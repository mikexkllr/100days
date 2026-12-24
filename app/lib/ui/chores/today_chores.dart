import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hundred_core/hundred_core.dart';

import '../../l10n/l10n.dart';
import '../../state/household_providers.dart';
import '../../theme/theme.dart';
import '../widgets/app_card.dart';
import 'chore_row.dart';
import 'chores_view.dart';

/// Today's chores on the Today screen, out of every group: ticked here, they
/// are ticked for everyone. Nothing at all when nothing is due.
class TodayChores extends ConsumerWidget {
  const TodayChores({super.key, required this.day});

  final DayKey day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(choreHabitSyncProvider);
    final List<GroupChores> groups = <GroupChores>[
      for (final GroupChores g in ref
              .watch(choresOnDayProvider(day))
              .valueOrNull ??
          const <GroupChores>[])
        if (g.due.isNotEmpty) g,
    ];
    if (groups.isEmpty) return const SizedBox.shrink();
    final AppLocalizations l10n = context.l10n;
    final List<DueChore> all =
        groups.expand((GroupChores g) => g.due).toList();
    void openPlan() => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => const ChoresScreen(),
          ),
        );
    return Column(
      key: const Key('today-chores'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHeader(
          l10n.choresToday,
          subtitle: l10n.choresProgress(
              all.where((DueChore d) => d.done).length, all.length),
        ),
        AppCard(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xs, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final GroupChores g in groups)
                for (final DueChore d in g.due)
                  ChoreRow(
                    key: ValueKey<String>('today-${d.chore.id}'),
                    group: g.group,
                    due: d,
                    showGroup: groups.length > 1,
                  ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const Key('today-chores-plan'),
                  onPressed: openPlan,
                  child: Text(l10n.choresOpenPlan),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
