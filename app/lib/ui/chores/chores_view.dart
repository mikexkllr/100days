import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hundred_core/hundred_core.dart';

import '../../data/app_repository.dart';
import '../../data/household_backend.dart';
import '../../l10n/l10n.dart';
import '../../state/household_providers.dart';
import '../../state/providers.dart';
import '../../theme/theme.dart';
import '../groups/group_bar.dart';
import '../mealplan/household_load_error.dart';
import '../settings/habits_editor_screen.dart';
import '../widgets/app_card.dart';
import 'chore_row.dart';
import 'chore_sheet.dart';

/// The chores as a screen of their own, for Today to lead to.
class ChoresScreen extends StatelessWidget {
  const ChoresScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.l10n.sharedChores)),
        body: const ChoresView(),
      );
}

/// The group's week of chores: what is to be done on which day and by whom,
/// ticked off live by everyone.
class ChoresView extends ConsumerStatefulWidget {
  const ChoresView({super.key});

  @override
  ConsumerState<ChoresView> createState() => _ChoresViewState();
}

class _ChoresViewState extends ConsumerState<ChoresView> {
  DayKey _weekStart = DayKey.today().weekStart;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    ref.watch(choreHabitSyncProvider);
    final EdgeInsets padding = EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xxl + MediaQuery.paddingOf(context).bottom);
    return RefreshIndicator(
      onRefresh: () async {
        retryHousehold(ref);
        ref.invalidate(choresProvider);
        ref.invalidate(choreTicksProvider);
        try {
          await ref.read(choresOnDayProvider(DayKey.today()).future);
        } on Object {
          // The error shows in the list.
        }
      },
      child: ref.watch(householdProvider(SharedThing.chores)).when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (Object _, StackTrace __) =>
                ListView(children: const <Widget>[HouseholdLoadError()]),
            data: (Household group) {
              final AsyncValue<List<Chore>> chores =
                  ref.watch(choresProvider(group.id));
              final AsyncValue<List<ChoreTick>> ticks =
                  ref.watch(choreTicksProvider((group.id, _weekStart)));
              final List<Chore>? all = chores.valueOrNull;
              return ListView(
                padding: padding,
                children: <Widget>[
                  const GroupBar(SharedThing.chores),
                  if (_offersHabit) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    const _HabitHint(),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  if (chores.hasError || ticks.hasError)
                    const HouseholdLoadError()
                  else if (all == null)
                    const Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (all.isEmpty)
                    EmptyState(
                      emoji: '🧹',
                      title: l10n.choresEmptyTitle,
                      body: l10n.choresEmptyBody,
                      action: FilledButton.icon(
                        key: const Key('chore-first'),
                        onPressed: () => showChoreSheet(context, ref,
                            group: group, day: DayKey.today()),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.choresAdd),
                      ),
                    )
                  else ...<Widget>[
                    _weekBar(l10n),
                    for (int i = 0; i < 7; i++)
                      _DayCard(
                        day: _weekStart.addDays(i),
                        group: group,
                        due: choresOn(
                          _weekStart.addDays(i),
                          chores: all,
                          ticks: ticks.valueOrNull ?? const <ChoreTick>[],
                          userId: ref.watch(repositoryProvider).userId,
                          members: group.memberIds,
                        ),
                      ),
                  ],
                ],
              );
            },
          ),
    );
  }

  /// Whether there is a challenge the household habit is not part of.
  bool get _offersHabit {
    final AppSnapshot? snapshot = ref.watch(appStateProvider).valueOrNull;
    // Added today it may only start tomorrow; it is part of it all the same.
    return snapshot?.challenge != null &&
        !snapshot!.challenge!.habits.any((Habit h) =>
            h.category == HabitCategory.household &&
            !h.isRetiredOn(snapshot.today));
  }

  Widget _weekBar(AppLocalizations l10n) => Row(
        children: <Widget>[
          IconButton(
            key: const Key('chores-previous-week'),
            onPressed: () => setState(() => _weekStart = _weekStart.addDays(-7)),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              l10n.periodLabel(
                  ShoppingPeriod(_weekStart, _weekStart.addDays(6))),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(
            key: const Key('chores-next-week'),
            onPressed: () => setState(() => _weekStart = _weekStart.addDays(7)),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      );
}

class _DayCard extends ConsumerWidget {
  const _DayCard({required this.day, required this.group, required this.due});

  final DayKey day;
  final Household group;
  final List<DueChore> due;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme text = Theme.of(context).textTheme;
    final bool isToday = day == DayKey.today();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        border: isToday ? AppColors.social : null,
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    isToday ? l10n.diaryToday : l10n.formatDay(day),
                    style: text.titleSmall,
                  ),
                ),
                if (due.isEmpty)
                  Text(l10n.choresNone,
                      style: text.bodySmall
                          ?.copyWith(color: AppColors.textTertiary)),
                IconButton(
                  key: Key('chore-add-$day'),
                  tooltip: l10n.choresAddOn(l10n.formatDay(day)),
                  onPressed: () =>
                      showChoreSheet(context, ref, group: group, day: day),
                  icon: const Icon(Icons.add, size: 20),
                ),
              ],
            ),
            for (final DueChore d in due)
              Transform.translate(
                // The checkbox brings a margin of its own.
                offset: const Offset(-12, 0),
                child: ChoreRow(
                  key: ValueKey<String>('${d.chore.id}-$day'),
                  group: group,
                  due: d,
                  onTap: () => showChoreSheet(context, ref,
                      group: group, day: day, chore: d.chore),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The chores count towards the 100 days through a habit; this leads there.
class _HabitHint extends StatelessWidget {
  const _HabitHint();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme text = Theme.of(context).textTheme;
    return AppCard(
      key: const Key('chores-habit-hint'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.choresHabitTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.choresHabitBody,
              style:
                  text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            key: const Key('chores-add-habit'),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    const HabitsEditorScreen(adding: HabitCategory.household),
              ),
            ),
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.choresHabitAction),
          ),
        ],
      ),
    );
  }
}
