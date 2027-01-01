/// [words] added to the text that was already there.
String dictatedText(String before, String words) {
  final w = words.trim();
  if (w.isEmpty) return before;
  return before.isEmpty || before.trimRight() != before ? '$before$w' : '$before $w';
}
