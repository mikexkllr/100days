import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hundred_core/hundred_core.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/household_backend.dart';
import '../../l10n/l10n.dart';
import '../../state/household_providers.dart';
import '../../state/providers.dart';
import '../../theme/theme.dart';
import '../groups/groups_screen.dart';
import '../widgets/app_card.dart';
import 'household_join.dart';
import 'household_load_error.dart';

/// One group: what it is called and shares, who is in it, the invite for
/// more of them, and what goes with what is shared — the user's tastes and
/// targets for the meals, the shopping days for the list.
///
/// One way of saving throughout: a switch or a chip saves when tapped, a
/// text field with its card's Save button, which lights up once something
/// changed. Every save says "saved" or, when it failed, puts the old value
/// back and says why.
class HouseholdScreen extends ConsumerWidget {
  const HouseholdScreen({super.key, this.groupId});

  /// Null: the group whose meals the app shows.
  final String? groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    ref.watch(sharedTargetsSyncProvider);
    final String? groupId = this.groupId;
    final AsyncValue<Household?> household = groupId == null
        ? ref.watch(householdProvider(SharedThing.meals))
        : ref.watch(myGroupsProvider).whenData((List<Household> all) =>
            all.where((Household h) => h.id == groupId).firstOrNull);
    final bool others =
        (ref.watch(myGroupsProvider).valueOrNull?.length ?? 1) > 1;
    final String me = ref.watch(repositoryProvider).userId;

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (household.valueOrNull) {
          final Household h => l10n.groupLabel(h, me),
          null => l10n.groupsTitle,
        }),
      ),
      // A realtime tick reloads the household; what is on screen stays, and
      // with it whatever is typed into the fields.
      body: household.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace _) => const HouseholdLoadError(),
        data: (Household? h) {
          // Left, deleted, or taken out by its owner.
          if (h == null) return Center(child: Text(l10n.groupGone));
          final bool owner = h.member(me)?.owner ?? false;
          final HouseholdMember? mine = h.member(me);
          // A scroll view rather than a list: the fields further down keep
          // their text when scrolled out of sight.
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                HouseholdLeftoverCard(group: h),
                SectionHeader(l10n.householdMembersTitle,
                    subtitle: l10n.householdMembersSub),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Column(
                    children: <Widget>[
                      for (final HouseholdMember m in h.members)
                        ListTile(
                          leading: EmojiAvatar(m.emoji, size: 36),
                          title: Text(m.userId == me
                              ? l10n.householdYou(m.displayName)
                              : m.displayName),
                          subtitle: !h.shares.contains(SharedThing.meals)
                              ? null
                              : Text(m.shareTargets && m.kcalTarget != null
                                  ? l10n.householdSharesTarget(m.kcalTarget!)
                                  : l10n.householdNoTarget),
                          trailing: owner && m.userId != me
                              ? IconButton(
                                  key: Key('household-remove-${m.userId}'),
                                  tooltip: l10n.actionRemove,
                                  icon: const Icon(Icons.person_remove_outlined),
                                  onPressed: () => _removeMember(context, ref, h.id, m),
                                )
                              : (m.owner
                                  ? const Icon(Icons.star_outline, size: 18)
                                  : null),
                        ),
                    ],
                  ),
                ),
                SectionHeader(l10n.groupSharesTitle,
                    subtitle: l10n.groupSharesSub),
                _GroupCard(key: ValueKey<String>('group-card-${h.id}'), group: h),
                SectionHeader(l10n.householdTogetherTitle,
                    subtitle: l10n.householdTogetherSub),
                _InviteCard(householdId: h.id),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  key: const Key('household-join'),
                  onPressed: () => joinWithCode(context, ref),
                  icon: const Icon(Icons.login, size: 18),
                  label: Text(l10n.householdJoin),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  key: const Key('household-new-group'),
                  onPressed: () => showNewGroupSheet(context, ref),
                  icon: const Icon(Icons.group_add_outlined, size: 18),
                  label: Text(l10n.groupsNew),
                ),
                if (mine != null &&
                    h.shares.contains(SharedThing.meals)) ...<Widget>[
                  SectionHeader(l10n.householdMeTitle, subtitle: l10n.householdMeSub),
                  _MyMembership(
                      key: ValueKey<String>('me-${h.id}'),
                      groupId: h.id,
                      member: mine),
                ],
                if (h.shares.contains(SharedThing.shopping)) ...<Widget>[
                  SectionHeader(l10n.householdShoppingTitle),
                  _CadenceCard(
                      key: ValueKey<String>('cadence-${h.id}'), household: h),
                ],
                // Alone in the only group there is nothing to leave: the app
                // would make the same one again.
                if (h.together || others) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  TextButton.icon(
                    key: h.together
                        ? const Key('household-leave')
                        : const Key('group-delete'),
                    onPressed: () => _leave(context, ref, h),
                    style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                    icon: Icon(h.together ? Icons.logout : Icons.delete_outline,
                        size: 18),
                    label: Text(
                        h.together ? l10n.householdLeave : l10n.groupDelete),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _removeMember(
      BuildContext context, WidgetRef ref, String groupId, HouseholdMember member) async {
    final AppLocalizations l10n = context.l10n;
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.householdRemoveTitle(member.displayName)),
        content: Text(l10n.householdRemoveBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('household-remove-confirm'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.actionRemove),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    try {
      await ref.read(householdActionsProvider).removeMember(groupId, member.userId);
    } on Object {
      if (context.mounted) showHouseholdSaveFailed(context);
    }
  }

  /// Leaves a group with others in it, or deletes one the user is alone in.
  Future<void> _leave(BuildContext context, WidgetRef ref, Household h) async {
    final AppLocalizations l10n = context.l10n;
    final bool together = h.together;
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final HouseholdActions actions = ref.read(householdActionsProvider);
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(
            together ? l10n.householdLeaveTitle : l10n.groupDeleteTitle),
        content:
            Text(together ? l10n.householdLeaveBody : l10n.groupDeleteBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('household-leave-confirm'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(together ? l10n.householdLeave : l10n.groupDelete),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await actions.leave(h.id);
      messenger.showSnackBar(SnackBar(
          content: Text(together ? l10n.householdLeft : l10n.groupDeleted)));
      // Opened for this group: there is nothing left to show.
      if (groupId != null && navigator.mounted) navigator.pop();
    } on Object {
      messenger.showSnackBar(SnackBar(
          content: Text(together
              ? l10n.householdLeaveFailed
              : l10n.householdSaveFailed)));
    }
  }
}

final FutureProviderFamily<String, String> _householdCodeProvider =
    FutureProvider.family<String, String>(
        (Ref ref, String householdId) => ref.watch(householdBackendProvider).inviteCode(householdId));

class _InviteCard extends ConsumerWidget {
  const _InviteCard({required this.householdId});

  final String householdId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<String> code = ref.watch(_householdCodeProvider(householdId));
    return AppCard(
      child: code.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace _) => Text(l10n.inviteErrorOffline),
        data: (String code) {
          final String link = 'hundreddays://household/$code';
          return Column(
            children: <Widget>[
              Text(l10n.householdInviteTitle,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.householdInviteSub,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: QrImageView(data: link, size: 160, backgroundColor: Colors.white),
              ),
              const SizedBox(height: AppSpacing.sm),
              SelectableText(code,
                  key: const Key('household-code'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFamily: 'monospace',
                        letterSpacing: 2,
                      )),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                onPressed: () => Share.share(l10n.householdShareText(link, code)),
                icon: const Icon(Icons.ios_share, size: 18),
                label: Text(l10n.actionShare),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Runs a household save and tells the user how it went — the same way for
/// every setting on this screen. Returns whether it went through.
Future<bool> _save(BuildContext context, Future<void> Function() write) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final AppLocalizations l10n = context.l10n;
  try {
    await write();
  } on Object {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.householdSaveFailed)));
    return false;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(l10n.householdSaved),
      duration: const Duration(seconds: 2),
    ));
  return true;
}

List<String> _split(String text) => text
    .split(',')
    .map((String s) => s.trim())
    .where((String s) => s.isNotEmpty)
    .toList();

/// Keeps a field in step with the server while the user has not touched
/// it: someone else's change shows, the user's unsaved typing stays.
void _follow(TextEditingController field, String before, String now) {
  if (field.text == before && before != now) field.text = now;
}

/// What the group is called and what it shares. The name saves with its
/// button, a switch when flipped.
class _GroupCard extends ConsumerStatefulWidget {
  const _GroupCard({super.key, required this.group});

  final Household group;

  @override
  ConsumerState<_GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends ConsumerState<_GroupCard> {
  static const List<String> _emojis = <String>[
    '🏠', '💞', '👨‍👩‍👧', '💪', '✨', '🎓', '🌿',
  ];

  late final TextEditingController _name =
      TextEditingController(text: widget.group.name)
        ..addListener(() => setState(() {}));

  /// Flipped and on its way to the server, shown as flipped.
  Set<SharedThing>? _pending;
  bool _saving = false;

  @override
  void didUpdateWidget(_GroupCard old) {
    super.didUpdateWidget(old);
    _follow(_name, old.group.name, widget.group.name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _write(
      {String? name, String? emoji, Set<SharedThing>? shares}) async {
    final HouseholdActions actions = ref.read(householdActionsProvider);
    setState(() {
      _saving = true;
      _pending = shares;
    });
    await _save(
        context,
        () => actions.updateHousehold(widget.group.id,
            name: name, emoji: emoji, shares: shares));
    if (!mounted) return;
    // As the server has it now; on a failure that is the old state.
    await ref
        .read(myGroupsProvider.future)
        .then((_) {}, onError: (Object _) {});
    if (mounted) {
      setState(() {
        _saving = false;
        _pending = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String name = _name.text.trim();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SharesSwitches(
            shares: _pending ?? widget.group.shares,
            onChanged: _saving
                ? null
                : (Set<SharedThing> shares) => _write(shares: shares),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            children: <Widget>[
              for (final String e in <String>{widget.group.emoji, ..._emojis})
                ChoiceChip(
                  label: Text(e),
                  showCheckmark: false,
                  selected: widget.group.emoji == e,
                  onSelected: _saving ? null : (_) => _write(emoji: e),
                ),
            ],
          ),
          TextField(
            key: const Key('group-rename'),
            controller: _name,
            maxLength: 40,
            decoration: InputDecoration(
                labelText: l10n.groupName, hintText: l10n.groupNameHint),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              key: const Key('group-save-name'),
              onPressed: name != widget.group.name && !_saving
                  ? () => _write(name: name)
                  : null,
              child: Text(l10n.actionSave),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyMembership extends ConsumerStatefulWidget {
  const _MyMembership({super.key, required this.groupId, required this.member});

  final String groupId;

  final HouseholdMember member;

  @override
  ConsumerState<_MyMembership> createState() => _MyMembershipState();
}

class _MyMembershipState extends ConsumerState<_MyMembership> {
  late bool _share = widget.member.shareTargets;
  late bool _logForMe = widget.member.logForMe;
  bool _saving = false;
  late final TextEditingController _diet =
      TextEditingController(text: widget.member.diet ?? '');
  late final TextEditingController _dislikes =
      TextEditingController(text: widget.member.dislikes.join(', '));
  late final TextEditingController _allergies =
      TextEditingController(text: widget.member.allergies.join(', '));

  @override
  void initState() {
    super.initState();
    for (final TextEditingController c in <TextEditingController>[
      _diet,
      _dislikes,
      _allergies,
    ]) {
      c.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void didUpdateWidget(_MyMembership old) {
    super.didUpdateWidget(old);
    final HouseholdMember was = old.member;
    final HouseholdMember now = widget.member;
    if (!_saving) {
      _share = now.shareTargets;
      _logForMe = now.logForMe;
    }
    _follow(_diet, was.diet ?? '', now.diet ?? '');
    _follow(_dislikes, was.dislikes.join(', '), now.dislikes.join(', '));
    _follow(_allergies, was.allergies.join(', '), now.allergies.join(', '));
  }

  @override
  void dispose() {
    _diet.dispose();
    _dislikes.dispose();
    _allergies.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _diet.text.trim() != (widget.member.diet ?? '') ||
      _split(_dislikes.text).join(', ') != widget.member.dislikes.join(', ') ||
      _split(_allergies.text).join(', ') != widget.member.allergies.join(', ');

  /// The whole membership, with [share] as the switch: the switch saves on
  /// its own, the text with the button — both send what is on screen.
  Future<bool> _store({required bool share}) {
    final NutritionPlan? plan =
        ref.read(appStateProvider).valueOrNull?.plan?.nutrition;
    final HouseholdActions actions = ref.read(householdActionsProvider);
    final HouseholdMember me = HouseholdMember(
      userId: widget.member.userId,
      displayName: widget.member.displayName,
      emoji: widget.member.emoji,
      diet: _diet.text.trim(),
      dislikes: _split(_dislikes.text),
      allergies: _split(_allergies.text),
      logForMe: _logForMe,
    ).withTargets(
      share: share && plan != null,
      kcal: plan?.kcal,
      protein: plan?.proteinG,
    );
    return _save(context, () => actions.updateMe(widget.groupId, me));
  }

  Future<void> _toggleShare(bool on) async {
    setState(() {
      _share = on;
      _saving = true;
    });
    final bool ok = await _store(share: on);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (!ok) _share = !on;
    });
  }

  Future<void> _toggleLogForMe(bool on) async {
    setState(() {
      _logForMe = on;
      _saving = true;
    });
    final bool ok = await _store(share: _share);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (!ok) _logForMe = !on;
    });
  }

  Future<void> _saveText() async {
    setState(() => _saving = true);
    await _store(share: _share);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NutritionPlan? plan =
        ref.watch(appStateProvider).valueOrNull?.plan?.nutrition;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SwitchListTile(
            key: const Key('household-share-targets'),
            contentPadding: EdgeInsets.zero,
            value: _share && plan != null,
            onChanged: plan == null || _saving ? null : _toggleShare,
            title: Text(l10n.householdShareTargets),
            subtitle: Text(plan == null
                ? l10n.householdShareTargetsNoPlan
                : l10n.householdShareTargetsSub(plan.kcal, plan.proteinG)),
          ),
          SwitchListTile(
            key: const Key('household-log-for-me'),
            contentPadding: EdgeInsets.zero,
            value: _logForMe,
            onChanged: _saving ? null : _toggleLogForMe,
            title: Text(l10n.householdLogForMe),
            subtitle: Text(l10n.householdLogForMeSub),
          ),
          TextField(
            controller: _diet,
            decoration: InputDecoration(
                labelText: l10n.householdDiet, hintText: l10n.householdDietHint),
          ),
          TextField(
            controller: _dislikes,
            decoration: InputDecoration(
                labelText: l10n.householdDislikes, hintText: l10n.householdListHint),
          ),
          TextField(
            controller: _allergies,
            decoration: InputDecoration(
                labelText: l10n.householdAllergies, hintText: l10n.householdListHint),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            key: const Key('household-save-me'),
            onPressed: _dirty && !_saving ? _saveText : null,
            child: Text(l10n.actionSave),
          ),
        ],
      ),
    );
  }
}

class _CadenceCard extends ConsumerStatefulWidget {
  const _CadenceCard({super.key, required this.household});

  final Household household;

  @override
  ConsumerState<_CadenceCard> createState() => _CadenceCardState();
}

class _CadenceCardState extends ConsumerState<_CadenceCard> {
  /// The rhythm tapped and on its way to the server, shown as chosen.
  ShoppingCadence? _pending;

  static String _key(ShoppingCadence c) => jsonEncode(c.toJson());

  @override
  void didUpdateWidget(_CadenceCard old) {
    super.didUpdateWidget(old);
    final ShoppingCadence? pending = _pending;
    if (pending != null && _key(pending) == _key(widget.household.cadence)) {
      _pending = null;
    }
  }

  Future<void> _choose(ShoppingCadence cadence) async {
    final HouseholdActions actions = ref.read(householdActionsProvider);
    setState(() => _pending = cadence);
    final bool ok =
        await _save(context, () => actions.updateHousehold(widget.household.id, cadence: cadence));
    if (!ok && mounted) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ShoppingCadence cadence = _pending ?? widget.household.cadence;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.cadenceLabel(cadence), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (int weekday = 1; weekday <= 7; weekday++)
                ChoiceChip(
                  key: Key('cadence-weekday-$weekday'),
                  label: Text(l10n.weekdayShort(weekday)),
                  selected: cadence is WeeklyShopping && cadence.weekday == weekday,
                  onSelected: (_) => _choose(WeeklyShopping(weekday: weekday)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            children: <Widget>[
              for (final int days in <int>[3, 4, 14])
                ChoiceChip(
                  label: Text(l10n.cadenceEveryNDays(days)),
                  selected: cadence is EveryNDays && cadence.days == days,
                  onSelected: (_) =>
                      _choose(EveryNDays(days: days, anchor: DayKey.today())),
                ),
              ChoiceChip(
                label: Text(l10n.cadenceManual),
                selected: cadence is ManualShopping,
                onSelected: (_) => _choose(const ManualShopping()),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _PantryField(
              groupId: widget.household.id, pantry: widget.household.pantry),
        ],
      ),
    );
  }
}

/// What is usually at home, left off lists made from the plan. Saved with
/// its own button, like the other text on this screen.
class _PantryField extends ConsumerStatefulWidget {
  const _PantryField({required this.groupId, required this.pantry});

  final String groupId;

  final List<String> pantry;

  @override
  ConsumerState<_PantryField> createState() => _PantryFieldState();
}

class _PantryFieldState extends ConsumerState<_PantryField> {
  late final TextEditingController _text =
      TextEditingController(text: widget.pantry.join(', '))
        ..addListener(() => setState(() {}));
  bool _saving = false;

  @override
  void didUpdateWidget(_PantryField old) {
    super.didUpdateWidget(old);
    _follow(_text, old.pantry.join(', '), widget.pantry.join(', '));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _store() async {
    final HouseholdActions actions = ref.read(householdActionsProvider);
    setState(() => _saving = true);
    await _save(context, () => actions.updateHousehold(widget.groupId, pantry: _split(_text.text)));
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool dirty = _split(_text.text).join(', ') != widget.pantry.join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          key: const Key('household-pantry'),
          controller: _text,
          decoration: InputDecoration(
            labelText: l10n.householdPantry,
            hintText: l10n.householdPantryHint,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            key: const Key('household-save-pantry'),
            onPressed: dirty && !_saving ? _store : null,
            child: Text(l10n.actionSave),
          ),
        ),
      ],
    );
  }
}
