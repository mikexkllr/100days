import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hundred_core/hundred_core.dart';

import '../data/app_prefs.dart';
import '../data/app_repository.dart';
import '../data/household_backend.dart';
import '../l10n/l10n.dart';
import 'providers.dart';

/// The household backend of the signed-in account. Tests override it.
final Provider<HouseholdBackend> householdBackendProvider =
    Provider<HouseholdBackend>((Ref ref) {
  final String userId = ref.watch(repositoryProvider).userId;
  final SupabaseHouseholdBackend backend = SupabaseHouseholdBackend(
    ref.watch(supabaseClientProvider),
    userId: userId,
  );
  ref.onDispose(() => unawaited(backend.dispose()));
  return backend;
});

/// Bumped on every change anyone makes in any of the user's groups, so the
/// plans and lists refresh live while the app is open.
class GroupChanges extends Notifier<int> {
  final Map<String, StreamSubscription<void>> _subscriptions =
      <String, StreamSubscription<void>>{};

  @override
  int build() {
    ref.watch(householdBackendProvider);
    ref.onDispose(() {
      for (final StreamSubscription<void> s in _subscriptions.values) {
        unawaited(s.cancel());
      }
      _subscriptions.clear();
    });
    return 0;
  }

  /// Listens to exactly these groups.
  void follow(Iterable<String> ids) {
    for (final String id in _subscriptions.keys.toSet().difference(ids.toSet())) {
      unawaited(_subscriptions.remove(id)!.cancel());
    }
    for (final String id in ids) {
      _subscriptions[id] ??= ref
          .read(householdBackendProvider)
          .changes(id)
          .listen((void _) => refresh());
    }
  }

  /// Loads everything on screen again — also for coming back into the app:
  /// realtime does not repeat what it sent while the phone slept.
  void refresh() => state++;
}

final NotifierProvider<GroupChanges, int> householdChangesProvider =
    NotifierProvider<GroupChanges, int>(GroupChanges.new);

/// Every group the user is in, the longest-standing first. A failure —
/// offline at the first start — stays cached until [retryHousehold], which
/// every "try again" calls.
final FutureProvider<List<Household>> myGroupsProvider =
    FutureProvider<List<Household>>((Ref ref) async {
  ref.watch(householdChangesProvider);
  final GroupChanges changes = ref.watch(householdChangesProvider.notifier);
  final List<Household> groups =
      await ref.watch(householdBackendProvider).households();
  changes.follow(groups.map((Household h) => h.id));
  return groups;
});

/// Loads the groups again; everything household-shaped depends on them.
void retryHousehold(WidgetRef ref) => ref.invalidate(myGroupsProvider);

/// Which of [groups] the user's [thing] is in: the one they [chose], or the
/// first they share it with anyone in, or the first there is. Joining a
/// second group does not move someone's plan under their feet.
Household groupSharing(
  SharedThing thing,
  List<Household> groups, {
  String? chose,
}) {
  final List<Household> sharing =
      groups.where((Household h) => h.shares.contains(thing)).toList();
  for (final Household h in sharing) {
    if (h.id == chose) return h;
  }
  return sharing.firstWhere((Household h) => h.together,
      orElse: () => sharing.first);
}

/// The user's groups other than one, with what is in them.
final FutureProviderFamily<List<OtherHousehold>, String> groupsBesidesProvider =
    FutureProvider.family<List<OtherHousehold>, String>(
        (Ref ref, String groupId) {
  ref.watch(householdChangesProvider);
  return ref.watch(householdBackendProvider).householdsBesides(groupId);
});

/// The group whose meals, lists or chores the app shows.
final FutureProviderFamily<Household, SharedThing> householdProvider =
    FutureProvider.family<Household, SharedThing>(
        (Ref ref, SharedThing thing) async {
  final String? chose = ref
      .watch(appPrefsProvider.select((AppPrefs p) => p.groupFor[thing]));
  return groupSharing(thing, await ref.watch(myGroupsProvider.future),
      chose: chose);
});

final FutureProviderFamily<String, SharedThing> householdIdProvider =
    FutureProvider.family<String, SharedThing>((Ref ref, SharedThing thing) =>
        ref.watch(householdProvider(thing).selectAsync((Household h) => h.id)));

final FutureProvider<Map<String, Recipe>> recipesProvider =
    FutureProvider<Map<String, Recipe>>((Ref ref) async {
  ref.watch(householdChangesProvider);
  final String id = await ref.watch(householdIdProvider(SharedThing.meals).future);
  return ref.watch(householdBackendProvider).recipes(id);
});

/// The plan of the week starting on [weekStart].
final FutureProviderFamily<List<PlanEntry>, DayKey> weekPlanProvider =
    FutureProvider.family<List<PlanEntry>, DayKey>(
        (Ref ref, DayKey weekStart) async {
  ref.watch(householdChangesProvider);
  final String id = await ref.watch(householdIdProvider(SharedThing.meals).future);
  return ref
      .watch(householdBackendProvider)
      .plan(id, weekStart, weekStart.addDays(6));
});

final FutureProvider<List<ShoppingListInfo>> openListsProvider =
    FutureProvider<List<ShoppingListInfo>>((Ref ref) async {
  ref.watch(householdChangesProvider);
  final String id = await ref.watch(householdIdProvider(SharedThing.shopping).future);
  return ref.watch(householdBackendProvider).openLists(id);
});

final FutureProviderFamily<List<ShoppingLine>, String> listItemsProvider =
    FutureProvider.family<List<ShoppingLine>, String>(
        (Ref ref, String listId) async {
  ref.watch(householdChangesProvider);
  return ref.watch(householdBackendProvider).items(listId);
});

/// A group's task plan.
final FutureProviderFamily<List<Chore>, String> choresProvider =
    FutureProvider.family<List<Chore>, String>((Ref ref, String groupId) {
  ref.watch(householdChangesProvider);
  return ref.watch(householdBackendProvider).chores(groupId);
});

/// What a group ticked off in the week starting on a day.
final FutureProviderFamily<List<ChoreTick>, (String, DayKey)>
    choreTicksProvider =
    FutureProvider.family<List<ChoreTick>, (String, DayKey)>(
        (Ref ref, (String, DayKey) key) {
  ref.watch(householdChangesProvider);
  final (String groupId, DayKey weekStart) = key;
  return ref
      .watch(householdBackendProvider)
      .choreTicks(groupId, weekStart, weekStart.addDays(6));
});

/// What is due in one group on one day.
class GroupChores {
  const GroupChores({required this.group, required this.due});

  final Household group;
  final List<DueChore> due;
}

/// What is due on a day, in every group of the user's with a task plan:
/// today is one day, whoever it is shared with.
final FutureProviderFamily<List<GroupChores>, DayKey> choresOnDayProvider =
    FutureProvider.family<List<GroupChores>, DayKey>(
        (Ref ref, DayKey day) async {
  final String me = ref.watch(repositoryProvider).userId;
  final List<Household> groups = await ref.watch(myGroupsProvider.future);
  return Future.wait(<Future<GroupChores>>[
    for (final Household group in groups)
      if (group.shares.contains(SharedThing.chores))
        () async {
          final Future<List<Chore>> chores =
              ref.watch(choresProvider(group.id).future);
          final Future<List<ChoreTick>> ticks =
              ref.watch(choreTicksProvider((group.id, day.weekStart)).future);
          return GroupChores(
            group: group,
            due: choresOn(
              day,
              chores: await chores,
              ticks: await ticks,
              userId: me,
              members: group.memberIds,
            ),
          );
        }(),
  ]);
});

/// For whom a planned meal was entered by someone else.
final FutureProviderFamily<List<LoggedMeal>, String> mealsLoggedForProvider =
    FutureProvider.family<List<LoggedMeal>, String>((Ref ref, String entryId) {
  ref.watch(householdChangesProvider);
  return ref.watch(householdBackendProvider).mealsLoggedFor(entryId);
});

/// The meal planner, or null without a reachable model.
final FutureProvider<MealPlanner?> mealPlannerProvider =
    FutureProvider<MealPlanner?>((Ref ref) async {
  final LlmClient llm = ref.watch(llmClientProvider);
  if (!llm.isReady) return null;
  final AppLocalizations l10n =
      await AppLocalizations.delegate.load(ref.watch(effectiveLocaleProvider));
  return MealPlanner(llm: llm, prompts: LocalizedMealPlanPrompts(l10n));
});

/// What "list from plan" did: made [list], or topped up the one already
/// open for those days. [added] is what it put on it.
class ListFromPlan {
  const ListFromPlan({
    required this.list,
    required this.created,
    required this.added,
  });

  final ShoppingListInfo list;
  final bool created;
  final List<ShoppingLine> added;
}

/// Everything the plan and list screens do, in one place.
///
/// Each action reloads what it changed once it is through: realtime echoes
/// a write too, but late or — on a shop's bad reception — not at all, and
/// never for a deletion.
class HouseholdActions {
  HouseholdActions(this._ref);

  final Ref _ref;

  HouseholdBackend get _backend => _ref.read(householdBackendProvider);
  Future<Household> _group(SharedThing thing) =>
      _ref.read(householdProvider(thing).future);
  Future<String> get _mealsId async => (await _group(SharedThing.meals)).id;
  Future<String> get _shoppingId async =>
      (await _group(SharedThing.shopping)).id;

  void _planChanged() {
    _ref.invalidate(weekPlanProvider);
    _ref.invalidate(recipesProvider);
  }

  void _listsChanged([String? listId]) {
    _ref.invalidate(openListsProvider);
    if (listId != null) _ref.invalidate(listItemsProvider(listId));
  }

  /// Stores [recipe] — or, when the household already has a dish of that
  /// name, that one (see [reconcileRecipe]): one recipe per name, however
  /// often it is planned. [known] is kept up to date for the next call.
  Future<Recipe> _store(
    String householdId,
    Recipe recipe,
    Map<String, Recipe> known, {
    bool fromAi = false,
  }) async {
    final Recipe? same = recipeNamed(known.values, recipe.title);
    final Recipe wanted = same == null ? recipe : reconcileRecipe(same, recipe);
    if (identical(wanted, same)) return same!;
    final Recipe stored =
        await _backend.saveRecipe(householdId, wanted, fromAi: fromAi);
    known[stored.id] = stored;
    return stored;
  }

  /// Writes accepted proposals: each recipe, then its slot with portions
  /// sized for every member who shares their target. A slot that already
  /// has a meal gets the new one instead — planning a week twice must not
  /// put two dinners on a day — which also makes a retry after a failed
  /// save pick up where it broke off.
  Future<void> acceptProposal(List<ProposedMeal> meals) async {
    if (meals.isEmpty) return;
    final Household household = await _group(SharedThing.meals);
    final String id = household.id;
    final List<DayKey> days = meals.map((ProposedMeal m) => m.day).toList()
      ..sort();
    final List<PlanEntry> before =
        await _backend.plan(id, days.first, days.last);
    final Map<String, Recipe> known =
        Map<String, Recipe>.of(await _backend.recipes(id));
    try {
      for (final ProposedMeal meal in meals) {
        final Recipe recipe =
            await _store(id, meal.recipe, known, fromAi: true);
        await _backend.saveEntry(
          id,
          PlanEntry(
            id: newEventId(),
            day: meal.day,
            slot: meal.slot,
            recipeId: recipe.id,
            portions: portionsForHousehold(household, recipe, meal.slot),
          ),
        );
        for (final PlanEntry old in before) {
          if (old.day == meal.day && old.slot == meal.slot) {
            await _backend.removeEntry(old.id);
          }
        }
      }
    } finally {
      _planChanged();
    }
  }

  /// Puts [recipe] on [day]'s [slot] and returns the entry as stored —
  /// with the household's own recipe of that name, if it has one.
  Future<(PlanEntry, Recipe)> setMeal(DayKey day, MealSlotKind slot, Recipe recipe,
      {bool fromAi = false, String? replacing}) async {
    final Household household = await _group(SharedThing.meals);
    final String id = household.id;
    final Recipe stored = await _store(
        id, recipe, Map<String, Recipe>.of(await _backend.recipes(id)),
        fromAi: fromAi);
    if (replacing != null) await _backend.removeEntry(replacing);
    final PlanEntry entry = PlanEntry(
      id: newEventId(),
      day: day,
      slot: slot,
      recipeId: stored.id,
      portions: portionsForHousehold(household, stored, slot),
    );
    await _backend.saveEntry(id, entry);
    _planChanged();
    return (entry, stored);
  }

  Future<void> removeEntry(String entryId) async {
    await _backend.removeEntry(entryId);
    _planChanged();
  }

  /// Puts a removed meal back as it was — the undo of [removeEntry].
  Future<void> restoreEntry(PlanEntry entry) async {
    await _backend.saveEntry(await _mealsId, entry);
    _planChanged();
  }

  /// Puts the user's own portion of a planned meal into their diary — with
  /// [logEaten], the one place where the plan turns into what was eaten.
  Future<void> eatAsPlanned(PlanEntry entry, Recipe recipe) =>
      logEaten(entry, recipe, <String>{_me});

  String get _me => _ref.read(repositoryProvider).userId;

  /// Enters a planned meal for everyone in [who] ate it, each with their
  /// own portion: the user's goes into their diary, for the others a note
  /// goes to their phone, which puts it into theirs. Returns the undo.
  Future<Future<void> Function()> logEaten(
      PlanEntry entry, Recipe recipe, Set<String> who) async {
    final AppController diary = _ref.read(appStateProvider.notifier);
    FoodEntry portion(String member) => FoodEntry(
          id: newEventId(),
          day: entry.day,
          meal: entry.slot,
          name: recipe.title,
          grams: 0,
          nutrients: nutrientsFor(entry, recipe, member),
          source: FoodSource.plan,
        );
    final List<Future<void> Function()> undo = <Future<void> Function()>[];
    try {
      // The others first: that needs a connection, one's own diary does
      // not, and a failure should not leave half of it logged unsaid.
      for (final String member in who.where((String m) => m != _me)) {
        final String? id = await _backend.logMealFor(
            await _mealsId, entry.id, member, portion(member));
        if (id != null) undo.add(() => _backend.withdrawMeal(id));
      }
      if (who.contains(_me)) {
        final FoodEntry mine = portion(_me);
        await diary.logFood(mine);
        undo.add(() => diary.removeFood(mine.id));
      }
    } on Object {
      await Future.wait(undo.map((Future<void> Function() u) => u()));
      rethrow;
    } finally {
      _ref.invalidate(mealsLoggedForProvider(entry.id));
    }
    return () async {
      try {
        for (final Future<void> Function() u in undo) {
          await u();
        }
      } finally {
        _ref.invalidate(mealsLoggedForProvider(entry.id));
      }
    };
  }

  /// Takes back a meal the user entered for someone else.
  Future<void> withdrawMeal(String entryId, LoggedMeal meal) async {
    try {
      await _backend.withdrawMeal(meal.id);
    } finally {
      _ref.invalidate(mealsLoggedForProvider(entryId));
    }
  }

  /// The list for the next trip, from the plan for its days. When a list
  /// for that trip is already open, it gets what it still lacks instead of
  /// a second, full list: the plan may have grown since.
  Future<ListFromPlan> listFromPlan({DayKey? from}) async {
    // Often one group, but not always: a couple's meals can go on the list
    // the whole flat shops from.
    final Household eating = await _group(SharedThing.meals);
    final Household household = await _group(SharedThing.shopping);
    final String id = household.id;
    final ShoppingPeriod period =
        household.cadence.periodFrom(from ?? DayKey.today());
    final List<PlanEntry> entries =
        await _backend.plan(eating.id, period.start, period.end);
    final Map<String, Recipe> recipes = await _backend.recipes(eating.id);
    final List<ShoppingItem> wanted = buildShoppingList(
      entries: entries,
      recipes: recipes,
      period: period,
      members: eating.memberIds,
      pantry: household.pantry.toSet(),
    );
    ShoppingListInfo? open;
    for (final ShoppingListInfo list in await _backend.openLists(id)) {
      if (_sameTrip(list.period, period)) {
        open = list;
        break;
      }
    }
    try {
      if (open == null) {
        final ShoppingListInfo list = await _backend.createList(id, period);
        open = list;
        return ListFromPlan(
          list: list,
          created: true,
          added: await _backend.addItems(id, list.id, wanted),
        );
      }
      final List<ShoppingLine> lines = await _backend.items(open.id);
      final List<ShoppingItem> missing = stillMissing(wanted, <ShoppingItem>[
        for (final ShoppingLine l in lines)
          ShoppingItem(
            name: l.name,
            category: l.category,
            quantity: l.quantity,
            checked: l.checked,
          ),
      ]);
      return ListFromPlan(
        list: open,
        created: false,
        added: await _backend.addItems(id, open.id, missing),
      );
    } finally {
      _listsChanged(open?.id);
    }
  }

  /// Whether an open list is the one for [wanted]'s trip: the same days,
  /// or a longer list that runs through them. A one-day extra list is not.
  static bool _sameTrip(ShoppingPeriod list, ShoppingPeriod wanted) =>
      list == wanted || (list.lengthDays > 1 && list.contains(wanted.start));

  /// An extra list for a quick top-up between trips.
  Future<ShoppingListInfo> emptyList() async {
    final String id = await _shoppingId;
    final DayKey today = DayKey.today();
    final ShoppingListInfo list =
        await _backend.createList(id, ShoppingPeriod(today, today));
    _listsChanged(list.id);
    return list;
  }

  /// Adds a line typed by hand. Returns it as stored.
  Future<List<ShoppingLine>> addItem(String listId, String text) async {
    final String name = text.trim();
    if (name.isEmpty) return const <ShoppingLine>[];
    try {
      return await _backend.addItems(await _shoppingId, listId, <ShoppingItem>[
        ShoppingItem(name: name, category: guessCategory(name)),
      ]);
    } finally {
      _listsChanged(listId);
    }
  }

  Future<void> setChecked(ShoppingLine line, bool checked) async {
    try {
      await _backend.setChecked(line.id, checked: checked);
    } finally {
      _listsChanged(line.listId);
    }
  }

  Future<void> removeItem(ShoppingLine line) async {
    try {
      await _backend.removeItem(line.id);
    } finally {
      _listsChanged(line.listId);
    }
  }

  /// Puts a removed line back, ticked if it was — the undo of
  /// [removeItem]. Returns it as stored now.
  Future<ShoppingLine?> restoreItem(ShoppingLine line) async {
    try {
      final List<ShoppingLine> added =
          await _backend.addItems(await _shoppingId, line.listId, <ShoppingItem>[
        ShoppingItem(
          name: line.name,
          category: line.category,
          quantity: line.quantity,
          recipeIds: line.recipeIds.toSet(),
        ),
      ]);
      if (added.isEmpty) return null;
      if (line.checked) {
        await _backend.setChecked(added.single.id, checked: true);
      }
      return added.single;
    } finally {
      _listsChanged(line.listId);
    }
  }

  /// Everything not ticked off moves to the next open list (made if there
  /// is none); this one is closed. An empty list is simply closed.
  Future<void> finishList(ShoppingListInfo list) async {
    final List<ShoppingLine> left = (await _backend.items(list.id))
        .where((ShoppingLine l) => !l.checked)
        .toList();
    if (left.isNotEmpty) {
      String? target;
      for (final ShoppingListInfo open in await _backend.openLists(await _shoppingId)) {
        if (open.id != list.id) {
          target = open.id;
          break;
        }
      }
      target ??= (await emptyList()).id;
      await _backend.moveItems(
          left.map((ShoppingLine l) => l.id).toList(), target);
    }
    await _backend.closeList(list.id);
    _listsChanged(list.id);
  }

  // ── The task plan ──

  void _choresChanged() {
    _ref.invalidate(choresProvider);
    _ref.invalidate(choreTicksProvider);
  }

  Future<void> saveChore(String groupId, Chore chore) async {
    try {
      await _backend.saveChore(groupId, chore);
    } finally {
      _choresChanged();
    }
  }

  Future<void> removeChore(String choreId) async {
    try {
      await _backend.removeChore(choreId);
    } finally {
      _choresChanged();
    }
  }

  /// Ticks a chore off for the group, or takes the tick back. Ticking the
  /// last one checks the household habit in (see [choreHabitSyncProvider]);
  /// unticking one takes that back again.
  Future<void> setChoreDone(String groupId, DueChore due,
      {required bool done}) async {
    try {
      await _backend.setChoreDone(groupId, due.chore.id, due.day, done: done);
    } finally {
      _choresChanged();
    }
    final DayKey today = DayKey.today();
    if (done || !due.mine || due.day != today) return;
    if (_ref.read(appPrefsProvider).choresCheckedIn != '$today') return;
    final Habit? habit =
        householdHabit(_ref.read(appStateProvider).valueOrNull, today);
    if (habit == null) return;
    // First the chores as they are now, or the sync would still see them
    // all done and check in once more.
    await _ref.read(choresOnDayProvider(today).future);
    await _ref.read(appStateProvider.notifier).undoCheckIn(habit, day: today);
    await _ref
        .read(appPrefsProvider.notifier)
        .update((AppPrefs p) => p.copyWith(choresCheckedIn: ''));
  }

  // ── Groups ──

  /// Shows [groupId]'s [thing] from now on.
  Future<void> show(SharedThing thing, String groupId) =>
      _ref.read(appPrefsProvider.notifier).update((AppPrefs p) => p.copyWith(
          groupFor: <SharedThing, String>{...p.groupFor, thing: groupId}));

  Future<String> createGroup({
    required String name,
    required String emoji,
    required Set<SharedThing> shares,
  }) async {
    try {
      return await _backend.createGroup(
          name: name, emoji: emoji, shares: shares);
    } finally {
      _ref.invalidate(myGroupsProvider);
    }
  }

  /// Settings show at once on this phone — the realtime echo is for the
  /// others.
  Future<void> updateHousehold(
    String groupId, {
    String? name,
    String? emoji,
    Set<SharedThing>? shares,
    ShoppingCadence? cadence,
    List<String>? pantry,
  }) async {
    try {
      await _backend.updateHousehold(groupId,
          name: name,
          emoji: emoji,
          shares: shares,
          cadence: cadence,
          pantry: pantry);
    } finally {
      _ref.invalidate(myGroupsProvider);
    }
  }

  /// Stores the user's own membership. When what they share of their
  /// targets changed, the meals still to come are sized again: sharing a
  /// target is for portions that fit, and those were worked out before.
  Future<void> updateMe(String groupId, HouseholdMember me) async {
    final HouseholdMember? before = _ref
        .read(myGroupsProvider)
        .valueOrNull
        ?.where((Household h) => h.id == groupId)
        .firstOrNull
        ?.member(_me);
    try {
      await _backend.updateMembership(groupId, me);
    } finally {
      _ref.invalidate(myGroupsProvider);
    }
    if (before != null &&
        (before.shareTargets != me.shareTargets ||
            before.kcalTarget != me.kcalTarget)) {
      await _fitQuietly(groupId);
    }
  }

  /// How far ahead meals are sized again when the household changes.
  static const int _fitDays = 60;

  /// Sizes the meals from today on for the group as it is now: a portion
  /// for everyone in it, fitted to the targets they share. A meal planned
  /// before someone joined, or brought along from a group of one, knew
  /// only who was there then. For the group whose meals the app shows,
  /// unless told.
  Future<void> fitPortions([String? groupId]) async {
    final String id = groupId ?? await _mealsId;
    final Household household = await _backend.household(id);
    final DayKey today = DayKey.today();
    final List<PlanEntry> entries =
        await _backend.plan(id, today, today.addDays(_fitDays));
    if (entries.isEmpty) return;
    final Map<String, Recipe> recipes = await _backend.recipes(id);
    try {
      for (final PlanEntry entry in entries) {
        final Recipe? recipe = recipes[entry.recipeId];
        if (recipe == null) continue;
        final Map<String, double> wanted =
            portionsForHousehold(household, recipe, entry.slot);
        if (_samePortions(wanted, entry.portions)) continue;
        await _backend.saveEntry(id, entry.withPortions(wanted));
      }
    } finally {
      _planChanged();
    }
  }

  static bool _samePortions(Map<String, double> a, Map<String, double> b) =>
      a.length == b.length &&
      a.entries.every((MapEntry<String, double> e) => b[e.key] == e.value);

  /// [fitPortions] after something else already went through. Until it
  /// does, everyone counts for one portion, so a failure here costs
  /// precision, not a meal — and is not worth reporting as the failure of
  /// what was asked for.
  Future<void> _fitQuietly(String groupId) async {
    try {
      await fitPortions(groupId);
    } on Object {
      // Offline: the next change to the household sizes them.
    }
  }

  /// What moved between groups: all of it is somewhere else now.
  void _everythingChanged() {
    _ref.invalidate(myGroupsProvider);
    _ref.invalidate(groupsBesidesProvider);
    _planChanged();
    _listsChanged();
    _choresChanged();
  }

  /// Joins the group behind [code], next to the ones the user is in, with
  /// [mine] for what they have alone (see [HouseholdBackend.join]). With
  /// [shareTargets], the group gets their calorie and protein target at
  /// once, so the meals already planned there are sized for them too.
  Future<void> join(String code,
      {required JoinChoice mine, bool shareTargets = false}) async {
    final String id = await _backend.join(code, mine: mine);
    _everythingChanged();
    final NutritionPlan? plan =
        _ref.read(appStateProvider).valueOrNull?.plan?.nutrition;
    try {
      if (shareTargets && plan != null) {
        final HouseholdMember? me =
            (await _backend.household(id)).member(_me);
        if (me != null && !me.shareTargets) {
          await _backend.updateMembership(
              id,
              me.withTargets(
                  share: true, kcal: plan.kcal, protein: plan.proteinG));
          _ref.invalidate(myGroupsProvider);
        }
      }
    } on Object {
      // The join went through; the switch on the group's screen is still
      // there.
    }
    await _fitQuietly(id);
  }

  /// Folds a group the user is alone in into another of theirs.
  Future<void> merge(String fromId, String intoId, {required bool bring}) async {
    try {
      await _backend.merge(fromId, intoId, bring: bring);
    } finally {
      _everythingChanged();
    }
    if (bring) await _fitQuietly(intoId);
  }

  Future<void> removeMember(String groupId, String userId) async {
    try {
      await _backend.removeMember(groupId, userId);
    } finally {
      _ref.invalidate(myGroupsProvider);
    }
  }

  /// Leaves a group. What it shared is then in another of the user's
  /// groups, or in a new one of their own.
  Future<void> leave(String groupId) async {
    await _backend.leave(groupId);
    _everythingChanged();
  }
}

final Provider<HouseholdActions> householdActionsProvider =
    Provider<HouseholdActions>(HouseholdActions.new);

/// Keeps the targets the user shares with their groups in step with their
/// nutrition plan. A group holds a copy — portions for everyone are sized
/// from it — and the copy went stale whenever the goals changed.
///
/// Alive from the first screen that watches it (plan, list, diary, group)
/// for as long as the app runs.
final Provider<void> sharedTargetsSyncProvider = Provider<void>((Ref ref) {
  var busy = false;
  Future<void> sync() async {
    if (busy) return;
    final NutritionPlan? plan =
        ref.read(appStateProvider).valueOrNull?.plan?.nutrition;
    if (plan == null) return;
    final String me = ref.read(repositoryProvider).userId;
    busy = true;
    try {
      for (final Household group
          in ref.read(myGroupsProvider).valueOrNull ?? const <Household>[]) {
        final HouseholdMember? mine = group.member(me);
        if (mine == null || !mine.shareTargets) continue;
        if (mine.kcalTarget == plan.kcal && mine.proteinG == plan.proteinG) {
          continue;
        }
        await ref.read(householdActionsProvider).updateMe(
            group.id,
            mine.withTargets(
                share: true, kcal: plan.kcal, protein: plan.proteinG));
      }
    } on Object {
      // Offline: the next change to either side tries again.
    } finally {
      busy = false;
    }
  }

  ref.listen<AsyncValue<AppSnapshot>>(
      appStateProvider, (Object? _, Object? __) => unawaited(sync()));
  ref.listen<AsyncValue<List<Household>>>(
      myGroupsProvider, (Object? _, Object? __) => unawaited(sync()),
      fireImmediately: true);
});

/// The habit the task plan checks in, if it is part of the challenge on
/// [day].
Habit? householdHabit(AppSnapshot? snapshot, DayKey day) =>
    snapshot?.challenge?.habits
        .where((Habit h) =>
            h.category == HabitCategory.household && h.isActiveOn(day))
        .firstOrNull;

/// Checks the household habit in once the user's chores for today are done,
/// whoever ticked them: what counts is that the day's work is. Alive for as
/// long as the app runs, so a tick on someone else's phone counts too.
final Provider<void> choreHabitSyncProvider = Provider<void>((Ref ref) {
  var today = DayKey.today();
  var busy = false;
  var alive = true;
  ref.onDispose(() => alive = false);

  Future<void> sync() async {
    if (busy || !alive) return;
    final AsyncValue<List<GroupChores>> chores =
        ref.read(choresOnDayProvider(today));
    final AppSnapshot? snapshot = ref.read(appStateProvider).valueOrNull;
    final Habit? habit = householdHabit(snapshot, today);
    // An answer on its way may say otherwise.
    if (chores.isLoading || habit == null || today != DayKey.today()) return;
    if (ref.read(appPrefsProvider).choresCheckedIn == '$today') return;
    if (snapshot!.me.logsByDay['$today']?.entryFor(habit.id) != null) return;
    final Iterable<DueChore> due =
        (chores.valueOrNull ?? const <GroupChores>[])
            .expand((GroupChores g) => g.due);
    if (!choresDone(due)) return;
    busy = true;
    try {
      await ref
          .read(appPrefsProvider.notifier)
          .update((AppPrefs p) => p.copyWith(choresCheckedIn: '$today'));
      await ref.read(appStateProvider.notifier).checkIn(habit, tracked: true);
    } finally {
      busy = false;
    }
  }

  // Never from within a build, this one's or another's: checking in changes
  // what others are built from.
  void soon() => scheduleMicrotask(() => unawaited(sync()));
  ProviderSubscription<Object?> follow(DayKey day) =>
      ref.listen<AsyncValue<List<GroupChores>>>(
          choresOnDayProvider(day), (Object? _, Object? __) => soon(),
          fireImmediately: true);

  // Past midnight it is the new day's chores that count.
  ProviderSubscription<Object?> chores = follow(today);
  ref.listen<AsyncValue<AppSnapshot>>(appStateProvider,
      (Object? _, AsyncValue<AppSnapshot> now) {
    final DayKey day = now.valueOrNull?.today ?? today;
    if (day != today) {
      today = day;
      chores.close();
      chores = follow(day);
    }
    soon();
  });
});

/// Puts meals others entered for the user into their diary, and takes out
/// what was withdrawn. The diary is written here and nowhere else: the
/// group only leaves a note.
final Provider<void> waitingMealsSyncProvider = Provider<void>((Ref ref) {
  var busy = false;
  var again = false;

  Future<void> take(WaitingMeal meal) async {
    final AppSnapshot? snapshot = ref.read(appStateProvider).valueOrNull;
    if (snapshot == null) return;
    final AppController diary = ref.read(appStateProvider.notifier);
    if (meal.withdrawn) {
      final bool there = snapshot.me.foodByDay.values
          .any((List<FoodEntry> day) => day.any((FoodEntry e) => e.id == meal.id));
      if (there) await diary.removeFood(meal.id);
    } else {
      final FoodEntry? entry = handedFood(meal.food,
          id: meal.id, by: meal.by, today: DayKey.today());
      // Entered by the user as well: once is enough.
      final bool already = entry != null &&
          snapshot.me.intakeOn(entry.day).entriesFor(entry.meal).any(
              (FoodEntry e) =>
                  e.source == FoodSource.plan && e.name == entry.name);
      if (entry != null && !already) await diary.logFood(entry);
    }
    await ref.read(householdBackendProvider).mealTaken(meal);
  }

  Future<void> sync() async {
    if (!(ref.read(appStateProvider).valueOrNull?.hasChallenge ?? false)) {
      return;
    }
    if (busy) {
      again = true;
      return;
    }
    busy = true;
    try {
      do {
        again = false;
        for (final WaitingMeal meal
            in await ref.read(householdBackendProvider).waitingMeals()) {
          await take(meal);
        }
      } while (again);
    } on Object {
      // Offline: they wait, and the next change asks again.
    } finally {
      busy = false;
    }
  }

  ref.watch(householdBackendProvider);
  // Follows the groups, so that a change in them is heard at all.
  ref.listen<AsyncValue<List<Household>>>(
      myGroupsProvider, (Object? _, Object? __) {});
  ref.listen<int>(
      householdChangesProvider, (Object? _, Object? __) => unawaited(sync()));
  ref.listen<bool>(
      appStateProvider.select((AsyncValue<AppSnapshot> s) =>
          s.valueOrNull?.hasChallenge ?? false),
      (Object? _, Object? __) => unawaited(sync()),
      fireImmediately: true);
});

/// Portions for everyone in [household]: sized to each member's shared
/// target, one portion for members who keep theirs to themselves.
Map<String, double> portionsForHousehold(
  Household household,
  Recipe recipe,
  MealSlotKind slot,
) =>
    <String, double>{
      for (final HouseholdMember m in household.members)
        m.userId: portionsFor(
          recipe: recipe,
          slot: slot,
          dailyKcal: m.shareTargets ? m.kcalTarget : null,
        ),
    };
