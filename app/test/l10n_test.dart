import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_core/hundred_core.dart';
import 'package:hundred_days/l10n/food_names.dart';
import 'package:hundred_days/l10n/l10n.dart';
import 'package:hundred_days/ui/mascot/mascot_mood.dart';

import 'helpers.dart';

/// Every identifier the core package can hand the UI, so a missing switch case
/// fails here rather than showing an enum name to a user.
void main() {
  late AppLocalizations en;
  late AppLocalizations de;

  setUpAll(() async {
    en = await localizationsFor(const Locale('en'));
    de = await localizationsFor(const Locale('de'));
  });

  Map<String, dynamic> readArb(String name) => jsonDecode(
        File('lib/l10n/$name').readAsStringSync(),
      ) as Map<String, dynamic>;

  group('translation files', () {
    test('both languages define exactly the same keys', () {
      final Set<String> enKeys = readArb('app_en.arb')
          .keys
          .where((String k) => !k.startsWith('@'))
          .toSet();
      final Set<String> deKeys = readArb('app_de.arb')
          .keys
          .where((String k) => !k.startsWith('@'))
          .toSet();

      expect(
        enKeys.difference(deKeys),
        isEmpty,
        reason: 'missing German translations',
      );
      expect(
        deKeys.difference(enKeys),
        isEmpty,
        reason: 'German keys with no English original',
      );
    });

    test('no value is left empty', () {
      for (final String name in <String>['app_en.arb', 'app_de.arb']) {
        readArb(name).forEach((String key, dynamic value) {
          if (key.startsWith('@')) return;
          expect(
            (value as String).trim(),
            isNotEmpty,
            reason: '$name: $key is empty',
          );
        });
      }
    });

    test('placeholders match between the two languages', () {
      // A bare {name} or an ICU {name, plural, …}. Anything else in braces is
      // a plural branch body such as `=1{Respect, 1 day!}`.
      final RegExp braces = RegExp(
        r'\{([a-zA-Z][a-zA-Z0-9]*)\s*,\s*(?:plural|select|gender)\b'
        r'|\{([a-zA-Z][a-zA-Z0-9]*)\}',
      );
      final Map<String, dynamic> enArb = readArb('app_en.arb');
      final Map<String, dynamic> deArb = readArb('app_de.arb');

      for (final MapEntry<String, dynamic> entry in enArb.entries) {
        if (entry.key.startsWith('@')) continue;
        final Set<String> a = braces
            .allMatches(entry.value as String)
            .map((RegExpMatch m) => m.group(1) ?? m.group(2)!)
            .toSet();
        final Set<String> b = braces
            .allMatches(deArb[entry.key] as String)
            .map((RegExpMatch m) => m.group(1) ?? m.group(2)!)
            .toSet();
        expect(b, equals(a), reason: 'placeholder mismatch in ${entry.key}');
      }
    });
  });

  group('every core identifier has wording', () {
    void bothLanguages(String what, String Function(AppLocalizations) get) {
      for (final AppLocalizations l10n in <AppLocalizations>[en, de]) {
        expect(get(l10n).trim(), isNotEmpty, reason: '$what has no wording');
      }
    }

    test('habits', () {
      for (final HabitCategory category in HabitCategory.values) {
        bothLanguages('${category.name} title', (AppLocalizations l) =>
            l.habitTitle(category));
        bothLanguages('${category.name} blurb', (AppLocalizations l) =>
            l.habitBlurb(category));
      }
    });

    test('every form of the flame, and everything Funki says', () {
      for (final FlameStage stage in FlameStage.values) {
        bothLanguages(stage.name, (AppLocalizations l) => l.stageName(stage));
      }
      // Distinct names in each language: a stage that reads like another
      // would make the evolution meaningless.
      for (final AppLocalizations l10n in <AppLocalizations>[en, de]) {
        expect(
          FlameStage.values.map(l10n.stageName).toSet(),
          hasLength(FlameStage.values.length),
        );
      }
      for (final MascotMood mood in MascotMood.values) {
        for (final AppLocalizations l10n in <AppLocalizations>[en, de]) {
          final List<String> lines =
              l10n.mascotLines(mood, day: 12, streak: 11, hoursLeft: 3);
          expect(lines, isNotEmpty, reason: '${mood.name} has no lines');
          for (final String line in lines) {
            expect(line.trim(), isNotEmpty, reason: mood.name);
          }
        }
        // Same number of lines in both languages, so a day picks the same
        // line in either.
        expect(
          en.mascotLines(mood, day: 1, streak: 1, hoursLeft: 1).length,
          de.mascotLines(mood, day: 1, streak: 1, hoursLeft: 1).length,
          reason: mood.name,
        );
      }
      expect(en.mascotPokes.length, de.mascotPokes.length);
      expect(en.mascotHopeful2, isNot(de.mascotHopeful2));
    });

    test('fed and sleepy, Funki goes to bed instead of calling it a rest day',
        () {
      for (final AppLocalizations l10n in <AppLocalizations>[en, de]) {
        final List<String> bedtime = l10n.mascotLines(MascotMood.sleepy,
            day: 12, streak: 11, hoursLeft: 1, doneToday: true);
        final List<String> rest = l10n.mascotLines(MascotMood.sleepy,
            day: 12, streak: 11, hoursLeft: 1);
        expect(bedtime, isNotEmpty);
        for (final String line in bedtime) {
          expect(line.trim(), isNotEmpty);
        }
        expect(bedtime.toSet().intersection(rest.toSet()), isEmpty);
      }
      expect(
        en.mascotLines(MascotMood.sleepy,
                day: 1, streak: 1, hoursLeft: 1, doneToday: true)
            .length,
        de.mascotLines(MascotMood.sleepy,
                day: 1, streak: 1, hoursLeft: 1, doneToday: true)
            .length,
      );
    });

    test('lines about numbers say the true number', () {
      expect(de.mascotWorried1(3), contains('3'));
      expect(en.mascotHappy4(42), contains('42 days'));
      expect(de.mascotHappy4(42), contains('42 Tage'));
      expect(de.mascotHappy4(1), contains('Ein Tag'));
      // Where the hours left are unknown or under one, no line names them.
      expect(
        de.mascotLines(MascotMood.worried, day: 5, streak: 4, hoursLeft: 0),
        isNot(contains(de.mascotWorried1(0))),
      );
      expect(
        de.mascotLines(MascotMood.worried, day: 5, streak: 4, hoursLeft: 2),
        contains(de.mascotWorried1(2)),
      );
      expect(en.stageNext(en.stageBlue, 1), 'Blue flame in 1 day');
      expect(de.stageNext(de.stageBlue, 8), 'Blaue Flamme in 8 Tagen');
    });

    test('every reward has a label and a sentence', () {
      const DayReward reward = DayReward(
        dayNumber: 30,
        streakBefore: 29,
        streak: 30,
        xpToday: 120,
        levelBefore: 7,
        level: 8,
        stageBefore: FlameStage.blaze,
        stage: FlameStage.inferno,
        highlights: RewardHighlight.values,
      );
      for (final RewardHighlight highlight in RewardHighlight.values) {
        bothLanguages('${highlight.name} label',
            (AppLocalizations l) => l.rewardBonusLabel(highlight));
        bothLanguages(
          '${highlight.name} text',
          (AppLocalizations l) =>
              l.rewardHighlightText(highlight, reward, cycleLength: 100),
        );
      }
      expect(de.rewardHighlightText(RewardHighlight.evolution, reward,
          cycleLength: 100), 'Neue Form: Inferno');
      expect(en.rewardHighlightText(RewardHighlight.milestone, reward,
          cycleLength: 100), 'Milestone: day 30');
    });

    test('goals', () {
      for (final GoalArchetype archetype in GoalArchetype.values) {
        bothLanguages('${archetype.name} title', (AppLocalizations l) =>
            l.goalTitle(archetype));
        bothLanguages('${archetype.name} pitch', (AppLocalizations l) =>
            l.goalPitch(archetype));
        expect(en.goalExamples(archetype), isNotEmpty);
        expect(de.goalExamples(archetype), isNotEmpty);
      }
    });

    test('every exercise in the library is named', () {
      for (final Exercise exercise in kExerciseLibrary) {
        bothLanguages(exercise.id, (AppLocalizations l) =>
            l.exerciseName(exercise.id));
        // The name must be a real translation, not the id falling through.
        expect(en.exerciseName(exercise.id), isNot(exercise.id));
        expect(de.exerciseName(exercise.id), isNot(exercise.id));
        if (exercise.hasCue) {
          expect(en.exerciseCue(exercise.id), isNotNull);
          expect(de.exerciseCue(exercise.id), isNotNull);
        }
      }
    });

    test('muscles, workouts and splits', () {
      for (final MuscleGroup group in MuscleGroup.values) {
        bothLanguages(group.name, (AppLocalizations l) => l.muscleName(group));
      }
      for (final WorkoutKind kind in WorkoutKind.values) {
        bothLanguages(kind.name, (AppLocalizations l) => l.workoutName(kind));
        bothLanguages('${kind.name} focus', (AppLocalizations l) =>
            l.workoutFocus(kind));
      }
      for (final SplitKind split in SplitKind.values) {
        bothLanguages(split.name, (AppLocalizations l) => l.splitName(split));
      }
      for (final SplitKind split in SplitKind.values) {
        bothLanguages('${split.name} blurb', (AppLocalizations l) =>
            l.splitBlurb(split));
      }
    });

    test('the food table is named in both languages', () {
      for (final FoodItem food in kFoodLibrary) {
        final FoodNames? names = kFoodNames[food.id];
        expect(names, isNotNull, reason: '${food.id} has no names');
        expect(names!.en, isNotEmpty, reason: '${food.id} en');
        expect(names.de, isNotEmpty, reason: '${food.id} de');
      }
      // And nothing is named that is not in the table.
      expect(kFoodNames.keys.toSet(),
          kFoodLibrary.map((FoodItem f) => f.id).toSet());
    });

    test('the parser finds what people actually type', () {
      for (final (Locale locale, String text, List<String> ids)
          in <(Locale, String, List<String>)>[
        (
          const Locale('de'),
          '2 Eier, eine Scheibe Vollkornbrot und Kaffee mit Milch',
          <String>['egg', 'wholegrain_bread', 'coffee', 'milk'],
        ),
        (
          const Locale('de'),
          '200g Hähnchenbrust mit Reis und Brokkoli',
          <String>['chicken_breast', 'rice', 'broccoli'],
        ),
        (
          const Locale('en'),
          'two bananas and a greek yogurt',
          <String>['banana', 'greek_yogurt'],
        ),
      ]) {
        final FoodIndex index = FoodIndex(locale);
        final List<ParsedFood> parsed = parseFoodText(
          text,
          vocabulary: foodVocabularyFor(locale),
          lookup: index.lookup,
        );
        expect(parsed.map((ParsedFood p) => p.food?.id), ids, reason: text);
      }
    });

    test('a compound is not its first word, a plural is its food', () {
      final FoodIndex de = FoodIndex(const Locale('de'));
      // Buttermilk is not 200 g of butter, a tuna pizza not tuna, a
      // cheesecake not cheese: unknown, so the model gets asked.
      for (final String compound in <String>[
        'buttermilch',
        'Thunfischpizza',
        'Käsekuchen',
        'Erdnussflips',
      ]) {
        expect(de.lookup(compound), isNull, reason: compound);
      }
      for (final (String typed, String id) in <(String, String)>[
        ('Bananen', 'banana'),
        ('Hähnchenbrustfilet', 'chicken_breast'),
        ('Joghurts', 'natural_yogurt'),
        ('Äpfeln', 'apple'),
        ('erdbeer', 'strawberries'),
        ('Brote', 'wholegrain_bread'),
      ]) {
        expect(de.lookup(typed)?.id, id, reason: typed);
      }

      List<ParsedFood> parse(String text) => parseFoodText(
            text,
            vocabulary: foodVocabularyFor(const Locale('de')),
            lookup: de.lookup,
          );
      final ParsedFood buttermilk = parse('ein Glas Buttermilch').single;
      expect(buttermilk.isRecognised, isFalse);
      expect(buttermilk.original, 'ein glas buttermilch');

      final List<ParsedFood> morning = parse('2 Eier. Danach eine Banane');
      expect(morning.map((ParsedFood p) => p.food?.id), <String>['egg', 'banana']);
      expect(morning.map((ParsedFood p) => p.amount), <double>[2, 1]);
      expect(parse('2 Eier und dann eine Banane').map((ParsedFood p) => p.food?.id),
          <String>['egg', 'banana']);

      expect(parse('eine halbe Pizza').single.grams, 175);
      expect(parse('1/2 Avocado').single.grams, 75);
      expect(parse('12 Sushi').single.grams, 360);
      expect(parse('ein paar Datteln').single.amount, 2);
    });

    test('nutrition identifiers', () {
      for (final MacroPreset preset in MacroPreset.values) {
        bothLanguages(preset.name, (AppLocalizations l) =>
            l.macroPresetName(preset));
        bothLanguages('${preset.name} blurb', (AppLocalizations l) =>
            l.macroPresetBlurb(preset));
      }
      for (final FoodSource source in FoodSource.values) {
        bothLanguages(source.name, (AppLocalizations l) =>
            l.foodSourceLabel(source));
      }
      for (final FoodDiet diet in FoodDiet.values) {
        bothLanguages(diet.name, (AppLocalizations l) => l.dietName(diet));
      }
      for (final MealIdea idea in kMealIdeas) {
        expect(en.mealIdeaName(idea), isNot(idea.id), reason: idea.id);
        expect(de.mealIdeaName(idea), isNot(idea.id), reason: idea.id);
      }
    });

    test('meals', () {
      for (final MealSlotKind kind in MealSlotKind.values) {
        bothLanguages(kind.name, (AppLocalizations l) => l.mealName(kind));
        expect(en.mealIdeas(kind), isNotEmpty);
        expect(de.mealIdeas(kind), hasLength(en.mealIdeas(kind).length));
      }
    });

    test('every abstinence milestone on every track', () {
      for (final HabitCategory category in HabitCategory.values) {
        for (final AbstinenceMilestone m in milestonesFor(category)) {
          bothLanguages('${m.id} title', (AppLocalizations l) =>
              l.milestoneTitle(m));
          bothLanguages('${m.id} body', (AppLocalizations l) =>
              l.milestoneBody(m));
        }
      }
    });

    test('tiers, leagues and options', () {
      for (int cycle = 0; cycle < 10; cycle++) {
        bothLanguages('tier $cycle', (AppLocalizations l) =>
            l.tierName(tierForCycle(cycle)));
      }
      for (final League league in League.values) {
        bothLanguages(league.name, (AppLocalizations l) =>
            l.leagueName(league));
      }
      for (final TrainingExperience e in TrainingExperience.values) {
        bothLanguages(e.name, (AppLocalizations l) => l.experienceTitle(e));
        bothLanguages('${e.name} body', (AppLocalizations l) =>
            l.experienceBody(e));
      }
      for (final EquipmentAccess a in EquipmentAccess.values) {
        bothLanguages(a.name, (AppLocalizations l) => l.equipmentTitle(a));
        bothLanguages('${a.name} body', (AppLocalizations l) =>
            l.equipmentBody(a));
      }
      for (final ActivityLevel level in ActivityLevel.values) {
        bothLanguages(level.name, (AppLocalizations l) =>
            l.activityLevelTitle(level));
      }
    });

    test('every habit unit formats a target', () {
      for (final HabitCategory category in HabitCategory.values) {
        final Habit habit = Habit.fromCategory(category);
        bothLanguages('${category.name} target', (AppLocalizations l) =>
            l.formatTarget(habit));
      }
    });

    test('coach templates, calls to action and hints', () {
      for (final CoachTemplate template in CoachTemplate.values) {
        final CoachDirective directive = CoachDirective(
          tone: CoachTone.steady,
          template: template,
          cta: CoachCta.checkInNow,
          dayNumber: 41,
          totalDays: 100,
          streak: 12,
          completionPercent: 88,
          milestoneDay: 50,
          daysToMilestone: 9,
          hoursLeft: 2,
          statement: 'Ein Ziel',
          habitCategory: HabitCategory.noSugar,
          recoveryHint: RecoveryHint.sugarBreakfast,
          freeformHeadline: 'Head',
          freeformBody: 'Body',
          peers: const <PeerMention>[
            PeerMention(
              userId: 'user-a',
              displayName: 'Marcel',
              avatarEmoji: '🦍',
              streak: 30,
            ),
          ],
        );
        bothLanguages('${template.name} headline', (AppLocalizations l) =>
            l.coachHeadline(directive));
        bothLanguages('${template.name} body', (AppLocalizations l) =>
            l.coachBody(directive));
      }
      for (final CoachCta cta in CoachCta.values) {
        bothLanguages(cta.name, (AppLocalizations l) => l.ctaLabel(cta));
      }
      for (final RecoveryHint hint in RecoveryHint.values) {
        bothLanguages(hint.name, (AppLocalizations l) =>
            l.recoveryHintText(hint));
      }
    });

    test('nudges and plan advice', () {
      for (final NudgeTemplate template in NudgeTemplate.values) {
        final NudgeSuggestion nudge = NudgeSuggestion(
          targetId: 'user-a',
          template: template,
          reason: NudgeReason.nothingToday,
          dayNumber: 12,
          peerStreak: 5,
          text: 'Generated',
        );
        bothLanguages(template.name, (AppLocalizations l) =>
            l.nudgeText(nudge));
      }
      for (final NudgeReason reason in NudgeReason.values) {
        bothLanguages(reason.name, (AppLocalizations l) =>
            l.nudgeReasonText(reason));
      }
      for (final PlanAdviceKind kind in PlanAdviceKind.values) {
        final PlanAdvice advice = PlanAdvice(
          kind: kind,
          habitCategory: HabitCategory.noAlcohol,
          completionPercent: 42,
          daysToMilestone: 6,
          milestone: 'alcohol_14',
          streak: 25,
          text: 'Generated',
        );
        bothLanguages(kind.name, (AppLocalizations l) => l.adviceText(advice));
      }
    });

    test('peer activity and nutrition rationale', () {
      for (final PeerActivityKind kind in PeerActivityKind.values) {
        bothLanguages(kind.name, (AppLocalizations l) =>
            l.peerActivityLabel(PeerActivity(
              kind: kind,
              category: HabitCategory.gym,
            )));
      }
      for (final GoalArchetype archetype in GoalArchetype.values) {
        final NutritionPlan plan = buildNutritionPlan(Goal(
          archetype: archetype,
          statement: 'x',
          body: const BodyProfile(
            sex: BiologicalSex.male,
            ageYears: 30,
            heightCm: 180,
            weightKg: 80,
            activityLevel: ActivityLevel.moderate,
          ),
        ));
        bothLanguages('${archetype.name} rationale', (AppLocalizations l) =>
            l.nutritionRationale(plan));
      }
    });
  });

  group('the two languages actually differ', () {
    test('a sample of user-facing strings is translated, not copied', () {
      expect(en.habitNoSugar, isNot(de.habitNoSugar));
      expect(en.obGoalTitle, isNot(de.obGoalTitle));
      expect(en.exerciseBackSquat, isNot(de.exerciseBackSquat));
      expect(en.coachSteadyRunning, isNot(de.coachSteadyRunning));
      expect(en.milestoneAlcohol7Body, isNot(de.milestoneAlcohol7Body));
    });

    test('plurals inflect in both languages', () {
      expect(en.coachHeadStreak(1), contains('1 day streak'));
      expect(en.coachHeadStreak(9), contains('9 days streak'));
      expect(de.coachHeadStreak(1), contains('1 Tag Streak'));
      expect(de.coachHeadStreak(9), contains('9 Tage Streak'));
    });

    test('the model prompt is written in the reading language', () {
      expect(en.promptPersonaCalm, isNot(de.promptPersonaCalm));
      expect(en.promptBriefing('a', 'b', 1, 2, 'c', 3, 4, 'd', '5', 'e', 'f'),
          contains('TITLE:'));
      expect(de.promptBriefing('a', 'b', 1, 2, 'c', 3, 4, 'd', '5', 'e', 'f'),
          contains('TITEL:'));
    });
  });
}
