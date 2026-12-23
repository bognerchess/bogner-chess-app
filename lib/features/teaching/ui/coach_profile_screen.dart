// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bogner_chess/core/api/models/coach_directory_models.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/coach_directory_screen.dart';
import 'package:bogner_chess/features/teaching/ui/coach_words.dart';
import 'package:bogner_chess/features/teaching/ui/report_sheet.dart';
import 'package:bogner_chess/features/teaching/ui/teacher_request_sheet.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

/// A coach of the directory: who they are, how they teach, and the request.
/// The contact appears once the coach accepted the user as a student.
class CoachProfileScreen extends ConsumerWidget {
  const CoachProfileScreen({required this.slug, super.key});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (
      slug: slug,
      language: Localizations.localeOf(context).languageCode,
    );
    final coach = ref.watch(coachProfileProvider(key));
    final me = ref.watch(myPlayerProfileProvider).value;
    final player = coach.value?.player;
    final canReport = player != null && player.playerRef != me?.playerRef;
    return AppScaffold(
      title: coach.value?.name ?? l10n.coachDirectoryTitle,
      actions: [
        if (canReport)
          IconButton(
            tooltip: l10n.teachingReport,
            onPressed: () => unawaited(showReportSheet(context, player)),
            icon: const Icon(CupertinoIcons.flag),
          ),
      ],
      body: switch (coach) {
        AsyncData(value: final found?) => RefreshIndicator(
          onRefresh: () => ref.refresh(coachProfileProvider(key).future),
          child: _Profile(coach: found, profileKey: key),
        ),
        AsyncData(value: null) => EmptyState(
          icon: CupertinoIcons.person_crop_circle_badge_xmark,
          title: l10n.coachNotFound,
        ),
        AsyncError() => ErrorRetry(
          onRetry: () => ref.invalidate(coachProfileProvider(key)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.coach, required this.profileKey});

  final CoachProfile coach;
  final ({String slug, String language}) profileKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final video = coach.welcomeVideo;
    final years = DateTime.now().year - coach.coachingSince;
    final teaches = [
      for (final code in coach.formats)
        if (l10n.coachFormat(code) case final word?)
          code == 'inPerson' && coach.city != null
              ? '$word (${coach.city})'
              : word,
      for (final code in coach.levels) ?l10n.coachLevel(code),
      for (final code in coach.ageGroups) ?l10n.coachAgeGroup(code),
    ];
    final focus = [
      for (final code in coach.specializations) ?l10n.coachSpecialization(code),
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        if (coach.bannerUrl case final banner?) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: AspectRatio(
              aspectRatio: 3,
              child: Image.network(
                banner,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (context, error, stack) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Center(child: CoachPortrait(url: coach.portraitUrl, size: 120)),
        const SizedBox(height: AppSpacing.md),
        CoachName(
          name: coach.name,
          title: coach.title,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          coach.headline,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        _Facts(
          facts: [
            if (coach.currentElo case final elo?)
              (l10n.coachFactElo, '$elo', null),
            if (coach.peakElo case final peak?)
              (
                l10n.coachFactPeak,
                '$peak',
                coach.peakEloYear == null ? null : '${coach.peakEloYear}',
              ),
            (
              l10n.coachFactExperience,
              l10n.coachYears(years < 1 ? 1 : years),
              l10n.coachSinceYear('${coach.coachingSince}'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _RequestPanel(coach: coach, profileKey: profileKey),
        if (video != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            identifier: TeachingIds.coachVideo,
            child: _WelcomeVideo(video: video),
          ),
        ],
        TeachingSectionHeader(l10n.coachSectionAbout),
        for (final paragraph in coach.about.split('\n\n')) ...[
          Text(paragraph, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (coach.approach case final approach?) ...[
          TeachingSectionHeader(l10n.coachSectionApproach),
          Text(approach, style: theme.textTheme.bodyLarge),
        ],
        TeachingSectionHeader(l10n.coachSectionLessons),
        _Chips(teaches),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${l10n.coachLanguages}: '
          '${[for (final code in coach.languages) ?l10n.coachLanguage(code)].join(', ')}',
          style: theme.textTheme.bodyMedium,
        ),
        if (focus.isNotEmpty) ...[
          TeachingSectionHeader(l10n.coachSectionFocus),
          _Chips(focus),
        ],
        if (coach.trainerLicences.isNotEmpty) ...[
          TeachingSectionHeader(l10n.coachSectionLicences),
          for (final licence in coach.trainerLicences)
            _Row(
              title: l10n.coachLicence(licence.code, licence.issuer),
              trailing: licence.year == null ? null : '${licence.year}',
            ),
        ],
        if (coach.career.isNotEmpty) ...[
          TeachingSectionHeader(l10n.coachSectionCareer),
          for (final entry in coach.career)
            _Row(
              title: entry.role,
              subtitle: entry.org,
              trailing: '${entry.from} – ${entry.to ?? l10n.coachToday}',
            ),
        ],
        if (coach.achievements.isNotEmpty) ...[
          TeachingSectionHeader(l10n.coachSectionAchievements),
          for (final achievement in coach.achievements)
            _Row(title: achievement.text, leading: '${achievement.year}'),
        ],
        if (coach.gallery.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: coach.gallery.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final image = coach.gallery[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: Image.network(
                    image.url,
                    fit: BoxFit.cover,
                    semanticLabel: image.caption,
                    errorBuilder: (context, error, stack) =>
                        const SizedBox.shrink(),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

/// Up to three numbers side by side, each with a label and a small note.
class _Facts extends StatelessWidget {
  const _Facts({required this.facts});

  final List<(String label, String value, String? note)> facts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return TeachingCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, value, note) in facts)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(value, style: theme.textTheme.titleLarge),
                    if (note != null)
                      Text(
                        note,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips(this.words);

  final List<String> words;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.xs,
    children: [for (final word in words) Chip(label: Text(word))],
  );
}

/// A line of the career, achievements or licences.
class _Row extends StatelessWidget {
  const _Row({required this.title, this.subtitle, this.leading, this.trailing});

  final String title;
  final String? subtitle;
  final String? leading;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null)
            SizedBox(width: 52, child: Text(leading!, style: muted)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.bodyLarge),
                if (subtitle != null) Text(subtitle!, style: muted),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(trailing!, style: muted),
          ],
        ],
      ),
    );
  }
}

/// The request, its state, and once the coach accepted, the contact.
class _RequestPanel extends ConsumerWidget {
  const _RequestPanel({required this.coach, required this.profileKey});

  final CoachProfile coach;
  final ({String slug, String language}) profileKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final player = coach.player;
    final me = ref.watch(myPlayerProfileProvider);
    // Blocked by the coach, the user's own profile, or still loading: no
    // request to make.
    if (player == null || me.isLoading) return const SizedBox.shrink();
    final myself = me.value;
    if (myself != null && myself.playerRef == player.playerRef) {
      return const SizedBox.shrink();
    }
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return switch (coach.teacherLinkStatus) {
      TeacherLinkStatus.active => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ContactCard(coach: coach),
          // Sharing and ending live on the link's own page, in the Learn
          // tab: go there, a push would land behind this page.
          if (ref
                  .watch(myTeachersProvider)
                  .where((link) => link.other?.playerRef == player.playerRef)
                  .firstOrNull
              case final link?)
            Semantics(
              identifier: TeachingIds.coachManageLink,
              child: TextButton(
                onPressed: () =>
                    context.go(AppRoutes.learnTeachingLinkOf(link.id)),
                child: Text(l10n.coachManageLessons),
              ),
            ),
        ],
      ),
      TeacherLinkStatus.requested => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.tonalIcon(
            onPressed: null,
            icon: const Icon(CupertinoIcons.checkmark),
            label: Text(l10n.coachRequestSent),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.coachRequestSentHint(coach.name),
            style: muted,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      _ when myself == null => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.coachNeedsProfile,
            style: muted,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () =>
                unawaited(context.push(AppRoutes.learnTeachingProfile)),
            child: Text(l10n.coachChooseHandle),
          ),
        ],
      ),
      _ => Semantics(
        identifier: TeachingIds.coachRequest,
        child: FilledButton.icon(
          onPressed: () async {
            final sent = await showTeacherRequestSheet(context, player);
            if (sent ?? false) ref.invalidate(coachProfileProvider(profileKey));
          },
          icon: const Icon(CupertinoIcons.person_2),
          label: Text(l10n.coachRequest),
        ),
      ),
    };
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.coach});

  final CoachProfile coach;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final contact = coach.contact;
    final email = contact?.email;
    final phone = contact?.phone;
    final website = contact?.website;
    return Semantics(
      identifier: TeachingIds.coachContact,
      child: TeachingCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Icon(
                    CupertinoIcons.checkmark_seal_fill,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(l10n.coachIsYours, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
            if (contact == null || contact.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(l10n.coachContactNone(coach.name)),
              ),
            if (email != null)
              ListTile(
                leading: const Icon(CupertinoIcons.mail),
                title: Text(email),
                onTap: () =>
                    unawaited(launchUrl(Uri(scheme: 'mailto', path: email))),
              ),
            if (phone != null)
              ListTile(
                leading: const Icon(CupertinoIcons.phone),
                title: Text(phone),
                onTap: () => unawaited(
                  launchUrl(
                    Uri(scheme: 'tel', path: phone.replaceAll(' ', '')),
                  ),
                ),
              ),
            if (website != null)
              ListTile(
                leading: const Icon(CupertinoIcons.globe),
                title: Text(Uri.parse(website).host),
                onTap: () => unawaited(
                  launchUrl(
                    Uri.parse(website),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The welcome video: the poster until it is tapped, then the player, with
/// captions in the profile's language when there are any (sound may be off).
class _WelcomeVideo extends StatefulWidget {
  const _WelcomeVideo({required this.video});

  final CoachVideo video;

  @override
  State<_WelcomeVideo> createState() => _WelcomeVideoState();
}

class _WelcomeVideoState extends State<_WelcomeVideo> {
  VideoPlayerController? _controller;
  bool _failed = false;

  Future<void> _start() async {
    final captions = widget.video.captionsUrl;
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.video.url),
      closedCaptionFile: captions == null ? null : _captions(captions),
    );
    setState(() => _controller = controller);
    controller.addListener(_changed);
    try {
      await controller.initialize();
      await controller.play();
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  static Future<ClosedCaptionFile> _captions(String url) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      return WebVTTCaptionFile(await response.transform(utf8.decoder).join());
    } finally {
      client.close();
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    final controller = _controller;
    if (controller != null) {
      controller.removeListener(_changed);
      unawaited(controller.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = _controller;
    final value = controller?.value;
    final ready = value?.isInitialized ?? false;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: AspectRatio(
        aspectRatio: ready ? value!.aspectRatio : 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
              if (controller == null || !ready)
                Image.network(
                  widget.video.posterUrl,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (context, error, stack) =>
                      const SizedBox.shrink(),
                )
              else ...[
                VideoPlayer(controller),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: AppSpacing.md,
                  child: ClosedCaption(text: value!.caption.text),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: VideoProgressIndicator(
                    controller,
                    allowScrubbing: true,
                  ),
                ),
              ],
              if (_failed)
                Center(
                  child: Text(
                    l10n.coursesVideoFailed,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                )
              else if (controller != null && !ready)
                const Center(child: CircularProgressIndicator())
              else
                Center(
                  child: Semantics(
                    button: true,
                    label: value?.isPlaying ?? false
                        ? l10n.coursesVideoPause
                        : l10n.coursesVideoPlay,
                    child: IconButton.filledTonal(
                      iconSize: 36,
                      onPressed: () {
                        if (controller == null) {
                          unawaited(_start());
                        } else if (value!.isPlaying) {
                          unawaited(controller.pause());
                        } else {
                          unawaited(controller.play());
                        }
                      },
                      icon: Icon(
                        value?.isPlaying ?? false
                            ? CupertinoIcons.pause_fill
                            : CupertinoIcons.play_fill,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
