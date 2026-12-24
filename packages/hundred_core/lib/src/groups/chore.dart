import 'package:meta/meta.dart';

import '../util/dates.dart';

/// When a chore comes round again.
@immutable
sealed class ChoreRepeat {
  const ChoreRepeat();

  factory ChoreRepeat.fromJson(Map<String, dynamic> json) {
    switch (json['kind']) {
      case 'weekly':
        final days = <int>{
          for (final Object? d in (json['weekdays'] as List?) ?? const <Object?>[])
            if (d is num && d >= 1 && d <= 7) d.toInt(),
        };
        return days.isEmpty ? const ChoreOnce() : ChoreWeekly(days);
      case 'everyNDays':
        return ChoreEveryNDays(((json['days'] as num?)?.toInt() ?? 7).clamp(1, 365));
      // One-off, or a rhythm a newer app knows: its first day at least.
      default:
        return const ChoreOnce();
    }
  }

  Map<String, dynamic> toJson();

  /// Whether a chore that starts on [start] is due on [day], which is not
  /// before it.
  bool _isDue(DayKey start, DayKey day);
}

/// One time, on the day it is planned for.
class ChoreOnce extends ChoreRepeat {
  const ChoreOnce();

  @override
  Map<String, dynamic> toJson() => const <String, dynamic>{'kind': 'once'};

  @override
  bool _isDue(DayKey start, DayKey day) => day == start;
}

/// Every week on [weekdays], [DateTime.monday] … [DateTime.sunday].
class ChoreWeekly extends ChoreRepeat {
  const ChoreWeekly(this.weekdays);

  final Set<int> weekdays;

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        'kind': 'weekly',
        'weekdays': weekdays.toList()..sort(),
      };

  @override
  bool _isDue(DayKey start, DayKey day) =>
      weekdays.contains(day.toDateTime().weekday);
}

/// Every [days] days, counted from the day it starts.
class ChoreEveryNDays extends ChoreRepeat {
  const ChoreEveryNDays(this.days);

  final int days;

  @override
  Map<String, dynamic> toJson() =>
      <String, dynamic>{'kind': 'everyNDays', 'days': days};

  @override
  bool _isDue(DayKey start, DayKey day) =>
      day.differenceInDays(start) % days == 0;
}

/// Something to do around the house — or whatever a group plans together.
@immutable
class Chore {
  const Chore({
    required this.id,
    required this.title,
    required this.start,
    this.emoji = '🧹',
    this.repeat = const ChoreOnce(),
    this.assignees = const <String>{},
  });

  factory Chore.fromJson(Map<String, dynamic> json) => Chore(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        emoji: json['emoji'] as String? ?? '🧹',
        start: DayKey.parse(json['starts'] as String),
        repeat: ChoreRepeat.fromJson(Map<String, dynamic>.from(
            json['repeat'] as Map? ?? const <String, dynamic>{})),
        assignees: <String>{
          for (final Object? id in (json['assignees'] as List?) ?? const <Object?>[])
            if (id is String) id,
        },
      );

  final String id;

  /// What the group called it. Never translated.
  final String title;
  final String emoji;

  /// The first day it can be due.
  final DayKey start;
  final ChoreRepeat repeat;

  /// Who does it. Empty: whoever gets to it.
  final Set<String> assignees;

  bool isDueOn(DayKey day) => !day.isBefore(start) && repeat._isDue(start, day);

  /// Whether it is [userId]'s to do in a group of [members]. A chore whose
  /// people have all left falls back to everyone rather than to nobody.
  bool concerns(String userId, Iterable<String> members) {
    final still = assignees.where(members.contains);
    return still.isEmpty || still.contains(userId);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'emoji': emoji,
        'starts': start.toString(),
        'repeat': repeat.toJson(),
        'assignees': assignees.toList(),
      };
}

/// That a chore was done on a day, and by whom.
@immutable
class ChoreTick {
  const ChoreTick({required this.choreId, required this.day, this.by});

  factory ChoreTick.fromJson(Map<String, dynamic> json) => ChoreTick(
        choreId: json['chore_id'] as String,
        day: DayKey.parse(json['day'] as String),
        by: json['done_by'] as String?,
      );

  final String choreId;
  final DayKey day;

  /// Null once the account that ticked it is gone.
  final String? by;
}

/// One chore on one day: done, by whom, and whether it is the user's.
@immutable
class DueChore {
  const DueChore({
    required this.chore,
    required this.day,
    required this.mine,
    this.tick,
  });

  final Chore chore;
  final DayKey day;
  final bool mine;
  final ChoreTick? tick;

  bool get done => tick != null;
}

/// What is due on [day], the user's own first, then by name. A one-off
/// ticked on its day stays listed, so the day shows what was done.
List<DueChore> choresOn(
  DayKey day, {
  required Iterable<Chore> chores,
  required Iterable<ChoreTick> ticks,
  required String userId,
  required Iterable<String> members,
}) {
  final byChore = <String, ChoreTick>{
    for (final ChoreTick t in ticks)
      if (t.day == day) t.choreId: t,
  };
  return <DueChore>[
    for (final Chore c in chores)
      if (c.isDueOn(day))
        DueChore(
          chore: c,
          day: day,
          mine: c.concerns(userId, members),
          tick: byChore[c.id],
        ),
  ]..sort((DueChore a, DueChore b) {
      if (a.mine != b.mine) return a.mine ? -1 : 1;
      final byTitle =
          a.chore.title.toLowerCase().compareTo(b.chore.title.toLowerCase());
      return byTitle != 0 ? byTitle : a.chore.id.compareTo(b.chore.id);
    });
}

/// Whether the user's chores among [due] are all done — what checks the
/// household habit in. A day with nothing for them is not a done day: there
/// was nothing to do, and nothing to claim.
bool choresDone(Iterable<DueChore> due) {
  final mine = due.where((DueChore d) => d.mine);
  return mine.isNotEmpty && mine.every((DueChore d) => d.done);
}
