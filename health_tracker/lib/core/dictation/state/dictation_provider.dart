import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../services/android/speech_service.dart';
import '../domain/dictated_text.dart';

final class DictationState {
  const DictationState({this.listening = false, this.text, this.error});
  final bool listening;

  /// The whole text of the field after the last dictated words; null before there are any.
  final String? text;
  final Object? error;
}

/// Dictation into one text field (F-AI-15). The words appear behind the text that was there. Nothing is sent: the user
/// reads and corrects the text first. Typing, clearing or sending the text ends the dictation.
class DictationNotifier extends Notifier<DictationState> {
  DictationNotifier(this.field);
  final TextEditingController field;

  /// Counts up with every start and end, so late answers of an old session are recognised.
  int _session = 0;
  bool _open = false;
  String _before = '';
  String _written = '';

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

  Future<void> start() async {
    final session = ++_session;
    bool current() => ref.mounted && _open && session == _session;
    _before = _written = field.text;
    _open = true;
    state = const DictationState(listening: true);
    try {
      await ref
          .read(speechRecognizerProvider)
          .listen(
            locale: L10n.speechLocale(WidgetsBinding.instance.platformDispatcher.locales),
            onWords: (words) {
              if (current()) _write(dictatedText(_before, words));
            },
            onEnd: (error) {
              if (current()) state = DictationState(error: error);
            },
          );
    } catch (e) {
      if (!current()) return;
      _open = false;
      state = DictationState(error: e);
    }
  }

  /// The last words may still follow.
  Future<void> stop() async {
    state = const DictationState();
    await ref.read(speechRecognizerProvider).stop();
  }

  /// Ends the dictation without waiting for the last words.
  void cancel() {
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
