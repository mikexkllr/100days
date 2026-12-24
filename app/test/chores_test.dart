import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_core/hundred_core.dart';
import 'package:hundred_days/data/app_repository.dart';
import 'package:hundred_days/data/household_backend.dart';
import 'package:hundred_days/state/household_providers.dart';
import 'package:hundred_days/ui/chores/chores_view.dart';
import 'package:hundred_days/ui/groups/groups_screen.dart';
import 'package:hundred_days/ui/home/home_screen.dart';
import 'package:hundred_days/ui/mealplan/household_screen.dart';
import 'package:hundred_days/ui/mealplan/recipe_sheet.dart';
import 'package:hundred_days/ui/mealplan/week_plan_view.dart';

import 'helpers.dart';

/// What groups share besides the plan and the list: chores that tick the
/// habit, meals entered for each other, and being in several of them.
void main() {
  late AppRepository repository;
  late MemoryHouseholdBackend backend;
  final DayKey today = DayKey.today();
  const HouseholdMember lena =
      HouseholdMember(userId: 'lena', displayName: 'Lena', emoji: '🦊');

  setUp(() async {
    repository = await testRepository();
    backend = MemoryHouseholdBackend(
        userId: repository.userId, displayName: 'Mike');
    await repository.startChallenge(testChallenge(habits: <HabitCategory>[
      HabitCategory.reading,
      HabitCategory.household,
    ]));
    await backend.ensureHousehold();
  });

  late WidgetRef ref;

  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(wrapForTest(
      repository: repository,
      household: backend,
      child: Consumer(builder: (BuildContext context, WidgetRef r, _) {
        ref = r;
        return child;
      }),
    ));
    await tester.pumpAndSettle();
  }

  Chore daily(String id, String title, {Set<String> who = const <String>{}}) =>
      Chore(
        id: id,
        title: title,
        start: today.addDays(-3),
        repeat: const ChoreWeekly(<int>{1, 2, 3, 4, 5, 6, 7}),
        assignees: who,
      );

  Future<bool> habitDone() async => (await repository.snapshot())
      .me
      .logsByDay['$today']
      ?.entryFor('household') !=
      null;

  Finder tick(String id, [DayKey? day]) =>
      find.byKey(Key('chore-tick-$id-${day ?? today}'));

  group('the chores plan', () {
    testWidgets('a chore is planned, shown on its days and ticked off',
        (WidgetTester tester) async {
      await pump(tester, const Scaffold(body: ChoresView()));
      expect(find.text('Noch keine Aufgaben'), findsOneWidget);

      await tester.tap(find.byKey(const Key('chore-first')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chore-save')));
      await tester.pumpAndSettle();
      expect(find.text('Schreib, was zu tun ist.'), findsOneWidget);

      await tester.tap(find.text('Staubsaugen'));
      await tester.tap(find.byKey(const Key('chore-when-daily')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chore-save')));
      await tester.pumpAndSettle();

      final Chore chore = (await backend.chores('home')).single;
      expect(chore.title, 'Staubsaugen');
      expect(chore.emoji, '🧹');
      expect(chore.repeat, isA<ChoreWeekly>());

      await tester.tap(tick(chore.id));
      await tester.pumpAndSettle();
      final ChoreTick done =
          (await backend.choreTicks('home', today, today)).single;
      expect(done.by, repository.userId);
      expect(tester.widget<Checkbox>(tick(chore.id)).value, isTrue);
    });

    testWidgets('a day to come cannot be ticked', (WidgetTester tester) async {
      await backend.saveChore('home', daily('a', 'Müll'));
      await pump(tester, const Scaffold(body: ChoresView()));
      await tester.tap(find.byKey(const Key('chores-next-week')));
      await tester.pumpAndSettle();
      final Checkbox box = tester
          .widget<Checkbox>(tick('a', today.weekStart.addDays(7)));
      expect(box.onChanged, isNull);
    });

    testWidgets('says who it is for and who did it',
        (WidgetTester tester) async {
      backend.addMember(lena);
      await backend.saveChore('home', daily('a', 'Müll', who: <String>{'lena'}));
      await backend.saveChore('home', daily('b', 'Bad'));
      backend.tickAs('lena', 'b', today);
      await pump(tester, const Scaffold(body: ChoresView()));
      expect(find.textContaining('Für Lena'), findsWidgets);
      expect(find.textContaining('Erledigt von Lena'), findsOneWidget);
    });

    testWidgets('a chore is changed, and deleted after asking',
        (WidgetTester tester) async {
      backend.addMember(lena);
      await backend.saveChore('home', daily('a', 'Müll'));
      await pump(tester, const Scaffold(body: ChoresView()));
      await tester.tap(find.byKey(Key('chore-a-$today')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('chore-title')), 'Altglas');
      await tester.tap(find.byKey(const Key('chore-who-lena')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('chore-save')));
      await tester.pumpAndSettle();
      final Chore changed = (await backend.chores('home')).single;
      expect(changed.title, 'Altglas');
      expect(changed.assignees, <String>{'lena'});
      expect(changed.start, today.addDays(-3));

      await tester.tap(find.byKey(Key('chore-a-$today')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chore-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chore-delete-confirm')));
      await tester.pumpAndSettle();
      expect(await backend.chores('home'), isEmpty);
    });

    testWidgets('offers the habit to a challenge without it, ready to save',
        (WidgetTester tester) async {
      await repository.startChallenge(testChallenge());
      await pump(tester, const Scaffold(body: ChoresView()));
      await tester.tap(find.byKey(const Key('chores-add-habit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('habits-save')));
      await tester.pumpAndSettle();
      expect(householdHabit(await repository.snapshot(), today), isNotNull);
      expect(find.byKey(const Key('chores-habit-hint')), findsNothing);
    });
  });

  group('Today', () {
    testWidgets('the last chore of mine ticks the habit, taking it back unticks',
        (WidgetTester tester) async {
      backend.addMember(lena);
      await backend.saveChore('home', daily('a', 'Staubsaugen'));
      await backend.saveChore(
          'home', daily('b', 'Müll', who: <String>{repository.userId}));
      // Lena's alone: not what my day depends on.
      await backend.saveChore('home', daily('c', 'Bad', who: <String>{'lena'}));
      await pump(tester, const Scaffold(body: HomeScreen()));
      expect(find.text('0 von 3 erledigt'), findsOneWidget);
      expect(
          find.descendant(
              of: find.byKey(const Key('tile-diary-household')),
              matching: find.text('0 von 2 erledigt')),
          findsOneWidget);

      await tester.tap(tick('a'));
      await tester.pumpAndSettle();
      expect(await habitDone(), isFalse);
      await tester.tap(tick('b'));
      await tester.pumpAndSettle();
      expect(await habitDone(), isTrue);

      await tester.tap(tick('b'));
      await tester.pumpAndSettle();
      expect(await habitDone(), isFalse);
      await tester.tap(tick('b'));
      await tester.pumpAndSettle();
      expect(await habitDone(), isTrue);
      // The day's celebration may still be running.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('a tick on someone else\'s phone counts',
        (WidgetTester tester) async {
      backend.addMember(lena);
      await backend.saveChore('home', daily('a', 'Staubsaugen'));
      await pump(tester, const Scaffold(body: HomeScreen()));
      backend.tickAs('lena', 'a', today);
      await tester.pumpAndSettle();
      expect(await habitDone(), isTrue);
      expect(find.textContaining('Erledigt von Lena'), findsOneWidget);
    });

    testWidgets('with nothing due there is no card and nothing is claimed',
        (WidgetTester tester) async {
      await pump(tester, const Scaffold(body: HomeScreen()));
      expect(find.byKey(const Key('today-chores')), findsNothing);
      expect(await habitDone(), isFalse);
    });

    testWidgets('chores of every group are listed',
        (WidgetTester tester) async {
      final String flat = await backend.createGroup(
          name: 'WG', emoji: '🏠', shares: <SharedThing>{SharedThing.chores});
      await backend.saveChore('home', daily('a', 'Staubsaugen'));
      await backend.saveChore(flat, daily('b', 'Treppenhaus'));
      await pump(tester, const Scaffold(body: HomeScreen()));
      expect(tick('a'), findsOneWidget);
      expect(tick('b'), findsOneWidget);
      expect(find.textContaining('WG'), findsOneWidget);
    });
  });

  group('who ate', () {
    late Recipe curry;
    late PlanEntry dinner;

    Future<void> openSheet(WidgetTester tester) async {
      await pump(
          tester,
          Builder(
              builder: (BuildContext context) => TextButton(
                    onPressed: () =>
                        showRecipeSheet(context, ref, dinner, curry),
                    child: const Text('open'),
                  )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    setUp(() async {
      await repository.startChallenge(Challenge(
        id: 'diet',
        goal: const Goal(
          archetype: GoalArchetype.loseFat,
          statement: 'Leichter werden',
          body: BodyProfile(
            sex: BiologicalSex.male,
            ageYears: 34,
            heightCm: 182,
            weightKg: 88,
            activityLevel: ActivityLevel.moderate,
          ),
          nutritionPlanEnabled: true,
        ),
        habits: <Habit>[Habit.fromCategory(HabitCategory.nutrition)],
        startDay: today,
      ));
      curry = await backend.saveRecipe(
          'home',
          const Recipe(
            id: 'curry',
            title: 'Curry',
            servings: 2,
            ingredients: <Ingredient>[],
            perServing:
                Nutrients(kcal: 600, proteinG: 40, carbsG: 70, fatG: 18),
          ));
      dinner = PlanEntry(
        id: 'dinner',
        day: today,
        slot: MealSlotKind.dinner,
        recipeId: 'curry',
        portions: <String, double>{repository.userId: 1.5, 'lena': 1},
      );
      await backend.saveEntry('home', dinner);
    });

    Future<List<FoodEntry>> diary() async =>
        (await repository.snapshot()).me.intakeOn(today).entries;

    testWidgets('I enter it for both of us, each with their own portion',
        (WidgetTester tester) async {
      backend.addMember(lena);
      await openSheet(tester);
      await tester.tap(find.byKey(const Key('who-ate-lena')));
      await tester.pumpAndSettle();
      expect(find.text('Für 2 Personen eintragen'), findsOneWidget);
      await tester.tap(find.byKey(const Key('eaten-as-planned')));
      await tester.pumpAndSettle();

      expect((await diary()).single.nutrients.kcal, 900);
      final LoggedMeal hers = (await backend.mealsLoggedFor('dinner')).single;
      expect(hers.userId, 'lena');
      expect(hers.by, repository.userId);
      expect(find.text('Eingetragen für dich, Lena.'), findsOneWidget);

      await tester.tap(find.text('Rückgängig'));
      await tester.pumpAndSettle();
      expect(await diary(), isEmpty);
      expect(await backend.mealsLoggedFor('dinner'), isEmpty);
    });

    testWidgets('only for her, and taken back later',
        (WidgetTester tester) async {
      backend.addMember(lena);
      await openSheet(tester);
      await tester.tap(find.byKey(Key('who-ate-${repository.userId}')));
      await tester.tap(find.byKey(const Key('who-ate-lena')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('eaten-as-planned')));
      await tester.pumpAndSettle();
      expect(await diary(), isEmpty);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Eintrag für Lena zurücknehmen'));
      await tester.pumpAndSettle();
      expect(await backend.mealsLoggedFor('dinner'), isEmpty);
    });

    testWidgets('whoever switched it off cannot be picked',
        (WidgetTester tester) async {
      backend.addMember(const HouseholdMember(
          userId: 'lena', displayName: 'Lena', emoji: '🦊', logForMe: false));
      await openSheet(tester);
      await tester.tap(find.byKey(const Key('who-ate-lena')));
      await tester.pumpAndSettle();
      expect(find.text('Trägt Essen lieber selbst ein: Lena.'), findsOneWidget);
      expect(find.text('Gegessen wie geplant'), findsOneWidget);
    });

    testWidgets('what she enters for me lands in my diary, and out again',
        (WidgetTester tester) async {
      backend.addMember(lena);
      await pump(tester, const SizedBox.shrink());
      ref.listenManual<void>(waitingMealsSyncProvider, (_, __) {});
      await tester.pumpAndSettle();
      final String id = backend.handMeal(
        'lena',
        'dinner',
        FoodEntry(
          id: 'hers',
          day: today,
          meal: MealSlotKind.dinner,
          name: 'Curry',
          grams: 0,
          nutrients:
              const Nutrients(kcal: 900, proteinG: 60, carbsG: 105, fatG: 27),
          source: FoodSource.plan,
        ),
      );
      await tester.pumpAndSettle();
      final FoodEntry mine = (await diary()).single;
      expect(mine.by, 'lena');
      expect(mine.nutrients.kcal, 900);
      expect(await backend.waitingMeals(), isEmpty);

      await backend.withdrawMeal(id);
      await tester.pumpAndSettle();
      expect(await diary(), isEmpty);
    });
  });

  group('groups', () {
    testWidgets('someone who planned alone names their group and keeps it all',
        (WidgetTester tester) async {
      await backend.saveChore('home', daily('a', 'Müll'));
      await pump(tester, const GroupsScreen());
      await tester.tap(find.byKey(const Key('group-new')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('group-kind-partner')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('group-create')));
      await tester.pumpAndSettle();

      final Household only = (await backend.households()).single;
      expect(only.name, 'Wir zwei');
      expect(only.shares, SharedThing.values.toSet());
      expect(await backend.chores(only.id), hasLength(1));
      // On its screen, with the code to invite someone.
      expect(find.byKey(const Key('household-code')), findsOneWidget);
    });

    testWidgets('gym buddies get a group of their own next to it',
        (WidgetTester tester) async {
      await pump(tester, const GroupsScreen());
      await tester.tap(find.byKey(const Key('group-new')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('group-kind-gym')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('group-create')));
      await tester.pumpAndSettle();
      final List<Household> all = await backend.households();
      expect(all, hasLength(2));
      expect(all.last.shares, <SharedThing>{SharedThing.meals});
      // Still mine on screen: nobody has joined the new one.
      expect(
          (await ref.read(householdProvider(SharedThing.meals).future)).id,
          'home');
    });

    testWidgets('the plan switches between the groups that share it',
        (WidgetTester tester) async {
      final String gym = await backend.createGroup(
          name: 'Gym', emoji: '💪', shares: <SharedThing>{SharedThing.meals});
      await pump(tester, const Scaffold(body: WeekPlanView()));
      await tester.tap(find.byKey(Key('show-group-$gym')));
      await tester.pumpAndSettle();
      expect(
          (await ref.read(householdProvider(SharedThing.meals).future)).id, gym);
      // The list does not follow: it is another thing.
      expect(
          (await ref.read(householdProvider(SharedThing.shopping).future)).id,
          'home');
    });

    testWidgets('a group shares what is switched on, and at least one thing',
        (WidgetTester tester) async {
      await pump(tester, const HouseholdScreen(groupId: 'home'));
      Future<void> flip(String thing) async {
        final Finder f = find.byKey(Key('share-$thing'));
        await tester.ensureVisible(f);
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await flip('meals');
      expect(find.byKey(const Key('household-share-targets')), findsNothing);
      await flip('shopping');
      expect(find.byKey(const Key('household-pantry')), findsNothing);
      await flip('chores');
      expect((await backend.household('home')).shares,
          <SharedThing>{SharedThing.chores});
    });

    testWidgets('nobody enters meals for me once I switch it off',
        (WidgetTester tester) async {
      await pump(tester, const HouseholdScreen());
      final Finder f = find.byKey(const Key('household-log-for-me'));
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
      expect((await backend.household('home')).members.single.logForMe, isFalse);
    });

    testWidgets('a group of my own is deleted after asking',
        (WidgetTester tester) async {
      final String gym = await backend.createGroup(
          name: 'Gym', emoji: '💪', shares: <SharedThing>{SharedThing.meals});
      await pump(tester, HouseholdScreen(groupId: gym));
      final Finder f = find.byKey(const Key('group-delete'));
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
      expect(find.text('Gruppe löschen?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('household-leave-confirm')));
      await tester.pumpAndSettle();
      expect(await backend.households(), hasLength(1));
    });
  });
}
