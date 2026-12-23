// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';
import 'dart:math' as math;

import 'package:bogner_chess/core/analysis/analysis_parser.dart';
import 'package:bogner_chess/core/analysis/analysis_view.dart';
import 'package:bogner_chess/core/chess/board_page.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/eval_bar.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/accuracy_chip.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/analysis_status/domain/workflow_tracker_providers.dart';
import 'package:bogner_chess/features/game_detail/game_detail.dart';
import 'package:bogner_chess/features/teaching/teaching.dart';
import 'package:bogner_chess/features/usage/usage.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:dartchess/dartchess.dart' show Position, Side;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/review_board.dart';
import '../domain/review_controller.dart';
import '../domain/review_repository.dart';
import 'coach_chat_sheet.dart';
import 'coach_tab.dart';
import 'engine_facts.dart';
import 'eval_graph.dart';
import 'moves_tab.dart';
import 'review_colors.dart';
import 'review_controls.dart';
import 'review_ids.dart';
import 'review_l10n.dart';
import 'summary_tab.dart';

/// The review screen of one analysed game (AN-3 to AN-7): the board, the
/// evaluation graph, and below them the coach, the moves and the summary.
///
/// The coach is the star and the engine is its evidence: the screen opens on
/// the coach tab, the prominent buttons and a swipe move between the moments
/// the coach picked, and evaluations appear in words.
class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({
    super.key,
    required this.gameId,
    this.initialPly,
    this.openChat = false,
    this.teacherLinkId,
  });

  /// The server id of the game, from the route `/games/:id/review`.
  final String gameId;

  /// Set when a teacher reads a game a student shares with them (from the
  /// student page): read-only, see [ReviewTarget].
  final String? teacherLinkId;

  /// The move to open at (the position after it), from `?ply=`: the mistakes
  /// dashboard links to single moves. Null opens at the start.
  final int? initialPly;

  /// Opens the chat about [initialPly] once the review is shown.
  final bool openChat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final target = ReviewTarget(gameId, teacherLinkId: teacherLinkId);
    final data = ref.watch(reviewDataProvider(target));
    void retry() => ref.invalidate(reviewDataProvider(target));

    // A stage that landed is a document with more in it — or, on a screen
    // that was opened before the first one was stored, the first document
    // there is. This listen sits here, above every state of the screen: in
    // the body it would only run once something had loaded, and a review
    // opened while the engine was still on stage 1 would stay on "nothing
    // available" although the assembly arrived seconds later.
    //
    // The run ids are compared as one string, because two equal maps are not
    // `==` and the tracker hands over a new map on every poll.
    ref.listen(
      trackedWorkflowsProvider.select(
        // A student's game is not tracked on the teacher's device.
        (workflows) =>
            target.isTeacher ? null : _readyRunIds(workflows[gameId]),
      ),
      (previous, next) {
        if (previous != next) {
          ref.invalidate(reviewDataProvider(target));
        }
      },
    );

    // A document that is being reloaded — a stage landed, so there is more to
    // show — keeps the screen up. Only a load with nothing to show at all
    // falls back to the skeleton, or the reader would watch it flash three
    // times while the pipeline runs.
    final loaded = data is AsyncError<ReviewData> ? null : data.value;
    return switch (loaded) {
      final value? when value.result is! AnalysisInvalid => _ReviewBody(
        target: target,
        initialPly: initialPly,
        openChat: openChat && !target.isTeacher,
      ),
      final _? => _Frame(
        child: ErrorRetry(message: l10n.reviewInvalidMessage, onRetry: retry),
      ),
      null => switch (data) {
        AsyncError() => _Frame(child: ErrorRetry(onRetry: retry)),
        _ => const _Frame(child: _Skeleton()),
      },
    };
  }

  /// The ready run ids as one comparable string; null when no pipeline of
  /// this game is being watched.
  static String? _readyRunIds(AnalysisWorkflow? workflow) {
    if (workflow == null) return null;
    final parts = [
      for (final MapEntry(:key, :value) in workflow.readyRunIds.entries)
        '${key.name}:$value',
    ]..sort();
    return parts.join(',');
  }
}

/// App bar and safe area for the states without a document.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reviewTitle)),
      body: SafeArea(child: child),
    );
  }
}

/// The shape of the screen while the analysis loads. Static on purpose: a
/// cached analysis is there within a frame or two.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget block({double? height, double? width}) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
    );
    return Semantics(
      label: context.l10n.reviewLoading,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final board = _boardSize(constraints, fixed: 150);
          return Column(
            children: [
              SizedBox.square(
                dimension: board,
                child: ColoredBox(color: scheme.surfaceContainerHigh),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      block(height: EvalGraph.defaultHeight),
                      const SizedBox(height: AppSpacing.md),
                      block(height: 20, width: 180),
                      const SizedBox(height: AppSpacing.sm),
                      Flexible(child: block(height: 64)),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The height the coach panel below the board is guaranteed.
const _minPanelHeight = 150.0;

/// The board takes up to 60 % of the height, as wide as the screen allows;
/// less when the coach panel would not get its minimum. [reserve] is the
/// width beside the board (eval bar, margins). Never below 180 points.
double _boardSize(
  BoxConstraints constraints, {
  required double fixed,
  double reserve = 0,
}) {
  final width = constraints.maxWidth - reserve;
  final byHeight = constraints.maxHeight - fixed - _minPanelHeight;
  return math.max(
    math.min(width, math.min(constraints.maxHeight * 0.6, byHeight)),
    math.min(width, 180),
  );
}

class _ReviewBody extends ConsumerStatefulWidget {
  const _ReviewBody({
    required this.target,
    this.initialPly,
    this.openChat = false,
  });

  final ReviewTarget target;

  String get gameId => target.gameId;
  final int? initialPly;
  final bool openChat;

  @override
  ConsumerState<_ReviewBody> createState() => _ReviewBodyState();
}

class _ReviewBodyState extends ConsumerState<_ReviewBody> {
  static const BoardTheme _boardTheme = BoardTheme();

  @override
  void initState() {
    super.initState();
    // Without this the first board has no pieces for a frame.
    unawaited(precacheBoardTheme(_boardTheme).catchError((Object _) {}));
    if (widget.initialPly case final ply?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final controller = ref.read(
          reviewControllerProvider(widget.target).notifier,
        )..goTo(ply);
        final label = controller.document?.nodeAt(ply)?.moveLabel;
        if (widget.openChat && label != null) {
          unawaited(
            showCoachChat(
              context,
              gameId: widget.gameId,
              ply: ply,
              moveLabel: label,
            ),
          );
        }
      });
    }
  }

  /// Analysing is started where it is explained: `game_detail` owns the quota,
  /// e-mail and consent sheets, and reaches them through its feature barrel.
  /// One request covers "try again" and "analyse again" both: the server
  /// resumes wherever it stopped.
  void _analyse() {
    final controller = ref.read(
      gameDetailControllerProvider(widget.gameId).notifier,
    );
    unawaited(runAnalyse(context, controller));
  }

  /// Writes the coach's text again, for an account without a limit.
  void _rerunCoach() {
    final controller = ref.read(
      gameDetailControllerProvider(widget.gameId).notifier,
    );
    unawaited(runRerunCoach(context, controller));
  }

  /// The teaching entries of the menu: a student shares the game and
  /// writes to each teacher it is shared with. A teacher's comments and
  /// messages are buttons above the tabs instead ([_TeacherActions]).
  List<_MenuEntry> _menuEntries(BuildContext context) {
    final l10n = context.l10n;
    final gameId = widget.gameId;
    if (widget.target.teacherLinkId != null) return const [];
    final teachers = ref.watch(myTeachersProvider);
    if (teachers.isEmpty) return const [];
    final shared = ref.watch(gameSharesProvider(gameId)).value ?? const [];
    return [
      (
        identifier: ReviewIds.menuShare,
        icon: CupertinoIcons.person_2,
        label: l10n.teachingShareGame,
        onTap: () => unawaited(showShareGameSheet(context, gameId)),
      ),
      for (final link in teachers)
        if (shared.contains(link.id))
          (
            identifier: ReviewIds.menuMessagesWith(link.id),
            icon: CupertinoIcons.chat_bubble_2,
            label: l10n.teachingMessagesWithTeacher(
              link.other?.displayName ?? l10n.teachingProfileGone,
            ),
            onTap: () => unawaited(
              context.push(
                _threadLocation(
                  link.id,
                  gameId,
                  ref.read(reviewControllerProvider(widget.target)).ply,
                ),
              ),
            ),
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final teacher = widget.target.isTeacher;
    // Keeps the game screen's controller alive for as long as this screen is
    // up, so that a coach request started from here survives its own await.
    // A teacher has no game screen for a student's game.
    if (!teacher) {
      ref.listen(gameDetailControllerProvider(widget.gameId), (_, _) {});
    }
    final provider = reviewControllerProvider(widget.target);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final document = controller.document;
    final partial = controller.partial;

    ref.listen(provider.select((s) => s.feedbackFailures), (previous, next) {
      if (previous != null && next > previous) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.reviewFeedbackFailed)));
      }
    });

    final workflow = teacher
        ? null
        : ref.watch(trackedWorkflowsProvider)[widget.gameId];
    // Whoever is developing the coach's voice reads the new text here, so the
    // banner keeps a way to ask for one over a finished analysis. It costs a
    // quota per run, so only an account without one is offered it. The quota
    // is only asked about when there is a finished analysis to offer it on,
    // so an ordinary review still opens without that request.
    final stage = _StageBannerState.of(
      workflow,
      canRerunCoach:
          !teacher &&
          workflow?.isComplete == true &&
          ref.watch(usageProvider).value?.policy == UsagePolicy.unlimited,
    );

    final board = document != null
        ? ReviewBoard.of(document, state)
        : ReviewBoard.ofPartial(partial!, state);
    final textScale = MediaQuery.textScalerOf(context).scale(100) / 100;
    // Room for one line of the label style (16 px, about 23 px tall) with
    // its descenders: at 22 the eval graph below cut into the text.
    final statusHeight = 26 * textScale.clamp(1.0, 2.0);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 40 + 14 * textScale.clamp(1.0, 1.6),
        titleSpacing: 0,
        title: _Header(
          header: controller.data.header,
          document: document,
          fallbackResult: document?.result ?? partial?.result,
        ),
        actions: [
          // The shown position, a line or a chat answer's included, on the
          // free board.
          Semantics(
            identifier: ReviewIds.analyse,
            child: IconButton(
              icon: const Icon(CupertinoIcons.scope),
              tooltip: l10n.reviewAnalyse,
              onPressed: () => unawaited(
                context.push(
                  AppRoutes.analysisOf(board.position.fen, board.orientation),
                ),
              ),
            ),
          ),
          _Menu(
            state: state,
            controller: controller,
            entries: _menuEntries(context),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fixed =
                statusHeight +
                (document == null ? 0 : EvalGraph.defaultHeight + 8) +
                _ControlBar.height +
                (document == null ? 72 : _TabSelector.height) +
                (stage == null ? 0 : _StageBanner.heightOf(stage, textScale)) +
                4;
            // The engine's numbers sit in a row under the board.
            final factsRow = EngineFacts.rowHeight * textScale.clamp(1.0, 1.6);
            const barGap = 6.0;
            final variation = controller.currentVariation;
            final barEval = document == null
                ? null
                : variation?.eval ?? _evalAt(document, state.ply);
            // A position from a chat answer has its own eval, when known.
            final preview = state.preview;
            final shownEval = preview == null || document == null
                ? barEval
                : preview.eval ?? _evalOfPosition(document, preview.position);
            final wide = BoardPage.isWide(constraints.biggest);
            final boardSize = wide
                ? math.min(
                    constraints.maxHeight - 2 * AppSpacing.sm,
                    constraints.maxWidth * BoardPage.boardShare -
                        AppSpacing.page -
                        EvalBar.width -
                        barGap,
                  )
                : _boardSize(
                    constraints,
                    fixed: barEval == null ? fixed : fixed + factsRow,
                    reserve: barEval == null
                        ? 0
                        : 2 * AppSpacing.page + EvalBar.width + barGap,
                  );
            final boardView = BoardView(
              size: boardSize,
              position: board.position,
              orientation: board.orientation,
              lastMove: board.lastMove,
              arrows: board.arrows,
              glyphs: board.glyphs,
              theme: ref.watch(boardThemeProvider),
              animate: state.animate,
              semanticsLabels: boardLabelsOf(l10n),
            );
            final withBar = barEval != null && document != null;
            final Widget evalBar = shownEval == null
                ? const SizedBox(width: EvalBar.width)
                : EvalBar(
                    eval: shownEval,
                    height: boardSize,
                    orientation: board.orientation,
                    semanticLabel: l10n.evalWords(shownEval),
                  );
            // The facts are the game move's: not for a position from a chat
            // answer.
            Widget factsOf({required bool inRow}) => document == null
                ? const SizedBox.shrink()
                : switch ((variation ?? preview, document.nodeAt(state.ply))) {
                    (null, final node?) => EngineFacts(
                      node: node,
                      inRow: inRow,
                    ),
                    (null, null)
                        when state.ply == 0 && document.nodes.isNotEmpty =>
                      EngineFacts(
                        node: document.nodes.first,
                        atStart: true,
                        inRow: inRow,
                      ),
                    _ => const SizedBox.shrink(),
                  };
            final panel = Column(
              children: [
                SizedBox(
                  height: statusHeight,
                  child: _StatusLine(
                    document: document,
                    partial: partial,
                    state: state,
                    variation: controller.currentVariation,
                  ),
                ),
                if (document != null) ...[
                  EvalGraph(
                    series: document.evalSeries(),
                    currentPly: state.ply,
                    markers: _markers(context, document),
                    onPlySelected: controller.goTo,
                    semanticLabel: l10n.reviewGraphLabel,
                    semanticValueOf: (ply) =>
                        _evalWordsAt(context, l10n, document, ply),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (!teacher && stage != null && document != null) ...[
                  _StageBanner(
                    state: stage,
                    onAnalyse: _analyse,
                    onRerunCoach: _rerunCoach,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (widget.target.teacherLinkId case final linkId?)
                  _TeacherActions(
                    linkId: linkId,
                    gameId: widget.gameId,
                    ply: state.ply,
                  )
                else
                  TeacherCommentsBanners(gameId: widget.gameId),
                if (document != null)
                  _TabSelector(selected: state.tab, onSelect: controller.setTab)
                else
                  const _UpdateBanner(),
                const SizedBox(height: 4),
              ],
            );
            final tab = Expanded(
              child: _FadingEdge(
                child: switch ((document, state.tab)) {
                  (_?, ReviewTab.coach) => CoachTab(target: widget.target),
                  (final document?, ReviewTab.summary) => SummaryTab(
                    document: document,
                    source: controller.data.source,
                    onEvidence: controller.showEvidence,
                  ),
                  _ => MovesTab(
                    moves: document != null
                        ? _movesOf(context, document)
                        : _movesOfPartial(context, partial!),
                    currentPly: state.ply,
                    onSelect: controller.goTo,
                  ),
                },
              ),
            );
            final controls = _ControlBar(
              child: state.inLine
                  ? LineControls(
                      onExit: controller.exitLine,
                      onPrevious: controller.canLineBack
                          ? controller.linePrevious
                          : null,
                      onNext: controller.canLineForward
                          ? controller.lineNext
                          : null,
                    )
                  : ReviewControls(
                      showMoments: document != null,
                      onFirst: controller.canGoBack ? controller.first : null,
                      onPrevious: controller.canGoBack
                          ? controller.previous
                          : null,
                      onNext: controller.canGoForward ? controller.next : null,
                      onLast: controller.canGoForward ? controller.last : null,
                      onPreviousMoment: controller.previousMomentPly != null
                          ? controller.previousMoment
                          : null,
                      onNextMoment: controller.nextMomentPly != null
                          ? controller.nextMoment
                          : null,
                    ),
            );
            if (wide) {
              // Landscape on a wide screen: the board as tall as the page on
              // the left, everything else in a column beside it.
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.sm,
                      0,
                      AppSpacing.sm,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (withBar) ...[
                          evalBar,
                          const SizedBox(width: barGap),
                        ],
                        boardView,
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      children: [
                        if (withBar)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              0,
                              AppSpacing.sm,
                              AppSpacing.page,
                              AppSpacing.sm,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: boardSize * 0.3,
                              ),
                              child: SingleChildScrollView(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: factsOf(inRow: false),
                                ),
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(
                            right: AppSpacing.page,
                          ),
                          child: panel,
                        ),
                        tab,
                        controls,
                      ],
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: [
                if (!withBar)
                  boardView
                else
                  // Eval bar and board, the engine's numbers in a row below.
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.page,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            evalBar,
                            const SizedBox(width: barGap),
                            boardView,
                          ],
                        ),
                        SizedBox(
                          height: factsRow,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: factsOf(inRow: true),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.page,
                  ),
                  child: panel,
                ),
                tab,
                controls,
              ],
            );
          },
        ),
      ),
    );
  }

  /// The eval the analysis has for [position]: after a game move, or on one
  /// of its lines. Null when it has none.
  static EvalScore? _evalOfPosition(
    AnalysisDocument document,
    Position position,
  ) {
    // Placement, side, castling and en passant: the move counters may differ.
    String key(String fen) => fen.split(' ').take(4).join(' ');
    final fen = key(position.fen);
    for (final node in document.nodes) {
      if (key(node.fenAfter) == fen) return node.evalAfter;
    }
    for (final node in document.nodes) {
      for (final variation in node.variations) {
        if (variation.moves.any((m) => key(m.fenAfter) == fen)) {
          return variation.eval;
        }
      }
    }
    return null;
  }

  static EvalScore? _evalAt(AnalysisDocument document, int ply) =>
      document.nodeAt(ply)?.evalAfter ?? document.nodes.firstOrNull?.evalBefore;

  static String _evalWordsAt(
    BuildContext context,
    AppLocalizations l10n,
    AnalysisDocument document,
    int ply,
  ) {
    final node = document.nodeAt(ply);
    final eval = node?.evalAfter ?? document.nodes.firstOrNull?.evalBefore;
    return [
      if (node != null)
        context.displaySanInText(node.moveLabel)
      else
        l10n.reviewStartPosition,
      if (eval != null) l10n.evalWords(eval),
    ].join(', ');
  }

  static List<EvalGraphMarker> _markers(
    BuildContext context,
    AnalysisDocument document,
  ) {
    final colors = ReviewColors.of(context);
    return [
      for (final node in document.nodes)
        if (node.isCritical)
          EvalGraphMarker(node.ply, colors.ofGlyph(document.glyphFor(node))),
    ];
  }

  static List<MoveListEntry> _movesOf(
    BuildContext context,
    AnalysisDocument document,
  ) {
    final l10n = context.l10n;
    final colors = ReviewColors.of(context);
    return [
      for (final node in document.nodes)
        () {
          final glyph = document.glyphFor(node);
          final hasComment = node.commentIds.isNotEmpty;
          return MoveListEntry(
            ply: node.ply,
            moveNumber: node.moveNumber,
            isWhite: node.side == Side.white,
            san: context.displaySan(node.san),
            glyph: glyph?.symbol,
            glyphColor: colors.ofGlyph(glyph),
            hasComment: hasComment,
            semanticLabel: [
              context.displaySanInText(node.moveLabel),
              l10n.classificationWords(
                node.classification,
                praised: glyph == AnalysisGlyph.good,
              ),
              if (hasComment) l10n.reviewMoveHasComment,
            ].join(', '),
          );
        }(),
    ];
  }

  static List<MoveListEntry> _movesOfPartial(
    BuildContext context,
    PartialAnalysis partial,
  ) => [
    for (final move in partial.moves)
      () {
        final san = context.displaySan(move.san);
        return MoveListEntry(
          ply: move.ply,
          moveNumber: move.moveNumber,
          isWhite: move.side == Side.white,
          san: san,
          semanticLabel: move.side == Side.white
              ? '${move.moveNumber}. $san'
              : '${move.moveNumber}... $san',
        );
      }(),
  ];
}

/// Players, result and date, and the accuracy of both sides as small chips.
class _Header extends StatelessWidget {
  const _Header({
    required this.header,
    required this.document,
    required this.fallbackResult,
  });

  final GameHeaderInfo header;
  final AnalysisDocument? document;
  final GameResult? fallbackResult;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    String name(String? value, String side) =>
        value == null || value.trim().isEmpty
        ? l10n.reviewSideName(side)
        : value.trim();
    final date = header.date;
    final details = [
      ?l10n.resultWords(header.result, fallbackResult ?? GameResult.unfinished),
      if (date != null) DateFormat.yMd(l10n.localeName).format(date),
    ].join(' · ');

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${name(header.white, 'white')} – ${name(header.black, 'black')}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          // Tight lines: the header has to fit a toolbar at large text.
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        Row(
          children: [
            Flexible(
              child: Text(
                details,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.2,
                ),
              ),
            ),
            for (final side in Side.values)
              if (document?.accuracyOf(side) case final accuracy?)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.sm,
                  ),
                  child: AccuracyChip(
                    white: side == Side.white,
                    accuracy: accuracy,
                    identifier: 'review-accuracy-${side.name}',
                  ),
                ),
          ],
        ),
      ],
    );
  }
}

/// The teacher's two actions on a student's game, above the tabs:
/// comment on it (the main one) and the messages about it.
/// The thread about the game, with the move on the board attached.
String _threadLocation(String linkId, String gameId, int ply) => ply > 0
    ? AppRoutes.learnTeachingThreadAt(linkId, gameId, ply)
    : AppRoutes.learnTeachingThreadOf(linkId, gameId);

class _TeacherActions extends ConsumerWidget {
  const _TeacherActions({
    required this.linkId,
    required this.gameId,
    required this.ply,
  });

  final String linkId;
  final String gameId;

  /// The move on the board, for the messages.
  final int ply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Ended lessons: the teacher reads their comments, writes no new ones.
    final ended = ref.watch(teacherLinkEndedProvider(linkId));
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              identifier: ReviewIds.annotate,
              child: FilledButton.icon(
                onPressed: () => unawaited(
                  context.push(
                    AppRoutes.learnTeachingAnnotateOf(linkId, gameId),
                  ),
                ),
                icon: Icon(
                  ended ? CupertinoIcons.doc_text : CupertinoIcons.pencil,
                ),
                label: Text(
                  ended ? l10n.teachingAnnotationsView : l10n.teachingAnnotate,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Semantics(
            identifier: ReviewIds.messages,
            child: IconButton.outlined(
              tooltip: l10n.teachingMessages,
              onPressed: () =>
                  unawaited(context.push(_threadLocation(linkId, gameId, ply))),
              icon: const Icon(CupertinoIcons.chat_bubble_2),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Anna K. hat 6 Kommentare geschrieben · Lesen" above the tabs (TEACH-23),
/// one banner per teacher who published comments on the game; nothing
/// while there are none.
/// One entry of the review menu besides the board options: sharing for the
/// student, comments and messages for a teacher, messages to each teacher.
typedef _MenuEntry = ({
  String identifier,
  IconData icon,
  String label,
  VoidCallback onTap,
});

class _Menu extends StatelessWidget {
  const _Menu({
    required this.state,
    required this.controller,
    this.entries = const [],
  });

  final ReviewState state;
  final ReviewController controller;
  final List<_MenuEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasArrows = controller.document != null;
    return Semantics(
      identifier: ReviewIds.menu,
      child: PopupMenuButton<VoidCallback>(
        tooltip: l10n.reviewMenu,
        icon: const Icon(Icons.tune),
        onSelected: (action) => action(),
        itemBuilder: (context) => [
          if (hasArrows) ...[
            CheckedPopupMenuItem(
              value: controller.toggleBestArrow,
              checked: state.showBestArrow,
              child: Semantics(
                identifier: ReviewIds.menuBestArrow,
                child: Text(l10n.reviewShowBestArrow),
              ),
            ),
            CheckedPopupMenuItem(
              value: controller.togglePlayedArrow,
              checked: state.showPlayedArrow,
              child: Semantics(
                identifier: ReviewIds.menuPlayedArrow,
                child: Text(l10n.reviewShowPlayedArrow),
              ),
            ),
          ],
          PopupMenuItem(
            value: controller.flipBoard,
            child: Semantics(
              identifier: ReviewIds.menuFlip,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.swap_vert),
                title: Text(l10n.reviewFlipBoard),
              ),
            ),
          ),
          for (final entry in entries)
            PopupMenuItem(
              value: entry.onTap,
              child: Semantics(
                identifier: entry.identifier,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(entry.icon),
                  title: Text(entry.label),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Which move is on the board, with its verdict, and what the position is
/// worth, in words.
class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.document,
    required this.partial,
    required this.state,
    required this.variation,
  });

  final AnalysisDocument? document;
  final PartialAnalysis? partial;
  final ReviewState state;
  final Variation? variation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = ReviewColors.of(context);
    final document = this.document;
    final node = document?.nodeAt(state.ply);

    final String move;
    String? glyph;
    Color? glyphColor;
    String words = '';
    if (state.ply == 0) {
      move = l10n.reviewStartPosition;
    } else if (node != null) {
      move = context.displaySanInText(node.moveLabel);
      final g = document!.glyphFor(node);
      glyph = g?.symbol;
      glyphColor = colors.ofGlyph(g);
    } else {
      final partialMove = partial?.moves.elementAtOrNull(state.ply - 1);
      final san = partialMove == null
          ? ''
          : context.displaySan(partialMove.san);
      move = partialMove == null
          ? ''
          : partialMove.side == Side.white
          ? '${partialMove.moveNumber}. $san'
          : '${partialMove.moveNumber}... $san';
    }
    if (document != null && !state.inLine) {
      final eval = node?.evalAfter ?? document.nodes.firstOrNull?.evalBefore;
      if (eval != null) words = l10n.evalWords(eval);
    }

    final muted = theme.textTheme.labelLarge?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    );
    return Row(
      children: [
        // The move is short; the limit only matters at very large type.
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.5,
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: move),
                if (glyph != null)
                  TextSpan(
                    text: glyph,
                    style: TextStyle(color: glyphColor),
                  ),
              ],
            ),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.fade,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: state.inLine ? scheme.onSurfaceVariant : scheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            words,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.fade,
            textAlign: TextAlign.end,
            style: muted,
          ),
        ),
      ],
    );
  }
}

/// Coach | Moves | Summary, as one compact segmented row.
class _TabSelector extends StatelessWidget {
  const _TabSelector({required this.selected, required this.onSelect});

  static const double height = 36;

  final ReviewTab selected;
  final ValueChanged<ReviewTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final tabs = [
      (ReviewTab.coach, ReviewIds.tabCoach, l10n.reviewTabCoach),
      (ReviewTab.moves, ReviewIds.tabMoves, l10n.reviewTabMoves),
      (ReviewTab.summary, ReviewIds.tabSummary, l10n.reviewTabSummary),
    ];
    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: [
          for (final (tab, identifier, label) in tabs)
            Expanded(
              child: _TabButton(
                identifier: identifier,
                label: label,
                selected: tab == selected,
                onTap: () => onSelect(tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.identifier,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String identifier;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ReviewIdentified(
      identifier: identifier,
      label: label,
      selected: selected,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? scheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadii.md - 3),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.12),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.fade,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// The step buttons, pinned to the bottom edge where the thumb is.
class _ControlBar extends StatelessWidget {
  const _ControlBar({required this.child});

  static const double height = 52;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: child,
    );
  }
}

/// Lets the panel's content fade out towards the control bar while there is
/// more below, so that a text that goes on reads as "scroll me" and not as
/// cut off.
class _FadingEdge extends StatefulWidget {
  const _FadingEdge({required this.child});

  final Widget child;

  @override
  State<_FadingEdge> createState() => _FadingEdgeState();
}

class _FadingEdgeState extends State<_FadingEdge> {
  static const double _extent = 20;

  bool _moreBelow = false;

  bool _onMetrics(ScrollMetrics metrics) {
    if (metrics.axis != Axis.vertical) return false;
    final moreBelow = metrics.extentAfter > 6;
    if (moreBelow != _moreBelow) setState(() => _moreBelow = moreBelow);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _onMetrics(n.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) => _onMetrics(n.metrics),
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            if (_moreBelow)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _extent,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [surface.withValues(alpha: 0), surface],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What the banner above the tabs says, and what it offers.
///
/// Three cases and no more: the coach is still writing, the analysis stopped,
/// the moves moved on. A finished analysis says nothing — the text is in the
/// coach tab, where the reader is looking.
enum _StageBannerState {
  coachWriting,
  failed,
  stale,

  /// A finished analysis of an account without a limit: nothing to report,
  /// only the offer to write the coach's text again.
  rerunCoach;

  /// Null when there is nothing to report.
  ///
  /// [canRerunCoach] is the one case that shows a banner over a finished
  /// analysis: the way to read a new coach text in place while the voice is
  /// being developed.
  static _StageBannerState? of(
    AnalysisWorkflow? workflow, {
    required bool canRerunCoach,
  }) {
    if (workflow == null) {
      return null;
    }
    switch (workflow.workflowState) {
      case AnalysisWorkflowState.stale:
        return stale;
      case AnalysisWorkflowState.failed:
        return failed;
      case AnalysisWorkflowState.analysing:
        // Something is running and the reader is already looking at a
        // document, so what is running is the part that is still missing.
        return coachWriting;
      case AnalysisWorkflowState.ready:
      case AnalysisWorkflowState.idle:
      case AnalysisWorkflowState.unknown:
        return workflow.coachReady && canRerunCoach ? rerunCoach : null;
    }
  }
}

/// One line above the tabs: whether anything is still coming, and the one
/// thing to do about it.
///
/// Mutually exclusive with [_UpdateBanner], which only shows when there is no
/// document at all.
class _StageBanner extends StatelessWidget {
  const _StageBanner({
    required this.state,
    required this.onAnalyse,
    required this.onRerunCoach,
  });

  final _StageBannerState state;

  /// Analyses the game again, which the server resumes where it stopped.
  final VoidCallback onAnalyse;
  final VoidCallback onRerunCoach;

  /// What the board layout has to leave for it. Scaled like the status line,
  /// and capped, so a huge text setting shrinks the board only so far.
  static double heightOf(_StageBannerState state, double textScale) {
    final text = 34 * textScale.clamp(1.0, 2.0);
    // A banner with an action is at least as tall as its tap target.
    final content = state == _StageBannerState.coachWriting
        ? text
        : math.max(text, _actionHeight);
    return content + AppSpacing.sm;
  }

  /// The least height of the banner's button: a full tap target.
  static const double _actionHeight = 44;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    // Null for the one state whose whole banner is its action: a finished
    // analysis has no news, only the offer to write the coach text again.
    final (String, IconData, Color)? line = switch (state) {
      _StageBannerState.rerunCoach => null,
      _StageBannerState.coachWriting => (
        l10n.reviewStageCoachWriting,
        Icons.edit_outlined,
        theme.colorScheme.onSurfaceVariant,
      ),
      _StageBannerState.failed => (
        l10n.reviewAnalysisFailed,
        Icons.error_outline,
        theme.colorScheme.error,
      ),
      _StageBannerState.stale => (
        l10n.reviewStageStale,
        Icons.history,
        colors.warning,
      ),
    };
    // Its identifier, its label, what it does, and the icon it carries when
    // it stands on its own rather than at the end of a line of text.
    final (String, String, VoidCallback, IconData?)? action = switch (state) {
      _StageBannerState.failed => (
        ReviewIds.stageRetry,
        l10n.reviewStageRetry,
        onAnalyse,
        null,
      ),
      _StageBannerState.stale => (
        ReviewIds.stageRetry,
        l10n.gameDetailReanalyse,
        onAnalyse,
        null,
      ),
      _StageBannerState.rerunCoach => (
        ReviewIds.stageRerunCoach,
        l10n.gameDetailRerunCoach,
        onRerunCoach,
        Icons.refresh,
      ),
      _StageBannerState.coachWriting => null,
    };
    return Semantics(
      container: true,
      identifier: ReviewIds.stageBanner,
      child: Row(
        children: [
          if (line case (final text, final icon, final color)) ...[
            Icon(icon, size: 16, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(color: color),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          if (action case (final id, final label, final onTap, final icon))
            // On its own the button takes the width, so that its label is
            // laid out against the screen and not against its own text.
            if (line == null)
              Expanded(child: _button(id, label, onTap, icon))
            else
              _button(id, label, onTap, icon),
        ],
      ),
    );
  }

  /// The banner's action. One line always: [heightOf] reserves the banner's
  /// height before the board is measured, so a label that wrapped would push
  /// the panel below out of the layout. A long translation therefore ends in
  /// an ellipsis rather than in an overflow.
  Widget _button(
    String identifier,
    String label,
    VoidCallback onTap,
    IconData? icon,
  ) {
    final style = TextButton.styleFrom(
      alignment: icon == null ? null : Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      minimumSize: const Size(48, _actionHeight),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    return ReviewIdentified(
      identifier: identifier,
      label: label,
      onTap: onTap,
      child: icon == null
          ? TextButton(onPressed: onTap, style: style, child: text)
          : TextButton.icon(
              onPressed: onTap,
              style: style,
              icon: Icon(icon, size: 16),
              label: text,
            ),
    );
  }
}

/// The analysis is of a newer major version: board and moves still work.
class _UpdateBanner extends StatelessWidget {
  const _UpdateBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Semantics(
      container: true,
      identifier: ReviewIds.updateBanner,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 4,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: colors.warning,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Row(
          children: [
            Icon(Icons.system_update, size: 20, color: colors.onWarning),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                context.l10n.reviewUpdateBanner,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onWarning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
