/// Existing records the AI may propose to change or delete. The user's Saved list is deliberately not one of them.
enum RecordType {
  foodEntry('food_entry', 'food entry', 'food entries'),
  activity('activity', 'activity', 'activities'),
  exercise('exercise', 'exercise', 'exercises'),
  workout('workout', 'workout', 'workouts'),
  session('session', 'logged workout', 'logged workouts'),
  bodyEntry('body_entry', 'body entry', 'body entries');

  const RecordType(this.id, this.label, this.plural);

  /// Name in tool calls and payloads.
  final String id;
  final String label;
  final String plural;

  static RecordType? byId(Object? id) => values.where((t) => t.id == id).firstOrNull;
}
