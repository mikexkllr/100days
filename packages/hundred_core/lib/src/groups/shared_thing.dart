import '../nutrition/food_entry.dart';
import '../util/dates.dart';

/// Something a group of people can share. A couple shares everything, a
/// flat the chores and the shopping, a gym buddy only the task plan.
///
/// The one place to add to when the app learns to share something new: the
/// server stores the names, and the screens go through [values].
enum SharedThing {
  /// The week of meals and its recipes.
  meals,

  /// The shopping lists.
  shopping,

  /// The task plan: who hoovers on which day.
  chores;

  /// Reads what the server stores. A thing a newer app shares is skipped;
  /// a server from before groups could choose shares everything it knew.
  static Set<SharedThing> parse(Object? names) {
    if (names is! List) return values.toSet();
    return <SharedThing>{
      for (final Object? name in names)
        if (values.asNameMap()[name] case final SharedThing thing) thing,
    };
  }
}

/// How long ago a meal may be that someone enters for someone else.
const int kHandedFoodMaxAgeDays = 14;

/// The diary entry in [food] that [by] made for the user, or null when it
/// is not one the diary should take: it was written on somebody else's
/// phone, so it is checked like any other input from outside.
///
/// The entry goes by [id], not by whatever the payload says: taking the same
/// one twice — on two phones, or again after a crash — is one entry.
FoodEntry? handedFood(
  Map<String, dynamic> food, {
  required String id,
  required String by,
  required DayKey today,
}) {
  final FoodEntry entry;
  try {
    entry = FoodEntry.fromPayload(<String, dynamic>{
      ...food,
      'id': id,
      'by': by,
      'src': FoodSource.plan.name,
    });
  } on Object {
    return null;
  }
  final n = entry.nutrients;
  final name = entry.name.trim();
  bool within(double value, double max) => value >= 0 && value <= max;
  // A day ahead is somebody in a time zone further east.
  if (entry.day.isAfter(today.addDays(1)) ||
      entry.day.isBefore(today.addDays(-kHandedFoodMaxAgeDays)) ||
      name.isEmpty ||
      name.length > 120 ||
      !within(entry.grams, 10000) ||
      !within(n.kcal, 6000) ||
      !within(n.proteinG, 1000) ||
      !within(n.carbsG, 1500) ||
      !within(n.fatG, 700)) {
    return null;
  }
  return entry;
}
