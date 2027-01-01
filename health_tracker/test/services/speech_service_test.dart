import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/dictation/domain/dictated_text.dart';
import 'package:health_tracker/services/android/speech_service.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text_platform_interface/speech_to_text_platform_interface.dart';

/// The phone's side of the plugin.
final class _Phone extends SpeechToTextPlatform {
  bool allowed = true;
  bool starts = true;
  SpeechListenOptions? options;
  List<String> asked = [];
  int cancels = 0;

  void words(String w, {bool last = false}) => onTextRecognition!(
    jsonEncode({
      'alternates': [
        {'recognizedWords': w, 'confidence': 0.9},
      ],
      'resultType': last ? 2 : 0,
    }),
  );
  void error(String e) => onError!(jsonEncode({'errorMsg': e, 'permanent': true}));

  @override
  Future<bool> initialize({debugLogging = false, List<SpeechConfigOption>? options}) async {
    asked = [for (final o in options!) o.name];
    return allowed;
  }

  @override
  Future<bool> listen({
    String? localeId,
    partialResults = true,
    onDevice = false,
    int listenMode = 0,
    sampleRate = 0,
    SpeechListenOptions? options,
  }) async {
    this.options = options;
    if (starts) onStatus!('listening');
    return starts;
  }

  @override
  Future<void> stop() async => onStatus!('notListening');
  @override
  Future<void> cancel() async => cancels++;
}

void main() {
  late _Phone phone;
  late SpeechService service;
  late List<String> heard;
  late List<Object?> ends;
  setUp(() {
    SpeechToTextPlatform.instance = phone = _Phone();
    service = SpeechService(SpeechToText.withMethodChannel());
    heard = [];
    ends = [];
  });
  Future<void> listen() => service.listen(locale: 'de-AT', onWords: heard.add, onEnd: ends.add);
  Matcher fails(ErrorCode c) => throwsA(isA<SpeechException>().having((e) => e.code, 'code', c));

  test('passes the language on, asks for no Bluetooth, and delivers the last words after a stop', () {
    fakeAsync((a) {
      listen();
      a.flushMicrotasks();
      expect(phone.options!.localeId, 'de-AT');
      expect(phone.asked, ['noBluetooth']);
      phone.words('zwei');
      service.stop();
      a.flushMicrotasks();
      phone.words('zwei Eier', last: true);
      a.elapse(const Duration(seconds: 10));
      expect(heard, ['zwei', 'zwei Eier']);
      expect(ends, [null], reason: 'told once');
    });
  });

  test('a cancelled session stays silent', () {
    fakeAsync((a) {
      listen();
      a.flushMicrotasks();
      service.cancel();
      a.flushMicrotasks();
      phone.words('spät');
      a.elapse(const Duration(seconds: 10));
      expect(heard, isEmpty);
      expect(ends, isEmpty);
    });
  });

  test('a pause ends it', () {
    fakeAsync((a) {
      listen();
      a.flushMicrotasks();
      phone.words('zwei');
      a.elapse(const Duration(seconds: 6));
      expect(ends, [null]);
    });
  });

  test('no permission', () {
    phone.allowed = false;
    expect(listen(), fails(ErrorCode.micDenied));
  });

  test('a phone that does not start', () {
    fakeAsync((a) {
      phone.starts = false;
      expect(listen(), fails(ErrorCode.speechFailed));
      a.elapse(const Duration(seconds: 6));
    });
  });

  test('errors: silence is none, an unknown language is named', () {
    fakeAsync((a) {
      for (final (msg, code) in [
        ('error_no_match', null),
        ('error_language_unavailable', ErrorCode.speechLanguage),
        ('error_network', ErrorCode.speechOffline),
        ('error_busy', ErrorCode.speechFailed),
      ]) {
        ends.clear();
        listen();
        a.flushMicrotasks();
        phone.error(msg);
        a.flushMicrotasks();
        expect((ends.single as SpeechException?)?.code, code, reason: msg);
        service.cancel();
        a.flushMicrotasks();
      }
    });
  });

  test('dictated words are separated from the text before', () {
    expect(dictatedText('', ' two eggs '), 'two eggs');
    expect(dictatedText('Lunch:', 'two eggs'), 'Lunch: two eggs');
    expect(dictatedText('Lunch:\n', 'two eggs'), 'Lunch:\ntwo eggs');
    expect(dictatedText('Lunch', ''), 'Lunch');
  });
}
