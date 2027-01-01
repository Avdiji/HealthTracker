import 'package:health_tracker/core/dictation/domain/speech_recognizer.dart';

/// A microphone under control of the test.
final class FakeSpeech implements SpeechRecognizer {
  /// Thrown by the next [listen].
  Object? refuse;
  String? locale;
  void Function(String words)? say;
  void Function(Object? error)? end;
  int stops = 0;
  int cancels = 0;

  @override
  Future<void> listen({
    required String locale,
    required void Function(String words) onWords,
    required void Function(Object? error) onEnd,
  }) async {
    this.locale = locale;
    if (refuse != null) throw refuse!;
    say = onWords;
    end = onEnd;
  }

  @override
  Future<void> stop() async => stops++;
  @override
  Future<void> cancel() async => cancels++;
}
