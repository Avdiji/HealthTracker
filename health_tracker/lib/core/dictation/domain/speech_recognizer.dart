/// Turns speech into text (F-AI-15). One session at a time; a new one replaces the running one.
abstract interface class SpeechRecognizer {
  /// Listens in [locale] ("de-AT"). [onWords] gets everything said so far, each time more or corrected.
  /// [onEnd] is called once when listening is over: after a pause, [stop], or with an error.
  /// The last words may still arrive after it.
  ///
  /// With [patient] a pause should not end it, as far as the phone allows, and [onEnd] comes after the last words, so
  /// that listening can go on right away.
  ///
  /// Throws a `SpeechException` when listening can't start.
  Future<void> listen({
    required String locale,
    required void Function(String words) onWords,
    required void Function(Object? error) onEnd,
    bool patient = false,
  });

  /// Changes `patient` of the running session. Not by listening anew: phones mix up sessions that follow too closely.
  void setPatient(bool patient);

  /// Ends listening and still delivers the last words.
  Future<void> stop();

  /// Ends listening and drops what was not delivered yet.
  Future<void> cancel();
}
