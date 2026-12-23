// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/analysis/analysis_parser.dart';
import 'package:bogner_chess/core/analysis/analysis_view.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/review_providers.dart';
import '../data/teacher_review_repository.dart';
import 'mentioned_moves.dart';
import 'review_repository.dart';
import 'review_state.dart';
import 'review_target.dart';

export 'mentioned_moves.dart';
export 'review_state.dart';
export 'review_target.dart';

const _log = Log('review');

/// Loads the analysis of one game. No automatic retry: the screen has a
/// retry button, and a repository that is not wired fails every time.
final reviewDataProvider = FutureProvider.autoDispose
    .family<ReviewData, ReviewTarget>(
      (ref, target) => switch (target.teacherLinkId) {
        final linkId? =>
          ref
              .watch(teacherReviewRepositoryProvider)
              .load(linkId, target.gameId),
        null => ref.watch(reviewRepositoryProvider).load(target.gameId),
      },
      retry: (_, _) => null,
    );

/// The games whose review was reported in this session. It lives outside the
/// controller, which goes away with its screen: a game that is opened again,
/// or whose document is loaded again, is not reported a second time.
final _reportedReviewsProvider = Provider<Set<String>>((ref) => {});

/// The state of the review screen of one game. Only read it once
/// [reviewDataProvider] has a value; the screen does.
final reviewControllerProvider = NotifierProvider.autoDispose
    .family<ReviewController, ReviewState, ReviewTarget>(ReviewController.new);

class ReviewController extends Notifier<ReviewState> {
  ReviewController(this.target);

  final ReviewTarget target;

  String get gameId => target.gameId;

  late ReviewData _data;

  /// Newest rating request per comment, so that the rollback of an old
  /// failure does not undo a newer tap.
  final Map<String, int> _ratingSeq = {};

  /// The key moments shown so far. The review is reported when every moment
  /// has been on the board, once per game ([_reportedReviewsProvider]).
  final Set<int> _momentsShown = {};

  ReviewData get data => _data;

  /// The document, or null when the analysis is of a newer major version (or
  /// invalid): then there is only a board and a move list.
  AnalysisDocument? get document => switch (_data.result) {
    AnalysisSupported(:final document) => document,
    _ => null,
  };

  PartialAnalysis? get partial => switch (_data.result) {
    AnalysisNewerMajor(:final partial) => partial,
    _ => null,
  };

  int get plyCount => document?.plyCount ?? partial?.moves.length ?? 0;

  /// An engine assembly the coach has not written on: the coach tab would be
  /// one engine fact per move and no comment anywhere.
  bool get _opensOnMoves =>
      _data.source == AnalysisSource.engine &&
      (document?.comments.isEmpty ?? true);

  /// Whether the document has any coach text at all. The coach tab turns its
  /// last button into "Ask the coach" when it has not.
  bool get hasCoachText => document?.comments.isNotEmpty ?? false;

  @override
  ReviewState build() {
    _data = ref.watch(reviewDataProvider(target)).requireValue;
    // The document is loaded again whenever a stage of the analysis lands, up
    // to three times while the reader is already in the game: the place on
    // the board, the tab and the toggles are theirs and stay.
    if (stateOrNull case final previous?) return _carriedOver(previous);
    return ReviewState(
      // The coach is the star, so the coach tab opens — unless there is no
      // coach yet. An engine assembly without a single comment has nothing to
      // show there, and the move list with the eval graph is what the three
      // engine stages actually produced.
      tab: document == null || _opensOnMoves
          ? ReviewTab.moves
          : ReviewTab.coach,
      feedback: {
        for (final MapEntry(:key, :value) in _data.myFeedback.entries)
          key: ?value,
      },
    );
  }

  /// [previous] on the document that was just loaded: everything the new
  /// document still has. The ratings stay as the reader left them, because a
  /// tap that is still on its way is not in the loaded ones yet.
  ReviewState _carriedOver(ReviewState previous) {
    final ply = previous.ply.clamp(0, plyCount);
    final moved = ply != previous.ply;

    var line = moved ? null : previous.line;
    if (line != null) {
      final moves = document
          ?.nodeAt(line.ply)
          ?.variationById(line.variationId)
          ?.moves;
      line = moves == null || moves.isEmpty
          ? null
          : line.withIndex(line.index.clamp(0, moves.length));
    }

    final selected = previous.selectedCommentId;
    return previous.copyWith(
      ply: ply,
      // The same position again: nothing to slide.
      animate: false,
      line: () => line,
      preview: moved ? () => null : null,
      selectedCommentId: () =>
          !moved && document?.commentsById[selected]?.ply == ply
          ? selected
          : _firstCommentAt(ply),
      // Without a readable document there is only the move list.
      tab: document == null ? ReviewTab.moves : null,
    );
  }

  // ---- main line ----------------------------------------------------------

  /// Shows the position after [ply] (clamped) and leaves the line viewer.
  void goTo(int ply, {ReviewTab? tab}) {
    final target = ply.clamp(0, plyCount);
    final from = state.inLine ? null : state.ply;
    state = state.copyWith(
      ply: target,
      // Pieces slide for a single step; a jump just shows the new position.
      animate: from != null && (from - target).abs() == 1,
      line: () => null,
      preview: () => null,
      selectedCommentId: () => _firstCommentAt(target),
      tab: tab,
    );
    _noteShown(target);
  }

  /// Reports the review once every key moment has been on the board, or the
  /// last move when the analysis picked none.
  void _noteShown(int ply) {
    final moments = document?.criticalPlies;
    // A teacher's look is not the student's review.
    if (moments == null || target.isTeacher) return;
    final reported = ref.read(_reportedReviewsProvider);
    if (reported.contains(gameId)) return;
    if (moments.isEmpty) {
      if (ply < plyCount) return;
    } else {
      _momentsShown.add(ply);
      if (!moments.every(_momentsShown.contains)) return;
    }
    if (_reporting || _reportFailures >= _maxReportFailures) return;
    _reporting = true;
    final log = ref.read(reviewLogProvider);
    unawaited(() async {
      try {
        await log.reviewed(gameId);
        // Only now: a report that failed (offline) is sent again the next
        // time a moment is shown, on this screen or a later one.
        reported.add(gameId);
      } on Object catch (e) {
        _log.warning('review not recorded', error: e);
        _reportFailures++;
      } finally {
        _reporting = false;
      }
    }());
  }

  /// A report of this review is on its way.
  bool _reporting = false;

  /// Failed reports on this screen; after a few it stops asking with every
  /// step through the game.
  int _reportFailures = 0;
  static const int _maxReportFailures = 3;

  void next() => goTo(state.ply + 1);
  void previous() => goTo(state.ply - 1);
  void first() => goTo(0);
  void last() => goTo(plyCount);

  bool get canGoBack => state.ply > 0;
  bool get canGoForward => state.ply < plyCount;

  int? get nextMomentPly => document?.nextCritical(state.ply);
  int? get previousMomentPly => document?.previousCritical(state.ply);

  /// Jumps to the next key moment and brings the coach forward. Returns
  /// false when there is none.
  bool nextMoment() => _toMoment(nextMomentPly);

  bool previousMoment() => _toMoment(previousMomentPly);

  bool _toMoment(int? ply) {
    if (ply == null) return false;
    goTo(ply, tab: ReviewTab.coach);
    return true;
  }

  /// A tap on an evidence chip of a lesson.
  void showEvidence(int ply) => goTo(ply, tab: ReviewTab.coach);

  void selectComment(String commentId) {
    if (document?.commentsById[commentId]?.ply != state.ply) return;
    state = state.copyWith(selectedCommentId: () => commentId);
  }

  String? _firstCommentAt(int ply) =>
      document?.nodeAt(ply)?.commentIds.firstOrNull;

  // ---- line viewer --------------------------------------------------------

  /// The variation the line viewer is in, or null.
  Variation? get currentVariation {
    final line = state.line;
    if (line == null) return null;
    return document?.nodeAt(line.ply)?.variationById(line.variationId);
  }

  /// Opens variation [variationId] of the current ply with its first move
  /// played: that move is the point of the line. With [index], after that
  /// many of its moves (clamped). With [keepsComment] only the board enters
  /// the line and the coach panel keeps the comment. Does nothing for an id
  /// the node does not have.
  void enterLine(
    String variationId, {
    int index = 1,
    bool keepsComment = false,
  }) {
    final variation = document?.nodeAt(state.ply)?.variationById(variationId);
    if (variation == null || variation.moves.isEmpty) return;
    state = state.copyWith(
      preview: () => null,
      line: () => LineCursor(
        ply: state.ply,
        variationId: variationId,
        index: index.clamp(1, variation.moves.length),
        keepsComment: keepsComment,
      ),
      animate: true,
      tab: ReviewTab.coach,
    );
  }

  /// A tap on a move the coach mentions: the board shows the position that
  /// move leads to, on the main line or inside the line it belongs to, and
  /// the coach panel keeps the comment. The targets come from
  /// [mentionedMoveTargets] on a comment of the current ply; a line of
  /// another ply is ignored.
  void showMove(MoveTarget target) {
    switch (target) {
      case MainLineTarget(:final ply):
        goTo(ply, tab: ReviewTab.coach);
      case LineTarget(:final cursor):
        if (cursor.ply != state.ply) return;
        enterLine(cursor.variationId, index: cursor.index, keepsComment: true);
      case PositionTarget():
        state = state.copyWith(preview: () => target, animate: false);
    }
  }

  /// Leaves a position a chat answer put on the board.
  void clearPreview() {
    if (state.preview == null) return;
    state = state.copyWith(preview: () => null, animate: false);
  }

  /// Whether the board shows the position [target] leads to.
  bool showsMove(MoveTarget target) => switch (target) {
    MainLineTarget(:final ply) =>
      !state.inLine && state.preview == null && state.ply == ply,
    PositionTarget() => state.preview == target,
    LineTarget(:final cursor) =>
      state.line?.ply == cursor.ply &&
          state.line?.variationId == cursor.variationId &&
          state.line?.index == cursor.index,
  };

  void lineGoTo(int index) {
    final line = state.line;
    final variation = currentVariation;
    if (line == null || variation == null) return;
    final target = index.clamp(0, variation.moves.length);
    state = state.copyWith(
      line: () => line.withIndex(target),
      animate: (target - line.index).abs() == 1,
    );
  }

  void lineNext() => lineGoTo((state.line?.index ?? 0) + 1);
  void linePrevious() => lineGoTo((state.line?.index ?? 0) - 1);

  bool get canLineBack => (state.line?.index ?? 0) > 0;
  bool get canLineForward =>
      (state.line?.index ?? 0) < (currentVariation?.moves.length ?? 0);

  /// Back to the main-line position the line started from.
  void exitLine() {
    if (!state.inLine) return;
    state = state.copyWith(line: () => null, animate: false);
  }

  // ---- toggles ------------------------------------------------------------

  void setTab(ReviewTab tab) {
    if (document == null && tab != ReviewTab.moves) return;
    // The line viewer lives on the coach tab; the other tabs are about the
    // game itself.
    final leaveLine = state.inLine && tab != ReviewTab.coach;
    state = state.copyWith(
      tab: tab,
      line: leaveLine ? () => null : null,
      animate: leaveLine ? false : null,
    );
  }

  void toggleBestArrow() =>
      state = state.copyWith(showBestArrow: !state.showBestArrow);

  void togglePlayedArrow() =>
      state = state.copyWith(showPlayedArrow: !state.showPlayedArrow);

  void flipBoard() =>
      state = state.copyWith(flipped: !state.flipped, animate: false);

  // ---- feedback -----------------------------------------------------------

  /// A tap on a thumb: the same thumb again withdraws the rating. The state
  /// changes at once; if the sink fails it goes back to what it was and
  /// [ReviewState.feedbackFailures] counts up.
  Future<void> rate(String commentId, CommentRating rating) async {
    // The ratings are the student's; a teacher's screen shows none.
    if (target.isTeacher) return;
    final before = state.feedback[commentId];
    final after = before == rating ? null : rating;
    final seq = (_ratingSeq[commentId] ?? 0) + 1;
    _ratingSeq[commentId] = seq;
    _setRating(commentId, after);

    try {
      await ref.read(feedbackSinkProvider).rate(commentId, after);
    } on Object catch (error, stack) {
      _log.warning('rating was not accepted', error: error, stackTrace: stack);
      if (!ref.mounted) return;
      if (_ratingSeq[commentId] == seq) _setRating(commentId, before);
      state = state.copyWith(feedbackFailures: state.feedbackFailures + 1);
    }
  }

  void _setRating(String commentId, CommentRating? rating) {
    final feedback = Map<String, CommentRating>.of(state.feedback);
    if (rating == null) {
      feedback.remove(commentId);
    } else {
      feedback[commentId] = rating;
    }
    state = state.copyWith(feedback: Map.unmodifiable(feedback));
  }
}
