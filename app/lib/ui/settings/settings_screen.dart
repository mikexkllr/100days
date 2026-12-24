import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hundred_core/hundred_core.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/backend_config.dart';
import '../../data/app_prefs.dart';
import '../../data/app_repository.dart';
import '../../data/auth_service.dart';
import '../../data/feed_sync.dart';
import '../../data/locale_store.dart';
import '../../l10n/l10n.dart';
import '../../state/providers.dart';
import '../../state/sign_out.dart';
import '../../theme/theme.dart';
import '../groups/groups_screen.dart';
import '../widgets/app_card.dart';
import 'ai_screen.dart';
import 'habits_editor_screen.dart';
import 'profile_edit_screen.dart';
import 'privacy_screen.dart';
import 'reminders_screen.dart';
import 'social_settings_screen.dart';
import '../mascot/flame_mascot.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const String repositoryUrl =
      'https://github.com/mikexkllr/100days';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<AppSnapshot> async = ref.watch(appStateProvider);
    final AsyncValue<CoachEngine> coach = ref.watch(coachEngineProvider);
    final AsyncValue<SyncReport> lastSync = ref.watch(syncReportsProvider);
    final String? email = ref.watch(accountEmailProvider);
    final BackendConfig backend = ref.watch(backendConfigProvider);

    return async.when(
      loading: () => const FunkiLoader(),
      error: (Object error, StackTrace _) => Center(child: Text('$error')),
      data: (AppSnapshot snapshot) => ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          // The dock floats over the end of the list.
          AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
        ),
        children: <Widget>[
          AppCard(
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const ProfileEditScreen(),
              ),
            ),
            child: Row(
              children: <Widget>[
                EmojiAvatar(snapshot.me.profile.avatarEmoji, size: 50),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(snapshot.me.profile.displayName,
                          style: Theme.of(context).textTheme.titleLarge),
                      if (email != null)
                        Text(
                          email,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: AppColors.textTertiary),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined,
                    size: 20, color: AppColors.textTertiary),
              ],
            ),
          ),
          if (snapshot.challenge != null) ...<Widget>[
            SectionHeader(l10n.setStreakModeSection),
            _Row(
              icon: Icons.checklist,
              iconColor: AppColors.primary,
              title: l10n.habitsEditRow,
              subtitle: l10n.habitsEditRowSub(snapshot.challenge!.habits
                  .where((Habit h) => !h.isRetiredOn(snapshot.today))
                  .length),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => const HabitsEditorScreen(),
                ),
              ),
            ),
            _StreakModeRow(challenge: snapshot.challenge!),
          ],
          _Row(
            icon: Icons.notifications_none,
            title: l10n.remindTitle,
            subtitle: ref.watch(appPrefsProvider).remindersOn
                ? l10n.remindRowSub(
                    ref.watch(appPrefsProvider).reminderTime.format(context))
                : l10n.remindRowOff,
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const RemindersScreen(),
              ),
            ),
          ),
          _Row(
            icon: Icons.lock_outline,
            iconColor: AppColors.success,
            title: l10n.setPrivacy,
            subtitle: l10n.setPrivacySub,
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const PrivacyScreen(),
              ),
            ),
          ),
          _Row(
            icon: Icons.people_outline,
            iconColor: AppColors.social,
            title: l10n.socialSettingsTitle,
            subtitle: l10n.socialSettingsSub,
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    const SocialSettingsScreen(),
              ),
            ),
          ),
          _Row(
            key: const Key('settings-groups'),
            icon: Icons.group_work_outlined,
            iconColor: AppColors.social,
            title: l10n.groupsTitle,
            subtitle: l10n.groupsSettingsSub,
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const GroupsScreen(),
              ),
            ),
          ),
          SectionHeader(l10n.setAppSection),
          const _AppPrefsCard(),
          const _LanguageRow(),
          SectionHeader(l10n.setCoachSection),
          _Row(
            icon: Icons.auto_awesome,
            iconColor: AppColors.reward,
            title: l10n.setAi,
            subtitle: coach.maybeWhen(
              data: (CoachEngine engine) => engine.modelName == null
                  ? l10n.setAiSubFree
                  : l10n.coachEngineModel(engine.modelName!),
              orElse: () => l10n.setAiSubFree,
            ),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const AiScreen(),
              ),
            ),
          ),
          SectionHeader(l10n.setAccountSection),
          _Row(
            icon: Icons.sync,
            title: l10n.setSyncNow,
            subtitle: lastSync.maybeWhen(
              data: (SyncReport report) => _describeSync(l10n, report),
              orElse: () => l10n.setSyncNever,
            ),
            onTap: () async {
              final SyncReport report =
                  await ref.read(appStateProvider.notifier).syncNow();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(_describeSync(l10n, report))),
              );
            },
          ),
          _Row(
            icon: Icons.logout,
            title: l10n.setSignOut,
            subtitle: l10n.setSignOutSub,
            onTap: () => _confirmSignOut(context, ref),
          ),
          if (snapshot.challenge != null)
            _Row(
              icon: Icons.restart_alt,
              title: l10n.setRestart,
              subtitle: l10n.setRestartSub,
              onTap: () => _confirmRestart(context, ref, snapshot.challenge!),
            ),
          _Row(
            icon: Icons.delete_forever_outlined,
            iconColor: AppColors.danger,
            title: l10n.setDeleteAccount,
            subtitle: l10n.setDeleteAccountSub,
            onTap: () => _confirmDeleteAccount(context, ref),
          ),
          SectionHeader(l10n.setAboutSection),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.setAboutTitle,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.setAboutBody,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.setServerInfo(backend.isCustom
                      ? l10n.setServerCustom(
                          Uri.tryParse(backend.supabaseUrl)?.host ?? '')
                      : l10n.setServerDefault),
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textTertiary, fontSize: 12.5),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse(repositoryUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.code, size: 18),
                  label: Text(l10n.setViewSource),
                ),
                const LegalLinks(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.setSignOut),
        content: Text(l10n.setSignOutBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.setSignOut),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final AppRepository repository = ref.read(repositoryProvider);
    // Send what is still waiting, so nothing logged offline is lost — and
    // if it cannot be sent, say so before throwing it away.
    await repository.sync.syncNow();
    final int unsent = await repository.unsentCount();
    if (unsent > 0) {
      if (!context.mounted) return;
      final bool? anyway = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(l10n.setSignOutUnsentTitle),
          content: Text(l10n.setSignOutUnsentBody(unsent)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.ink,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.setSignOutAnyway),
            ),
          ],
        ),
      );
      if (anyway != true) return;
    }
    await forgetThisPhoneAndSignOut(ref);
  }

  Future<void> _confirmRestart(
    BuildContext context,
    WidgetRef ref,
    Challenge challenge,
  ) async {
    final AppLocalizations l10n = context.l10n;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.setRestartTitle),
        content: Text(l10n.setRestartBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.ink,
              minimumSize: const Size(120, 44),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.setRestartConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    // The habits as they are today, without the ones taken out and without
    // the history of changes: a clean day 1.
    final DayKey today = DayKey.today();
    await ref.read(appStateProvider.notifier).restartChallenge(
          Challenge(
            id: challenge.id,
            goal: challenge.goal,
            habits: <Habit>[
              for (final Habit h in challenge.habits)
                if (!h.isRetiredOn(today))
                  Habit(
                    id: h.id,
                    category: h.category,
                    target: h.target,
                    daysPerWeek: h.daysPerWeek,
                    title: h.title,
                    note: h.note,
                  ),
            ],
            startDay: today,
            lengthDays: challenge.lengthDays,
            sharing: challenge.sharing,
            streakMode: challenge.streakMode,
          ),
        );
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.setDeleteAccountTitle),
        content: Text(
          ref.read(authServiceProvider).signedInWithApple
              ? '${l10n.setDeleteAccountBody}\n\n${l10n.setDeleteAccountAppleNote}'
              : l10n.setDeleteAccountBody,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(120, 44),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    // Deleting takes a few seconds and must not be tapped twice.
    unawaited(showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: AppColors.surface,
          content: Row(
            children: <Widget>[
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(l10n.setDeletingAccount)),
            ],
          ),
        ),
      ),
    ));
    final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authServiceProvider).deleteAccount();
    } on AccountDeletionCancelled {
      navigator.pop();
      return;
    } on Object {
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.setDeleteAccountFailed)),
      );
      return;
    }
    navigator.pop();
    await forgetThisPhoneAndSignOut(ref);
  }
}

/// One line describing the most recent sync.
String _describeSync(AppLocalizations l10n, SyncReport report) {
  if (!report.ok) return l10n.setSyncOffline;
  return l10n.setSyncDone(report.sent, report.received);
}

/// Gentle, balanced or strict — how hard the challenge-wide streak is on a
/// day that is not fully done. A relapse resets only its own habit in every
/// mode; the choice applies from today on and never re-scores the past.
class _StreakModeRow extends ConsumerWidget {
  const _StreakModeRow({required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final StreakMode selected = challenge.streakMode;
    final TextStyle? note = Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(color: AppColors.textSecondary, fontSize: 12.5);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.tune,
                    size: 20, color: AppColors.textSecondary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(l10n.setStreakMode,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Wrap(
              spacing: AppSpacing.sm,
              children: <Widget>[
                for (final StreakMode mode in StreakMode.values)
                  ChoiceChip(
                    label: Text(l10n.streakModeName(mode)),
                    selected: selected == mode,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    onSelected: (_) async {
                      if (mode == selected) return;
                      // From tomorrow, and asked first: switching to gentle
                      // at five to midnight must not rescue today.
                      final bool? ok = await showDialog<bool>(
                        context: context,
                        builder: (BuildContext context) => AlertDialog(
                          backgroundColor: AppColors.surface,
                          title: Text(l10n.setStreakModeConfirmTitle(
                              l10n.streakModeName(mode))),
                          content: Text(
                            '${l10n.streakModeDescription(mode)}\n\n'
                            '${l10n.setStreakModeConfirmBody}',
                          ),
                          actions: <Widget>[
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(context).pop(false),
                              child: Text(l10n.actionCancel),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                  minimumSize: const Size(120, 44)),
                              onPressed: () =>
                                  Navigator.of(context).pop(true),
                              child: Text(l10n.setStreakModeTomorrow),
                            ),
                          ],
                        ),
                      );
                      if (ok != true) return;
                      await ref.read(appStateProvider.notifier).updateChallenge(
                            challenge.withStreakMode(mode,
                                from: DayKey.today().addDays(1)),
                          );
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (challenge.streakModeOn(DayKey.today()) != selected) ...<Widget>[
              Text(l10n.setStreakModePending(l10n.streakModeName(selected)),
                  style: note?.copyWith(color: AppColors.primarySoft)),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text(l10n.streakModeDescription(selected),
                style: note?.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.setStreakModeNote, style: note),
          ],
        ),
      ),
    );
  }
}

/// How this phone checks in and whether it makes sounds.
class _AppPrefsCard extends ConsumerWidget {
  const _AppPrefsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AppPrefs prefs = ref.watch(appPrefsProvider);
    final AppPrefsController controller = ref.read(appPrefsProvider.notifier);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Column(
          children: <Widget>[
            SwitchListTile(
              key: const Key('pref-tap'),
              value: prefs.tapToCheckIn,
              secondary: const Icon(Icons.touch_app_outlined),
              title: Text(l10n.setTapToCheckIn),
              subtitle: Text(l10n.setTapToCheckInSub),
              onChanged: (bool on) => controller
                  .update((AppPrefs p) => p.copyWith(tapToCheckIn: on)),
            ),
            SwitchListTile(
              key: const Key('pref-sound'),
              value: prefs.soundOn,
              secondary: const Icon(Icons.volume_up_outlined),
              title: Text(l10n.setSound),
              subtitle: Text(l10n.setSoundSub),
              onChanged: (bool on) =>
                  controller.update((AppPrefs p) => p.copyWith(soundOn: on)),
            ),
          ],
        ),
      ),
    );
  }
}

/// System language by default, with an explicit override for the many people
/// whose phone language is not the language they think in.
class _LanguageRow extends ConsumerWidget {
  const _LanguageRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final Locale? selected = ref.watch(localeProvider);
    final String activeName = _languageName(l10n, Localizations.localeOf(context));

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.translate,
                    size: 20, color: AppColors.textSecondary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l10n.setLanguage,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        selected == null
                            ? l10n.setLanguageSystemSub(activeName)
                            : _languageName(l10n, selected),
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Wrap(
              spacing: AppSpacing.sm,
              children: <Widget>[
                ChoiceChip(
                  label: Text(l10n.setLanguageSystem),
                  selected: selected == null,
                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                  onSelected: (_) =>
                      ref.read(localeProvider.notifier).set(null),
                ),
                for (final Locale locale in kSupportedLocales)
                  ChoiceChip(
                    label: Text(_languageName(l10n, locale)),
                    selected: selected?.languageCode == locale.languageCode,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    onSelected: (_) =>
                        ref.read(localeProvider.notifier).set(locale),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _languageName(AppLocalizations l10n, Locale locale) =>
      locale.languageCode == 'de'
          ? l10n.setLanguageGerman
          : l10n.setLanguageEnglish;
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 4,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: iconColor ?? AppColors.textSecondary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                        ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
