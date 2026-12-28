enum HandoffKind {
  mealPhoto('meal photo'),
  mealText('meal description'),
  nutritionLabel('nutrition label'),
  import('file import'),
  workout('workout request'),
  targets('intake targets'),
  routine('workout routine');

  const HandoffKind(this.label);
  final String label;
}

/// A task handed to the Claude app with a file and an instruction (F-AI-08).
final class Handoff {
  const Handoff({
    required this.id,
    required this.kind,
    this.filePath,
    required this.instruction,
    required this.createdAt,
  });
  final String id;
  final HandoffKind kind;
  final String? filePath;
  final String instruction;
  final DateTime createdAt;
}
