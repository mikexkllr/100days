import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hundred_core/hundred_core.dart';

import '../../data/household_backend.dart';
import '../../l10n/l10n.dart';
import '../../state/household_providers.dart';
import '../../state/providers.dart';
import '../../theme/theme.dart';
import '../mealplan/household_join.dart';
import '../mealplan/household_load_error.dart';
import '../mealplan/household_screen.dart';
import '../widgets/app_card.dart';

/// Every group the user shares something with — a partner, a flat, gym
/// buddies — and the ways to one more: starting it, or joining with a code.
class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  static void _open(BuildContext context, String groupId) =>
      Navigator.of(context).push<void>(MaterialPageRoute<void>(
        builder: (BuildContext context) => HouseholdScreen(groupId: groupId),
      ));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme text = Theme.of(context).textTheme;
    final String me = ref.watch(repositoryProvider).userId;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.groupsTitle)),
      body: ref.watch(myGroupsProvider).when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (Object _, StackTrace __) => const HouseholdLoadError(),
            data: (List<Household> groups) => ListView(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, 0, AppSpacing.md, AppSpacing.xxl),
              children: <Widget>[
                Text(l10n.groupsSub,
                    style: text.bodyMedium
                        ?.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: AppSpacing.md),
                for (final Household h in groups)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      key: Key('group-${h.id}'),
                      onTap: () => _open(context, h.id),
                      child: Row(
                        children: <Widget>[
                          EmojiAvatar(h.emoji),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(l10n.groupLabel(h, me),
                                    style: text.titleMedium),
                                Text(
                                  h.together
                                      ? <String>[
                                          for (final HouseholdMember m
                                              in h.members)
                                            if (m.userId != me) m.displayName,
                                        ].join(', ')
                                      : l10n.householdJustYou,
                                  style: text.bodySmall?.copyWith(
                                      color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(l10n.sharedThingsLabel(h.shares),
                                    style: text.bodySmall
                                        ?.copyWith(color: AppColors.social)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              color: AppColors.textTertiary),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.icon(
                  key: const Key('group-new'),
                  onPressed: () => showNewGroupSheet(context, ref),
                  icon: const Icon(Icons.group_add_outlined, size: 18),
                  label: Text(l10n.groupsNew),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  key: const Key('household-join'),
                  onPressed: () => joinWithCode(context, ref),
                  icon: const Icon(Icons.login, size: 18),
                  label: Text(l10n.householdJoin),
                ),
              ],
            ),
          ),
    );
  }
}

/// Starts a group and opens it, where the invite is.
Future<void> showNewGroupSheet(BuildContext context, WidgetRef ref) async {
  final String? id = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext context) => const _NewGroupSheet(),
  );
  if (id != null && context.mounted) GroupsScreen._open(context, id);
}

/// What a kind of group usually shares. A start, all of it changeable.
enum _Kind {
  partner('💞', <SharedThing>{
    SharedThing.meals,
    SharedThing.shopping,
    SharedThing.chores,
  }),
  flat('🏠', <SharedThing>{
    SharedThing.meals,
    SharedThing.shopping,
    SharedThing.chores,
  }),
  family('👨‍👩‍👧', <SharedThing>{
    SharedThing.meals,
    SharedThing.shopping,
    SharedThing.chores,
  }),
  gym('💪', <SharedThing>{SharedThing.meals}),
  custom('✨', <SharedThing>{SharedThing.chores});

  const _Kind(this.emoji, this.shares);

  final String emoji;
  final Set<SharedThing> shares;

  String label(AppLocalizations l10n) => switch (this) {
        partner => l10n.groupPartner,
        flat => l10n.groupFlat,
        family => l10n.groupFamily,
        gym => l10n.groupGym,
        custom => l10n.groupCustom,
      };
}

class _NewGroupSheet extends ConsumerStatefulWidget {
  const _NewGroupSheet();

  @override
  ConsumerState<_NewGroupSheet> createState() => _NewGroupSheetState();
}

class _NewGroupSheetState extends ConsumerState<_NewGroupSheet> {
  final TextEditingController _name = TextEditingController();
  _Kind? _kind;
  Set<SharedThing> _shares = SharedThing.values.toSet();
  bool _nameMissing = false;
  bool _failed = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _pick(_Kind kind) {
    final AppLocalizations l10n = context.l10n;
    // A name typed by hand stays; one a chip put there is replaced.
    final bool ours = _name.text.trim().isEmpty ||
        _Kind.values.any((_Kind k) => k.label(l10n) == _name.text);
    setState(() {
      _kind = kind;
      _shares = kind.shares;
      _nameMissing = false;
      if (ours) _name.text = kind == _Kind.custom ? '' : kind.label(l10n);
    });
  }

  Future<void> _create() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    setState(() {
      _busy = true;
      _failed = false;
    });
    final HouseholdActions actions = ref.read(householdActionsProvider);
    final String emoji = (_kind ?? _Kind.custom).emoji;
    try {
      // Someone who has only planned alone so far, in the group the app
      // made for them: that one becomes the new group, so what they have
      // is in it instead of left behind.
      final List<Household> groups = await ref.read(myGroupsProvider.future);
      final Household? own = groups.length == 1 &&
              !groups.single.together &&
              groups.single.name.isEmpty &&
              _shares.containsAll(groups.single.shares)
          ? groups.single
          : null;
      final String id;
      if (own != null) {
        await actions.updateHousehold(own.id,
            name: name, emoji: emoji, shares: _shares);
        id = own.id;
      } else {
        id = await actions.createGroup(
            name: name, emoji: emoji, shares: _shares);
      }
      if (mounted) Navigator.of(context).pop(id);
    } on Object {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.groupsNew, style: text.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            children: <Widget>[
              for (final _Kind k in _Kind.values)
                ChoiceChip(
                  key: Key('group-kind-${k.name}'),
                  avatar: Text(k.emoji),
                  label: Text(k.label(l10n)),
                  selected: _kind == k,
                  onSelected: (_) => _pick(k),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: const Key('group-name'),
            controller: _name,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) {
              if (_nameMissing) setState(() => _nameMissing = false);
            },
            decoration: InputDecoration(
              labelText: l10n.groupName,
              hintText: l10n.groupNameHint,
              errorText: _nameMissing ? l10n.groupNameMissing : null,
            ),
          ),
          Text(l10n.groupSharesTitle, style: text.titleMedium),
          SharesSwitches(
            shares: _shares,
            onChanged: _busy
                ? null
                : (Set<SharedThing> shares) => setState(() => _shares = shares),
          ),
          if (_failed)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(l10n.householdSaveFailed,
                  style: text.bodyMedium?.copyWith(color: AppColors.danger)),
            ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            key: const Key('group-create'),
            onPressed: _busy ? null : _create,
            child: Text(l10n.groupsCreate),
          ),
        ],
      ),
    );
  }
}

/// A switch for each thing that can be shared. One always stays on: a
/// group that shares nothing would be a list of people.
class SharesSwitches extends StatelessWidget {
  const SharesSwitches({super.key, required this.shares, this.onChanged});

  final Set<SharedThing> shares;
  final ValueChanged<Set<SharedThing>>? onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ValueChanged<Set<SharedThing>>? onChanged = this.onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final SharedThing thing in SharedThing.values)
          SwitchListTile(
            key: Key('share-${thing.name}'),
            contentPadding: EdgeInsets.zero,
            value: shares.contains(thing),
            onChanged: onChanged == null ||
                    (shares.length == 1 && shares.contains(thing))
                ? null
                : (bool on) => onChanged(on
                    ? <SharedThing>{...shares, thing}
                    : shares.difference(<SharedThing>{thing})),
            title: Text(l10n.sharedThingName(thing)),
            subtitle: Text(l10n.sharedThingSub(thing)),
          ),
        if (shares.length == 1)
          Text(l10n.groupSharesLast,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.textTertiary)),
      ],
    );
  }
}
