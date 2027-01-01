/// The automatic training check (F-WO-14): whether it is on and when a check last ran, by button or on its own.
final class TrainingCheck {
  const TrainingCheck({this.auto = false, this.lastRunAt});

  /// An exercise says something about progress from this many logged sessions on.
  static const minSessions = 3;
  static const interval = Duration(days: 7);

  /// Off by default: every check costs the user money.
  final bool auto;
  final DateTime? lastRunAt;

  bool isDue(DateTime now) => auto && (lastRunAt == null || now.difference(lastRunAt!) >= interval);

  Map<String, dynamic> toJson() => {
    'auto': auto,
    if (lastRunAt != null) 'last_run_at': lastRunAt!.toUtc().toIso8601String(),
  };

  factory TrainingCheck.fromJson(Map<String, dynamic> j) =>
      TrainingCheck(auto: j['auto'] as bool? ?? false, lastRunAt: DateTime.tryParse(j['last_run_at'] as String? ?? ''));
}
