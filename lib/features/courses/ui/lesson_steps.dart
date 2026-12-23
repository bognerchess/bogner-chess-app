// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/chess/board_slot.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/courses/domain/course_games.dart';
import 'package:bogner_chess/features/courses/domain/course_models.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart' show NormalMove;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

/// One step of a lesson. [onSolved] fires once a step that asks something
/// has been answered or played; reading and watching need nothing.
class LessonStepView extends StatelessWidget {
  const LessonStepView({required this.step, required this.onSolved, super.key});

  final LessonStep step;
  final VoidCallback onSolved;

  /// Whether Continue is open before [onSolved].
  static bool openFromStart(LessonStep step) =>
      step is TextStep || step is VideoStep;

  @override
  Widget build(BuildContext context) => switch (step) {
    final TextStep s => _TextView(step: s),
    final VideoStep s => _VideoView(step: s),
    final QuizStep s => _QuizView(step: s, onSolved: onSolved),
    final TargetsStep s => _TargetsView(step: s, onSolved: onSolved),
    final MovesStep s => _MovesView(step: s, onSolved: onSolved),
  };
}

/// A board that only shows.
class _Picture extends ConsumerWidget {
  const _Picture(this.picture);

  final BoardPicture picture;

  @override
  Widget build(BuildContext context, WidgetRef ref) => BoardSlot(
    child: BoardView(
      position: picture.position,
      orientation: picture.orientation,
      arrows: [for (final m in picture.arrows) ?BoardArrow.ofMove(m)],
      circles: circlesOf(picture.squares),
      theme: ref.watch(boardThemeProvider),
      semanticsLabels: boardLabelsOf(context.l10n),
    ),
  );
}

class _Prose extends StatelessWidget {
  const _Prose(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.35),
  );
}

/// A line of feedback with its icon.
class _Feedback extends StatelessWidget {
  const _Feedback({required this.text, required this.good});

  final String text;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final color = good
        ? AppColors.of(context).success
        : Theme.of(context).colorScheme.error;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            good
                ? CupertinoIcons.checkmark_circle_fill
                : CupertinoIcons.xmark_circle_fill,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _TextView extends StatelessWidget {
  const _TextView({required this.step});

  final TextStep step;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (step.board case final board?) ...[
        _Picture(board),
        const SizedBox(height: AppSpacing.md),
      ],
      _Prose(step.text),
    ],
  );
}

class _VideoView extends StatefulWidget {
  const _VideoView({required this.step});

  final VideoStep step;

  @override
  State<_VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<_VideoView> {
  late final VideoPlayerController _controller =
      VideoPlayerController.networkUrl(widget.step.url);
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(
      _controller.initialize().then(
        (_) {
          if (mounted) setState(() {});
        },
        onError: (Object _) {
          if (mounted) setState(() => _failed = true);
        },
      ),
    );
    _controller.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = _controller.value;
    final ready = value.isInitialized;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: AspectRatio(
            aspectRatio: ready ? value.aspectRatio : 16 / 9,
            child: ColoredBox(
              color: Colors.black,
              child: _failed
                  ? Center(
                      child: Text(
                        l10n.coursesVideoFailed,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : !ready
                  ? const Center(child: CircularProgressIndicator())
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        VideoPlayer(_controller),
                        Semantics(
                          button: true,
                          label: value.isPlaying
                              ? l10n.coursesVideoPause
                              : l10n.coursesVideoPlay,
                          child: IconButton.filledTonal(
                            iconSize: 36,
                            onPressed: () => value.isPlaying
                                ? _controller.pause()
                                : _controller.play(),
                            icon: Icon(
                              value.isPlaying
                                  ? CupertinoIcons.pause_fill
                                  : CupertinoIcons.play_fill,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: VideoProgressIndicator(
                            _controller,
                            allowScrubbing: true,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _Prose(widget.step.caption),
      ],
    );
  }
}

class _QuizView extends StatefulWidget {
  const _QuizView({required this.step, required this.onSolved});

  final QuizStep step;
  final VoidCallback onSolved;

  @override
  State<_QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<_QuizView> {
  final Set<int> _tried = {};
  bool _solved = false;

  void _choose(int i) {
    if (_solved || _tried.contains(i)) return;
    setState(() {
      _tried.add(i);
      _solved = widget.step.options[i].correct;
    });
    if (_solved) {
      widget.onSolved();
    } else {
      unawaited(HapticFeedback.mediumImpact());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final last = _tried.isEmpty ? null : widget.step.options[_tried.last];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.step.board case final board?) ...[
          _Picture(board),
          const SizedBox(height: AppSpacing.md),
        ],
        _Prose(widget.step.question),
        const SizedBox(height: AppSpacing.md),
        for (final (i, option) in widget.step.options.indexed) ...[
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              foregroundColor: !_tried.contains(i)
                  ? null
                  : option.correct
                  ? colors.success
                  : theme.colorScheme.error,
              side: !_tried.contains(i)
                  ? null
                  : BorderSide(
                      color: option.correct
                          ? colors.success
                          : theme.colorScheme.error,
                      width: 2,
                    ),
            ),
            onPressed: () => _choose(i),
            child: Text(option.text),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (last != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _Feedback(
            good: last.correct,
            text:
                last.explanation ??
                (last.correct ? l10n.coursesRight : l10n.coursesTryAgain),
          ),
        ],
      ],
    );
  }
}

class _TargetsView extends ConsumerStatefulWidget {
  const _TargetsView({required this.step, required this.onSolved});

  final TargetsStep step;
  final VoidCallback onSolved;

  @override
  ConsumerState<_TargetsView> createState() => _TargetsViewState();
}

class _TargetsViewState extends ConsumerState<_TargetsView> {
  late TargetsGame _game = TargetsGame.start(widget.step);
  TargetsOutcome? _outcome;

  void _play(NormalMove move) {
    if (_game.done) return;
    final (game, outcome) = _game.play(move);
    if (outcome == TargetsOutcome.check || outcome == TargetsOutcome.tooMany) {
      unawaited(HapticFeedback.mediumImpact());
    }
    setState(() {
      _game = game;
      _outcome = outcome;
    });
    if (outcome == TargetsOutcome.done) widget.onSolved();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final max = widget.step.maxMoves;
    final feedback = switch (_outcome) {
      TargetsOutcome.done => (l10n.coursesTargetsDone, true),
      TargetsOutcome.check => (l10n.coursesTargetsCheck, false),
      TargetsOutcome.tooMany => (l10n.coursesTargetsTooMany, false),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Prose(widget.step.text),
        const SizedBox(height: AppSpacing.sm),
        BoardSlot(
          child: BoardView(
            position: _game.position,
            orientation: widget.step.orientation,
            interaction: _game.done
                ? BoardInteraction.readOnly
                : BoardInteraction.entry,
            lastMove: _game.lastMove,
            circles: circlesOf(_game.left),
            // The lessons call the targets stars.
            glyphs: {
              for (final square in _game.left)
                square: const BoardGlyph('\u2605', BoardGlyphTone.positive),
            },
            autoQueen: true,
            theme: ref.watch(boardThemeProvider),
            semanticsLabels: boardLabelsOf(l10n),
            onMove: _play,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          max == null
              ? l10n.coursesTargetsLeft(_game.left.length)
              : l10n.coursesTargetsLeftOf(_game.left.length, _game.moves, max),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        if (feedback case (final text, final good)) ...[
          const SizedBox(height: AppSpacing.sm),
          _Feedback(text: text, good: good),
        ],
      ],
    );
  }
}

class _MovesView extends ConsumerStatefulWidget {
  const _MovesView({required this.step, required this.onSolved});

  final MovesStep step;
  final VoidCallback onSolved;

  @override
  ConsumerState<_MovesView> createState() => _MovesViewState();
}

class _MovesViewState extends ConsumerState<_MovesView> {
  /// How long the opponent's reply waits, for the student to see it.
  static const Duration replyDelay = Duration(milliseconds: 500);

  late MovesGame _game = MovesGame.start(widget.step);
  NormalMove? _wrong;
  bool _replying = false;

  void _play(NormalMove move) {
    if (_game.done || _replying) return;
    final (game, outcome) = _game.play(move);
    switch (outcome) {
      case MovesOutcome.wrong:
        unawaited(HapticFeedback.mediumImpact());
        setState(() => _wrong = move);
      case MovesOutcome.right:
        setState(() {
          _game = game;
          _wrong = null;
          _replying = true;
        });
        unawaited(
          Future<void>.delayed(replyDelay, () {
            if (!mounted) return;
            setState(() {
              _game = _game.replied();
              _replying = false;
            });
          }),
        );
      case MovesOutcome.done:
        setState(() {
          _game = game;
          _wrong = null;
        });
        widget.onSolved();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wrong = _wrong;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Prose(widget.step.text),
        const SizedBox(height: AppSpacing.sm),
        BoardSlot(
          child: BoardView(
            position: _game.position,
            orientation: widget.step.orientation,
            interaction: _game.done || _replying
                ? BoardInteraction.readOnly
                : BoardInteraction.entry,
            lastMove: _game.lastMove,
            arrows: [
              if (wrong != null)
                ?BoardArrow.ofMove(wrong, style: BoardArrowStyle.danger),
            ],
            theme: ref.watch(boardThemeProvider),
            semanticsLabels: boardLabelsOf(l10n),
            onMove: _play,
          ),
        ),
        if (_game.done) ...[
          const SizedBox(height: AppSpacing.sm),
          _Feedback(text: widget.step.success ?? l10n.coursesRight, good: true),
        ] else if (wrong != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _Feedback(
            text: widget.step.hint ?? l10n.coursesTryAgain,
            good: false,
          ),
        ],
      ],
    );
  }
}
