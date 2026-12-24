import 'package:hundred_core/hundred_core.dart';
import 'package:intl/intl.dart';

import '../data/household_backend.dart';
import 'core_l10n.dart';
import 'generated/app_localizations.dart';
import 'plan_l10n.dart';

/// Wording for what groups share: meals, shopping lists and chores.
extension MealPlanL10n on AppLocalizations {
  String shopCategoryName(ShopCategory category) => switch (category) {
        ShopCategory.produce => shopProduce,
        ShopCategory.bakery => shopBakery,
        ShopCategory.dairy => shopDairy,
        ShopCategory.meat => shopMeat,
        ShopCategory.fish => shopFish,
        ShopCategory.pantry => shopPantry,
        ShopCategory.frozen => shopFrozen,
        ShopCategory.drinks => shopDrinks,
        ShopCategory.household => shopHousehold,
        ShopCategory.other => shopOther,
      };

  /// "380 g", "1,5 l", "3 Stk.", "2 EL".
  String quantityLabel(Quantity q) {
    final NumberFormat number = NumberFormat.decimalPattern(localeName)
      ..maximumFractionDigits = 1;
    return switch (q.unit) {
      QtyUnit.g when q.amount >= 1000 => '${number.format(q.amount / 1000)} kg',
      QtyUnit.g => '${number.format(q.amount)} g',
      QtyUnit.ml when q.amount >= 1000 => '${number.format(q.amount / 1000)} l',
      QtyUnit.ml => '${number.format(q.amount)} ml',
      QtyUnit.piece => qtyPieces(number.format(q.amount)),
      QtyUnit.tbsp => qtyTbsp(number.format(q.amount)),
      QtyUnit.tsp => qtyTsp(number.format(q.amount)),
    };
  }

  /// "Every Saturday", "Every 3 days", "Whenever you like".
  String cadenceLabel(ShoppingCadence cadence) => switch (cadence) {
        WeeklyShopping(:final int weekday) => cadenceWeekly(weekdayLong(weekday)),
        EveryNDays(:final int days) => cadenceEveryNDays(days),
        ManualShopping() => cadenceManual,
      };

  String weekdayLong(int weekday) =>
      DateFormat.EEEE(localeName).format(DateTime(2026, 11, 16 + weekday - 1));

  /// "Sa, 21.11. – Fr, 27.11."
  String periodLabel(ShoppingPeriod period) => period.lengthDays == 1
      ? formatDay(period.start)
      : '${formatDay(period.start)} – ${formatDay(period.end)}';

  /// "5 meals planned · 11 recipes · 1 shopping list" — what is in a
  /// household, leaving out what there is none of. Empty for an empty one.
  String householdContentsLabel(HouseholdContents contents) => <String>[
        if (contents.planned > 0) householdPlannedCount(contents.planned),
        if (contents.recipes > 0) householdRecipeCount(contents.recipes),
        if (contents.lists > 0) householdListCount(contents.lists),
        if (contents.chores > 0) householdChoreCount(contents.chores),
      ].join(' · ');

  String sharedThingName(SharedThing thing) => switch (thing) {
        SharedThing.meals => sharedMeals,
        SharedThing.shopping => sharedShopping,
        SharedThing.chores => sharedChores,
      };

  String sharedThingSub(SharedThing thing) => switch (thing) {
        SharedThing.meals => sharedMealsSub,
        SharedThing.shopping => sharedShoppingSub,
        SharedThing.chores => sharedChoresSub,
      };

  /// "Essensplan · Einkaufsliste", in the order the app has them.
  String sharedThingsLabel(Set<SharedThing> things) => <String>[
        for (final SharedThing t in SharedThing.values)
          if (things.contains(t)) sharedThingName(t),
      ].join(' · ');

  /// What a group is called: its name, or who else is in it.
  String groupLabel(Household group, String me) => group.name.isNotEmpty
      ? group.name
      : group.together
          ? <String>[
              for (final HouseholdMember m in group.members)
                if (m.userId != me) m.displayName,
            ].join(', ')
          : groupJustMe;

  /// "Jeden Montag", "Mo, Do", "Alle 3 Tage"; nothing for a one-off.
  String? choreRepeatLabel(ChoreRepeat repeat) => switch (repeat) {
        ChoreOnce() => null,
        ChoreWeekly(:final Set<int> weekdays) when weekdays.length == 7 =>
          choreDaily,
        ChoreWeekly(:final Set<int> weekdays) when weekdays.length == 1 =>
          cadenceWeekly(weekdayLong(weekdays.single)),
        ChoreWeekly(:final Set<int> weekdays) =>
          (weekdays.toList()..sort()).map(weekdayShort).join(', '),
        ChoreEveryNDays(days: 1) => choreDaily,
        ChoreEveryNDays(:final int days) => choreEveryNDays(days),
      };

  /// "1,25 portions" — for the portion chips.
  String portionLabel(double portions) {
    final NumberFormat number = NumberFormat.decimalPattern(localeName)
      ..maximumFractionDigits = 2;
    return portionsCount(number.format(portions));
  }
}

/// The meal plan prompt, in the language the user reads.
class LocalizedMealPlanPrompts implements MealPlanPromptBuilder {
  const LocalizedMealPlanPrompts(this.l10n);

  final AppLocalizations l10n;

  @override
  String proposeWeek(MealPlanRequest request) {
    final String days = request.days
        .map((DayKey d) =>
            '- $d (${l10n.weekdayShort(d.toDateTime().weekday)}): '
            '${request.slots.map((MealSlotKind s) => '${s.name} (${l10n.mealName(s)})').join(', ')}')
        .join('\n');
    final String people = request.people.map(_person).join('\n');
    final List<String> extra = <String>[
      if (request.wish != null && request.wish!.trim().isNotEmpty)
        l10n.promptPlanWish(request.wish!.trim()),
      if (request.maxMinutes != null) l10n.promptPlanMinutes(request.maxMinutes!),
      if (request.plannedTitles.isNotEmpty)
        l10n.promptPlanAlreadyPlanned(request.plannedTitles.join(', ')),
      if (request.avoidTitles.isNotEmpty)
        l10n.promptPlanAvoid(request.avoidTitles.join(', ')),
    ];
    return l10n.promptMealPlan(days, people, extra.join('\n'), kMealPlanJson);
  }

  @override
  String draftMeal(MealDraftRequest request) {
    final List<String> extra = <String>[
      if (request.hasTitle)
        l10n.promptMealDraftTitle(request.title!.trim())
      else
        l10n.promptMealDraftAny,
      if (request.kcalPerServing != null)
        l10n.promptMealDraftKcal(request.kcalPerServing!),
      if (request.maxMinutes != null) l10n.promptPlanMinutes(request.maxMinutes!),
    ];
    return l10n.promptMealDraft(
      '${request.slot.name} (${l10n.mealName(request.slot)})',
      '${request.day} (${l10n.weekdayShort(request.day.toDateTime().weekday)})',
      request.people.map(_person).join('\n'),
      extra.join('\n'),
      kMealPlanJson,
    );
  }

  String _person(PlanFor p) {
    final List<String> parts = <String>[p.name];
    if (p.dailyKcal != null) parts.add(l10n.promptPlanKcal(p.dailyKcal!));
    if (p.proteinG != null) parts.add(l10n.promptPlanProtein(p.proteinG!));
    if (p.diet != null && p.diet!.isNotEmpty) parts.add(p.diet!);
    if (p.allergies.isNotEmpty) {
      parts.add(l10n.promptPlanAllergies(p.allergies.join(', ')));
    }
    if (p.dislikes.isNotEmpty) {
      parts.add(l10n.promptPlanDislikes(p.dislikes.join(', ')));
    }
    return '- ${parts.join('; ')}';
  }
}
