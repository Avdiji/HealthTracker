import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/dictation/domain/dictated_text.dart';
import '../../core/dictation/domain/speech_recognizer.dart';
import '../../utils/exceptions/app_exception.dart';

/// The speech recognition of the phone (F-AI-15). Which service that is, and whether it works offline, is up to the
/// phone; mostly it is Google's. Asks for the microphone permission at the first use.
final class SpeechService implements SpeechRecognizer {
  SpeechService([SpeechToText? plugin]) : _speech = plugin ?? SpeechToText();
  final SpeechToText _speech;

  /// A pause this long ends the dictation.
  static const _pause = Duration(seconds: 4);

  /// For holding the microphone. Many phones stop earlier by themselves.
  static const _patientPause = Duration(minutes: 1);
  static const _startTimeout = Duration(seconds: 5);

  void Function(Object? error)? _onEnd;
  Completer<void>? _started;
  bool _patient = false;
  Future<void>? _stopping;

  @override
  Future<void> listen({
    required String locale,
    required void Function(String words) onWords,
    required void Function(Object? error) onEnd,
    bool patient = false,
  }) async {
    _onEnd = null;
    _patient = patient;
    final started = _started = Completer<void>();
    final bool allowed;
    try {
      // Without noBluetooth the plugin also asks for access to nearby devices.
      allowed = await _speech.initialize(
        onStatus: _onStatus,
        onError: _onError,
        options: [SpeechToText.androidNoBluetooth],
      );
    } on PlatformException catch (e) {
      throw SpeechException('No speech recognition: ${e.code}', code: ErrorCode.speechUnavailable);
    }
    // Cancelled while the permission dialog was open.
    if (!identical(started, _started)) return;
    if (!allowed) throw const SpeechException('No microphone permission', code: ErrorCode.micDenied);
    // A stop that is still running would end the new session too.
    await _stopping;
    if (!identical(started, _started)) return;
    if (_speech.isListening) await _speech.cancel();
    if (!identical(started, _started)) return;
    _onEnd = onEnd;
    final startedPatient = _patient;
    final phrases = SpokenPhrases();
    try {
      await _speech.listen(
        onResult: (r) {
          if (!identical(started, _started)) return;
          onWords(phrases.add(r.recognizedWords, settled: r.hasConfidenceRating));
          if (r.finalResult && _onEnd != null) {
            _stopping = _speech.stop();
            _end();
          }
        },
        // `SpeechToText.locales()` is not asked first: on some phones it never answers. A missing language is an error.
        listenOptions: SpeechListenOptions(
          localeId: locale,
          listenMode: ListenMode.dictation,
          pauseFor: startedPatient ? _patientPause : _pause,
        ),
      );
      // The plugin does not tell when the phone refuses to listen.
      await started.future.timeout(_startTimeout);
      if (identical(started, _started) && _patient != startedPatient) setPatient(_patient);
    } on ListenFailedException catch (e) {
      _onEnd = null;
      throw SpeechException('Listening failed: ${e.message}', code: ErrorCode.speechFailed);
    } on TimeoutException {
      _onEnd = null;
      unawaited(_speech.cancel());
      throw const SpeechException('Listening did not start', code: ErrorCode.speechFailed);
    }
  }

  @override
  void setPatient(bool patient) {
    _patient = patient;
    // Otherwise [listen] does it once the phone listens.
    if (_speech.isListening) _speech.changePauseFor(patient ? _patientPause : _pause);
  }

  @override
  Future<void> stop() async {
    if (_started?.isCompleted ?? true) {
      await _speech.stop();
    } else {
      await cancel(); // not listening yet, so there are no last words
    }
  }

  @override
  Future<void> cancel() async {
    final started = _started;
    _started = null;
    _onEnd = null;
    if (started != null && !started.isCompleted) started.complete();
    await _speech.cancel();
  }

  void _end([Object? error]) {
    final end = _onEnd;
    _onEnd = null;
    end?.call(error);
  }

  void _onStatus(String status) {
    if (status == SpeechToText.listeningStatus) {
      if (!(_started?.isCompleted ?? true)) _started!.complete();
    } else if (status == SpeechToText.doneStatus || (status == SpeechToText.notListeningStatus && !_patient)) {
      if (_started?.isCompleted ?? false) _end();
    }
  }

  void _onError(SpeechRecognitionError e) {
    if (!(_started?.isCompleted ?? true)) _started!.complete();
    _end(errorOf(e.errorMsg));
  }

  /// Null when it is no problem: nothing was said.
  static SpeechException? errorOf(String error) {
    final code = switch (error) {
      'error_no_match' || 'error_speech_timeout' => null,
      'error_permission' => ErrorCode.micDenied,
      'error_language_not_supported' || 'error_language_unavailable' => ErrorCode.speechLanguage,
      'error_network' ||
      'error_network_timeout' ||
      'error_server' ||
      'error_server_disconnected' => ErrorCode.speechOffline,
      _ => ErrorCode.speechFailed,
    };
    return code == null ? null : SpeechException('Speech recognition: $error', code: code);
  }
}

final speechRecognizerProvider = Provider<SpeechRecognizer>((ref) => SpeechService());
