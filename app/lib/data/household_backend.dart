import 'dart:async';

import 'package:hundred_core/hundred_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Someone in the household.
class HouseholdMember {
  const HouseholdMember({
    required this.userId,
    required this.displayName,
    required this.emoji,
    this.owner = false,
    this.shareTargets = false,
    this.kcalTarget,
    this.proteinG,
    this.diet,
    this.dislikes = const <String>[],
    this.allergies = const <String>[],
    this.logForMe = true,
  });

  final String userId;
  final String displayName;
  final String emoji;
  final bool owner;

  /// Whether this member lets the household see their targets — needed for
  /// portions that fit them. The server deletes the numbers when it is off.
  final bool shareTargets;
  final int? kcalTarget;
  final int? proteinG;
  final String? diet;
  final List<String> dislikes;
  final List<String> allergies;

  /// Whether the others may enter a planned meal for this member (see
  /// [HouseholdBackend.logMealFor]).
  final bool logForMe;

  /// This member with [kcal] and [protein] as the shared targets.
  HouseholdMember withTargets({required bool share, int? kcal, int? protein}) =>
      HouseholdMember(
        userId: userId,
        displayName: displayName,
        emoji: emoji,
        owner: owner,
        shareTargets: share,
        kcalTarget: share ? kcal : null,
        proteinG: share ? protein : null,
        diet: diet,
        dislikes: dislikes,
        allergies: allergies,
        logForMe: logForMe,
      );

  PlanFor toPlanFor() => PlanFor(
        name: displayName,
        dailyKcal: shareTargets ? kcalTarget : null,
        proteinG: shareTargets ? proteinG : null,
        dislikes: dislikes,
        allergies: allergies,
        diet: diet,
      );

  Map<String, dynamic> preferencesJson() => <String, dynamic>{
        if (diet != null && diet!.isNotEmpty) 'diet': diet,
        'dislikes': dislikes,
        'allergies': allergies,
      };
}

/// People who share something: a couple, a flat, gym buddies. Someone may be
/// in several, and each says what it shares ([shares]). The server and the
/// code call every one of them a household, after the first kind there was.
class Household {
  const Household({
    required this.id,
    required this.name,
    required this.cadence,
    required this.members,
    this.pantry = const <String>[],
    this.emoji = '🏠',
    this.shares = const <SharedThing>{
      SharedThing.meals,
      SharedThing.shopping,
      SharedThing.chores,
    },
  });

  final String id;
  final String name;
  final ShoppingCadence cadence;
  final List<HouseholdMember> members;

  /// Things usually at home, left off generated lists.
  final List<String> pantry;
  final String emoji;
  final Set<SharedThing> shares;

  /// Whether anyone but the user is in it.
  bool get together => members.length > 1;

  Iterable<String> get memberIds =>
      members.map((HouseholdMember m) => m.userId);

  Household copyWith({
    String? name,
    String? emoji,
    Set<SharedThing>? shares,
    ShoppingCadence? cadence,
    List<String>? pantry,
    List<HouseholdMember>? members,
  }) =>
      Household(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        shares: shares ?? this.shares,
        cadence: cadence ?? this.cadence,
        pantry: pantry ?? this.pantry,
        members: members ?? this.members,
      );

  HouseholdMember? member(String userId) {
    for (final HouseholdMember m in members) {
      if (m.userId == userId) return m;
    }
    return null;
  }
}

/// What a household holds, in the numbers shown before a plan is taken
/// along, left or deleted.
class HouseholdContents {
  const HouseholdContents({
    this.planned = 0,
    this.recipes = 0,
    this.lists = 0,
    this.chores = 0,
  });

  /// Meals planned for today or later.
  final int planned;
  final int recipes;

  /// Open shopping lists with something on them.
  final int lists;

  /// Chores that come round, or are still to come.
  final int chores;

  bool get isEmpty =>
      planned == 0 && recipes == 0 && lists == 0 && chores == 0;

  /// The part of it that is about [things].
  HouseholdContents only(Set<SharedThing> things) => HouseholdContents(
        planned: things.contains(SharedThing.meals) ? planned : 0,
        recipes: things.contains(SharedThing.meals) ? recipes : 0,
        lists: things.contains(SharedThing.shopping) ? lists : 0,
        chores: things.contains(SharedThing.chores) ? chores : 0,
      );

  HouseholdContents operator +(HouseholdContents other) => HouseholdContents(
        planned: planned + other.planned,
        recipes: recipes + other.recipes,
        lists: lists + other.lists,
        chores: chores + other.chores,
      );
}

class HouseholdInvitePreview {
  const HouseholdInvitePreview({
    required this.householdId,
    required this.name,
    required this.memberNames,
    this.contents = const HouseholdContents(),
    this.alreadyMember = false,
    this.emoji = '🏠',
    this.shares = const <SharedThing>{
      SharedThing.meals,
      SharedThing.shopping,
      SharedThing.chores,
    },
  });

  final String householdId;
  final String name;
  final List<String> memberNames;

  /// What the household has planned — the plan a joiner will see.
  final HouseholdContents contents;

  /// The user is in this household already.
  final bool alreadyMember;
  final String emoji;
  final Set<SharedThing> shares;
}

/// What becomes of what someone has alone when they join a group that
/// shares the same kind of thing.
enum JoinChoice {
  /// It moves into the group.
  bring,

  /// It stays a group of their own, next to the one joined.
  keep,

  /// It is deleted.
  drop,
}

/// A group the user is in besides the one in front of them.
class OtherHousehold {
  const OtherHousehold({
    required this.id,
    this.otherNames = const <String>[],
    this.contents = const HouseholdContents(),
  });

  final String id;

  /// Who else is in it. Empty: it is the user's alone.
  final List<String> otherNames;
  final HouseholdContents contents;

  /// The user's alone, so what is in it is theirs to bring or delete.
  bool get alone => otherNames.isEmpty;
}

class ShoppingListInfo {
  const ShoppingListInfo({
    required this.id,
    required this.title,
    required this.period,
    this.done = false,
  });

  final String id;
  final String title;
  final ShoppingPeriod period;
  final bool done;
}

/// One line of a shopping list as stored — ticked off live by everyone.
class ShoppingLine {
  const ShoppingLine({
    required this.id,
    required this.listId,
    required this.name,
    required this.category,
    this.quantity,
    this.checked = false,
    this.checkedBy,
    this.recipeIds = const <String>[],
  });

  final String id;
  final String listId;
  final String name;
  final ShopCategory category;
  final Quantity? quantity;
  final bool checked;
  final String? checkedBy;
  final List<String> recipeIds;

  /// This line ticked by [by], or unticked — what the list shows before
  /// the server has confirmed it.
  ShoppingLine ticked(bool on, {String? by}) => ShoppingLine(
        id: id,
        listId: listId,
        name: name,
        category: category,
        quantity: quantity,
        checked: on,
        checkedBy: on ? by : null,
        recipeIds: recipeIds,
      );
}

/// A planned meal someone entered for a member, as the group sees it.
class LoggedMeal {
  const LoggedMeal({required this.id, required this.userId, required this.by});

  final String id;

  /// Who ate it.
  final String userId;

  /// Who entered it.
  final String by;
}

/// A meal someone entered for the user, waiting for this phone to put it
/// into their diary — or, [withdrawn], to take it out again.
class WaitingMeal {
  const WaitingMeal({
    required this.id,
    required this.by,
    required this.food,
    this.withdrawn = false,
  });

  final String id;
  final String by;

  /// Written on somebody else's phone: read it with [handedFood].
  final Map<String, dynamic> food;
  final bool withdrawn;
}

/// The server side of households. Rules — who may see and change what —
/// live in the database policies (`supabase/migrations/*_households.sql`).
abstract class HouseholdBackend {
  /// Every group the user is in, the longest-standing first. Each
  /// [SharedThing] is shared by at least one of them: where none does — on
  /// first use, or after leaving — a group of the user's own is made for it,
  /// so planning alone and planning together are the same thing.
  Future<List<Household>> households();

  Future<Household> household(String householdId);

  /// A new group with the user in it. Returns its id.
  Future<String> createGroup({
    required String name,
    required String emoji,
    required Set<SharedThing> shares,
  });

  Future<void> updateHousehold(
    String householdId, {
    String? name,
    String? emoji,
    Set<SharedThing>? shares,
    ShoppingCadence? cadence,
    List<String>? pantry,
  });

  /// The user's own row: whether targets are shared, the targets, tastes.
  Future<void> updateMembership(String householdId, HouseholdMember me);

  Future<String> inviteCode(String householdId);
  Future<HouseholdInvitePreview?> previewInvite(String code);

  /// The user's households other than [householdId], oldest first.
  Future<List<OtherHousehold>> householdsBesides(String householdId);

  /// Joins the group behind [code], next to the ones the user is in.
  /// [mine] says what becomes of what they have alone, as far as the group
  /// shares it too. Returns the id of the group joined.
  Future<String> join(String code, {required JoinChoice mine});

  /// Folds [fromId], which the user is alone in, into [intoId]: what both
  /// share goes over with [bring], or is deleted.
  Future<void> merge(String fromId, String intoId, {required bool bring});

  /// Takes the user out of [householdId]. The server hands ownership on to
  /// whoever has been in it longest; the plan and the lists stay with the
  /// others. A group nobody is left in is deleted.
  Future<void> leave(String householdId);

  Future<void> removeMember(String householdId, String userId);

  Future<Map<String, Recipe>> recipes(String householdId);

  /// Stores [recipe] (its id included). Returns it as stored.
  Future<Recipe> saveRecipe(String householdId, Recipe recipe, {bool fromAi = false});

  Future<List<PlanEntry>> plan(String householdId, DayKey from, DayKey to);
  Future<void> saveEntry(String householdId, PlanEntry entry);
  Future<void> removeEntry(String entryId);

  Future<List<ShoppingListInfo>> openLists(String householdId);
  Future<ShoppingListInfo> createList(String householdId, ShoppingPeriod period, {String title = ''});
  Future<void> closeList(String listId);
  Future<List<ShoppingLine>> items(String listId);

  /// Returns the lines as stored, so an undo can take exactly these away.
  Future<List<ShoppingLine>> addItems(String householdId, String listId, List<ShoppingItem> items);
  Future<void> setChecked(String itemId, {required bool checked});
  Future<void> removeItem(String itemId);

  /// Moves items to another list of the same household — "next time".
  Future<void> moveItems(List<String> itemIds, String toListId);

  // ── The task plan ──

  Future<List<Chore>> chores(String householdId);

  /// Stores [chore] (its id included), new or changed.
  Future<void> saveChore(String householdId, Chore chore);
  Future<void> removeChore(String choreId);

  /// What was ticked from [from] to [to].
  Future<List<ChoreTick>> choreTicks(String householdId, DayKey from, DayKey to);

  /// Ticks a chore off for a day, in the user's name, or takes the tick
  /// back, whoever made it. Ticked already, it stays as it is.
  Future<void> setChoreDone(String householdId, String choreId, DayKey day,
      {required bool done});

  // ── Meals entered for others ──

  /// Tells [userId]'s phone to put [food], their portion of the planned meal
  /// [entryId], into their diary. The diary stays theirs: nothing of it is
  /// read, and only their own phone writes to it. Returns the note's id, or
  /// null when someone was faster.
  Future<String?> logMealFor(
      String householdId, String entryId, String userId, FoodEntry food);

  /// Takes [logMealFor] back.
  Future<void> withdrawMeal(String id);

  /// For whom the planned meal [entryId] was entered by someone else.
  Future<List<LoggedMeal>> mealsLoggedFor(String entryId);

  /// What others entered for the user that no phone of theirs has taken.
  Future<List<WaitingMeal>> waitingMeals();

  /// [meal] has been dealt with as it was read. Changed since — withdrawn
  /// while this phone was at it — it stays waiting.
  Future<void> mealTaken(WaitingMeal meal);

  /// Fires on every change anyone in the household makes — the user's own
  /// included, as soon as the write is through rather than when its echo
  /// comes back.
  Stream<void> changes(String householdId);

  Future<void> dispose();
}

/// How long a burst of realtime events is gathered into one more tick.
const Duration kHouseholdTickWindow = Duration(milliseconds: 300);

/// The household tables a phone shows rows of, and so hears about.
const List<String> _rowTables = <String>[
  'meal_plan_entries',
  'shopping_lists',
  'shopping_items',
  'recipes',
];

/// The same, for the tables that came with groups: on a channel of their
/// own, so a server without them cannot silence the plan and the list.
const List<String> _groupTables = <String>[
  'chores',
  'chore_ticks',
  'meals_logged_for',
];

/// Every tick reloads the plan and the list, and realtime delivers in
/// bursts: a list from the plan is twenty inserts. The first event of a
/// burst goes out at once, the rest as a single tick at its end.
class _Ticks {
  final StreamController<void> _out = StreamController<void>.broadcast();
  Timer? _window;
  bool _pending = false;

  Stream<void> get stream => _out.stream;

  void add() {
    if (_out.isClosed) return;
    if (_window != null) {
      _pending = true;
      return;
    }
    _out.add(null);
    _window = Timer(kHouseholdTickWindow, () {
      _window = null;
      if (_pending) {
        _pending = false;
        add();
      }
    });
  }

  Future<void> close() async {
    _window?.cancel();
    await _out.close();
  }
}

/// [HouseholdBackend] on Supabase.
class SupabaseHouseholdBackend implements HouseholdBackend {
  SupabaseHouseholdBackend(this._client, {required this.userId});

  final SupabaseClient _client;
  final String userId;
  final Map<String, List<RealtimeChannel>> _channels =
      <String, List<RealtimeChannel>>{};
  final Map<String, _Ticks> _ticks = <String, _Ticks>{};

  /// Ids of the rows this phone has shown. Realtime cannot filter deletes
  /// by household, so it hears every household's; only these are ours.
  final Set<String> _known = <String>{};

  /// A write of the user's own went through: tell the screens now, not
  /// when realtime echoes it — on a shop's bad reception that can be never.
  void _touched() {
    for (final _Ticks ticks in _ticks.values) {
      ticks.add();
    }
  }

  void _saw(Iterable<Map<String, dynamic>> rows) {
    for (final Map<String, dynamic> row in rows) {
      if (row['id'] case final String id) _known.add(id);
    }
  }

  Future<List<Household>>? _loading;

  /// One load at a time: two that both find nothing would both make a
  /// household.
  @override
  Future<List<Household>> households() =>
      _loading ??= _households().whenComplete(() => _loading = null);

  Future<List<Household>> _households() async {
    final List<Household> found = await _load();
    final Set<SharedThing> missing = SharedThing.values.toSet()
      ..removeAll(found.expand((Household h) => h.shares));
    if (missing.isEmpty) return found;
    if (found.isEmpty) {
      await _client.rpc('create_household');
    } else {
      await createGroup(name: '', emoji: '🏠', shares: missing);
    }
    return _load();
  }

  @override
  Future<Household> household(String householdId) async =>
      (await _load(householdId)).single;

  /// The user's groups, or only [only].
  Future<List<Household>> _load([String? only]) async {
    final List<String> ids;
    if (only != null) {
      ids = <String>[only];
    } else {
      final List<Map<String, dynamic>> mine = await _client
          .from('household_members')
          .select('household_id')
          .eq('user_id', userId)
          .order('joined_at');
      ids = <String>[
        for (final Map<String, dynamic> m in mine) m['household_id'] as String,
      ];
    }
    if (ids.isEmpty) return const <Household>[];
    final List<Map<String, dynamic>> rows =
        await _client.from('households').select().inFilter('id', ids);
    final List<Map<String, dynamic>> members = await _client
        .from('household_members')
        .select()
        .inFilter('household_id', ids)
        .order('joined_at');
    final List<Map<String, dynamic>> profiles = members.isEmpty
        ? const <Map<String, dynamic>>[]
        : await _client.from('profiles').select('id, display_name, emoji').inFilter(
            'id',
            members.map((Map<String, dynamic> m) => m['user_id']).toSet().toList());
    final Map<String, Map<String, dynamic>> byId = <String, Map<String, dynamic>>{
      for (final Map<String, dynamic> p in profiles) p['id'] as String: p,
    };
    return <Household>[
      for (final Map<String, dynamic> row in rows)
        Household(
          id: row['id'] as String,
          name: row['name'] as String? ?? '',
          emoji: row['emoji'] as String? ?? '🏠',
          shares: SharedThing.parse(row['shares']),
          cadence: ShoppingCadence.fromJson(Map<String, dynamic>.from(
              row['cadence'] as Map? ?? const <String, dynamic>{})),
          pantry: ((row['pantry'] as List?) ?? const <Object?>[])
              .whereType<String>()
              .toList(),
          members: <HouseholdMember>[
            for (final Map<String, dynamic> m in members)
              if (m['household_id'] == row['id'])
                _member(m, byId[m['user_id'] as String]),
          ],
        ),
    ]..sort((Household a, Household b) =>
        ids.indexOf(a.id).compareTo(ids.indexOf(b.id)));
  }

  @override
  Future<String> createGroup({
    required String name,
    required String emoji,
    required Set<SharedThing> shares,
  }) async =>
      await _client.rpc('create_group', params: <String, dynamic>{
        'p_name': name,
        'p_emoji': emoji,
        'p_shares': _names(shares),
      }) as String;

  static List<String> _names(Set<SharedThing> things) =>
      <String>[for (final SharedThing t in things) t.name];

  HouseholdMember _member(Map<String, dynamic> m, Map<String, dynamic>? profile) {
    final Map<String, dynamic> prefs =
        Map<String, dynamic>.from(m['preferences'] as Map? ?? const <String, dynamic>{});
    List<String> strings(Object? value) =>
        ((value as List?) ?? const <Object?>[]).whereType<String>().toList();
    return HouseholdMember(
      userId: m['user_id'] as String,
      displayName: profile?['display_name'] as String? ?? '',
      emoji: profile?['emoji'] as String? ?? '🙂',
      owner: m['role'] == 'owner',
      shareTargets: m['share_targets'] as bool? ?? false,
      kcalTarget: (m['kcal_target'] as num?)?.toInt(),
      proteinG: (m['protein_g'] as num?)?.toInt(),
      diet: prefs['diet'] as String?,
      dislikes: strings(prefs['dislikes']),
      allergies: strings(prefs['allergies']),
      // A server without the column cannot pass a meal on either.
      logForMe: m['log_for_me'] as bool? ?? false,
    );
  }

  @override
  Future<void> updateHousehold(
    String householdId, {
    String? name,
    String? emoji,
    Set<SharedThing>? shares,
    ShoppingCadence? cadence,
    List<String>? pantry,
  }) async {
    await _client.from('households').update(<String, dynamic>{
      if (name != null) 'name': name,
      if (emoji != null) 'emoji': emoji,
      if (shares != null) 'shares': _names(shares),
      if (cadence != null) 'cadence': cadence.toJson(),
      if (pantry != null) 'pantry': pantry,
    }).eq('id', householdId);
    _touched();
  }

  @override
  Future<void> updateMembership(String householdId, HouseholdMember me) async {
    await _client
        .from('household_members')
        .update(<String, dynamic>{
          'share_targets': me.shareTargets,
          'kcal_target': me.shareTargets ? me.kcalTarget : null,
          'protein_g': me.shareTargets ? me.proteinG : null,
          'preferences': me.preferencesJson(),
          'log_for_me': me.logForMe,
        })
        .eq('household_id', householdId)
        .eq('user_id', userId);
    _touched();
  }

  @override
  Future<String> inviteCode(String householdId) async => await _client.rpc(
      'household_invite_code',
      params: <String, dynamic>{'p_household': householdId}) as String;

  @override
  Future<HouseholdInvitePreview?> previewInvite(String code) async {
    final Object? result = await _client.rpc('household_invite_preview',
        params: <String, dynamic>{
          'p_code': _normalize(code),
          'p_today': DayKey.today().toString(),
        });
    if (result is! List || result.isEmpty) return null;
    final Map<String, dynamic> row = Map<String, dynamic>.from(result.first as Map);
    return HouseholdInvitePreview(
      householdId: row['household_id'] as String,
      name: row['name'] as String? ?? '',
      memberNames: _people(row['members']),
      contents: _contents(row),
      alreadyMember: row['member'] as bool? ?? false,
      emoji: row['emoji'] as String? ?? '🏠',
      shares: SharedThing.parse(row['shares']),
    );
  }

  @override
  Future<List<OtherHousehold>> householdsBesides(String householdId) async {
    final Object? result = await _client.rpc('households_besides',
        params: <String, dynamic>{
          'p_household': householdId,
          'p_today': DayKey.today().toString(),
        });
    return <OtherHousehold>[
      for (final Object? entry in (result as List?) ?? const <Object?>[])
        if (entry is Map)
          OtherHousehold(
            id: entry['household_id'] as String,
            otherNames: _people(entry['others']),
            contents: _contents(Map<String, dynamic>.from(entry)),
          ),
    ];
  }

  /// "🙂 Mike" for each person in a list the server sends.
  static List<String> _people(Object? people) => <String>[
        for (final Object? p in (people as List?) ?? const <Object?>[])
          if (p is Map) '${p['emoji'] ?? ''} ${p['name'] ?? ''}'.trim(),
      ];

  static HouseholdContents _contents(Map<String, dynamic> row) => HouseholdContents(
        planned: (row['planned'] as num?)?.toInt() ?? 0,
        recipes: (row['recipes'] as num?)?.toInt() ?? 0,
        lists: (row['lists'] as num?)?.toInt() ?? 0,
        chores: (row['chores'] as num?)?.toInt() ?? 0,
      );

  @override
  Future<String> join(String code, {required JoinChoice mine}) async {
    final String id = await _client.rpc('join_group', params: <String, dynamic>{
      'p_code': _normalize(code),
      'p_mine': mine.name,
    }) as String;
    _touched();
    return id;
  }

  @override
  Future<void> merge(String fromId, String intoId, {required bool bring}) async {
    await _client.rpc('merge_group', params: <String, dynamic>{
      'p_from': fromId,
      'p_into': intoId,
      'p_bring': bring,
    });
    _touched();
  }

  @override
  Future<void> leave(String householdId) async {
    try {
      await _client.rpc('leave_household',
          params: <String, dynamic>{'p_household': householdId});
    } on PostgrestException catch (error) {
      // A server without the function yet: a member may still delete
      // their own row. An owner may not — nobody would be left to hand
      // the household to.
      if (error.code != 'PGRST202' && error.code != '42883') rethrow;
      final Household current = await household(householdId);
      if (current.member(userId)?.owner ?? true) rethrow;
      await removeMember(householdId, userId);
    }
    _touched();
  }

  @override
  Future<void> removeMember(String householdId, String memberId) async {
    await _client
        .from('household_members')
        .delete()
        .eq('household_id', householdId)
        .eq('user_id', memberId);
    _touched();
  }

  @override
  Future<Map<String, Recipe>> recipes(String householdId) async {
    final List<Map<String, dynamic>> rows =
        await _client.from('recipes').select().eq('household_id', householdId);
    _saw(rows);
    return <String, Recipe>{
      for (final Map<String, dynamic> row in rows) row['id'] as String: Recipe.fromJson(row),
    };
  }

  @override
  Future<Recipe> saveRecipe(String householdId, Recipe recipe, {bool fromAi = false}) async {
    final Map<String, dynamic> row = await _client
        .from('recipes')
        .upsert(<String, dynamic>{
          ...recipe.toJson(),
          'household_id': householdId,
          'source': fromAi ? 'ai' : 'manual',
          'created_by': userId,
        })
        .select()
        .single();
    _saw(<Map<String, dynamic>>[row]);
    _touched();
    return Recipe.fromJson(row);
  }

  @override
  Future<List<PlanEntry>> plan(String householdId, DayKey from, DayKey to) async {
    final List<Map<String, dynamic>> rows = await _client
        .from('meal_plan_entries')
        .select()
        .eq('household_id', householdId)
        .gte('day', from.toString())
        .lte('day', to.toString());
    _saw(rows);
    return rows.map(PlanEntry.fromJson).toList();
  }

  @override
  Future<void> saveEntry(String householdId, PlanEntry entry) async {
    await _client.from('meal_plan_entries').upsert(<String, dynamic>{
      ...entry.toJson(),
      'household_id': householdId,
      'created_by': userId,
    });
    _known.add(entry.id);
    _touched();
  }

  @override
  Future<void> removeEntry(String entryId) async {
    await _client.from('meal_plan_entries').delete().eq('id', entryId);
    _touched();
  }

  @override
  Future<List<ShoppingListInfo>> openLists(String householdId) async {
    final List<Map<String, dynamic>> rows = await _client
        .from('shopping_lists')
        .select()
        .eq('household_id', householdId)
        .eq('status', 'open')
        .order('period_start');
    _saw(rows);
    return rows.map(_list).toList();
  }

  ShoppingListInfo _list(Map<String, dynamic> row) => ShoppingListInfo(
        id: row['id'] as String,
        title: row['title'] as String? ?? '',
        period: ShoppingPeriod(
          DayKey.parse(row['period_start'] as String),
          DayKey.parse(row['period_end'] as String),
        ),
        done: row['status'] == 'done',
      );

  @override
  Future<ShoppingListInfo> createList(String householdId, ShoppingPeriod period,
      {String title = ''}) async {
    final Map<String, dynamic> row = await _client
        .from('shopping_lists')
        .insert(<String, dynamic>{
          'household_id': householdId,
          'title': title,
          'period_start': period.start.toString(),
          'period_end': period.end.toString(),
          'created_by': userId,
        })
        .select()
        .single();
    _saw(<Map<String, dynamic>>[row]);
    _touched();
    return _list(row);
  }

  @override
  Future<void> closeList(String listId) async {
    await _client
        .from('shopping_lists')
        .update(<String, dynamic>{'status': 'done'}).eq('id', listId);
    _touched();
  }

  @override
  Future<List<ShoppingLine>> items(String listId) async {
    final List<Map<String, dynamic>> rows =
        await _client.from('shopping_items').select().eq('list_id', listId);
    _saw(rows);
    return rows.map(_line).toList();
  }

  ShoppingLine _line(Map<String, dynamic> row) => ShoppingLine(
        id: row['id'] as String,
        listId: row['list_id'] as String,
        name: row['name'] as String,
        category: ShopCategory.values.asNameMap()[row['category'] as String?] ??
            ShopCategory.other,
        quantity: row['qty'] == null
            ? null
            : Quantity((row['qty'] as num).toDouble(),
                QtyUnit.values.asNameMap()[row['unit'] as String?] ?? QtyUnit.piece),
        checked: row['checked'] as bool? ?? false,
        checkedBy: row['checked_by'] as String?,
        recipeIds: ((row['recipe_ids'] as List?) ?? const <Object?>[])
            .whereType<String>()
            .toList(),
      );

  @override
  Future<List<ShoppingLine>> addItems(
      String householdId, String listId, List<ShoppingItem> items) async {
    if (items.isEmpty) return const <ShoppingLine>[];
    final List<Map<String, dynamic>> rows =
        await _client.from('shopping_items').insert(<Map<String, dynamic>>[
      for (final ShoppingItem item in items)
        <String, dynamic>{
          'list_id': listId,
          'household_id': householdId,
          'name': item.name,
          'qty': item.quantity?.amount,
          'unit': item.quantity?.unit.name,
          'category': item.category.name,
          'recipe_ids': item.recipeIds.toList(),
          'added_by': userId,
        },
    ]).select();
    _saw(rows);
    _touched();
    return rows.map(_line).toList();
  }

  @override
  Future<void> setChecked(String itemId, {required bool checked}) async {
    await _client.from('shopping_items').update(<String, dynamic>{
      'checked': checked,
      'checked_by': checked ? userId : null,
    }).eq('id', itemId);
    _touched();
  }

  @override
  Future<void> removeItem(String itemId) async {
    await _client.from('shopping_items').delete().eq('id', itemId);
    _touched();
  }

  @override
  Future<void> moveItems(List<String> itemIds, String toListId) async {
    if (itemIds.isEmpty) return;
    await _client
        .from('shopping_items')
        .update(<String, dynamic>{'list_id': toListId}).inFilter('id', itemIds);
    _touched();
  }

  @override
  Future<List<Chore>> chores(String householdId) async {
    final List<Map<String, dynamic>> rows =
        await _client.from('chores').select().eq('household_id', householdId);
    _saw(rows);
    return rows.map(Chore.fromJson).toList();
  }

  @override
  Future<void> saveChore(String householdId, Chore chore) async {
    await _client.from('chores').upsert(<String, dynamic>{
      ...chore.toJson(),
      'household_id': householdId,
    });
    _known.add(chore.id);
    _touched();
  }

  @override
  Future<void> removeChore(String choreId) async {
    await _client.from('chores').delete().eq('id', choreId);
    _touched();
  }

  @override
  Future<List<ChoreTick>> choreTicks(
      String householdId, DayKey from, DayKey to) async {
    final List<Map<String, dynamic>> rows = await _client
        .from('chore_ticks')
        .select()
        .eq('household_id', householdId)
        .gte('day', from.toString())
        .lte('day', to.toString());
    _saw(rows);
    return rows.map(ChoreTick.fromJson).toList();
  }

  @override
  Future<void> setChoreDone(String householdId, String choreId, DayKey day,
      {required bool done}) async {
    if (done) {
      await _client.from('chore_ticks').upsert(
        <String, dynamic>{
          'household_id': householdId,
          'chore_id': choreId,
          'day': day.toString(),
          'done_by': userId,
        },
        onConflict: 'chore_id,day',
        ignoreDuplicates: true,
      );
    } else {
      await _client
          .from('chore_ticks')
          .delete()
          .eq('chore_id', choreId)
          .eq('day', day.toString());
    }
    _touched();
  }

  @override
  Future<String?> logMealFor(String householdId, String entryId,
      String forUser, FoodEntry food) async {
    try {
      final Map<String, dynamic> row = await _client
          .from('meals_logged_for')
          .insert(<String, dynamic>{
            'household_id': householdId,
            'entry_id': entryId,
            'user_id': forUser,
            'logged_by': userId,
            'food': food.toPayload(),
          })
          .select('id')
          .single();
      _touched();
      return row['id'] as String;
    } on PostgrestException catch (error) {
      // Somebody else entered it a moment ago.
      if (error.code == '23505') return null;
      rethrow;
    }
  }

  @override
  Future<void> withdrawMeal(String id) async {
    await _client.from('meals_logged_for').update(
        <String, dynamic>{'withdrawn': true, 'taken_at': null}).eq('id', id);
    _touched();
  }

  @override
  Future<List<LoggedMeal>> mealsLoggedFor(String entryId) async {
    final List<Map<String, dynamic>> rows = await _client
        .from('meals_logged_for')
        .select('id, user_id, logged_by')
        .eq('entry_id', entryId)
        .eq('withdrawn', false);
    return <LoggedMeal>[
      for (final Map<String, dynamic> row in rows)
        LoggedMeal(
          id: row['id'] as String,
          userId: row['user_id'] as String,
          by: row['logged_by'] as String,
        ),
    ];
  }

  @override
  Future<List<WaitingMeal>> waitingMeals() async {
    final List<Map<String, dynamic>> rows = await _client
        .from('meals_logged_for')
        .select()
        .eq('user_id', userId)
        .isFilter('taken_at', null)
        .order('created_at');
    return <WaitingMeal>[
      for (final Map<String, dynamic> row in rows)
        WaitingMeal(
          id: row['id'] as String,
          by: row['logged_by'] as String,
          food: Map<String, dynamic>.from(row['food'] as Map),
          withdrawn: row['withdrawn'] as bool? ?? false,
        ),
    ];
  }

  @override
  Future<void> mealTaken(WaitingMeal meal) => _client
      .from('meals_logged_for')
      .update(<String, dynamic>{
        'taken_at': DateTime.now().toUtc().toIso8601String(),
      })
      .eq('id', meal.id)
      .eq('withdrawn', meal.withdrawn);

  /// Several channels, so one the server refuses — a table not yet in the
  /// publication — cannot silence the others:
  ///
  /// - inserts and updates of the household's rows, filtered by household;
  /// - the household's own row, which changes with its settings and with
  ///   every join and leave (its members are not published: realtime
  ///   would hand their deletions to everyone);
  /// - deletions, which realtime cannot filter, so this hears every
  ///   household's and passes on only the rows this phone has shown.
  @override
  Stream<void> changes(String householdId) {
    final _Ticks ticks = _ticks.putIfAbsent(householdId, _Ticks.new);
    _channels.putIfAbsent(householdId, () {
      RealtimeChannel rowsOf(String topic, List<String> tables) {
        RealtimeChannel rows = _client.channel('$topic:$householdId');
        for (final String table in tables) {
          rows = rows.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: table,
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'household_id',
              value: householdId,
            ),
            callback: (PostgresChangePayload change) {
              _saw(<Map<String, dynamic>>[change.newRecord]);
              ticks.add();
            },
          );
        }
        return rows;
      }

      final RealtimeChannel settings = _client
          .channel('household-settings:$householdId')
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'households',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'id',
              value: householdId,
            ),
            callback: (PostgresChangePayload _) => ticks.add(),
          );
      RealtimeChannel deletionsOf(String topic, List<String> tables) {
        RealtimeChannel deletions = _client.channel('$topic:$householdId');
        for (final String table in tables) {
          deletions = deletions.onPostgresChanges(
            event: PostgresChangeEvent.delete,
            schema: 'public',
            table: table,
            callback: (PostgresChangePayload change) {
              if (change.oldRecord['id'] case final String id
                  when _known.remove(id)) {
                ticks.add();
              }
            },
          );
        }
        return deletions;
      }

      return <RealtimeChannel>[
        rowsOf('household', _rowTables).subscribe(),
        rowsOf('group', _groupTables).subscribe(),
        settings.subscribe(),
        deletionsOf('household-deletions', _rowTables).subscribe(),
        deletionsOf('group-deletions', _groupTables).subscribe(),
      ];
    });
    return ticks.stream;
  }

  @override
  Future<void> dispose() async {
    for (final List<RealtimeChannel> channels in _channels.values) {
      for (final RealtimeChannel channel in channels) {
        await _client.removeChannel(channel);
      }
    }
    _channels.clear();
    for (final _Ticks ticks in _ticks.values) {
      await ticks.close();
    }
    _ticks.clear();
  }

  static String _normalize(String code) {
    var c = code.trim();
    final Uri? uri = Uri.tryParse(c);
    if (uri != null && uri.hasScheme && uri.pathSegments.isNotEmpty) {
      c = uri.pathSegments.last;
    }
    return c.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }
}

/// An in-memory [HouseholdBackend]: for tests, and for the screens without a
/// server.
class MemoryHouseholdBackend implements HouseholdBackend {
  MemoryHouseholdBackend({
    this.userId = 'me',
    this.displayName = 'Ich',
    this.emoji = '🙂',
  });

  final String userId;
  final String displayName;
  final String emoji;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  final Map<String, Household> _groups = <String, Household>{};

  /// Which group a recipe, meal, list or chore belongs to.
  final Map<String, String> _groupOf = <String, String>{};
  final Map<String, Recipe> _recipes = <String, Recipe>{};
  final Map<String, PlanEntry> _entries = <String, PlanEntry>{};
  final Map<String, ShoppingListInfo> _lists = <String, ShoppingListInfo>{};
  final Map<String, ShoppingLine> _items = <String, ShoppingLine>{};
  final Map<String, Chore> _chores = <String, Chore>{};
  final List<ChoreTick> _choreTicks = <ChoreTick>[];
  final Map<String, (String entryId, String userId, WaitingMeal)> _handed =
      <String, (String, String, WaitingMeal)>{};
  final Set<String> _taken = <String>{};
  int _ids = 0;

  String _id(String prefix) => '$prefix-${++_ids}';
  void _changed() => _changes.add(null);

  /// The rows of [all] that belong to [householdId].
  Iterable<T> _of<T>(Map<String, T> all, String householdId) => all.entries
      .where((MapEntry<String, T> e) => _groupOf[e.key] == householdId)
      .map((MapEntry<String, T> e) => e.value);

  /// Test hook: someone else in the group — the first one, unless told.
  void addMember(HouseholdMember member, {String? to}) {
    final Household h = _groups[to ?? _groups.keys.first]!;
    _groups[h.id] =
        h.copyWith(members: <HouseholdMember>[...h.members, member]);
    _changed();
  }

  /// Test hook: [by] ticks a chore off on their own phone.
  void tickAs(String by, String choreId, DayKey day) {
    _choreTicks.add(ChoreTick(choreId: choreId, day: day, by: by));
    _changed();
  }

  /// Test hook: [by] enters a planned meal for the user on their own phone.
  String handMeal(String by, String entryId, FoodEntry food) {
    final String id = _id('handed');
    _handed[id] =
        (entryId, userId, WaitingMeal(id: id, by: by, food: food.toPayload()));
    _changed();
    return id;
  }

  Household _own(String id, String name, String emoji, Set<SharedThing> shares) =>
      Household(
        id: id,
        name: name,
        emoji: emoji,
        shares: shares,
        cadence: const WeeklyShopping(),
        members: <HouseholdMember>[
          HouseholdMember(
              userId: userId,
              displayName: displayName,
              emoji: this.emoji,
              owner: true),
        ],
      );

  /// The first group, made if there is none: 'home'.
  Future<String> ensureHousehold() async {
    if (_groups.isEmpty) {
      _groups['home'] = _own('home', '', '🏠', SharedThing.values.toSet());
    }
    return _groups.keys.first;
  }

  @override
  Future<List<Household>> households() async {
    await ensureHousehold();
    final Set<SharedThing> missing = SharedThing.values.toSet()
      ..removeAll(_groups.values.expand((Household h) => h.shares));
    if (missing.isNotEmpty) {
      final String id = _id('home');
      _groups[id] = _own(id, '', '🏠', missing);
    }
    return _groups.values.toList();
  }

  @override
  Future<Household> household(String householdId) async {
    await ensureHousehold();
    return _groups[householdId]!;
  }

  @override
  Future<String> createGroup({
    required String name,
    required String emoji,
    required Set<SharedThing> shares,
  }) async {
    await ensureHousehold();
    final String id = _id('group');
    _groups[id] = _own(id, name, emoji, shares);
    _changed();
    return id;
  }

  @override
  Future<void> updateHousehold(String householdId,
      {String? name,
      String? emoji,
      Set<SharedThing>? shares,
      ShoppingCadence? cadence,
      List<String>? pantry}) async {
    _groups[householdId] = (await household(householdId)).copyWith(
      name: name,
      emoji: emoji,
      shares: shares,
      cadence: cadence,
      pantry: pantry,
    );
    _changed();
  }

  @override
  Future<void> updateMembership(String householdId, HouseholdMember me) async {
    final Household h = await household(householdId);
    _groups[householdId] = h.copyWith(members: <HouseholdMember>[
      for (final HouseholdMember m in h.members)
        if (m.userId == userId)
          HouseholdMember(
            userId: m.userId,
            displayName: m.displayName,
            emoji: m.emoji,
            owner: m.owner,
            shareTargets: me.shareTargets,
            kcalTarget: me.shareTargets ? me.kcalTarget : null,
            proteinG: me.shareTargets ? me.proteinG : null,
            diet: me.diet,
            dislikes: me.dislikes,
            allergies: me.allergies,
            logForMe: me.logForMe,
          )
        else
          m,
    ]);
    _changed();
  }

  @override
  Future<String> inviteCode(String householdId) async => 'HOME2345';

  @override
  Future<HouseholdInvitePreview?> previewInvite(String code) async => null;

  @override
  Future<List<OtherHousehold>> householdsBesides(String householdId) async =>
      <OtherHousehold>[
        for (final Household h in _groups.values)
          if (h.id != householdId)
            OtherHousehold(
              id: h.id,
              otherNames: <String>[
                for (final HouseholdMember m in h.members)
                  if (m.userId != userId) '${m.emoji} ${m.displayName}',
              ],
              contents: HouseholdContents(
                planned: _of(_entries, h.id).length,
                recipes: _of(_recipes, h.id).length,
                lists: _of(_lists, h.id).length,
                chores: _of(_chores, h.id).length,
              ),
            ),
      ];

  @override
  Future<String> join(String code, {required JoinChoice mine}) async =>
      throw StateError('invalid invite');

  @override
  Future<void> merge(String fromId, String intoId, {required bool bring}) async {
    if (bring) {
      _groupOf.updateAll((String _, String group) => group == fromId ? intoId : group);
    }
    _remove(fromId);
    _changed();
  }

  void _remove(String householdId) {
    _groups.remove(householdId);
    bool gone(String id, Object? _) => _groupOf[id] == householdId;
    _items.removeWhere(
        (String _, ShoppingLine l) => _groupOf[l.listId] == householdId);
    _recipes.removeWhere(gone);
    _entries.removeWhere(gone);
    _lists.removeWhere(gone);
    _chores.removeWhere(gone);
  }

  /// The plan and the lists stay with the others; on this phone they go.
  @override
  Future<void> leave(String householdId) async {
    _remove(householdId);
    _changed();
  }

  @override
  Future<void> removeMember(String householdId, String memberId) async {
    final Household h = await household(householdId);
    _groups[householdId] = h.copyWith(
        members:
            h.members.where((HouseholdMember m) => m.userId != memberId).toList());
    _changed();
  }

  @override
  Future<Map<String, Recipe>> recipes(String householdId) async =>
      <String, Recipe>{
        for (final Recipe r in _of(_recipes, householdId)) r.id: r,
      };

  @override
  Future<Recipe> saveRecipe(String householdId, Recipe recipe, {bool fromAi = false}) async {
    _recipes[recipe.id] = recipe;
    _groupOf[recipe.id] = householdId;
    _changed();
    return recipe;
  }

  @override
  Future<List<PlanEntry>> plan(String householdId, DayKey from, DayKey to) async =>
      _of(_entries, householdId)
          .where((PlanEntry e) => !e.day.isBefore(from) && !e.day.isAfter(to))
          .toList();

  @override
  Future<void> saveEntry(String householdId, PlanEntry entry) async {
    _entries[entry.id] = entry;
    _groupOf[entry.id] = householdId;
    _changed();
  }

  @override
  Future<void> removeEntry(String entryId) async {
    _entries.remove(entryId);
    _changed();
  }

  @override
  Future<List<ShoppingListInfo>> openLists(String householdId) async =>
      _of(_lists, householdId).where((ShoppingListInfo l) => !l.done).toList()
        ..sort((ShoppingListInfo a, ShoppingListInfo b) =>
            a.period.start.compareTo(b.period.start));

  @override
  Future<ShoppingListInfo> createList(String householdId, ShoppingPeriod period,
      {String title = ''}) async {
    final ShoppingListInfo list =
        ShoppingListInfo(id: _id('list'), title: title, period: period);
    _lists[list.id] = list;
    _groupOf[list.id] = householdId;
    _changed();
    return list;
  }

  @override
  Future<void> closeList(String listId) async {
    final ShoppingListInfo? l = _lists[listId];
    if (l == null) return;
    _lists[listId] = ShoppingListInfo(id: l.id, title: l.title, period: l.period, done: true);
    _changed();
  }

  @override
  Future<List<ShoppingLine>> items(String listId) async =>
      _items.values.where((ShoppingLine i) => i.listId == listId).toList();

  @override
  Future<List<ShoppingLine>> addItems(
      String householdId, String listId, List<ShoppingItem> items) async {
    final List<ShoppingLine> added = <ShoppingLine>[];
    for (final ShoppingItem item in items) {
      final String id = _id('item');
      added.add(_items[id] = ShoppingLine(
        id: id,
        listId: listId,
        name: item.name,
        category: item.category,
        quantity: item.quantity,
        recipeIds: item.recipeIds.toList(),
      ));
    }
    _changed();
    return added;
  }

  @override
  Future<void> setChecked(String itemId, {required bool checked}) async {
    final ShoppingLine? i = _items[itemId];
    if (i == null) return;
    _items[itemId] = ShoppingLine(
      id: i.id,
      listId: i.listId,
      name: i.name,
      category: i.category,
      quantity: i.quantity,
      checked: checked,
      checkedBy: checked ? userId : null,
      recipeIds: i.recipeIds,
    );
    _changed();
  }

  @override
  Future<void> removeItem(String itemId) async {
    _items.remove(itemId);
    _changed();
  }

  @override
  Future<void> moveItems(List<String> itemIds, String toListId) async {
    for (final String id in itemIds) {
      final ShoppingLine? i = _items[id];
      if (i == null) continue;
      _items[id] = ShoppingLine(
        id: i.id,
        listId: toListId,
        name: i.name,
        category: i.category,
        quantity: i.quantity,
        checked: i.checked,
        checkedBy: i.checkedBy,
        recipeIds: i.recipeIds,
      );
    }
    _changed();
  }

  @override
  Future<List<Chore>> chores(String householdId) async =>
      _of(_chores, householdId).toList();

  @override
  Future<void> saveChore(String householdId, Chore chore) async {
    _chores[chore.id] = chore;
    _groupOf[chore.id] = householdId;
    _changed();
  }

  @override
  Future<void> removeChore(String choreId) async {
    _chores.remove(choreId);
    _choreTicks.removeWhere((ChoreTick t) => t.choreId == choreId);
    _changed();
  }

  @override
  Future<List<ChoreTick>> choreTicks(
          String householdId, DayKey from, DayKey to) async =>
      _choreTicks
          .where((ChoreTick t) =>
              _groupOf[t.choreId] == householdId &&
              !t.day.isBefore(from) &&
              !t.day.isAfter(to))
          .toList();

  @override
  Future<void> setChoreDone(String householdId, String choreId, DayKey day,
      {required bool done}) async {
    bool same(ChoreTick t) => t.choreId == choreId && t.day == day;
    if (!done) {
      _choreTicks.removeWhere(same);
    } else if (!_choreTicks.any(same)) {
      _choreTicks.add(ChoreTick(choreId: choreId, day: day, by: userId));
    }
    _changed();
  }

  @override
  Future<String?> logMealFor(String householdId, String entryId,
      String forUser, FoodEntry food) async {
    final bool already = _handed.values.any(
        ((String, String, WaitingMeal) h) =>
            h.$1 == entryId && h.$2 == forUser && !h.$3.withdrawn);
    if (already) return null;
    final String id = _id('handed');
    _handed[id] = (
      entryId,
      forUser,
      WaitingMeal(id: id, by: userId, food: food.toPayload()),
    );
    _changed();
    return id;
  }

  @override
  Future<void> withdrawMeal(String id) async {
    final (String entryId, String forUser, WaitingMeal meal) = _handed[id]!;
    _handed[id] = (
      entryId,
      forUser,
      WaitingMeal(id: id, by: meal.by, food: meal.food, withdrawn: true),
    );
    _taken.remove(id);
    _changed();
  }

  @override
  Future<List<LoggedMeal>> mealsLoggedFor(String entryId) async => <LoggedMeal>[
        for (final (String entry, String forUser, WaitingMeal meal)
            in _handed.values)
          if (entry == entryId && !meal.withdrawn)
            LoggedMeal(id: meal.id, userId: forUser, by: meal.by),
      ];

  @override
  Future<List<WaitingMeal>> waitingMeals() async => <WaitingMeal>[
        for (final (String _, String forUser, WaitingMeal meal)
            in _handed.values)
          if (forUser == userId && !_taken.contains(meal.id)) meal,
      ];

  @override
  Future<void> mealTaken(WaitingMeal meal) async {
    if (_handed[meal.id]?.$3.withdrawn == meal.withdrawn) _taken.add(meal.id);
  }

  @override
  Stream<void> changes(String householdId) => _changes.stream;

  @override
  Future<void> dispose() => _changes.close();
}
