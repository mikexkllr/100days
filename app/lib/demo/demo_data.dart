import 'package:flutter/widgets.dart';
import 'package:hundred_core/hundred_core.dart';

import '../data/app_repository.dart';
import '../data/household_backend.dart';
import '../data/social_backend.dart';

/// A believable account for store screenshots and demos: day 24 of a
/// challenge with an unbroken streak, three friends, a planned week and a
/// shopping list. Everything lives in memory; nothing touches a server.
Future<(AppRepository, MemoryHouseholdBackend)> seedDemo(Locale locale) async {
  final bool de = locale.languageCode == 'de';
  const String me = 'demo-me';
  final AppRepository repository = AppRepository(
    userId: me,
    store: MemoryFeedStore(),
    social: MemorySocialBackend(userId: me),
  );

  await _seedFeed(repository, me, de ? 'Mike' : 'Mike', '🔥',
      daysBack: 23, inactiveDays: 1, statement: de ? 'Fitter in 100 Tagen' : 'Fitter in 100 days');
  for (final (String name, String emoji, int days, int idle) in <(String, String, int, int)>[
    ('Lena', '🦊', 31, 0),
    ('Sophie', '🐼', 41, 0),
    ('Marcel', '🐻', 12, 1),
  ]) {
    final String id = 'demo-${name.toLowerCase()}';
    await _seedFeed(repository, id, name, emoji,
        daysBack: days, inactiveDays: idle, statement: '100');
    (repository.social as MemorySocialBackend).link(FriendLink(
      userId: id,
      displayName: name,
      emoji: emoji,
      status: FriendStatus.friends,
    ));
  }
  await repository.refreshFriends();

  final MemoryHouseholdBackend household =
      MemoryHouseholdBackend(userId: me, displayName: 'Mike');
  final String home = await household.ensureHousehold();
  household.addMember(const HouseholdMember(
      userId: 'demo-lena', displayName: 'Lena', emoji: '🦊'));
  await household.updateHousehold(home,
      name: de ? 'Wir zwei' : 'Us two', emoji: '💞');
  final DayKey monday = DayKey.today().weekStart;
  final List<(String, String, int, int)> meals = <(String, String, int, int)>[
    ('Hähnchen-Curry mit Reis', 'Chicken curry with rice', 640, 42),
    ('Linsen-Dal', 'Lentil dal', 520, 24),
    ('Lachs mit Ofengemüse', 'Salmon with roast vegetables', 580, 38),
    ('Vollkorn-Pasta mit Pesto', 'Wholegrain pasta with pesto', 610, 22),
    ('Chili sin Carne', 'Chili sin carne', 540, 26),
    ('Shakshuka', 'Shakshuka', 450, 25),
  ];
  for (int i = 0; i < meals.length; i++) {
    final Recipe recipe = await household.saveRecipe(
      home,
      Recipe(
        id: newEventId(),
        title: de ? meals[i].$1 : meals[i].$2,
        servings: 2,
        minutes: 25,
        perServing: Nutrients(
          kcal: meals[i].$3.toDouble(),
          proteinG: meals[i].$4.toDouble(),
          carbsG: 60,
          fatG: 16,
        ),
        ingredients: const <Ingredient>[],
      ),
    );
    await household.saveEntry(
      home,
      PlanEntry(
        id: newEventId(),
        day: monday.addDays(i),
        slot: MealSlotKind.dinner,
        recipeId: recipe.id,
        portions: const <String, double>{me: 1, 'demo-lena': 1},
      ),
    );
  }
  final ShoppingListInfo list = await household.createList(
      home, ShoppingPeriod(monday, monday.addDays(6)));
  await household.addItems(home, list.id, <ShoppingItem>[
    for (final (String d, String e, ShopCategory c) in <(String, String, ShopCategory)>[
      ('Hähnchenbrust', 'Chicken breast', ShopCategory.meat),
      ('Lachsfilet', 'Salmon fillet', ShopCategory.meat),
      ('Rote Linsen', 'Red lentils', ShopCategory.pantry),
      ('Basmatireis', 'Basmati rice', ShopCategory.pantry),
      ('Brokkoli', 'Broccoli', ShopCategory.produce),
      ('Paprika', 'Peppers', ShopCategory.produce),
      ('Tomaten', 'Tomatoes', ShopCategory.produce),
      ('Joghurt', 'Yoghurt', ShopCategory.dairy),
      ('Eier', 'Eggs', ShopCategory.dairy),
    ])
      ShoppingItem(name: de ? d : e, category: c),
  ]);
  final DayKey today = DayKey.today();
  for (final (String d, String e, String emoji, ChoreRepeat repeat, String? who)
      in <(String, String, String, ChoreRepeat, String?)>[
    ('Staubsaugen', 'Vacuum', '🧹', ChoreWeekly(<int>{today.toDateTime().weekday, 3}), me),
    ('Müll rausbringen', 'Take out the bins', '🗑️', const ChoreEveryNDays(3), null),
    ('Bad putzen', 'Clean the bathroom', '🛁', const ChoreWeekly(<int>{6}), 'demo-lena'),
    ('Abwasch', 'Do the dishes', '🍽️',
        const ChoreWeekly(<int>{1, 2, 3, 4, 5, 6, 7}), 'demo-lena'),
  ]) {
    await household.saveChore(
      home,
      Chore(
        id: newEventId(),
        title: de ? d : e,
        emoji: emoji,
        start: today.addDays(-9),
        repeat: repeat,
        assignees: <String>{if (who != null) who},
      ),
    );
  }
  for (final Chore c in await household.chores(home)) {
    for (DayKey day = monday; !day.isAfter(today); day = day.addDays(1)) {
      final bool hers = c.assignees.contains('demo-lena');
      if (c.isDueOn(day) && (hers || day.isBefore(today))) {
        household.tickAs(hers ? 'demo-lena' : me, c.id, day);
      }
    }
  }
  return (repository, household);
}

Future<void> _seedFeed(
  AppRepository repository,
  String author,
  String name,
  String emoji, {
  required int daysBack,
  required int inactiveDays,
  required String statement,
}) async {
  final FeedWriter writer = FeedWriter(author: author, store: repository.store);
  final Challenge challenge = Challenge(
    id: 'challenge-$author',
    goal: Goal(archetype: GoalArchetype.discipline, statement: statement),
    habits: <Habit>[
      Habit.fromCategory(HabitCategory.noSugar),
      Habit.fromCategory(HabitCategory.reading),
      Habit.fromCategory(HabitCategory.gym),
      Habit.fromCategory(HabitCategory.household),
    ],
    startDay: DayKey.today().addDays(-daysBack),
  );
  final DateTime start =
      challenge.startDay.toDateTime().add(const Duration(hours: 8));
  await writer.append(
    FeedEventType.profile,
    <String, dynamic>{'displayName': name, 'avatarEmoji': emoji},
    timestamp: start,
  );
  await writer.append(
    FeedEventType.challengeStarted,
    <String, dynamic>{
      'challenge': challenge.toJson(),
      'statement': statement,
    },
    timestamp: start.add(const Duration(minutes: 5)),
  );
  for (int i = daysBack; i >= inactiveDays; i--) {
    final DayKey day = DayKey.today().addDays(-i);
    for (final Habit habit in challenge.habits) {
      await writer.append(
        FeedEventType.checkIn,
        <String, dynamic>{
          ...CheckIn(
            habitId: habit.id,
            category: habit.category,
            day: day,
            value: habit.target,
            loggedAt: day.toDateTime(),
          ).toPayload(),
          'streak': daysBack - i + 1,
        },
        timestamp: day.toDateTime().add(const Duration(hours: 9)),
      );
    }
  }
}
