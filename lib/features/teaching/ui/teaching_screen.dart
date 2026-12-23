// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/profile_form.dart';
import 'package:bogner_chess/features/teaching/ui/teacher_request_row.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Unterricht: on the first visit the username form, afterwards the
/// teachers and the students, and the way to the contacts.
class TeachingScreen extends ConsumerWidget {
  const TeachingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(myPlayerProfileProvider);
    return AppScaffold(
      title: l10n.teachingTitle,
      actions: [
        if (profile case AsyncData(value: final _?))
          Semantics(
            identifier: TeachingIds.menu,
            child: PopupMenuButton<String>(
              icon: const Icon(CupertinoIcons.ellipsis_circle),
              onSelected: (_) =>
                  unawaited(context.push(AppRoutes.learnTeachingProfile)),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'profile',
                  child: Text(l10n.teachingEditProfile),
                ),
              ],
            ),
          ),
      ],
      body: switch (profile) {
        AsyncData(value: null) => const ProfileSetup(),
        AsyncData(value: final me?) => _Home(me: me),
        AsyncError() => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(myPlayerProfileProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Home extends ConsumerWidget {
  const _Home({required this.me});

  final Player me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final links = ref.watch(teacherLinksProvider);
    final open = links.value ?? const <TeacherLink>[];
    List<TeacherLink> active(TeacherLinkRole role) => [
      for (final link in open)
        if (link.role == role && link.status == TeacherLinkStatus.active) link,
    ];
    final requests = [
      for (final link in open)
        if (link.status == TeacherLinkStatus.requested) link,
    ];
    final teachers = active(TeacherLinkRole.student);
    final students = active(TeacherLinkRole.teacher);
    return RefreshIndicator(
      onRefresh: () async {
        ref
          ..invalidate(myPlayerProfileProvider)
          ..invalidate(teacherLinksProvider);
        await ref.read(teacherLinksProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.sm,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        children: [
          TeachingCard(
            child: ListTile(
              leading: PlayerAvatar(player: me),
              title: Text(me.displayName, style: theme.textTheme.titleMedium),
              subtitle: Text('@${me.handle}'),
              trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
              onTap: () => unawaited(
                context.push(AppRoutes.learnTeachingPlayerOf(me.handle)),
              ),
            ),
          ),
          if (requests.isNotEmpty) ...[
            TeachingSectionHeader(l10n.teachingRequests),
            for (final link in requests) ...[
              TeacherRequestRow(link: link),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
          if (links case AsyncError()) ...[
            const SizedBox(height: AppSpacing.md),
            ErrorRetry(
              message: l10n.teachingLoadFailed,
              onRetry: () => ref.invalidate(teacherLinksProvider),
            ),
          ],
          TeachingSectionHeader(l10n.teachingMyTeachers),
          if (teachers.isEmpty)
            TeachingEmptyRow(l10n.teachingMyTeachersEmpty)
          else
            for (final link in teachers) ...[
              TeacherLinkRow(link: link),
              const SizedBox(height: AppSpacing.sm),
            ],
          const FindCoachTile(),
          TeachingSectionHeader(l10n.teachingMyStudents),
          if (students.isEmpty)
            TeachingEmptyRow(l10n.teachingMyStudentsEmpty)
          else
            for (final link in students) ...[
              TeacherLinkRow(link: link),
              const SizedBox(height: AppSpacing.sm),
            ],
          // Ended lessons: the teacher still reads what was shared.
          if (ref.watch(formerStudentsProvider) case final former
              when former.isNotEmpty) ...[
            TeachingSectionHeader(l10n.teachingFormerStudents),
            for (final link in former) ...[
              TeacherLinkRow(link: link),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
          TeachingSectionHeader(l10n.teachingContacts),
          Semantics(
            identifier: TeachingIds.contacts,
            child: TeachingCard(
              child: ListTile(
                leading: const Icon(CupertinoIcons.person_2),
                title: Text(l10n.teachingContacts),
                subtitle: Text(l10n.teachingContactsFind),
                trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
                onTap: () => unawaited(context.push(AppRoutes.contacts)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
