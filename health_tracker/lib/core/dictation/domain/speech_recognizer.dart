/// Turns speech into text (F-AI-15). One session at a time; a new one replaces the running one.
abstract interface class SpeechRecognizer {
  /// Listens in [locale] ("de-AT"). [onWords] gets everything said so far, each time more or corrected.
  /// [onEnd] is called once when listening is over: after a pause, [stop], or with an error.
  /// The last words may still arrive after it.
  ///
  /// Throws a `SpeechException` when listening can't start.
  Future<void> listen({
    required String locale,
    required void Function(String words) onWords,
    required void Function(Object? error) onEnd,
  });

  /// Ends listening and still delivers the last words.
  Future<void> stop();

  /// Ends listening and drops what was not delivered yet.
  Future<void> cancel();
}
