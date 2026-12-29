import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/domain/commit_result.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/domain/proposal_payloads.dart';
import 'package:health_tracker/core/assistant/data/tools/system_tools.dart';
import 'package:health_tracker/core/imports/data/parsers/csv_util.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/settings/domain/app_language.dart';
import 'package:health_tracker/core/settings/domain/app_settings_entity.dart';
import 'package:health_tracker/l10n/date_fmt.dart';
import 'package:health_tracker/l10n/l10n.dart';
import 'package:health_tracker/l10n/labels.dart';
import 'package:health_tracker/l10n/proposal_text.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';
import 'package:health_tracker/utils/exceptions/exception_mapper.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';
import 'package:health_tracker/utils/extensions/num_ext.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(initializeDateFormatting);
  tearDown(() => L10n.use(const Locale('en')));

  void german() => L10n.use(const Locale('de'));

  test('dates', () {
    final a = DateTime(2026, 12, 14), b = DateTime(2026, 12, 20), c = DateTime(2027, 1, 3);
    expect([DateFmt.dayLong(a), DateFmt.full(a), DateFmt.range(a, b)], ['Mon, 14 Dec', '14/12/2026', '14 – 20 Dec']);
    expect(DateFmt.weekdayLetters.join(), 'MTWTFSS');
    german();
    expect([DateFmt.dayLong(a), DateFmt.full(a), DateFmt.range(a, b)], ['Mo, 14. Dez', '14.12.2026', '14. – 20. Dez']);
    expect(DateFmt.range(b, c), '20. Dez – 3. Jan');
    expect(DateFmt.month(DateTime(2026, 3)), 'März');
    expect(DateFmt.weekdayLetters.join(), 'MDMDFSS');
    expect(
      [
        for (final d in [0, 1, 5]) DateFmt.relativeDays(Days.today.addDays(-d)),
      ],
      ['heute', 'gestern', 'vor 5 Tagen'],
    );
  });

  test('dates, numbers and counts in French, Spanish and Italian', () {
    final a = DateTime(2026, 12, 14), b = DateTime(2026, 12, 20);
    String serving(double n) =>
        FoodLogEntry(day: a, loggedAt: a, meal: Meal.lunch, name: 'x', servings: n, macros: Macros.zero).amountLabel;
    List<String> all(String code) {
      L10n.use(Locale(code));
      return [
        DateFmt.dayLong(a),
        DateFmt.range(a, b),
        DateFmt.month(a),
        DateFmt.relativeDays(Days.today.addDays(-5)),
        2350.grouped.replaceAll(RegExp(r'\s'), ' '),
        107.5.trim,
        l10n.setsCount(0),
        l10n.setsCount(1),
        l10n.setsCount(2),
        serving(1.5),
      ];
    }

    expect(all('fr'), [
      ...['lun. 14 déc.', '14 – 20 déc.', 'Décembre', 'il y a 5 jours', '2 350', '107,5'],
      ...['0 série', '1 série', '2 séries', '1,5 portion'],
    ]);
    expect(all('es'), [
      ...['lun, 14 dic', '14 – 20 dic', 'Diciembre', 'hace 5 días', '2.350', '107,5'],
      ...['0 series', '1 serie', '2 series', '1,5 raciones'],
    ]);
    expect(all('it'), [
      ...['lun 14 dic', '14 – 20 dic', 'Dicembre', '5 giorni fa', '2.350', '107,5'],
      ...['0 serie', '1 serie', '2 serie', '1,5 porzioni'],
    ]);
    L10n.use(const Locale('en'));
    expect([serving(1), serving(1.5)], ['1 serving', '1.5 servings']);
  });

  test('numbers: shown in the language, stored and sent the same everywhere', () {
    String all() => '${2350.grouped} ${107.5.trim} ${105.0.trim} ${76.0.fixed()} ${(-0.5).signed(1)}';
    expect(all(), '2,350 107.5 105 76.0 −0.5');
    german();
    expect(all(), '2.350 107,5 105 76,0 −0,5');
    expect(107.5.plain, '107.5');
    expect(DateTime(2026, 1, 1, 7, 5).hhmm, '07:05');
  });

  test('typed numbers', () {
    expect([parseNum('2\u202f350', whole: true), parseNum('2 350,5')], [2350, 2350.5]);
    expect([parseNum('82,4'), parseNum('82.4'), parseNum('x')], [82.4, 82.4, null]);
    expect(
      [
        for (final s in ['2.350', '2,350', '2350', '350']) parseNum(s, whole: true),
      ],
      [2350, 2350, 2350, 350],
    );
  });

  test('every error has a text in every language, with its details', () {
    for (final l in AppLanguage.values) {
      L10n.use(Locale(l.name));
      for (final code in ErrorCode.values) {
        final text = ExceptionMapper.message(AiException('technical', code: code, args: const ['Xyz', 'why']));
        expect(text, isNotEmpty);
        expect(text, isNot(contains('technical')), reason: '$code');
        expect(text, isNot(contains('{')), reason: '$code');
      }
    }
    german();
    expect(
      ExceptionMapper.message(const AuthException('no', code: ErrorCode.keyRejected, args: ['Claude'])),
      'Claude hat den API-Schlüssel nicht akzeptiert.',
    );
    expect(
      ExceptionMapper.message(const AiException('', code: ErrorCode.refused, args: ['Mistral', ''])),
      'Mistral hat die Anfrage abgewiesen.',
    );
  });

  test('settings remember the language; missing or unknown ones follow the phone', () {
    const s = AppSettings();
    expect(s.language, isNull);
    expect(AppSettings.fromJson(s.toJson()).language, isNull);
    expect(AppSettings.fromJson(s.withLanguage(AppLanguage.de).toJson()).language, AppLanguage.de);
    expect(AppSettings.fromJson({...s.toJson(), 'language': 'xx'}).language, isNull);
    expect(s.withLanguage(AppLanguage.de).copyWith(onboarded: true).language, AppLanguage.de);
    expect(s.withLanguage(AppLanguage.de).withLanguage(null).language, isNull);
  });

  test('proposals are described in the language; the AI keeps English', () {
    final (kind, payload) = (
      ProposalKind.mealLog,
      <String, dynamic>{
        'day': '2026-12-28',
        'meal': 'lunch',
        'dishes': [
          {'name': 'Pasta · scharf', 'kcal': 1640, 'protein_g': 30, 'carbs_g': 80, 'fat_g': 12},
          {'name': 'Salat', 'kcal': 120, 'protein_g': 2, 'carbs_g': 6, 'fat_g': 8},
        ],
      },
    );
    german();
    expect(describeProposal(kind, payload), ('Mittagessen · Pasta · scharf +1', 'Mahlzeit · 2 Gerichte · 1.760 kcal'));
    expect(ProposalPayloads.describe(kind, payload).$1, startsWith('Lunch'));
    expect(
      commitMessage(const CommitResult(ProposalKind.mealLog, count: 2, meal: Meal.snack, savedForLater: 1)),
      '2 Gerichte zu den Snacks hinzugefügt, 1 für später gespeichert',
    );
  });

  test('changes and deletions are described in the language', () {
    german();
    final item = <String, dynamic>{
      'type': 'food_entry',
      'id': 1,
      'label': 'Pasta',
      'detail': 'Lunch',
      'effect': '',
      'before': {'day': '2026-12-28', 'meal': 'lunch', 'kcal': 1350, 'grams': 107.5},
      'set': {'meal': 'dinner', 'grams': 200},
    };
    expect(
      describeProposal(ProposalKind.edit, {
        'items': [item],
      }).$1,
      'Pasta ändern',
    );
    expect(recordDetail(item), 'Mo, 28. Dez · Mittagessen · 1.350 kcal');
    expect(describeChanges(item), [
      (label: 'Mahlzeit', before: 'Mittagessen', after: 'Abendessen'),
      (label: 'Menge (g)', before: '107,5', after: '200'),
    ]);
    final squat = <String, dynamic>{
      'type': 'exercise',
      'id': 1,
      'label': 'Squat',
      'detail': '',
      'effect': 'Also deletes …',
      'before': {'logged_sets': 3, 'logged_in': 1, 'used_in': 2},
    };
    expect(
      recordEffect(squat),
      'Löscht auch 3 Sätze aus 1 Workout in deinem Verlauf. Sie wird aus 2 gespeicherten Workouts entfernt.',
    );
  });

  test('mistakes in imported files are explained in the language of the app', () {
    String error(ProposalKind kind, Map<String, dynamic> payload) {
      try {
        ProposalPayloads.normalize(kind, payload);
      } on AppException catch (e) {
        return ExceptionMapper.message(e);
      }
      return 'accepted';
    }

    final noKcal = {
      'meal': 'lunch',
      'dishes': [
        {'name': 'Pasta'},
      ],
    };
    expect(error(ProposalKind.mealLog, noKcal), startsWith('“dishes[0].kcal” is missing.'));
    german();
    expect(error(ProposalKind.mealLog, noKcal), startsWith('„dishes[0].kcal“ fehlt.'));
    expect(
      error(ProposalKind.mealLog, {'meal': 'brunch'}),
      startsWith('„meal“ muss einer dieser Werte sein: breakfast'),
    );
    expect(error(ProposalKind.exercises, {'exercises': <Object>[]}), '„exercises“ darf nicht leer sein.');
    expect(error(ProposalKind.intakeTargets, {'kcal': 'viel'}), '„kcal“ muss eine Zahl sein.');
    expect(ExceptionMapper.message(const ValidationException('technical')), isNot(contains('technical')));
  });

  test('the AI is told the language of the app', () {
    expect(assistantInstructions(DateTime(2026), language: AppLanguage.de), contains('Answer in German'));
    expect(assistantInstructions(DateTime(2026)), contains('Answer in English'));
  });

  test('CSV files with German headers and month names are read in any language', () {
    final t = CsvTable.parse('Übung;Hüfte;Datum\nBankdrücken;98,5;7. März 2026, 18:05\nx;1;7 Dec 2026, 08:00\n');
    expect(t.header, ['ubung', 'hufte', 'datum']);
    expect([for (final r in t.rows) CsvTable.date(r, 2)], [DateTime(2026, 3, 7, 18, 5), DateTime(2026, 12, 7, 8)]);
    expect(CsvTable.parse('Séance;Año\nx;1\n').header, ['seance', 'ano']);
    expect(
      [
        for (final s in [
          ...['1er juin 2026', '7 juil. 2026 à 18:05', '7 août 2026', '7 févr. 2026'],
          ...['7 de diciembre de 2026', '7 ene 2026', '7 sept 2026', '7 luglio 2026', '7 set 2026', '7 xyz 2026'],
        ])
          CsvTable.date([s], 0),
      ],
      [
        ...[DateTime(2026, 6), DateTime(2026, 7, 7, 18, 5), DateTime(2026, 8, 7), DateTime(2026, 2, 7)],
        ...[DateTime(2026, 12, 7), DateTime(2026, 1, 7), DateTime(2026, 9, 7), DateTime(2026, 7, 7)],
        ...[DateTime(2026, 9, 7), null],
      ],
    );
  });
}
