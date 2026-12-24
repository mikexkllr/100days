import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hundred_core/hundred_core.dart';

import '../../data/household_backend.dart';
import '../../l10n/l10n.dart';
import '../../state/household_providers.dart';
import '../../state/providers.dart';
import '../../theme/theme.dart';
import '../mealplan/household_screen.dart';
import '../widgets/app_card.dart';
import 'groups_screen.dart';

/// Whose meals, list or chores these are: the user's alone, or shared and
/// with whom. The same bar on everything that can be shared, and the way
/// to sharing it. In several groups that share the thing, the user picks
/// here which one they look at.
class GroupBar extends ConsumerWidget {
  const GroupBar(this.thing, {super.key});

  final SharedThing thing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final Household? group = ref.watch(householdProvider(thing)).valueOrNull;
    if (group == null) return const SizedBox.shrink();
    final List<Household> all =
        ref.watch(myGroupsProvider).valueOrNull ?? <Household>[group];
    final List<Household> sharing =
        all.where((Household h) => h.shares.contains(thing)).toList();
    final String me = ref.watch(repositoryProvider).userId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppCard(
          key: const Key('household-bar'),
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              // With one group there is nothing to choose from.
              builder: (BuildContext context) => all.length > 1
                  ? const GroupsScreen()
                  : HouseholdScreen(groupId: group.id),
            ),
          ),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            children: <Widget>[
              for (final HouseholdMember m in group.members.take(5))
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: EmojiAvatar(m.emoji, size: 28),
                ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  !group.together
                      ? l10n.householdJustYou
                      : group.name.isEmpty
                          ? l10n.householdSharedWith(l10n.groupLabel(group, me))
                          : group.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (!group.together)
                Text(
                  l10n.householdInviteShort,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.social),
                ),
              const Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ],
          ),
        ),
        if (sharing.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                for (final Household h in sharing)
                  ChoiceChip(
                    key: Key('show-group-${h.id}'),
                    avatar: Text(h.emoji),
                    label: Text(l10n.groupLabel(h, me)),
                    selected: h.id == group.id,
                    onSelected: (_) =>
                        ref.read(householdActionsProvider).show(thing, h.id),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
