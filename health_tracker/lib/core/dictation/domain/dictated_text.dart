/// [words] added to the text that was already there.
String dictatedText(String before, String words) {
  final w = words.trim();
  if (w.isEmpty) return before;
  return before.isEmpty || before.trimRight() != before ? '$before$w' : '$before $w';
}

/// Puts the phrases of one session together. Google's recognizer starts with an empty text again after a short pause in
/// speech, and its last result only has the last phrase.
final class SpokenPhrases {
  String _done = '';
  String _phrase = '';
  bool _settled = false;

  /// Takes the next result and returns everything said so far. [settled]: the phone is sure about these words.
  String add(String words, {required bool settled}) {
    final w = words.trim();
    // A new phrase is announced by an empty result or by the space in front of it.
    if (_settled && (w.isEmpty || (words.startsWith(' ') && w != _phrase))) {
      _done = dictatedText(_done, _phrase);
      _phrase = '';
      _settled = false;
    }
    if (w.isNotEmpty) {
      _phrase = w;
      _settled = settled;
    }
    return dictatedText(_done, _phrase);
  }
}
