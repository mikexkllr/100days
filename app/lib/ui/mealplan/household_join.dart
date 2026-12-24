import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hundred_core/hundred_core.dart';

import '../../data/household_backend.dart';
import '../../l10n/l10n.dart';
import '../../state/household_providers.dart';
import '../../state/providers.dart';
import '../../theme/theme.dart';
import '../widgets/app_card.dart';

/// Joining a group, and what becomes of what the joiner has on their own.
///
/// Before anyone joins, the sheet puts both side by side: what they will
/// share from now on, which stays as it is, and what they have alone, which
/// comes along, stays theirs or is deleted — their choice, made here, with
/// nothing left hidden. Groups they already share with others are not
/// touched: a person can be in several.

/// Asks for a code, then joins with it (see [joinHouseholdFlow]).
Future<void> joinWithCode(BuildContext context, WidgetRef ref) async {
  final String? entered = await showDialog<String>(
    context: context,
    builder: (BuildContext context) => const _CodeDialog(),
  );
  if (entered == null || entered.trim().isEmpty || !context.mounted) return;
  await joinHouseholdFlow(context, ref, entered);
}

class _CodeDialog extends StatefulWidget {
  const _CodeDialog();

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.householdJoin),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.householdJoinCodeBody),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: const Key('household-join-code'),
            controller: _code,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(hintText: l10n.inviteCodeHint),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('household-join-next'),
          onPressed: () => Navigator.of(context).pop(_code.text),
          child: Text(l10n.actionNext),
        ),
      ],
    );
  }
}

/// Looks up whose group [code] is for, shows what joining does, and joins
/// once the user has said what to do with what is only theirs.
Future<void> joinHouseholdFlow(BuildContext context, WidgetRef ref, String code) async {
  final AppLocalizations l10n = context.l10n;
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final HouseholdBackend backend = ref.read(householdBackendProvider);
  final HouseholdInvitePreview? preview;
  List<OtherHousehold> mine = const <OtherHousehold>[];
  try {
    preview = await backend.previewInvite(code);
    if (preview != null && !preview.alreadyMember) {
      mine = await backend.householdsBesides(preview.householdId);
    }
  } on Object {
    messenger.showSnackBar(SnackBar(content: Text(l10n.inviteErrorOffline)));
    return;
  }
  if (preview == null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.inviteErrorMalformed)));
    return;
  }
  if (preview.alreadyMember) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.householdAlreadyIn)));
    return;
  }
  if (!context.mounted) return;
  final HouseholdInvitePreview found = preview;
  final List<OtherHousehold> now = mine;
  final bool? brought = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext context) =>
        _JoinSheet(code: code, preview: found, mine: now),
  );
  if (brought == null) return;
  messenger.showSnackBar(SnackBar(
      content: Text(brought ? l10n.householdJoinedBrought : l10n.householdJoined)));
}

class _JoinSheet extends ConsumerStatefulWidget {
  const _JoinSheet({required this.code, required this.preview, required this.mine});

  final String code;
  final HouseholdInvitePreview preview;

  /// The groups the user is in now.
  final List<OtherHousehold> mine;

  @override
  ConsumerState<_JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends ConsumerState<_JoinSheet> {
  /// Nothing is deleted unless the user picks that.
  JoinChoice _mine = JoinChoice.bring;
  late bool _share = _sharesNow;
  bool _joining = false;
  bool _failed = false;

  /// What the user has alone of the things this group shares: theirs to
  /// bring, keep or delete. The rest is not up for decision — it stays.
  HouseholdContents get _own => widget.mine
      .where((OtherHousehold h) => h.alone)
      .fold(const HouseholdContents(),
          (HouseholdContents sum, OtherHousehold h) => sum + h.contents)
      .only(widget.preview.shares);

  bool get _inOthers => widget.mine.any((OtherHousehold h) => !h.alone);

  bool get _meals => widget.preview.shares.contains(SharedThing.meals);

  /// Whoever shares their targets somewhere now is asked to keep doing so;
  /// whoever does not is not signed up for it by a default.
  bool get _sharesNow {
    final String me = ref.read(repositoryProvider).userId;
    return (ref.read(myGroupsProvider).valueOrNull ?? const <Household>[])
        .any((Household h) => h.member(me)?.shareTargets ?? false);
  }

  Future<void> _join() async {
    // With nothing to decide about, the empty group is folded away.
    final JoinChoice mine = _own.isEmpty ? JoinChoice.bring : _mine;
    setState(() {
      _joining = true;
      _failed = false;
    });
    try {
      await ref
          .read(householdActionsProvider)
          .join(widget.code, mine: mine, shareTargets: _meals && _share);
      if (mounted) {
        Navigator.of(context).pop(mine == JoinChoice.bring && !_own.isEmpty);
      }
    } on Object {
      if (mounted) {
        setState(() {
          _joining = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme text = Theme.of(context).textTheme;
    final HouseholdInvitePreview preview = widget.preview;
    final HouseholdContents own = _own;
    final HouseholdContents theirs = preview.contents.only(preview.shares);
    final NutritionPlan? plan =
        ref.watch(appStateProvider).valueOrNull?.plan?.nutrition;
    final String who = preview.memberNames.join(', ');
    final bool deletes = _mine == JoinChoice.drop && !own.isEmpty;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg,
            AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.householdJoinTitle(preview.name.isEmpty ? who : preview.name),
              style: text.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.householdJoinBody,
                style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              key: const Key('join-theirs'),
              color: AppColors.social,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Label(l10n.householdJoinTheirs, color: AppColors.social),
                  const SizedBox(height: AppSpacing.xs),
                  if (preview.name.isNotEmpty && who.isNotEmpty)
                    Text(who,
                        style: text.bodyMedium
                            ?.copyWith(color: AppColors.textSecondary)),
                  Text(
                    l10n.sharedThingsLabel(preview.shares),
                    key: const Key('join-shares'),
                    style: text.titleMedium,
                  ),
                  Text(
                    theirs.isEmpty
                        ? l10n.householdJoinTheirsEmpty
                        : l10n.householdContentsLabel(theirs),
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(l10n.householdJoinTheirsNote,
                      style: text.bodySmall
                          ?.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              key: const Key('join-mine'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Label(l10n.householdJoinMine),
                  const SizedBox(height: AppSpacing.xs),
                  if (own.isEmpty)
                    Text(l10n.householdJoinMineNothing, style: text.bodyMedium),
                  if (!own.isEmpty) ...<Widget>[
                    Text(l10n.householdContentsLabel(own), style: text.titleMedium),
                    RadioGroup<JoinChoice>(
                      groupValue: _mine,
                      onChanged: (JoinChoice? mine) {
                        if (!_joining && mine != null) {
                          setState(() => _mine = mine);
                        }
                      },
                      child: Column(
                        children: <Widget>[
                          RadioListTile<JoinChoice>(
                            key: const Key('join-bring'),
                            value: JoinChoice.bring,
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.householdJoinBring),
                            subtitle: Text(l10n.householdJoinBringSub),
                          ),
                          RadioListTile<JoinChoice>(
                            key: const Key('join-keep'),
                            value: JoinChoice.keep,
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.householdJoinKeep),
                            subtitle: Text(l10n.householdJoinKeepSub),
                          ),
                          RadioListTile<JoinChoice>(
                            key: const Key('join-drop'),
                            value: JoinChoice.drop,
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.householdJoinDrop),
                            subtitle: Text(l10n.householdJoinDropSub),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_inOthers)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(
                        l10n.householdJoinOthersStay,
                        key: const Key('join-others-stay'),
                        style: text.bodySmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                ],
              ),
            ),
            if (plan != null && _meals)
              SwitchListTile(
                key: const Key('join-share-targets'),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                value: _share,
                onChanged:
                    _joining ? null : (bool on) => setState(() => _share = on),
                title: Text(l10n.householdShareTargets),
                subtitle:
                    Text(l10n.householdShareTargetsSub(plan.kcal, plan.proteinG)),
              ),
            if (_failed)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  l10n.householdJoinFailed,
                  key: const Key('join-failed'),
                  style: text.bodyMedium?.copyWith(color: AppColors.danger),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const Key('join-confirm'),
              style: deletes
                  ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
                  : null,
              onPressed: _joining ? null : _join,
              child: _joining
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(deletes
                      ? l10n.householdJoinActionDrop
                      : l10n.householdJoinAction),
            ),
            TextButton(
              onPressed: _joining ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.actionCancel),
            ),
          ],
        ),
      ),
    );
  }
}

/// The small line over a card that says whose plan it is about.
class _Label extends StatelessWidget {
  const _Label(this.text, {this.color = AppColors.textSecondary});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: color, letterSpacing: 0.8),
      );
}

/// What the user has alone, in a group of one, that this group shares too:
/// kept when they joined, or left there by an older app. Offers to bring it
/// over or to delete it. Nothing for everyone else.
class HouseholdLeftoverCard extends ConsumerStatefulWidget {
  const HouseholdLeftoverCard({super.key, required this.group});

  /// The group on screen, where it would go.
  final Household group;

  @override
  ConsumerState<HouseholdLeftoverCard> createState() => _HouseholdLeftoverCardState();
}

class _HouseholdLeftoverCardState extends ConsumerState<HouseholdLeftoverCard> {
  bool _working = false;

  List<OtherHousehold> _own(List<OtherHousehold> others) => <OtherHousehold>[
        for (final OtherHousehold h in others)
          if (h.alone && !h.contents.only(widget.group.shares).isEmpty) h,
      ];

  Future<void> _settle({required bool bring}) async {
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _working = true);
    try {
      final HouseholdActions actions = ref.read(householdActionsProvider);
      for (final OtherHousehold h in _own(
          await ref.read(groupsBesidesProvider(widget.group.id).future))) {
        await actions.merge(h.id, widget.group.id, bring: bring);
      }
      messenger.showSnackBar(SnackBar(
          content: Text(bring
              ? l10n.householdLeftoverBrought
              : l10n.householdLeftoverDropped)));
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.householdSaveFailed)));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _drop(String contents) async {
    final AppLocalizations l10n = context.l10n;
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.householdLeftoverDropTitle),
        content: Text(l10n.householdLeftoverDropBody(contents)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('leftover-drop-confirm'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (yes == true && mounted) await _settle(bring: false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme text = Theme.of(context).textTheme;
    // Offline, or a server that cannot say: then there is nothing to offer.
    final HouseholdContents own = _own(
            ref.watch(groupsBesidesProvider(widget.group.id)).valueOrNull ??
                const <OtherHousehold>[])
        .fold(const HouseholdContents(),
            (HouseholdContents sum, OtherHousehold h) => sum + h.contents)
        .only(widget.group.shares);
    if (own.isEmpty) return const SizedBox.shrink();
    final String contents = l10n.householdContentsLabel(own);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: AppCard(
        key: const Key('household-leftover'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.householdLeftoverTitle, style: text.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(contents, style: text.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.householdLeftoverBody,
                style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              key: const Key('leftover-bring'),
              onPressed: _working ? null : () => _settle(bring: true),
              child: Text(l10n.householdLeftoverBring),
            ),
            TextButton(
              key: const Key('leftover-drop'),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              onPressed: _working ? null : () => _drop(contents),
              child: Text(l10n.actionDelete),
            ),
          ],
        ),
      ),
    );
  }
}
