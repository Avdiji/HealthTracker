import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../services/android/speech_service.dart';
import '../../../utils/exceptions/app_exception.dart';
import '../domain/dictated_text.dart';

final class DictationState {
  const DictationState({this.listening = false, this.text, this.error});
  final bool listening;

  /// The whole text of the field after the last dictated words; null before there are any.
  final String? text;
  final Object? error;
}

/// Dictation into one text field (F-AI-15). The words appear behind the text that was there. Nothing is sent: the user
/// reads and corrects the text first. A tap listens until a pause, holding listens until the release. Typing, clearing or sending the text ends the dictation.
class DictationNotifier extends Notifier<DictationState> {
  DictationNotifier(this.field);
  final TextEditingController field;

  /// Counts up with every start and end, so late answers of an old session are recognised.
  int _session = 0;
  bool _open = false;
  String _before = '';
  String _written = '';

  /// The finger is on the microphone: when the phone stops listening by itself, it starts again.
  bool _held = false;
  bool _wasListening = false;

  /// Starts in a row that ended at once without a word.
  int _misses = 0;
  static const _maxMisses = 3;
  static const _missedWithin = Duration(seconds: 1);
  static const _retryAfter = Duration(milliseconds: 300);

  @override
  DictationState build() {
    // Kept, because `ref` can't be used in onDispose.
    final recognizer = ref.watch(speechRecognizerProvider);
    field.addListener(_onField);
    ref.onDispose(() {
      field.removeListener(_onField);
      if (_open) recognizer.cancel();
      _open = false;
      _session++;
    });
    return const DictationState();
  }

  Future<void> toggle() => state.listening ? stop() : start();

  Future<void> start() {
    _held = false;
    return _listen();
  }

  /// Listens until [release], also through pauses.
  Future<void> hold() async {
    _wasListening = state.listening;
    _held = true;
    _misses = 0;
    if (!_wasListening) return _listen();
    ref.read(speechRecognizerProvider).setPatient(true);
  }

  /// The finger is lifted. After a [short] press it was meant as a tap.
  Future<void> release({bool short = false}) async {
    if (!_held) return;
    _held = false;
    if (!short || _wasListening) return stop();
    ref.read(speechRecognizerProvider).setPatient(false);
  }

  Future<void> _listen() async {
    final held = _held;
    final since = DateTime.now();
    var heard = false;
    final session = ++_session;
    bool current() => ref.mounted && _open && session == _session;
    _before = _written = field.text;
    _open = true;
    state = DictationState(listening: true, text: state.text);
    try {
      await ref
          .read(speechRecognizerProvider)
          .listen(
            locale: L10n.speechLocale(WidgetsBinding.instance.platformDispatcher.locales),
            onWords: (words) {
              if (!current()) return;
              heard |= words.isNotEmpty;
              _write(dictatedText(_before, words));
            },
            patient: held,
            onEnd: (error) {
              if (!current()) return;
              if (!_held) {
                state = DictationState(error: error);
              } else {
                _again(session, error, missed: !heard && DateTime.now().difference(since) < _missedWithin);
              }
            },
          );
    } catch (e) {
      if (!current()) return;
      _open = _held = false;
      state = DictationState(error: e);
    }
  }

  /// The phone stopped listening although the microphone is still held.
  Future<void> _again(int session, Object? error, {required bool missed}) async {
    final fatal = error != null && !(error is AppException && error.code == ErrorCode.speechFailed);
    _misses = missed ? _misses + 1 : 0;
    if (fatal || _misses >= _maxMisses) {
      _held = false;
      state = DictationState(
        error: error ?? const SpeechException('Listening keeps ending', code: ErrorCode.speechFailed),
      );
      return;
    }
    if (missed || error != null) await Future<void>.delayed(_retryAfter);
    if (ref.mounted && _held && session == _session) await _listen();
  }

  /// The last words may still follow.
  Future<void> stop() async {
    _held = false;
    state = const DictationState();
    await ref.read(speechRecognizerProvider).stop();
  }

  /// Ends the dictation without waiting for the last words.
  void cancel() {
    _held = false;
    if (_open) {
      _open = false;
      _session++;
      ref.read(speechRecognizerProvider).cancel();
    }
    if (state.listening || state.error != null) state = const DictationState();
  }

  void _write(String text) {
    // Before the field is set, because that calls [_onField].
    _written = text;
    field.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    state = DictationState(listening: state.listening, text: text);
  }

  void _onField() {
    if (field.text == _written) return;
    _written = field.text;
    cancel();
  }
}

final dictationProvider = NotifierProvider.autoDispose.family<DictationNotifier, DictationState, TextEditingController>(
  DictationNotifier.new,
);
