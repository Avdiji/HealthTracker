import '../../../utils/extensions/date_ext.dart';
import 'plan_day_entity.dart';

/// Weekly schedule of workouts (F-WO-03).
final class Plan {
  const Plan({
    this.id,
    required this.name,
    this.goal = '',
    required this.startDate,
    this.weeks = 8,
    this.isActive = false,
    this.days = const [],
    this.source = 'manual',
  });

  final int? id;
  final String name;
  final String goal;
  final DateTime startDate;
  final int weeks;
  final bool isActive;
  final List<PlanDay> days;
  final String source;

  DateTime get endDate => startDate.dateOnly.addDays(weeks * 7 - 1);

  /// 1-based week number for [day], or null outside the plan.
  int? weekOf(DateTime day) {
    final d = day.dateOnly.difference(startDate.dateOnly.weekStart).inDays;
    if (d < 0) return null;
    final w = d ~/ 7 + 1;
    return w > weeks ? null : w;
  }

  bool covers(DateTime day) => !day.dateOnly.isBefore(startDate.dateOnly) && !day.dateOnly.isAfter(endDate);

  List<PlanDay> daysOn(DateTime day) => covers(day) ? days.where((d) => d.weekday == day.weekday).toList() : const [];

  /// "Mon · Tue · Thu · Fri"
  String get weekdaysLabel {
    final wds = days.map((d) => d.weekday).toSet().toList()..sort();
    return wds.map(DateFmt.weekdayShort).join(' · ');
  }

  Plan copyWith({int? id, String? name, String? goal, DateTime? startDate, int? weeks, bool? isActive, List<PlanDay>? days}) =>
      Plan(
        id: id ?? this.id,
        name: name ?? this.name,
        goal: goal ?? this.goal,
        startDate: startDate ?? this.startDate,
        weeks: weeks ?? this.weeks,
        isActive: isActive ?? this.isActive,
        days: days ?? this.days,
        source: source,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'goal': goal,
    'start_date': startDate.dayKey,
    'weeks': weeks,
    'is_active': isActive,
    'days': [
      for (final d in days)
        {
          'weekday': d.weekday,
          'workout_id': d.workout.id,
          'workout': d.workout.name,
          if (d.timeOfDay != null) 'time': DateFmt.minutesOfDay(d.timeOfDay!),
        },
    ],
  };
}
