import 'package:hundred_core/hundred_core.dart';
import 'package:test/test.dart';

void main() {
  const monday = DayKey(2026, 11, 30);

  group('when a chore is due', () {
    Chore chore(ChoreRepeat repeat) =>
        Chore(id: 'c', title: 'Staubsaugen', start: monday, repeat: repeat);
    List<int> dueIn(Chore c, int days) => <int>[
          for (int i = -7; i < days; i++)
            if (c.isDueOn(monday.addDays(i))) i,
        ];

    test('once, on its day', () => expect(dueIn(chore(const ChoreOnce()), 14), <int>[0]));

    test('weekly on its weekdays, never before it starts', () {
      expect(dueIn(chore(const ChoreWeekly(<int>{1, 4})), 14), <int>[0, 3, 7, 10]);
    });

    test('every few days from the start, across the year', () {
      expect(dueIn(chore(const ChoreEveryNDays(3)), 10), <int>[0, 3, 6, 9]);
      expect(chore(const ChoreEveryNDays(3)).isDueOn(monday.addDays(366)), isTrue);
    });

    test('survives the wire; an unknown rhythm is its first day', () {
      for (final repeat in const <ChoreRepeat>[
        ChoreOnce(),
        ChoreWeekly(<int>{2, 7}),
        ChoreEveryNDays(5),
      ]) {
        final back = Chore.fromJson(chore(repeat).toJson());
        expect(dueIn(back, 40), dueIn(chore(repeat), 40));
      }
      final odd = ChoreRepeat.fromJson(const <String, dynamic>{'kind': 'fullMoon'});
      expect(dueIn(chore(odd), 14), <int>[0]);
    });
  });

  group("a day's chores", () {
    const mine = Chore(id: 'a', title: 'Müll', start: monday, assignees: <String>{'me'});
    const hers = Chore(id: 'b', title: 'Bad', start: monday, assignees: <String>{'lena'});
    const anyones = Chore(id: 'c', title: 'Küche', start: monday);
    List<DueChore> due(List<String> done, {List<String> members = const <String>['me', 'lena']}) =>
        choresOn(monday,
            chores: const <Chore>[hers, mine, anyones],
            ticks: <ChoreTick>[
              for (final id in done) ChoreTick(choreId: id, day: monday, by: 'lena'),
            ],
            userId: 'me',
            members: members);

    test('lists mine first', () {
      expect(due(<String>[]).map((DueChore d) => d.chore.id), <String>['c', 'a', 'b']);
    });

    test('is done with mine and the open ones, whoever ticked them', () {
      expect(choresDone(due(<String>['a'])), isFalse);
      expect(choresDone(due(<String>['a', 'c'])), isTrue);
    });

    test('with nothing for me is not a done day', () {
      expect(choresDone(const <DueChore>[]), isFalse);
      expect(choresDone(due(<String>['b']).where((DueChore d) => !d.mine)), isFalse);
    });

    test('a chore of someone who left is everyone’s', () {
      expect(due(<String>[], members: <String>['me']).every((DueChore d) => d.mine), isTrue);
    });
  });

  group('the household habit', () {
    test('travels as a custom habit an older app can read', () {
      final habit = Habit.fromCategory(HabitCategory.household);
      final json = habit.toJson();
      expect(json['category'], 'custom');
      expect(Habit.fromJson(json).category, HabitCategory.household);
      expect(habitDefinition(HabitCategory.household).difficulty,
          habitDefinition(HabitCategory.custom).difficulty);

      final payload = CheckIn(
        habitId: habit.id,
        category: habit.category,
        day: monday,
        value: 1,
        loggedAt: monday.toDateTime(),
      ).toPayload();
      expect(payload['category'], 'custom');
      expect(CheckIn.fromPayload(payload, loggedAt: monday.toDateTime()).category,
          HabitCategory.household);
    });

    test('a later category this app does not know reads as custom', () {
      final json = Habit.fromCategory(HabitCategory.household).toJson();
      expect(Habit.fromJson(<String, dynamic>{...json, 'as': 'juggling'}).category,
          HabitCategory.custom);
    });
  });

  group('a meal someone else entered for me', () {
    Map<String, dynamic> food({double kcal = 640, String name = 'Curry', int ago = 0}) => FoodEntry(
          id: 'theirs',
          day: monday.addDays(-ago),
          meal: MealSlotKind.dinner,
          name: name,
          grams: 0,
          nutrients: Nutrients(kcal: kcal, proteinG: 40, carbsG: 60, fatG: 16),
          source: FoodSource.plan,
        ).toPayload();
    FoodEntry? take(Map<String, dynamic> f) =>
        handedFood(f, id: 'row', by: 'mike', today: monday);

    test('goes by the id of the hand-over and says who it was', () {
      final entry = take(food())!;
      expect(entry.id, 'row');
      expect(entry.by, 'mike');
      expect(entry.source, FoodSource.plan);
      expect(FoodEntry.fromPayload(entry.toPayload()).by, 'mike');
      expect(entry.corrected(grams: 0, kcal: 300).by, 'mike');
    });

    test('is refused when it makes no sense', () {
      expect(take(food(kcal: 90000)), isNull);
      expect(take(food(kcal: -5)), isNull);
      expect(take(food(name: ' ')), isNull);
      expect(take(food(ago: 60)), isNull);
      expect(take(const <String, dynamic>{'day': 7}), isNull);
    });
  });

  test('shared things: unknown ones are skipped, none named means all', () {
    expect(SharedThing.parse(<String>['chores', 'holidays']), <SharedThing>{SharedThing.chores});
    expect(SharedThing.parse(null), SharedThing.values.toSet());
  });
}
