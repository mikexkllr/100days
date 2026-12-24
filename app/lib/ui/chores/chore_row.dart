import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hundred_core/hundred_core.dart';

import '../../data/household_backend.dart';
import '../../l10n/l10n.dart';
import '../../state/household_providers.dart';
import '../../state/providers.dart';
import '../../theme/theme.dart';
import '../mealplan/household_load_error.dart';

/// One chore on one day with its checkbox. A tick shows at once and goes to
/// the server behind it; if that fails it moves back and the user is told.
class ChoreRow extends ConsumerStatefulWidget {
  const ChoreRow({
    super.key,
    required this.group,
    required this.due,
    this.onTap,
    this.showGroup = false,
  });

  final Household group;
  final DueChore due;
  final VoidCallback? onTap;

  /// Says which group it is from, where several are listed together.
  final bool showGroup;

  @override
  ConsumerState<ChoreRow> createState() => _ChoreRowState();
}

class _ChoreRowState extends ConsumerState<ChoreRow> {
  /// What was tapped, until the server has said the same.
  bool? _pending;

  Future<void> _set(bool done) async {
    if (_pending != null) return;
    HapticFeedback.selectionClick();
    setState(() => _pending = done);
    final HouseholdActions actions = ref.read(householdActionsProvider);
    try {
      await actions.setChoreDone(widget.group.id, widget.due, done: done);
      // Until the new state is on screen, or the box would flicker back.
      await ref
          .read(choreTicksProvider(
              (widget.group.id, widget.due.day.weekStart)).future);
    } on Object {
      if (mounted) showHouseholdSaveFailed(context);
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  String _who(AppLocalizations l10n, String me) {
    final Household group = widget.group;
    final DueChore due = widget.due;
    final List<HouseholdMember> assigned = <HouseholdMember>[
      for (final HouseholdMember m in group.members)
        if (due.chore.assignees.contains(m.userId)) m,
    ];
    final String? by = due.tick?.by;
    return <String>[
      if (widget.showGroup) l10n.groupLabel(group, me),
      if (_pending ?? due.done)
        if (group.together && _pending == null && by != null)
          l10n.choreDoneBy(by == me
              ? l10n.choreYouDid
              : group.member(by)?.displayName ?? l10n.diarySomeone)
        else
          l10n.choreDone
      else if (group.together)
        assigned.isEmpty
            ? l10n.choreForAnyone
            : l10n.choreFor(assigned
                .map((HouseholdMember m) =>
                    m.userId == me ? l10n.choreYou : m.displayName)
                .join(', ')),
      if (l10n.choreRepeatLabel(due.chore.repeat) case final String rhythm)
        rhythm,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme text = Theme.of(context).textTheme;
    final String me = ref.watch(repositoryProvider).userId;
    final Chore chore = widget.due.chore;
    final bool done = _pending ?? widget.due.done;
    // A day to come cannot be done yet.
    final bool canTick = !widget.due.day.isAfter(DayKey.today());
    final String who = _who(l10n, me);
    return Row(
      children: <Widget>[
        Checkbox(
          key: Key('chore-tick-${chore.id}-${widget.due.day}'),
          value: done,
          semanticLabel: chore.title,
          onChanged: canTick ? (bool? on) => _set(on ?? false) : null,
        ),
        Expanded(
          child: InkWell(
            key: Key('chore-${chore.id}-${widget.due.day}'),
            borderRadius: AppRadius.cardAll,
            onTap: widget.onTap ?? (canTick ? () => _set(!done) : null),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${chore.emoji} ${chore.title}',
                    style: text.bodyMedium?.copyWith(
                      color: done ? AppColors.textTertiary : null,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (who.isNotEmpty)
                    Text(
                      who,
                      style: text.bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
