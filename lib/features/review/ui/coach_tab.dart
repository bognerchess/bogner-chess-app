// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/analysis/analysis_parser.dart';
import 'package:bogner_chess/core/analysis/analysis_view.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/review_controller.dart';
import '../domain/review_repository.dart';
import 'coach_chat_sheet.dart';
import 'line_panel.dart';
import 'review_colors.dart';
import 'review_ids.dart';
import 'review_l10n.dart';

/// The coach's panel: the comment on the current move, or the open line, or
/// (on a move the coach said nothing about) one engine fact and the way to
/// the next key moment. A horizontal swipe moves between key moments.
class CoachTab extends ConsumerWidget {
  const CoachTab({super.key, required this.target});

  /// A teacher's target is read-only: no ratings, no chat.
  final ReviewTarget target;

  String get gameId => target.gameId;

  /// Fling speed, in logical pixels per second, that counts as a swipe.
  static const double _swipeVelocity = 250;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = reviewControllerProvider(target);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final document = controller.document;
    if (document == null) return const SizedBox.shrink();

    final variation = controller.currentVariation;
    final node = document.nodeAt(state.ply);
    final comments = document.commentsAt(state.ply);

    final Widget content;
    final Key contentKey;
    final line = state.line;
    if (line != null &&
        !line.keepsComment &&
        variation != null &&
        node != null) {
      contentKey = ValueKey('line-${state.line!.variationId}');
      content = LinePanel(
        variation: variation,
        label: _labelOf(document, node, variation),
        index: state.line!.index,
        onSelect: controller.lineGoTo,
      );
    } else if (comments.isNotEmpty) {
      contentKey = ValueKey('comments-${state.ply}');
      final moments = document.criticalPlies;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, comment) in comments.indexed) ...[
            if (index > 0) const Divider(height: AppSpacing.lg),
            CommentCard(
              comment: comment,
              node: node!,
              glyph: document.glyphFor(node),
              momentIndex: moments.indexOf(state.ply) + 1,
              momentCount: moments.length,
              // Identifiers must be unique on screen: only the selected
              // comment carries the plain ones.
              primary:
                  comment.id == state.selectedCommentId ||
                  (index == 0 &&
                      !comments.any((c) => c.id == state.selectedCommentId)),
              rating: state.feedback[comment.id],
              moveTargets: mentionedMoveTargets(document, comment),
              lineMoveTargets: {
                for (final line in comment.lines)
                  if (line.text != null)
                    line.variationId: mentionedMoveTargets(
                      document,
                      comment,
                      preferLine: line.variationId,
                    ),
              },
              showsMove: controller.showsMove,
              onSelect: () => controller.selectComment(comment.id),
              onRate: target.isTeacher
                  ? null
                  : (rating) => controller.rate(comment.id, rating),
              onShowMove: (target) {
                controller
                  ..selectComment(comment.id)
                  ..showMove(target);
              },
              onShowLine: (variationId) {
                controller
                  ..selectComment(comment.id)
                  ..enterLine(variationId);
              },
            ),
          ],
        ],
      );
    } else {
      contentKey = ValueKey('fact-${state.ply}');
      content = _EngineFact(
        document: document,
        node: node,
        hasNextMoment: controller.nextMomentPly != null,
        hasCoachText: controller.hasCoachText,
        onNextMoment: controller.nextMoment,
        onOpenSummary: () => controller.setTab(ReviewTab.summary),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() < _swipeVelocity) return;
        final forward = velocity < 0;
        // While the comment stays on screen a swipe steps the board through
        // the line the reader opened from the text.
        if (state.inLine) {
          forward ? controller.lineNext() : controller.linePrevious();
        } else {
          forward ? controller.nextMoment() : controller.previousMoment();
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: SingleChildScrollView(
          key: contentKey,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.xs,
            AppSpacing.page,
            AppSpacing.sm + 4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              content,
              // The chat is the student's coach; a teacher has none here.
              if (!target.isTeacher &&
                  state.ply > 0 &&
                  node != null &&
                  !(line != null && !line.keepsComment))
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      // A move the coach said nothing about: one tap gets
                      // the coach's standard explanation of it.
                      if (comments.isEmpty)
                        Semantics(
                          identifier: ReviewIds.explainMove,
                          child: FilledButton.tonalIcon(
                            icon: const Icon(Icons.auto_awesome, size: 18),
                            label: Text(context.l10n.reviewExplainMove),
                            onPressed: () => showCoachChat(
                              context,
                              gameId: gameId,
                              ply: state.ply,
                              moveLabel: node.moveLabel,
                              explain: true,
                            ),
                          ),
                        ),
                      Semantics(
                        identifier: ReviewIds.askCoach,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.chat_bubble_outline, size: 18),
                          label: Text(context.l10n.coachChatAsk),
                          onPressed: () => showCoachChat(
                            context,
                            gameId: gameId,
                            ply: state.ply,
                            moveLabel: node.moveLabel,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The label the coach gave the line, or the kind in words for a line no
  /// comment refers to.
  static String? _labelOf(
    AnalysisDocument document,
    AnalysisNode node,
    Variation variation,
  ) {
    for (final comment in document.commentsOf(node)) {
      for (final line in comment.lines) {
        if (line.variationId == variation.id && line.label.isNotEmpty) {
          return line.label;
        }
      }
    }
    return null;
  }
}

/// One coach comment. A fallback comment (written from a template when the
/// model's text did not pass verification) looks exactly the same: the
/// player is not bothered with how the text came about.
class CommentCard extends StatelessWidget {
  const CommentCard({
    super.key,
    required this.comment,
    required this.node,
    required this.glyph,
    required this.momentIndex,
    required this.momentCount,
    required this.primary,
    required this.rating,
    required this.moveTargets,
    required this.lineMoveTargets,
    required this.showsMove,
    required this.onSelect,
    required this.onRate,
    required this.onShowLine,
    required this.onShowMove,
  });

  final CoachComment comment;
  final AnalysisNode node;
  final AnalysisGlyph? glyph;

  /// 1-based position among the key moments; 0 when the ply is not one.
  final int momentIndex;
  final int momentCount;
  final bool primary;
  final CommentRating? rating;

  /// Where a tap on each of the comment's mentioned moves takes the board
  /// (`mentionedMoveTargets`). A move that is not in here is plain text.
  final Map<String, MoveTarget> moveTargets;

  /// The same for the explanation of each line that has one, by variation
  /// id: a move there goes to that line first.
  final Map<String, Map<String, MoveTarget>> lineMoveTargets;

  /// Whether the board shows the position of a target: that move is marked
  /// in the text.
  final bool Function(MoveTarget target) showsMove;

  final VoidCallback onSelect;

  /// Null hides the thumbs (a teacher reading a student's game).
  final ValueChanged<CommentRating>? onRate;
  final ValueChanged<String> onShowLine;
  final ValueChanged<MoveTarget> onShowMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = ReviewColors.of(context);
    final themeLabel = l10n.themeWords(comment.theme);
    final verdictColor = comment.isPositive
        ? colors.positive
        : colors.ofGlyph(glyph);
    final suffix = primary ? '' : '-${comment.id}';

    return Semantics(
      container: true,
      identifier: '${ReviewIds.commentCard}$suffix',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: primary ? null : onSelect,
        // No box around the comment: the panel is the coach's, and a card
        // inside it would cost a line of text on a small phone.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      VerdictPill(
                        symbol: glyph?.symbol,
                        label: l10n.classificationWords(
                          node.classification,
                          praised: comment.isPositive,
                        ),
                        color: verdictColor,
                      ),
                      if (themeLabel != null) _ThemeChip(label: themeLabel),
                    ],
                  ),
                ),
                if (onRate case final rate?) ...[
                  _Thumb(
                    identifier: '${ReviewIds.thumbUp}$suffix',
                    label: l10n.reviewThumbUp,
                    icon: Icons.thumb_up_outlined,
                    selectedIcon: Icons.thumb_up,
                    selected: rating == CommentRating.up,
                    onTap: () => rate(CommentRating.up),
                  ),
                  _Thumb(
                    identifier: '${ReviewIds.thumbDown}$suffix',
                    label: l10n.reviewThumbDown,
                    icon: Icons.thumb_down_outlined,
                    selectedIcon: Icons.thumb_down,
                    selected: rating == CommentRating.down,
                    onTap: () => rate(CommentRating.down),
                  ),
                ],
              ],
            ),
            if (comment.title.isNotEmpty) ...[
              Text(
                context.displaySanInText(comment.title),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            MoveLinkText(
              text: comment.text,
              movesMentioned: comment.movesMentioned,
              moveTargets: moveTargets,
              showsMove: showsMove,
              identifierSuffix: suffix,
              onShowMove: onShowMove,
            ),
            // The lines the coach explained: one block each, under the
            // comment, with the line's moves tappable like those above.
            for (final line in comment.lines)
              if (line.text case final text?)
                if (node.variationById(line.variationId) case final variation?)
                  _LineExplanation(
                    variation: variation,
                    explanation: MoveLinkText(
                      text: text,
                      movesMentioned: comment.movesMentioned,
                      moveTargets:
                          lineMoveTargets[line.variationId] ?? const {},
                      showsMove: showsMove,
                      identifierSuffix: '-${variation.id}$suffix',
                      onShowMove: onShowMove,
                    ),
                    button: _LineButton(
                      identifier:
                          '${ReviewIds.commentLine(variation.id)}$suffix',
                      label: line.label,
                      variation: variation,
                      onTap: () => onShowLine(variation.id),
                    ),
                  ),
            if (comment.lines.any((line) => line.text == null)) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final line in comment.lines)
                    if (line.text == null)
                      if (node.variationById(line.variationId)
                          case final variation?)
                        _LineButton(
                          identifier:
                              '${ReviewIds.commentLine(variation.id)}$suffix',
                          label: line.label,
                          variation: variation,
                          onTap: () => onShowLine(variation.id),
                        ),
                ],
              ),
            ],
            if (comment.lines.every((line) => line.text != null) &&
                comment.lines.isNotEmpty)
              const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.reviewCoachAiNote,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (momentIndex > 0)
                  Text(
                    '$momentIndex/$momentCount',
                    semanticsLabel: l10n.reviewMomentCounter(
                      momentIndex,
                      momentCount,
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The comment's text with its mentioned moves emphasised, and those the
/// board has a position for tappable: a tap shows that position, on the main
/// line or inside the engine line the move belongs to.
class MoveLinkText extends StatefulWidget {
  const MoveLinkText({
    super.key,
    required this.text,
    required this.movesMentioned,
    required this.moveTargets,
    required this.showsMove,
    required this.identifierSuffix,
    required this.onShowMove,
  });

  final String text;

  /// The comment's `moves_mentioned`: the moves that are emphasised.
  final List<String> movesMentioned;
  final Map<String, MoveTarget> moveTargets;
  final bool Function(MoveTarget target) showsMove;
  final String identifierSuffix;
  final ValueChanged<MoveTarget> onShowMove;

  @override
  State<MoveLinkText> createState() => _MoveLinkTextState();
}

class _MoveLinkTextState extends State<MoveLinkText> {
  /// One recognizer per tappable move (keyed by the SAN as sent), kept across
  /// builds because a recognizer must be disposed.
  final Map<String, TapGestureRecognizer> _recognizers = {};

  @override
  void dispose() {
    for (final recognizer in _recognizers.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _recognizerFor(String san, MoveTarget target) {
    final recognizer = _recognizers.putIfAbsent(san, TapGestureRecognizer.new);
    recognizer.onTap = () => widget.onShowMove(target);
    return recognizer;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Both sides of the match are localised, so the German reader still gets
    // the German move in semi-bold; the SAN as sent is what the targets are
    // keyed by.
    final sanOf = {
      for (final move in widget.movesMentioned) context.displaySan(move): move,
    };
    final scheme = theme.colorScheme;
    final linkStyle = TextStyle(
      fontWeight: FontWeight.w700,
      color: scheme.primary,
    );
    // The move whose position is on the board: filled, like the current
    // move of the line viewer.
    final shownStyle = linkStyle.copyWith(
      color: scheme.onPrimary,
      background: Paint()..color = scheme.primary,
    );
    return Text.rich(
      TextSpan(
        children: emphasizeMoves(
          context.displaySanInText(widget.text),
          sanOf.keys.toList(),
          spanFor: (shown) {
            final san = sanOf[shown];
            final target = san == null ? null : widget.moveTargets[san];
            if (san == null || target == null) return null;
            final selected = widget.showsMove(target);
            return TextSpan(
              text: shown,
              style: selected ? shownStyle : linkStyle,
              recognizer: _recognizerFor(san, target),
              // No separate label: the span is its own semantics node, and a
              // label would also replace the move in the paragraph's plain
              // text. The reader hears the move and can activate it.
              semanticsIdentifier:
                  '${ReviewIds.commentMove(san)}${widget.identifierSuffix}',
            );
          },
        ),
      ),
      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
    );
  }
}

/// The coach's explanation of one line, set off by the line's colour: the
/// button that plays the line through ("Better · Nxe4"), then what happens in
/// it.
class _LineExplanation extends StatelessWidget {
  const _LineExplanation({
    required this.variation,
    required this.button,
    required this.explanation,
  });

  final Variation variation;
  final Widget button;
  final Widget explanation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm + 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: lineColor(context, variation.kind),
              width: 3,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.sm + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [button, explanation],
          ),
        ),
      ),
    );
  }
}

/// [text] with every move of [moves] (the comment's `moves_mentioned`) in
/// semi-bold, so that the eye finds on the board what the sentence is about.
/// [spanFor] may replace the span of a move; null keeps the semi-bold one.
List<InlineSpan> emphasizeMoves(
  String text,
  List<String> moves, {
  InlineSpan? Function(String move)? spanFor,
}) {
  final tokens = moves.where((m) => m.isNotEmpty).toSet().toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  if (tokens.isEmpty) return [TextSpan(text: text)];
  final pattern = RegExp(
    '(?<![A-Za-z0-9])(?:${tokens.map(RegExp.escape).join('|')})'
    '(?![A-Za-z0-9+#=])',
  );
  final spans = <InlineSpan>[];
  var start = 0;
  for (final match in pattern.allMatches(text)) {
    if (match.start > start) {
      spans.add(TextSpan(text: text.substring(start, match.start)));
    }
    final move = match.group(0)!;
    spans.add(
      spanFor?.call(move) ??
          TextSpan(
            text: move,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
    );
    start = match.end;
  }
  if (start < text.length) spans.add(TextSpan(text: text.substring(start)));
  return spans;
}

/// "?? Blunder": the verdict on a move as a filled pill.
class VerdictPill extends StatelessWidget {
  const VerdictPill({
    super.key,
    required this.label,
    required this.color,
    this.symbol,
  });

  final String? symbol;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          symbol == null ? label : '$symbol  $label',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.surface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  const _ThemeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _LineButton extends StatelessWidget {
  const _LineButton({
    required this.identifier,
    required this.label,
    required this.variation,
    required this.onTap,
  });

  final String identifier;
  final String label;
  final Variation variation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = label.isEmpty
        ? l10n.reviewLineKind(variation.kind.name)
        : context.displaySanInText(label);
    final first = context.displaySan(variation.moves.first.san);
    return ReviewIdentified(
      identifier: identifier,
      label: l10n.reviewShowLine('$name, $first'),
      onTap: onTap,
      child: ActionChip(
        onPressed: onTap,
        visualDensity: VisualDensity.compact,
        avatar: Icon(
          Icons.play_arrow_rounded,
          size: 18,
          color: lineColor(context, variation.kind),
        ),
        label: Text('$name · $first'),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.identifier,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String identifier;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The icon sits in the middle of a 44-point target; the shift lines the
    // right-hand icon up with the text margin.
    return Transform.translate(
      offset: const Offset(10, 0),
      child: ReviewIdentified(
        identifier: identifier,
        label: label,
        toggled: selected,
        onTap: onTap,
        child: IconButton(
          tooltip: label,
          isSelected: selected,
          onPressed: onTap,
          iconSize: 22,
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          padding: EdgeInsets.zero,
          color: scheme.onSurfaceVariant,
          icon: Icon(icon),
          selectedIcon: Icon(selectedIcon, color: scheme.primary),
        ),
      ),
    );
  }
}

/// What the coach tab shows on a move without a comment: the engine's
/// verdict in one line, and the way on.
class _EngineFact extends StatelessWidget {
  const _EngineFact({
    required this.document,
    required this.node,
    required this.hasNextMoment,
    required this.hasCoachText,
    required this.onNextMoment,
    required this.onOpenSummary,
  });

  final AnalysisDocument document;

  /// Null on the start position.
  final AnalysisNode? node;
  final bool hasNextMoment;

  /// False while the coach has not written: after the last key moment there
  /// is then nothing to open, and the panel says so instead of offering a
  /// summary with no lessons in it.
  final bool hasCoachText;

  final VoidCallback onNextMoment;
  final VoidCallback onOpenSummary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = ReviewColors.of(context);
    final node = this.node;

    final List<Widget> head;
    if (node == null) {
      head = [
        Text(
          l10n.reviewStartPositionTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.reviewStartPositionHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ];
    } else {
      final glyph = document.glyphFor(node);
      final best = node.best;
      final showBest =
          best != null &&
          best.san != node.san &&
          glyph != null &&
          glyph != AnalysisGlyph.good;
      head = [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.displaySanInText(node.moveLabel),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            VerdictPill(
              symbol: glyph?.symbol,
              label: l10n.classificationWords(node.classification),
              color: colors.ofClassification(node.classification),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          [
            if (showBest)
              l10n.reviewFactBetterWas(context.displaySan(best.san)),
            '${l10n.evalWords(node.evalAfter)}.',
          ].join(' '),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ];
    }

    // After the last key moment: the summary, once the coach has written it.
    // Null while it has not, and then the panel says that in words — there is
    // nothing for the reader to do about it, the analysis is already running.
    final (String, String, IconData, VoidCallback)? terminal = hasCoachText
        ? (
            l10n.reviewOpenSummary,
            ReviewIds.coachNext,
            Icons.school,
            onOpenSummary,
          )
        : null;
    final action = hasNextMoment
        ? (
            node == null ? l10n.reviewFirstMoment : l10n.reviewNextMoment,
            ReviewIds.coachNext,
            Icons.keyboard_double_arrow_right,
            onNextMoment,
          )
        : terminal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          identifier: ReviewIds.engineFact,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: head,
          ),
        ),
        const SizedBox(height: AppSpacing.sm + 4),
        if (action case (
          final nextLabel,
          final nextId,
          final nextIcon,
          final onNext,
        ))
          ReviewIdentified(
            identifier: nextId,
            label: nextLabel,
            onTap: onNext,
            child: FilledButton.tonalIcon(
              onPressed: onNext,
              style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
              icon: Icon(nextIcon),
              label: Text(nextLabel),
            ),
          )
        else
          Text(
            l10n.reviewSummaryNoCoach,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
