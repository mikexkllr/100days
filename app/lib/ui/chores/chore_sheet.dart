import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hundred_core/hundred_core.dart';

import '../../data/household_backend.dart';
import '../../l10n/l10n.dart';
import '../../state/household_providers.dart';
import '../../theme/theme.dart';

/// Plans a chore for [group] from [day] on, or changes [chore].
Future<void> showChoreSheet(
  BuildContext context,
  WidgetRef ref, {
  required Household group,
  required DayKey day,
  Chore? chore,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) =>
          _ChoreSheet(group: group, day: day, chore: chore),
    );

enum _When { once, daily, weekly, interval }

class _ChoreSheet extends ConsumerStatefulWidget {
  const _ChoreSheet({required this.group, required this.day, this.chore});

  final Household group;
  final DayKey day;
  final Chore? chore;

  @override
  ConsumerState<_ChoreSheet> createState() => _ChoreSheetState();
}

class _ChoreSheetState extends ConsumerState<_ChoreSheet> {
  static const List<int> _intervals = <int>[2, 3, 4, 10, 14, 28];

  late final Chore? _old = widget.chore;
  late final TextEditingController _title =
      TextEditingController(text: _old?.title);
  late DayKey _start = _old?.start ?? widget.day;
  late _When _when = switch (_old?.repeat) {
    null || ChoreOnce() => _When.once,
    ChoreWeekly(:final Set<int> weekdays) when weekdays.length == 7 =>
      _When.daily,
    ChoreWeekly() => _When.weekly,
    ChoreEveryNDays() => _When.interval,
  };
  late Set<int> _weekdays = switch (_old?.repeat) {
    ChoreWeekly(:final Set<int> weekdays) => weekdays,
    _ => <int>{widget.day.toDateTime().weekday},
  };
  late int _days = switch (_old?.repeat) {
    ChoreEveryNDays(:final int days) => days,
    _ => 3,
  };

  /// Only people still in the group: whoever left cannot be unticked here.
  late Set<String> _who = <String>{
    for (final String id in _old?.assignees ?? const <String>{})
      if (widget.group.member(id) != null) id,
  };
  bool _titleMissing = false;
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Map<String, String> _ideas(AppLocalizations l10n) => <String, String>{
        l10n.choreIdeaVacuum: '🧹',
        l10n.choreIdeaMop: '🧽',
        l10n.choreIdeaBathroom: '🛁',
        l10n.choreIdeaKitchen: '🍳',
        l10n.choreIdeaDishes: '🍽️',
        l10n.choreIdeaLaundry: '🧺',
        l10n.choreIdeaBins: '🗑️',
        l10n.choreIdeaBeds: '🛏️',
        l10n.choreIdeaPlants: '🪴',
        l10n.choreIdeaCook: '🥘',
      };

  ChoreRepeat get _repeat => switch (_when) {
        _When.once => const ChoreOnce(),
        _When.daily => const ChoreWeekly(<int>{1, 2, 3, 4, 5, 6, 7}),
        _When.weekly => ChoreWeekly(_weekdays),
        _When.interval => ChoreEveryNDays(_days),
      };

  Future<void> _write(Future<void> Function(HouseholdActions actions) write) async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await write(ref.read(householdActionsProvider));
      if (mounted) Navigator.of(context).pop();
    } on Object {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _titleMissing = true);
      return;
    }
    await _write((HouseholdActions actions) => actions.saveChore(
          widget.group.id,
          Chore(
            id: _old?.id ?? newEventId(),
            title: title,
            emoji: _ideas(context.l10n)[title] ??
                (title == _old?.title ? _old!.emoji : '✅'),
            start: _start,
            repeat: _repeat,
            assignees: _who,
          ),
        ));
  }

  Future<void> _delete(Chore chore) async {
    final AppLocalizations l10n = context.l10n;
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.choreDeleteTitle(chore.title)),
        content: Text(l10n.choreDeleteBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('chore-delete-confirm'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _write((HouseholdActions actions) => actions.removeChore(chore.id));
  }

  Future<void> _pickDay() async {
    final DateTime first = DayKey.today().addDays(-365).toDateTime();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _start.toDateTime(),
      firstDate: _start.toDateTime().isBefore(first) ? _start.toDateTime() : first,
      lastDate: DayKey.today().addDays(730).toDateTime(),
    );
    if (picked != null && mounted) {
      setState(() => _start = DayKey.fromDateTime(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme text = Theme.of(context).textTheme;
    final Chore? old = _old;
    final Map<String, String> ideas = _ideas(l10n);
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(old == null ? l10n.choreNew : l10n.choreEdit,
              style: text.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: const Key('chore-title'),
            controller: _title,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() => _titleMissing = false),
            decoration: InputDecoration(
              labelText: l10n.choreTitle,
              hintText: l10n.choreTitleHint,
              errorText: _titleMissing ? l10n.choreTitleMissing : null,
            ),
          ),
          if (old == null)
            Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                for (final MapEntry<String, String> idea in ideas.entries)
                  ChoiceChip(
                    avatar: Text(idea.value),
                    label: Text(idea.key),
                    showCheckmark: false,
                    selected: _title.text == idea.key,
                    onSelected: (_) => setState(() {
                      _title.text = idea.key;
                      _titleMissing = false;
                    }),
                  ),
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.choreWhen, style: text.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: <Widget>[
              for (final _When w in _When.values)
                ChoiceChip(
                  key: Key('chore-when-${w.name}'),
                  label: Text(switch (w) {
                    _When.once => l10n.choreOnce,
                    _When.daily => l10n.choreDaily,
                    _When.weekly => l10n.choreWeekly,
                    _When.interval => l10n.choreInterval,
                  }),
                  selected: _when == w,
                  onSelected: (_) => setState(() {
                    _when = w;
                    // Switched over from "every day": start from one.
                    if (w == _When.weekly && _weekdays.length == 7) {
                      _weekdays = <int>{widget.day.toDateTime().weekday};
                    }
                  }),
                ),
            ],
          ),
          if (_when == _When.weekly)
            Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                for (int d = DateTime.monday; d <= DateTime.sunday; d++)
                  FilterChip(
                    key: Key('chore-weekday-$d'),
                    label: Text(l10n.weekdayShort(d)),
                    showCheckmark: false,
                    selected: _weekdays.contains(d),
                    // The last one stays: a chore on no day is none.
                    onSelected: (bool on) => setState(() {
                      final Set<int> next = on
                          ? <int>{..._weekdays, d}
                          : _weekdays.difference(<int>{d});
                      if (next.isNotEmpty) _weekdays = next;
                    }),
                  ),
              ],
            ),
          if (_when == _When.interval)
            Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                for (final int n in <int>{..._intervals, _days}.toList()..sort())
                  ChoiceChip(
                    key: Key('chore-interval-$n'),
                    label: Text(l10n.choreEveryNDays(n)),
                    selected: _days == n,
                    onSelected: (_) => setState(() => _days = n),
                  ),
              ],
            ),
          TextButton.icon(
            key: const Key('chore-day'),
            style: TextButton.styleFrom(alignment: Alignment.centerLeft),
            onPressed: _pickDay,
            icon: const Icon(Icons.event_outlined, size: 18),
            label: Text(_when == _When.once
                ? l10n.choreOnDay(l10n.formatDay(_start))
                : l10n.choreFromDay(l10n.formatDay(_start))),
          ),
          if (widget.group.together) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.choreWho, style: text.titleMedium),
            Text(l10n.choreWhoHint,
                style:
                    text.bodySmall?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                for (final HouseholdMember m in widget.group.members)
                  FilterChip(
                    key: Key('chore-who-${m.userId}'),
                    avatar: Text(m.emoji),
                    label: Text(m.displayName),
                    showCheckmark: false,
                    selected: _who.contains(m.userId),
                    onSelected: (bool on) => setState(() => _who = on
                        ? <String>{..._who, m.userId}
                        : _who.difference(<String>{m.userId})),
                  ),
              ],
            ),
          ],
          if (_failed)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(l10n.householdSaveFailed,
                  style: text.bodyMedium?.copyWith(color: AppColors.danger)),
            ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            key: const Key('chore-save'),
            onPressed: _busy ? null : _save,
            child: Text(l10n.actionSave),
          ),
          if (old != null)
            TextButton(
              key: const Key('chore-delete'),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              onPressed: _busy ? null : () => _delete(old),
              child: Text(l10n.actionDelete),
            ),
        ],
      ),
    );
  }
}
