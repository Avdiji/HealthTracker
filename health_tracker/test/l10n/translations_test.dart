import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/settings/domain/app_language.dart';

Map<String, dynamic> _arb(String code) =>
    jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map<String, dynamic>;

/// Texts of the ARB file, without its metadata.
Map<String, String> _texts(String code) => {
  for (final e in _arb(code).entries)
    if (!e.key.startsWith('@')) e.key: e.value as String,
};

/// Placeholders and plural/select variables of a message.
Set<String> _variables(String s) => {
  for (final m in RegExp(r'\{(\w+)(?:\}|\s*,\s*(?:plural|select)\s*,)').allMatches(s)) m[1]!,
};

void main() {
  final en = _texts('en');

  for (final l in AppLanguage.values) {
    test('${l.englishName} has every text, with the same variables', () {
      final other = _texts(l.name);
      expect(en.keys.toSet().difference(other.keys.toSet()), isEmpty, reason: 'missing');
      expect(other.keys.toSet().difference(en.keys.toSet()), isEmpty, reason: 'unknown');
      for (final e in other.entries) {
        expect(e.value.trim(), isNotEmpty, reason: e.key);
        // Single words in plural branches look like variables, so only the declared ones count.
        final declared = ((_arb('en')['@${e.key}'] as Map?)?['placeholders'] as Map? ?? const {}).keys.toSet();
        expect(_variables(e.value).intersection(declared), declared, reason: e.key);
      }
    });
  }

  test('counts keep their number in the singular', () {
    // French uses the singular for 0 as well, so "one{1 série}" would show "1 série" for none.
    for (final l in AppLanguage.values.where((l) => l != AppLanguage.en && l != AppLanguage.de)) {
      for (final e in _texts(l.name).entries) {
        expect(RegExp(r'\bone\{[^{}]*\d').hasMatch(e.value), isFalse, reason: '${l.name}: ${e.key}');
      }
    }
  });

  test('every text is used', () {
    final code = StringBuffer();
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (f.path.endsWith('.dart') && !f.path.endsWith('.g.dart')) code.write(f.readAsStringSync());
    }
    final used = {for (final m in RegExp(r'l10n\s*\.(\w+)').allMatches('$code')) m[1]};
    expect(en.keys.where((k) => !used.contains(k)), isEmpty);
  });

  test('the code contains no fixed texts', () {
    // Not texts: formats, locale codes, file types and widget keys.
    const technical = {'LLLL', 'LLL', 'GB', 'en_US', 'application/json', 'we--'};
    // Units would pass as identifiers. "kcal" is also a field name, so it only counts as a value to show.
    const units = {'g', 'kg', 'km', 'cm', 'lb', 'in', 's', 'kJ', 'KB'};
    final files = [
      File('lib/app.dart'),
      for (final d in ['lib/presentation', 'lib/l10n']) ...Directory(d).listSync(recursive: true).whereType<File>(),
    ].where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'));
    final found = <String>[];
    for (final f in files) {
      for (final (:text, :before) in _literals(f.readAsStringSync())) {
        final t = text.trim();
        // English on purpose: the message for logs next to an ErrorCode. Patterns are no texts either.
        if (technical.contains(t) || RegExp(r'(?:Exception|RegExp)\(\s*r?$').hasMatch(before)) continue;
        final identifier = RegExp(r'^[a-z][a-zA-Z0-9]*(_[a-z0-9]+)*$|^_[a-z0-9_]+$').hasMatch(t);
        final isKey = RegExp(r'\[\s*$').hasMatch(before);
        final shown = RegExp(r'(?:unit|label|title|subtitle|hint|message|name|text): $|Text\($').hasMatch(before);
        if (!RegExp('[A-Za-z]').hasMatch(t)) continue;
        if (!identifier || (units.contains(t) && !isKey) || (shown && !isKey)) found.add('${f.path}: "$text"');
      }
    }
    expect(found, isEmpty);
  });
}

/// Every string literal of [s] without its `${…}` parts and escapes, and the code right before it. Strings inside
/// `${…}` are listed on their own.
List<({String text, String before})> _literals(String s) {
  final out = <({String text, String before})>[];
  var i = 0;
  void literal() {
    final start = i, raw = i > 0 && s[i - 1] == 'r', quote = s.startsWith(s[i] * 3, i) ? s[i] * 3 : s[i];
    final text = StringBuffer();
    i += quote.length;
    while (!s.startsWith(quote, i)) {
      if (!raw && s[i] == r'\') {
        i += 2;
      } else if (!raw && s.startsWith(r'${', i)) {
        i += 2;
        for (var depth = 1; depth > 0;) {
          if (s[i] == "'" || s[i] == '"') {
            literal();
            continue;
          }
          if (s[i] == '{') depth++;
          if (s[i] == '}') depth--;
          i++;
        }
      } else if (!raw && s[i] == r'$') {
        i += RegExp(r'\$\w+').matchAsPrefix(s, i)!.group(0)!.length;
      } else {
        text.write(s[i++]);
      }
    }
    i += quote.length;
    final before = s.substring(start < 60 ? 0 : start - 60, start);
    if (!RegExp(r'(?:^|\n)(?:import|export|part) $').hasMatch(before)) out.add((text: '$text', before: before));
  }

  while (i < s.length) {
    if (s.startsWith('//', i)) {
      final end = s.indexOf('\n', i);
      i = end < 0 ? s.length : end;
    } else if (s[i] == "'" || s[i] == '"') {
      literal();
    } else {
      i++;
    }
  }
  return out;
}
