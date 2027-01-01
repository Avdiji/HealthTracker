// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.g.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get dateDayLong => 'ccc, d. LLL';

  @override
  String get dateDayMonth => 'd. LLL';

  @override
  String get dateFull => 'dd.MM.yyyy';

  @override
  String dateRange(String from, String to) {
    return '$from. – $to';
  }

  @override
  String get dateHint => 'TT.MM.JJJJ';

  @override
  String relativeDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'vor $n Tagen', one: 'gestern', zero: 'heute');
    return '$_temp0';
  }

  @override
  String get back => 'Zurück';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Fertig';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get remove => 'Entfernen';

  @override
  String get discard => 'Verwerfen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get rename => 'Umbenennen';

  @override
  String get change => 'Ändern';

  @override
  String get copy => 'Kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get now => 'jetzt';

  @override
  String get newItem => 'Neu';

  @override
  String get noMatch => 'Kein Treffer.';

  @override
  String get name => 'Name';

  @override
  String get notes => 'Notizen';

  @override
  String get notesOptional => 'Notizen · optional';

  @override
  String get noteOptional => 'Notiz · optional';

  @override
  String get all => 'Alle';

  @override
  String get day => 'Tag';

  @override
  String get week => 'Woche';

  @override
  String get month => 'Monat';

  @override
  String get today => 'Heute';

  @override
  String deleteQuestion(String what) {
    return '$what löschen?';
  }

  @override
  String deleteThing(String what) {
    return '$what löschen';
  }

  @override
  String removeQuestion(String what) {
    return '$what entfernen?';
  }

  @override
  String get notEnoughData => 'Noch nicht genug Daten';

  @override
  String kcalValue(String value) {
    return '$value kcal';
  }

  @override
  String gramsProtein(String grams) {
    return '$grams g Eiweiß';
  }

  @override
  String get unitGramsProtein => 'g Eiweiß';

  @override
  String get perDay => 'pro Tag';

  @override
  String get navToday => 'Heute';

  @override
  String get navTrain => 'Training';

  @override
  String get navFood => 'Essen';

  @override
  String get navMe => 'Ich';

  @override
  String runningNamed(String name) {
    return '$name · läuft';
  }

  @override
  String get resume => 'Fortsetzen';

  @override
  String get resumeArrow => 'Fortsetzen →';

  @override
  String get languageTitle => 'Sprache wählen';

  @override
  String get languageSub => 'Du kannst sie jederzeit unter Ich → Einstellungen ändern.';

  @override
  String get next => 'Weiter';

  @override
  String get startTracking => 'Los geht’s';

  @override
  String get testKeyStart => 'Schlüssel testen & starten';

  @override
  String get aboutYou => 'Über dich';

  @override
  String get aboutYouSub => 'Damit wird dein Kalorienverbrauch geschätzt. Die Angaben bleiben auf diesem Handy.';

  @override
  String get activityGoal => 'Aktivität & Ziel';

  @override
  String get onboardingAiSub =>
      'Optional. Er trägt Mahlzeiten anhand von Fotos ein, liest Dateien und beantwortet Fragen. Jederzeit unter Ich änderbar.';

  @override
  String get yourTargets => 'Deine Tagesziele';

  @override
  String get yourTargetsSub => 'Aus deinem Profil berechnet. Du kannst alles anpassen.';

  @override
  String bmrTimes(String bmr, String factor) {
    return '$bmr Grundumsatz × $factor';
  }

  @override
  String minusForCut(String kcal) {
    return '− $kcal zum Abnehmen';
  }

  @override
  String plusForBulk(String kcal) {
    return '+ $kcal zum Aufbauen';
  }

  @override
  String dailyUnit(String unit) {
    return '$unit pro Tag';
  }

  @override
  String proteinPerKg(String ratio) {
    return 'g Eiweiß · $ratio g / kg';
  }

  @override
  String get carbsOptional => 'Kohlenhydrate · optional';

  @override
  String get carbsTarget => 'Kohlenhydrat-Ziel';

  @override
  String get birthDate => 'Geburtsdatum';

  @override
  String ageShort(String years) {
    return '$years J.';
  }

  @override
  String get sex => 'Geschlecht';

  @override
  String get male => 'Männlich';

  @override
  String get female => 'Weiblich';

  @override
  String get height => 'Größe';

  @override
  String get weight => 'Gewicht';

  @override
  String get dayToDay => 'Im Alltag, ohne Training';

  @override
  String get goal => 'Ziel';

  @override
  String get targetWeight => 'Zielgewicht';

  @override
  String get rate => 'Tempo';

  @override
  String get ratePerWeek => 'Tempo pro Woche';

  @override
  String unitPerWeek(String unit) {
    return '$unit / Woche';
  }

  @override
  String get activitySedentary => 'Überwiegend sitzend';

  @override
  String get activitySedentaryHint => 'Bürojob, wenig Bewegung';

  @override
  String get activityModerate => 'Mäßig aktiv';

  @override
  String get activityModerateHint => 'einen Teil des Tages auf den Beinen';

  @override
  String get activityVery => 'Sehr aktiv';

  @override
  String get activityVeryHint => 'körperliche Arbeit';

  @override
  String get goalCut => 'Abnehmen';

  @override
  String get goalMaintain => 'Halten';

  @override
  String get goalBulk => 'Aufbauen';

  @override
  String goalInline(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {'cut': 'abnehmen', 'maintain': 'halten', 'other': 'aufbauen'});
    return '$_temp0';
  }

  @override
  String get settings => 'Einstellungen';

  @override
  String get language => 'Sprache';

  @override
  String get theme => 'Design';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get auto => 'Auto';

  @override
  String get energy => 'Energie';

  @override
  String get length => 'Länge';

  @override
  String get showFat => 'Fett anzeigen';

  @override
  String get showFatSub => 'Im Ernährungstagebuch und bei den Makros';

  @override
  String appFooter(String app, String version) {
    return '$app $version · alle Daten bleiben auf diesem Handy';
  }

  @override
  String get progress => 'Fortschritt';

  @override
  String get progressSub => 'Übungen, Rekorde, Energie';

  @override
  String get body => 'Körper';

  @override
  String get bodySub => 'Gewicht und Körpermaße';

  @override
  String get dailyTargets => 'Tagesziele';

  @override
  String get notSet => 'nicht festgelegt';

  @override
  String get profile => 'Profil';

  @override
  String get profileSub => 'Zum Schätzen deines Verbrauchs';

  @override
  String get profileWeightSub => 'Als Gewicht zählt dein letzter Eintrag auf der Waage, falls vorhanden.';

  @override
  String get askAi => 'KI fragen';

  @override
  String get askAiArrow => 'KI fragen →';

  @override
  String get askAiSub => 'Fragen und Änderungen zu deinen Daten';

  @override
  String get fromAi => 'Von der KI';

  @override
  String get fromAiInline => 'von der KI';

  @override
  String get nothingWaiting => 'Nichts offen';

  @override
  String waitingForReview(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Vorschläge zu prüfen',
      one: '1 Vorschlag zu prüfen',
    );
    return '$_temp0';
  }

  @override
  String get aiAssistant => 'KI-Assistent';

  @override
  String get optionalOff => 'Optional · aus';

  @override
  String get setUp => 'Einrichten';

  @override
  String get backupImport => 'Backup & Import';

  @override
  String get backupImportSub => 'JSON-Export, CSV- und Datei-Import';

  @override
  String get settingsSub => 'Sprache, Einheiten, Design';

  @override
  String get saveTargets => 'Ziele speichern';

  @override
  String suggestedKcal(String kcal) {
    return 'empfohlen $kcal';
  }

  @override
  String get carbs => 'Kohlenhydrate';

  @override
  String get carbsShort => 'Carbs';

  @override
  String get protein => 'Eiweiß';

  @override
  String get fat => 'Fett';

  @override
  String get fatOptional => 'Fett · optional';

  @override
  String get suggestionFromProfile => 'Vorschlag aus deinem Profil';

  @override
  String suggestionLine(String bmr, String tdee, String energy, String protein) {
    return 'Grundumsatz $bmr · Gesamtumsatz $tdee → $energy, $protein g Eiweiß.';
  }

  @override
  String suggestionLineGoal(String bmr, String tdee, String adjustment, String energy, String protein) {
    return 'Grundumsatz $bmr · Gesamtumsatz $tdee · $adjustment für dein Ziel → $energy, $protein g Eiweiß.';
  }

  @override
  String get useSuggestion => 'Vorschlag übernehmen';

  @override
  String get suggestTargetsForMe => 'Schlag mir Tagesziele vor';

  @override
  String get onTargetHint => '„Im Ziel“ heißt: höchstens ±10 % vom kcal-Ziel entfernt.';

  @override
  String get nothingSavedUntil => 'Nichts wird gespeichert, bevor du zustimmst.';

  @override
  String get nothingWaitingDot => 'Nichts offen.';

  @override
  String get recent => 'Zuletzt';

  @override
  String get review => 'Prüfen';

  @override
  String get approved => 'angenommen';

  @override
  String get rejected => 'abgelehnt';

  @override
  String get cantBeUndone => 'Das lässt sich nicht rückgängig machen.';

  @override
  String get reject => 'Ablehnen';

  @override
  String get approve => 'Annehmen';

  @override
  String get dishesHint =>
      'Jedes Gericht wird ein eigener Eintrag. Tippe es an, um es zu ändern, oder auf den Punkt, um es wegzulassen.';

  @override
  String get alreadyInLibrary => 'schon vorhanden';

  @override
  String get newExerciseInline => 'neue Übung';

  @override
  String get dailyKcal => 'kcal pro Tag';

  @override
  String get workoutName => 'Name des Workouts';

  @override
  String get changeAmount => 'Menge ändern · Werte passen sich an';

  @override
  String get changeEnergy => 'Energie ändern';

  @override
  String get changeProtein => 'Eiweiß ändern';

  @override
  String get saveForLater => 'Für später speichern';

  @override
  String recordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Einträge', one: '1 Eintrag');
    return '$_temp0';
  }

  @override
  String get kindMeal => 'Mahlzeit';

  @override
  String get kindExercises => 'Übungen';

  @override
  String get kindWorkout => 'Workout';

  @override
  String get kindWorkoutLog => 'Trainingsprotokoll';

  @override
  String get kindBody => 'Körper';

  @override
  String get kindTargets => 'Ziele';

  @override
  String get kindEdit => 'Änderung';

  @override
  String get kindDelete => 'Löschung';

  @override
  String dishesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Gerichte', one: '1 Gericht');
    return '$_temp0';
  }

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Übungen', one: '1 Übung');
    return '$_temp0';
  }

  @override
  String workoutsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Workouts', one: '1 Workout');
    return '$_temp0';
  }

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Sätze', one: '1 Satz');
    return '$_temp0';
  }

  @override
  String entriesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Einträge', one: '1 Eintrag');
    return '$_temp0';
  }

  @override
  String rowsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Datensätze', one: '1 Datensatz');
    return '$_temp0';
  }

  @override
  String servingsCount(int n, String value) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$value Portionen', one: '$value Portion');
    return '$_temp0';
  }

  @override
  String get bodyMeasurements => 'Körpermaße';

  @override
  String weightValue(String weight) {
    return 'Gewicht $weight';
  }

  @override
  String targetsValue(String energy) {
    return 'Ziele $energy';
  }

  @override
  String changeThing(String what) {
    return '$what ändern';
  }

  @override
  String recordKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'foodEntry': 'Essenseintrag',
      'activity': 'Aktivität',
      'exercise': 'Übung',
      'workout': 'Workout',
      'session': 'Absolviertes Workout',
      'other': 'Körpereintrag',
    });
    return '$_temp0';
  }

  @override
  String recordKindCount(String type, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Essenseinträge', one: '1 Essenseintrag');
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Aktivitäten', one: '1 Aktivität');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Übungen', one: '1 Übung');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Workouts', one: '1 Workout');
    String _temp4 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n absolvierte Workouts',
      one: '1 absolviertes Workout',
    );
    String _temp5 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Körpereinträge', one: '1 Körpereintrag');
    String _temp6 = intl.Intl.selectLogic(type, {
      'foodEntry': '$_temp0',
      'activity': '$_temp1',
      'exercise': '$_temp2',
      'workout': '$_temp3',
      'session': '$_temp4',
      'other': '$_temp5',
    });
    return '$_temp6';
  }

  @override
  String bodyOn(String date) {
    return 'Körper · $date';
  }

  @override
  String effectSets(String sets, String workouts) {
    return 'Löscht auch $sets aus $workouts in deinem Verlauf.';
  }

  @override
  String effectWorkouts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sie wird aus $n gespeicherten Workouts entfernt.',
      one: 'Sie wird aus 1 gespeicherten Workout entfernt.',
    );
    return '$_temp0';
  }

  @override
  String get fieldTime => 'Uhrzeit';

  @override
  String get fieldMeal => 'Mahlzeit';

  @override
  String get fieldAmountG => 'Menge (g)';

  @override
  String get fieldEnergyKcal => 'Energie (kcal)';

  @override
  String get fieldProteinG => 'Eiweiß (g)';

  @override
  String get fieldCarbsG => 'Kohlenhydrate (g)';

  @override
  String get fieldFatG => 'Fett (g)';

  @override
  String get fieldNote => 'Notiz';

  @override
  String get fieldMuscles => 'Muskeln';

  @override
  String get fieldStart => 'Beginn';

  @override
  String get fieldBurnedKcal => 'Verbrannt (kcal)';

  @override
  String fieldWithUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String commitExercises(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Übungen hinzugefügt',
      one: '1 Übung hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String commitWorkout(String name) {
    return 'Workout $name gespeichert';
  }

  @override
  String commitSessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Workouts gespeichert',
      one: '1 Workout gespeichert',
    );
    return '$_temp0';
  }

  @override
  String commitBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Körpereinträge gespeichert',
      one: '1 Körpereintrag gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get commitTargets => 'Ziele aktualisiert';

  @override
  String commitMeal(int n, String toMeal) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Gerichte $toMeal hinzugefügt',
      one: '1 Gericht $toMeal hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String commitKept(String text, int n) {
    return '$text, $n für später gespeichert';
  }

  @override
  String commitChanged(String what) {
    return '$what geändert';
  }

  @override
  String commitDeleted(String what) {
    return '$what gelöscht';
  }

  @override
  String get mealBreakfast => 'Frühstück';

  @override
  String get mealLunch => 'Mittagessen';

  @override
  String get mealDinner => 'Abendessen';

  @override
  String get mealSnack => 'Snack';

  @override
  String mealTabs(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Frühstück',
      'lunch': 'Mittag',
      'dinner': 'Abend',
      'other': 'Snack',
    });
    return '$_temp0';
  }

  @override
  String toMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'zum Frühstück',
      'lunch': 'zum Mittagessen',
      'dinner': 'zum Abendessen',
      'other': 'zu den Snacks',
    });
    return '$_temp0';
  }

  @override
  String addToMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Zum Frühstück hinzufügen',
      'lunch': 'Zum Mittagessen hinzufügen',
      'dinner': 'Zum Abendessen hinzufügen',
      'other': 'Zu den Snacks hinzufügen',
    });
    return '$_temp0';
  }

  @override
  String addToMealShort(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Zum Frühstück',
      'lunch': 'Zum Mittagessen',
      'dinner': 'Zum Abendessen',
      'other': 'Zu den Snacks',
    });
    return '$_temp0';
  }

  @override
  String forMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'für das Frühstück',
      'lunch': 'für das Mittagessen',
      'dinner': 'für das Abendessen',
      'other': 'für die Snacks',
    });
    return '$_temp0';
  }

  @override
  String macroProtein(String grams) {
    return 'E $grams';
  }

  @override
  String macroCarbs(String grams) {
    return 'KH $grams';
  }

  @override
  String macroFat(String grams) {
    return 'F $grams';
  }

  @override
  String get activity => 'Aktivität';

  @override
  String get activityInline => 'Aktivität';

  @override
  String get clear => 'Leeren';

  @override
  String get storedOnPhone => 'Nur auf diesem Handy gespeichert.';

  @override
  String get noRequests => 'Noch keine Anfragen.';

  @override
  String get toolRead => 'gelesen';

  @override
  String get toolProposal => 'Vorschlag';

  @override
  String get toolRequest => 'Anfrage';

  @override
  String get errorTag => 'Fehler';

  @override
  String tokensUsed(String input, String output) {
    return '$input Tokens gesendet, $output empfangen';
  }

  @override
  String get aiActivity => 'Aktivität';

  @override
  String get noAi => 'Keine KI';

  @override
  String get noAiHint => 'Alles andere funktioniert auch ohne';

  @override
  String get ollamaHint => 'Dein eigener Server zu Hause oder ollama.com';

  @override
  String get ownKeyHint => 'Mit deinem eigenen API-Schlüssel';

  @override
  String get serverAddress => 'Serveradresse';

  @override
  String providerApiKey(String provider) {
    return '$provider-API-Schlüssel';
  }

  @override
  String get apiKeyOllama => 'API-Schlüssel · nur für ollama.com';

  @override
  String get createKey => 'Schlüssel erstellen →';

  @override
  String aiCostNote(String provider) {
    return 'Du bezahlst $provider nach Verbrauch; ein $provider-Abo deckt die API-Nutzung nicht ab. Bei einer Anfrage gehen deine Frage, Fotos und die nötigen Daten direkt an $provider. Der Schlüssel bleibt auf diesem Handy und ist nie Teil eines Backups.';
  }

  @override
  String get aiServerNote =>
      'Eine einfache http-Adresse ist nicht verschlüsselt, nutze sie also nur in deinem Heimnetz. Bei einer Anfrage gehen deine Frage, Fotos und die nötigen Daten direkt an diesen Server. Der Schlüssel bleibt auf diesem Handy und ist nie Teil eines Backups.';

  @override
  String get testConnect => 'Testen & verbinden';

  @override
  String get chooseAi => 'Wähle deine KI';

  @override
  String get chooseAiSub =>
      'Sie kann Mahlzeiten anhand von Fotos eintragen, Dateien lesen, Fragen beantworten und Änderungen vorschlagen.';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get chooseGallery => 'Aus der Galerie wählen';

  @override
  String get chooseFile => 'Datei wählen';

  @override
  String get askExample1 => 'Wie viel Eiweiß habe ich diese Woche im Schnitt gegessen?';

  @override
  String get askExample2 => 'Das Mittagessen gestern war nur die halbe Portion';

  @override
  String get askExample3 => 'Bei welcher Übung komme ich nicht weiter?';

  @override
  String get addPhotoFile => 'Foto oder Datei hinzufügen';

  @override
  String get fileKinds => 'PDF, Webseite, CSV, Text oder Bild';

  @override
  String get photo => 'Foto';

  @override
  String get photoOptional => 'Foto · optional';

  @override
  String get questionOrChange => 'Frage oder Änderung';

  @override
  String get whatToKnow => 'Was möchtest du wissen?';

  @override
  String get changesPrepared =>
      'Änderungen werden nur vorbereitet. Du prüfst jede einzelne, bevor sie gespeichert wird.';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get you => 'Du';

  @override
  String get thinking => 'Denkt nach …';

  @override
  String get preparingProposal => 'Bereitet einen Vorschlag vor …';

  @override
  String get readingData => 'Liest deine Daten …';

  @override
  String get noAnswer => 'Keine Antwort. Formuliere die Frage anders.';

  @override
  String providerModel(String provider) {
    return '$provider-Modell';
  }

  @override
  String get recommended => 'Empfohlen';

  @override
  String get aiSettingsSub =>
      'Optional. Du kannst jederzeit wechseln; jeder Schlüssel bleibt gespeichert, bis du ihn entfernst.';

  @override
  String get off => 'Aus';

  @override
  String get notSetUp => 'Nicht eingerichtet';

  @override
  String get model => 'Modell';

  @override
  String get serverAndKey => 'Server & API-Schlüssel';

  @override
  String get apiKey => 'API-Schlüssel';

  @override
  String get savedOnPhone => 'Auf diesem Handy gespeichert';

  @override
  String get forgetsServer => 'Vergisst Server und Schlüssel';

  @override
  String get deletesKey => 'Löscht den Schlüssel von diesem Handy';

  @override
  String get keyDeleted => 'Der Schlüssel wird von diesem Handy gelöscht. Deine Daten bleiben.';

  @override
  String get whatAiReads => 'Was die KI lesen darf';

  @override
  String get allowProposals => 'Vorschläge erlauben';

  @override
  String get allowProposalsSub => 'Neue Einträge, Änderungen und Löschungen. Du bestätigst jede einzeln.';

  @override
  String get activityLogSub => 'Jede Anfrage und was die KI gelesen hat';

  @override
  String get categoryProfile => 'Profil & Ziele';

  @override
  String get categoryTraining => 'Training';

  @override
  String get categoryNutrition => 'Ernährung';

  @override
  String get categoryBody => 'Körper & Maße';

  @override
  String get addFood => 'Essen hinzufügen';

  @override
  String get workout => 'Workout';

  @override
  String get workouts => 'Workouts';

  @override
  String get workoutInline => 'Workout';

  @override
  String workoutsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Workouts', one: 'Workout');
    return '$_temp0';
  }

  @override
  String eatenUnit(String unit) {
    return '$unit gegessen';
  }

  @override
  String unitLeftOf(String unit, String total) {
    return '$unit übrig von $total';
  }

  @override
  String unitOver(String unit, String total) {
    return '$unit über $total';
  }

  @override
  String leftOf(String total) {
    return 'übrig von $total';
  }

  @override
  String overTotal(String total) {
    return 'über $total';
  }

  @override
  String burnedBalance(String burned, String balance) {
    return 'verbrannt ≈ $burned · Bilanz $balance';
  }

  @override
  String proposalsWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Vorschläge warten',
      one: '1 Vorschlag wartet',
    );
    return '$_temp0';
  }

  @override
  String get ai => 'KI';

  @override
  String get nothingOnDay => 'An diesem Tag ist nichts eingetragen.';

  @override
  String sinceDate(String unit, String date) {
    return '$unit seit $date';
  }

  @override
  String weightNow(String weight) {
    return 'jetzt $weight';
  }

  @override
  String get onTarget => 'im Ziel';

  @override
  String get over => 'darüber';

  @override
  String get under => 'darunter';

  @override
  String get daysOnTarget => 'Tage im Ziel';

  @override
  String get avgProtein => 'Ø Eiweiß';

  @override
  String averagePerDay(String unit) {
    return 'Ø $unit pro Tag';
  }

  @override
  String targetValue(String value) {
    return 'Ziel $value';
  }

  @override
  String get legendBreakfast => 'Frühstück';

  @override
  String get legendLunch => 'Mittag';

  @override
  String get legendDinnerSnacks => 'Abend & Snacks';

  @override
  String unitThisWeek(String unit) {
    return '$unit diese Woche';
  }

  @override
  String get library => 'Übungen';

  @override
  String get noSetsInRange => 'Keine Sätze in diesem Zeitraum.';

  @override
  String metricLastSession(String metric) {
    return '$metric · letztes Workout';
  }

  @override
  String changeInRange(String change, String range) {
    return '$change in $range';
  }

  @override
  String changeOverall(String change) {
    return '$change insgesamt';
  }

  @override
  String get bestSet => 'Bester Satz';

  @override
  String get maxReps => 'Meiste Wdh.';

  @override
  String get bestVolumeWorkout => 'Höchstes Volumen in einem Workout';

  @override
  String get mostInWorkout => 'Meiste in einem Workout';

  @override
  String get repMaxes => 'Bestgewichte nach Wdh.';

  @override
  String get repMaxesHint => 'Dein höchstes Gewicht für mindestens so viele Wiederholungen.';

  @override
  String atLeastReps(int n) {
    return '$n+ Wdh.';
  }

  @override
  String totalsIn(String range) {
    return 'Gesamt · $range';
  }

  @override
  String get perWeekInline => 'pro Woche';

  @override
  String get lastTimeInline => 'zuletzt';

  @override
  String volumeInline(String unit) {
    return '$unit Volumen';
  }

  @override
  String get totalTimeInline => 'Gesamtzeit';

  @override
  String get recordHistory => 'Rekordverlauf';

  @override
  String sessionsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Workouts', one: 'Workout');
    return '$_temp0';
  }

  @override
  String get personalRecord => 'persönlicher Rekord';

  @override
  String get reps => 'Wiederholungen';

  @override
  String get repsUnit => 'Wdh.';

  @override
  String repsValue(String value) {
    return '$value Wdh.';
  }

  @override
  String get metricMax => 'Max.';

  @override
  String get metricVolume => 'Volumen';

  @override
  String get range1w => '1W';

  @override
  String get range1m => '1M';

  @override
  String get range3m => '3M';

  @override
  String get range1y => '1J';

  @override
  String get editExercise => 'Übung bearbeiten';

  @override
  String get editExerciseArrow => 'Übung bearbeiten →';

  @override
  String get newExercise => 'Neue Übung';

  @override
  String get deleteExercise => 'Übung löschen';

  @override
  String get exerciseDeleteNote => 'Alle protokollierten Sätze werden mitgelöscht.';

  @override
  String usedIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In $n Workouts verwendet · Änderungen gelten überall',
      one: 'In 1 Workout verwendet · Änderungen gelten auch dort',
    );
    return '$_temp0';
  }

  @override
  String get muscleGroups => 'Muskelgruppen';

  @override
  String get muscleHint => 'Quadrizeps, Gesäß';

  @override
  String get equipment => 'Ausrüstung';

  @override
  String get equipmentHint => 'Langhantel';

  @override
  String get trackedAs => 'Erfasst als';

  @override
  String get category => 'Kategorie';

  @override
  String get trackRepsWeight => 'Wdh. × kg';

  @override
  String get trackTime => 'Zeit';

  @override
  String get trackDistance => 'Distanz';

  @override
  String get catLegs => 'Beine';

  @override
  String get catPush => 'Push';

  @override
  String get catPull => 'Pull';

  @override
  String get catCore => 'Rumpf';

  @override
  String get catCardio => 'Cardio';

  @override
  String get catOther => 'Sonstige';

  @override
  String get addExercise => 'Übung hinzufügen';

  @override
  String get swapExercise => 'Übung tauschen';

  @override
  String get noExercisesYetNoAi => 'Noch keine Übungen. Lege eine an, um loszulegen.';

  @override
  String get noExercisesYetLong =>
      'Noch keine Übungen. Lege eine an oder importiere einen Plan unter Training → Workouts.';

  @override
  String get searchExercises => 'Übungen suchen';

  @override
  String get nutritionLabel => 'Nährwerttabelle';

  @override
  String get whatIAte => 'Was ich gegessen habe';

  @override
  String get estimate => 'Schätzen';

  @override
  String get dish => 'Gericht';

  @override
  String get photographLabel => 'Fotografiere die Nährwerttabelle';

  @override
  String get whatDidYouEat => 'Was hast du gegessen?';

  @override
  String labelSub(String forMeal) {
    return 'Die KI liest die Tabelle und schlägt eine Portion $forMeal vor.';
  }

  @override
  String dishSub(String forMeal) {
    return 'Beschreibe es, füge ein Foto hinzu oder beides. Die KI schätzt jedes Gericht und schlägt es $forMeal vor.';
  }

  @override
  String get description => 'Beschreibung';

  @override
  String get labelNoteHint => 'Ich hatte die halbe Packung';

  @override
  String get dishHint => '2 Eier, Toast mit Butter, ein Latte';

  @override
  String get photoAdded => 'Foto hinzugefügt';

  @override
  String get nothingLoggedUntil => 'Nichts wird eingetragen, bevor du zustimmst.';

  @override
  String lookingUp(String code) {
    return 'Suche $code …';
  }

  @override
  String get scanSaved => 'gespeichert';

  @override
  String get scanNotFound => 'nicht gefunden, bitte Werte eingeben';

  @override
  String get scanBarcode => 'Barcode scannen';

  @override
  String get enterManually => 'Manuell eingeben';

  @override
  String get scanHint => 'Halte die Kamera auf den Barcode. Gesucht wird bei Open Food Facts, ganz ohne Konto.';

  @override
  String get backupSaved => 'Backup gespeichert';

  @override
  String get readWithAiTitle => 'Datei mit der KI lesen?';

  @override
  String readWithAiBody(String file) {
    return '$file kann nicht direkt gelesen werden. Deine KI kann daraus einen Vorschlag machen, den du prüfst, bevor etwas gespeichert wird.';
  }

  @override
  String get readFile => 'Datei lesen';

  @override
  String importNamed(String file) {
    return '$file importieren';
  }

  @override
  String backupFrom(String date, String rows) {
    return 'Backup vom $date · $rows';
  }

  @override
  String backupUndated(String rows) {
    return 'Backup ohne Datum · $rows';
  }

  @override
  String get merge => 'Zusammenführen';

  @override
  String get replaceEverything => 'Alles ersetzen';

  @override
  String get mergeSub => 'Ergänzt, was fehlt, und behält deine aktuellen Daten';

  @override
  String get replaceSub => 'Löscht zuerst die Daten auf diesem Handy';

  @override
  String get replaceTitle => 'Alle Daten ersetzen?';

  @override
  String get replaceBody => 'Alles auf diesem Handy wird durch das Backup ersetzt.';

  @override
  String get replace => 'Ersetzen';

  @override
  String importedRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Datensätze importiert',
      one: '1 Datensatz importiert',
    );
    return '$_temp0';
  }

  @override
  String get backupSub => 'Deine Daten liegen nur auf diesem Handy. Erstelle ab und zu ein Backup.';

  @override
  String get backup => 'Backup';

  @override
  String get saveBackup => 'Backup-Datei speichern';

  @override
  String get neverExported => 'Noch nie exportiert';

  @override
  String lastExport(String date) {
    return 'Zuletzt am $date';
  }

  @override
  String get shareBackup => 'Backup teilen';

  @override
  String get shareBackupSub => 'An Drive, per E-Mail, auf ein anderes Handy …';

  @override
  String get importTitle => 'Import';

  @override
  String get importVerb => 'Importieren';

  @override
  String get importFile => 'Datei importieren';

  @override
  String get importFileSub => 'Backup, Trainings-CSV (Strong, Hevy …), Körper-CSV, Workout-JSON';

  @override
  String get importNote =>
      'PDFs, Webseiten und Fotos (z. B. ein Plan von deinem Coach) liest deine KI, wenn sie eingerichtet ist. API-Schlüssel sind nie Teil eines Backups.';

  @override
  String andMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '… und $n weitere');
    return '$_temp0';
  }

  @override
  String get unknownExercises => 'Unbekannte Übungen werden angelegt, bekannte über den Namen zugeordnet.';

  @override
  String warnSkippedRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Zeilen ohne Datum oder Übung wurden übersprungen.',
      one: '1 Zeile ohne Datum oder Übung wurde übersprungen.',
    );
    return '$_temp0';
  }

  @override
  String get warnPounds => 'Gewichte in lb wurden nicht umgerechnet; prüfe die Vorschau.';

  @override
  String get addTo => 'Hinzufügen zu';

  @override
  String get barcode => 'Barcode';

  @override
  String get newEntry => 'Neuer Eintrag';

  @override
  String get searchSaved => 'Gespeichertes durchsuchen';

  @override
  String get savedEmptyHint =>
      'Noch nichts gespeichert. Aktiviere bei einem Eintrag „Für später speichern“, dann findest du ihn hier wieder.';

  @override
  String get savedNoMatch => 'Kein Treffer unter „Gespeichert“. Lege einen neuen Eintrag an oder scanne den Barcode.';

  @override
  String get saved => 'Gespeichert';

  @override
  String burnedLine(String total, String parts) {
    return 'Verbrannt ≈ $total · $parts';
  }

  @override
  String burnedWorkouts(String energy) {
    return 'Workouts $energy';
  }

  @override
  String burnedActivities(String energy) {
    return 'Aktivitäten $energy';
  }

  @override
  String get burnedBase => 'Grundumsatz + Alltag';

  @override
  String get nothingYet => 'noch nichts';

  @override
  String get entriesKeepValues => 'Bereits eingetragene Mahlzeiten behalten ihre Werte.';

  @override
  String get savedItem => 'Gespeicherter Eintrag';

  @override
  String get newSavedItem => 'Eintrag speichern';

  @override
  String get deleteSavedItem => 'Gespeicherten Eintrag löschen';

  @override
  String get entryNameHint => 'Pasta bei Luca';

  @override
  String get amountOptional => 'Menge · optional';

  @override
  String get noteHint => 'Was drin war';

  @override
  String get saveForLaterSub => 'Legt eine Kopie unter „Gespeichert“ ab, damit du es wieder eintragen kannst.';

  @override
  String get favorite => 'Favorit';

  @override
  String get entryStandsAlone =>
      'Jeder Eintrag steht für sich: Spätere Änderungen wirken sich nie auf „Gespeichert“ aus.';

  @override
  String get changeServings => 'Portionen ändern';

  @override
  String get changeGrams => 'Gramm ändern';

  @override
  String get moveToMeal => 'Zu anderer Mahlzeit verschieben';

  @override
  String get servings => 'Portionen';

  @override
  String get servingsUnit => 'Portionen';

  @override
  String get grams => 'Gramm';

  @override
  String get moveTo => 'Verschieben zu';

  @override
  String savedForLater(String name) {
    return '$name für später gespeichert';
  }

  @override
  String get measureWaist => 'Taille';

  @override
  String get measureChest => 'Brust';

  @override
  String get measureArm => 'Arm';

  @override
  String get measureHips => 'Hüfte';

  @override
  String measureInline(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'weight': 'Gewicht',
      'waist': 'Taille',
      'chest': 'Brust',
      'arm': 'Arm',
      'other': 'Hüfte',
    });
    return '$_temp0';
  }

  @override
  String logMeasure(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'weight': 'Gewicht eintragen',
      'waist': 'Taille eintragen',
      'chest': 'Brust eintragen',
      'arm': 'Arm eintragen',
      'other': 'Hüfte eintragen',
    });
    return '$_temp0';
  }

  @override
  String measureToday(String measure) {
    return '$measure heute';
  }

  @override
  String get log => 'Eintragen';

  @override
  String get latest => 'aktuell';

  @override
  String changeInDays(String change, int n) {
    return '$change in $n T.';
  }

  @override
  String get twoEntriesNeeded => 'Trage mindestens zwei Werte ein, um einen Trend zu sehen.';

  @override
  String get sevenDayAverage => '7-Tage-Schnitt';

  @override
  String get weighIns => 'Messungen';

  @override
  String get entries => 'Einträge';

  @override
  String entryOf(String date) {
    return 'Eintrag vom $date';
  }

  @override
  String sourceInline(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'ai': 'von der KI',
      'claude': 'von der KI',
      'import': 'importiert',
      'other': 'von $source',
    });
    return '$_temp0';
  }

  @override
  String get exercises => 'Übungen';

  @override
  String get records => 'Rekorde';

  @override
  String get trendsEmpty => 'Absolviere ein paar Workouts, um Trends zu sehen.';

  @override
  String ofTotal(String total) {
    return 'von $total';
  }

  @override
  String gotStronger(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Übungen verbessert', one: 'Übung verbessert');
    return '$_temp0';
  }

  @override
  String bestOn(String date) {
    return 'Bestwert · $date';
  }

  @override
  String get noChange => 'unverändert';

  @override
  String get recordsEmpty => 'Noch keine Rekorde. Ein Satz, der alle früheren übertrifft, ist ein PR.';

  @override
  String recordsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Rekorde', one: 'Rekord');
    return '$_temp0';
  }

  @override
  String personalRecordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Rekorde', one: '1 Rekord');
    return '$_temp0';
  }

  @override
  String lastExercise(String name) {
    return 'zuletzt: $name';
  }

  @override
  String sinceDay(String date) {
    return 'seit $date';
  }

  @override
  String get averageBalance => 'Ø Tagesbilanz · 4 Wochen';

  @override
  String perWeekApprox(String weight) {
    return '≈ $weight / Woche';
  }

  @override
  String get eaten => 'gegessen';

  @override
  String get burnedEstimate => 'verbrannt (geschätzt)';

  @override
  String get avgEaten => 'Ø gegessen';

  @override
  String get avgBurned => 'Ø verbrannt';

  @override
  String daysLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Tage erfasst', one: 'Tag erfasst');
    return '$_temp0';
  }

  @override
  String get burnedExplained =>
      'Verbrannt = Grundumsatz × Aktivität + Workouts + eingetragene Aktivitäten. Eine Schätzung, keine Messung.';

  @override
  String get enterValues => 'Werte eingeben';

  @override
  String get addedToToday => 'Zu heute hinzugefügt';

  @override
  String get search => 'Suchen';

  @override
  String get savedListEmpty =>
      'Noch nichts gespeichert. Aktiviere beim Eintragen „Für später speichern“ oder lege es mit ＋ Neu an.';

  @override
  String newRecordToast(String exercise) {
    return 'Neuer persönlicher Rekord · $exercise';
  }

  @override
  String get finishWorkoutQ => 'Workout beenden?';

  @override
  String get finish => 'Beenden';

  @override
  String get discardWorkout => 'Workout verwerfen';

  @override
  String get discardWorkoutQ => 'Dieses Workout verwerfen?';

  @override
  String get allSetsDeleted => 'Alle eingetragenen Sätze werden gelöscht.';

  @override
  String get addAnExercise => 'Übung hinzufügen';

  @override
  String logSet(String number) {
    return 'Satz $number eintragen';
  }

  @override
  String get emptyWorkout => 'Leeres Workout. Füge die Übungen nach und nach hinzu.';

  @override
  String positionOf(String position, String total) {
    return '$position von $total';
  }

  @override
  String lastTime(String sets) {
    return 'Letztes Mal  $sets';
  }

  @override
  String setNumber(String number) {
    return 'Satz $number';
  }

  @override
  String setNumberInline(String number) {
    return 'Satz $number';
  }

  @override
  String get prTag => 'PR';

  @override
  String prCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n PR');
    return '$_temp0';
  }

  @override
  String prsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'PRs', one: 'PR');
    return '$_temp0';
  }

  @override
  String get minSec => 'min:s';

  @override
  String get seconds => 'Sekunden';

  @override
  String get secUnit => 's';

  @override
  String get distance => 'Distanz';

  @override
  String get timeOptional => 'Zeit · optional';

  @override
  String get minutes => 'Minuten';

  @override
  String setsProgress(String done, String target) {
    return '$done / $target Sätze';
  }

  @override
  String get deleteLoggedWorkout => 'Absolviertes Workout löschen';

  @override
  String get itsSetsDeleted => 'Die eingetragenen Sätze werden mitgelöscht.';

  @override
  String get workoutDone => 'Workout geschafft';

  @override
  String setsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Sätze', one: 'Satz');
    return '$_temp0';
  }

  @override
  String unitVolume(String unit) {
    return '$unit Volumen';
  }

  @override
  String get burnedByYou => 'Verbrannt · von dir festgelegt';

  @override
  String get burnedFromSets => 'Verbrannt · aus deinen Sätzen geschätzt';

  @override
  String get burned => 'Verbrannt';

  @override
  String get noSetsLogged => 'Keine Sätze eingetragen.';

  @override
  String get editNotes => 'Notizen bearbeiten';

  @override
  String get reestimate => 'Verbrauch neu schätzen';

  @override
  String get activitySub => 'Verbrauch außerhalb deiner Workouts, z. B. ein langer Spaziergang oder eine Radtour.';

  @override
  String get what => 'Was';

  @override
  String get activityHint => 'Spaziergang 45 min';

  @override
  String get addActivity => 'Aktivität hinzufügen';

  @override
  String get history => 'Verlauf';

  @override
  String get runningNow => 'Läuft gerade';

  @override
  String setsLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Sätze eingetragen',
      one: '1 Satz eingetragen',
    );
    return '$_temp0';
  }

  @override
  String get readyToStart => 'Bereit zum Start';

  @override
  String lastWorkoutWhen(String when) {
    return 'Letztes Workout · $when';
  }

  @override
  String get start => 'Starten';

  @override
  String get moreWorkouts => 'Weitere Workouts';

  @override
  String get noWorkoutsYetNoAi => 'Noch keine Workouts. Erstelle eins, um loszulegen.';

  @override
  String get noWorkoutsYet => 'Noch keine Workouts. Erstelle eins, importiere einen Plan oder frag die KI.';

  @override
  String newTarget(String target) {
    return 'Neues Ziel  $target';
  }

  @override
  String get checkTraining => 'Fortschritt prüfen';

  @override
  String get checkTrainingRequest =>
      'Prüfe mein Training und meine Kalorienziele und schlage vor, was sich ändern sollte';

  @override
  String checkTrainingTooEarly(int n) {
    return 'Noch zu wenig Daten. Trage eine Übung erst in mindestens $n Workouts ein.';
  }

  @override
  String get autoCheckTraining => 'Training automatisch prüfen';

  @override
  String autoCheckTrainingSub(int days) {
    return 'Nach einem Workout, höchstens alle $days Tage: Übungen und Kalorienziele. Nutzt deinen API-Schlüssel. Du bestätigst jeden Vorschlag.';
  }

  @override
  String get startEmpty => 'Leer starten';

  @override
  String get importRoutine => 'Plan importieren';

  @override
  String get whatShouldWorkoutDo => 'Was soll das Workout bringen?';

  @override
  String get workoutRequestHint => 'Oberkörper, nur Kurzhanteln, 5 Übungen';

  @override
  String get historyEmpty => 'Noch nichts eingetragen. Starte ein Workout oder füge eine Aktivität hinzu.';

  @override
  String get sameAsBefore => 'wie in der Vorwoche';

  @override
  String vsWeekBefore(String diff) {
    return '$diff zur Vorwoche';
  }

  @override
  String get nothingInWeek => 'In dieser Woche ist nichts eingetragen.';

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String weekOf(String date) {
    return 'Woche vom $date';
  }

  @override
  String aDay(String energy) {
    return '$energy pro Tag';
  }

  @override
  String get noExercisesYet => 'Noch keine Übungen';

  @override
  String get metricSets => 'Sätze';

  @override
  String get discardChangesQ => 'Änderungen verwerfen?';

  @override
  String get editsNotSaved => 'Deine Änderungen an diesem Workout sind nicht gespeichert.';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get newWorkout => 'Neues Workout';

  @override
  String get duplicate => 'Duplizieren';

  @override
  String get deleteWorkout => 'Workout löschen';

  @override
  String get nameWorkout => 'Name des Workouts';

  @override
  String get workoutNotesHint => 'Aufwärmen, Hinweise, Fokus …';

  @override
  String get editorEmpty => 'Füge Übungen hinzu. Zum Sortieren an ⋮⋮ ziehen.';

  @override
  String copyName(String name) {
    return '$name (Kopie)';
  }

  @override
  String savedCopy(String name) {
    return 'Kopie von $name gespeichert';
  }

  @override
  String get workoutsStay => 'Absolvierte Workouts bleiben in deinem Verlauf.';

  @override
  String get durationSeconds => 'Dauer in Sekunden';

  @override
  String get removeFromWorkout => 'Aus dem Workout entfernen';

  @override
  String get swap => 'Tauschen';

  @override
  String unitOptional(String unit) {
    return '$unit · optional';
  }

  @override
  String get tapNumber => 'Tippe auf eine Zahl, um sie einzugeben.';

  @override
  String get notifChannel => 'KI-Vorschläge';

  @override
  String get notifChannelSub => 'Vorschläge der KI, die auf deine Zustimmung warten';

  @override
  String notifTitle(String title) {
    return 'Bereit zum Prüfen: $title';
  }

  @override
  String notifBody(String summary) {
    return '$summary · zum Prüfen tippen';
  }

  @override
  String get errNoConnection => 'Keine Verbindung. Prüfe dein Netzwerk und versuche es erneut.';

  @override
  String get errInvalidData => 'Die Daten sind ungültig oder unvollständig.';

  @override
  String errUnknown(String detail) {
    return 'Etwas ist schiefgelaufen: $detail';
  }

  @override
  String get errServerUrlMissing => 'Gib die Adresse deines Ollama-Servers ein.';

  @override
  String get errServerUrlInvalid => 'Das sieht nicht nach einer Serveradresse aus.';

  @override
  String errKeyMissing(String provider) {
    return 'Füge deinen $provider-API-Schlüssel ein.';
  }

  @override
  String get errKeyInvalid => 'Das sieht nicht nach einem API-Schlüssel aus. Kopiere ihn noch einmal.';

  @override
  String errProviderNotSetUp(String provider) {
    return '$provider ist noch nicht eingerichtet.';
  }

  @override
  String get errNoAi => 'Es ist keine KI eingerichtet. Wähle eine unter Ich → KI-Assistent.';

  @override
  String errKeyLost(String provider) {
    return 'Der $provider-API-Schlüssel fehlt. Gib ihn unter Ich → KI-Assistent erneut ein.';
  }

  @override
  String get errTooManySteps =>
      'Abgebrochen: Die KI brauchte zu viele Schritte. Versuche es mit einer kleineren Anfrage.';

  @override
  String get errUnrealistic => 'Bitte gib einen realistischen Wert ein.';

  @override
  String get errValueMissing => 'Gib mindestens einen Wert ein.';

  @override
  String get errExerciseName => 'Eine Übung braucht einen Namen.';

  @override
  String errExerciseExists(String name) {
    return 'Es gibt schon eine Übung namens „$name“.';
  }

  @override
  String get errNameMissing => 'Gib einen Namen ein.';

  @override
  String get errNegative => 'Werte dürfen nicht negativ sein.';

  @override
  String get errGrams => 'Gib eine Menge über 0 g ein.';

  @override
  String errKcalTarget(String min, String max) {
    return 'Das kcal-Ziel muss zwischen $min und $max liegen.';
  }

  @override
  String get errProteinTarget => 'Das Eiweißziel muss zwischen 0 und 500 g liegen.';

  @override
  String get errBurnedMissing => 'Gib die verbrannten kcal ein.';

  @override
  String get errWorkoutName => 'Ein Workout braucht einen Namen.';

  @override
  String get errNothingSelected => 'Nichts ausgewählt.';

  @override
  String errRecordGone(String name) {
    return '$name gibt es nicht mehr. Lass den Eintrag weg oder lehne den Vorschlag ab.';
  }

  @override
  String errRecordChanged(String name) {
    return '$name wurde seit dem Vorschlag geändert. Lass den Eintrag weg oder frag erneut.';
  }

  @override
  String get errNoValueLeft => 'Es bliebe kein Wert übrig. Lösche stattdessen den Eintrag.';

  @override
  String get errCsvEmpty => 'Die CSV-Datei enthält keine Daten.';

  @override
  String get errCsvNoBody => 'Keine Gewichts- oder Maßwerte mit Datum gefunden.';

  @override
  String get errCsvNoWorkouts => 'Keine Workouts gefunden. Die Datei braucht eine Datums- und eine Übungsspalte.';

  @override
  String get errJsonUnknown => 'Unbekannter JSON-Aufbau.';

  @override
  String get errJsonInvalid => 'Diese Datei ist kein gültiges JSON.';

  @override
  String get errImportFormat => 'Dieses Dateiformat kann nicht direkt importiert werden.';

  @override
  String get errNotBackup => 'Das ist kein HealthTracker-Backup.';

  @override
  String get errBackupNewer => 'Dieses Backup stammt aus einer neueren App-Version. Aktualisiere zuerst die App.';

  @override
  String get errFileUnreadable => 'Die Datei konnte nicht gelesen werden.';

  @override
  String errFileNamedUnreadable(String file) {
    return '$file konnte nicht gelesen werden.';
  }

  @override
  String get errPdfTooLarge => 'Dieses PDF ist zu groß (höchstens 30 MB).';

  @override
  String errFileFormat(String file) {
    return 'Das Format von $file kann die KI nicht lesen. Nutze ein PDF, Foto, eine Webseite oder Textdatei.';
  }

  @override
  String errFileEmpty(String file) {
    return '$file ist leer.';
  }

  @override
  String errFileTooLong(String file) {
    return '$file ist zu lang für die KI.';
  }

  @override
  String get errCancelled => 'Abgebrochen.';

  @override
  String errAnswerUnreadable(String provider) {
    return '$provider hat eine Antwort geschickt, die die App nicht lesen kann. Prüfe die Serveradresse.';
  }

  @override
  String errAnswerUnusable(String provider) {
    return '$provider hat keine brauchbare Antwort geschickt. Versuche es erneut.';
  }

  @override
  String errDeclined(String provider) {
    return '$provider hat diese Anfrage abgelehnt.';
  }

  @override
  String errTimeout(String provider) {
    return '$provider hat zu lange für die Antwort gebraucht. Versuche es erneut.';
  }

  @override
  String errUnreachable(String provider) {
    return '$provider ist nicht erreichbar. Prüfe deine Verbindung.';
  }

  @override
  String errNoCredit(String provider) {
    return 'Dein $provider-Konto hat kein Guthaben mehr. Lade es auf der Website des Anbieters auf.';
  }

  @override
  String errKeyRejected(String provider) {
    return '$provider hat den API-Schlüssel nicht akzeptiert.';
  }

  @override
  String errKeyForbidden(String detail) {
    return 'Dieser API-Schlüssel hat dafür keine Berechtigung. $detail';
  }

  @override
  String errModelUnknown(String provider, String detail) {
    return '$provider kennt dieses Modell oder diese Adresse nicht. $detail';
  }

  @override
  String errFileTooLargeFor(String provider) {
    return 'Die Datei ist zu groß für $provider.';
  }

  @override
  String errRateLimited(String provider) {
    return '$provider begrenzt gerade die Anfragen. Warte kurz und versuche es erneut.';
  }

  @override
  String errProviderDown(String provider) {
    return '$provider hat gerade Probleme. Versuche es später erneut.';
  }

  @override
  String errRefused(String provider, String detail) {
    return '$provider hat die Anfrage abgewiesen. $detail';
  }

  @override
  String get errCutOff => 'Die Antwort war zu lang und wurde abgeschnitten. Versuche es mit einer kleineren Anfrage.';

  @override
  String get errOllamaNoModels =>
      'Auf diesem Server gibt es noch keine Modelle. Installiere zuerst eins mit „ollama pull“.';

  @override
  String get errOllamaPdf =>
      'Ollama kann keine PDFs lesen. Nutze Fotos der Seiten oder wechsle dafür zu einer anderen KI.';

  @override
  String errModelNoVision(String model) {
    return '$model kann keine Fotos sehen. Wähle unter Ich → KI-Assistent ein Modell mit Bilderkennung.';
  }

  @override
  String get dictate => 'Diktieren';

  @override
  String get stopDictation => 'Diktat beenden';

  @override
  String get listening => 'Hört zu …';

  @override
  String get dictationNote =>
      'Das Mikrofon nutzt die Spracherkennung deines Handys. Je nach Handy wird das Gesagte an deren Anbieter gesendet, meist Google. Die KI bekommt nur den Text, den du abschickst.';

  @override
  String get errMicDenied =>
      'HealthTracker darf das Mikrofon nicht verwenden. Erlaube es in den Android-Einstellungen der App.';

  @override
  String get errSpeechUnavailable => 'Dieses Handy hat keine Spracherkennung.';

  @override
  String errSpeechLanguage(String language) {
    return 'Die Spracherkennung dieses Handys kennt diese Sprache nicht: $language. Du kannst sie in den Android-Einstellungen für die Spracheingabe hinzufügen.';
  }

  @override
  String get errSpeechOffline => 'Die Spracherkennung hat gerade keine Verbindung.';

  @override
  String get errSpeechFailed => 'Das Diktat hat nicht geklappt. Bitte versuche es noch einmal.';

  @override
  String get errOffUnreachable => 'Open Food Facts ist gerade nicht erreichbar.';

  @override
  String removeThing(String what) {
    return '$what entfernen';
  }

  @override
  String get appName => 'HealthTracker';

  @override
  String get languageName => 'Deutsch';

  @override
  String get openFoodFacts => 'Open Food Facts';

  @override
  String get serverAddressHint => '192.168.1.20:11434';

  @override
  String get unitG => 'g';

  @override
  String get unitKg => 'kg';

  @override
  String get unitLb => 'lb';

  @override
  String get unitKm => 'km';

  @override
  String get unitCm => 'cm';

  @override
  String get unitIn => 'in';

  @override
  String get unitKcal => 'kcal';

  @override
  String get unitKj => 'kJ';

  @override
  String valueWithUnit(String value, String unit) {
    return '$value $unit';
  }

  @override
  String gramsValue(String value) {
    return '$value g';
  }

  @override
  String kgValue(String value) {
    return '$value kg';
  }

  @override
  String cmValue(String value) {
    return '$value cm';
  }

  @override
  String kmValue(String value) {
    return '$value km';
  }

  @override
  String secondsValue(String value) {
    return '$value s';
  }

  @override
  String kilobytesValue(String value) {
    return '$value KB';
  }

  @override
  String gramsOfGoal(String value, String goal) {
    return '$value / $goal g';
  }

  @override
  String errFieldEmpty(String field) {
    return '„$field“ darf nicht leer sein.';
  }

  @override
  String errFieldMissing(String field) {
    return '„$field“ fehlt.';
  }

  @override
  String errFieldNumber(String field) {
    return '„$field“ muss eine Zahl sein.';
  }

  @override
  String errFieldRange(String field) {
    return '„$field“ liegt außerhalb des erlaubten Bereichs.';
  }

  @override
  String errFieldOneOf(String field, String allowed) {
    return '„$field“ muss einer dieser Werte sein: $allowed.';
  }

  @override
  String errFieldList(String field) {
    return '„$field“ muss eine Liste von Einträgen sein.';
  }

  @override
  String errFieldDate(String value) {
    return '„$value“ ist kein gültiges Datum. Verwende die Form 2026-12-31.';
  }

  @override
  String errFieldTime(String field) {
    return '„$field“ muss eine Uhrzeit wie 18:30 sein.';
  }

  @override
  String errFieldFixed(String field) {
    return '„$field“ kann hier nicht geändert werden.';
  }

  @override
  String errDishKcal(String field) {
    return '„$field“ fehlt. Gib die gesamten kcal an oder die kcal pro 100 g zusammen mit den Gramm.';
  }

  @override
  String get errExerciseSets => 'Jede Übung braucht mindestens einen Satz.';

  @override
  String get plan => 'Plan';

  @override
  String get planWeekdays => 'Wochentage';

  @override
  String get planInterval => 'Intervall';

  @override
  String get planOrder => 'Reihenfolge';

  @override
  String get planInOrder => 'In der Reihenfolge';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Alle $n Tage', one: 'Jeden Tag');
    return '$_temp0';
  }

  @override
  String daysUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Tage', one: 'Tag');
    return '$_temp0';
  }

  @override
  String get planOffHint => 'Nicht geplant. Starte es, wann du willst.';

  @override
  String get planWeekdaysHint => 'Wird jede Woche an diesen Tagen vorgeschlagen.';

  @override
  String get planIntervalHint => 'Gezählt ab dem ersten Tag, auch nach einem verpassten.';

  @override
  String get planOrderHint =>
      'Ein Eintrag pro Tag, dann geht es von vorn los. Bei einem verpassten Workout wartet sie, damit die Reihenfolge immer gleich bleibt. Tippe auf einen Eintrag, um ihn zum nächsten zu machen.';

  @override
  String get planFirstDay => 'Erster Tag';

  @override
  String planNextOn(String name) {
    return 'Als Nächstes: $name';
  }

  @override
  String get restDay => 'Ruhetag';

  @override
  String get addWorkout => 'Workout hinzufügen';

  @override
  String get addRestDay => 'Ruhetag hinzufügen';

  @override
  String get plannedToday => 'Für heute geplant';

  @override
  String get missed => 'Verpasst';

  @override
  String nextPlannedOn(String day) {
    return 'Als Nächstes geplant · $day';
  }

  @override
  String missedOn(String day) {
    return 'Verpasst · $day';
  }

  @override
  String get skip => 'Auslassen';

  @override
  String get move => 'Verschieben';

  @override
  String skippedNamed(String name) {
    return '$name ausgelassen';
  }

  @override
  String movedNamed(String name, String day) {
    return '$name verschoben auf $day';
  }

  @override
  String moveNamedTo(String name) {
    return '$name verschieben auf';
  }

  @override
  String planOf(String name) {
    return 'Plan: $name';
  }

  @override
  String plansCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Pläne', one: '1 Plan');
    return '$_temp0';
  }

  @override
  String planFrom(String day) {
    return 'ab $day';
  }

  @override
  String planReplaces(String names) {
    return 'Ersetzt den eigenen Plan von $names.';
  }

  @override
  String commitPlans(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Pläne aktualisiert',
      one: 'Plan aktualisiert',
    );
    return '$_temp0';
  }

  @override
  String get errPlanNoDay => 'Wähle mindestens einen Tag.';

  @override
  String get errPlanNoWorkout => 'Die Reihenfolge braucht mindestens ein Workout.';

  @override
  String errPlanWorkoutUnknown(String name) {
    return 'Es gibt kein Workout namens $name. Falls es noch auf deine Freigabe wartet, gib es zuerst frei.';
  }

  @override
  String get notifMissedChannel => 'Verpasste Workouts';

  @override
  String get notifMissedChannelSub => 'Am Morgen nach einem geplanten Workout, das du nicht gemacht hast';

  @override
  String notifMissedTitle(String names) {
    return 'Gestern verpasst: $names';
  }

  @override
  String get notifMissedBody => 'Lass es aus oder verschiebe es auf einen anderen Tag.';

  @override
  String get widgets => 'Widgets';

  @override
  String get widgetsSub => 'Essen, Workouts und Fortschritt auf dem Startbildschirm';

  @override
  String get widgetsHint =>
      'Füge hier eins hinzu oder halte eine freie Stelle auf dem Startbildschirm gedrückt und wähle Widgets. Jedes lässt sich in der Größe ändern.';

  @override
  String get widgetsPrivacy => 'Widgets zeigen deine Daten jedem, der deinen Startbildschirm sieht.';

  @override
  String get widgetsNoPin =>
      'Dein Launcher kann von hier keine Widgets hinzufügen. Halte eine freie Stelle auf dem Startbildschirm gedrückt und wähle Widgets.';

  @override
  String get widgetAdd => 'Hinzufügen';

  @override
  String get widgetSets => 'Ganze Seiten';

  @override
  String get widgetSingle => 'Einzelne Widgets';

  @override
  String get widgetDaySet => 'Tagesseite';

  @override
  String get widgetDaySetSub => 'Essen, Workout, Muskeln und eine Statistik in einem Widget';

  @override
  String get widgetProgressSet => 'Fortschrittsseite';

  @override
  String get widgetProgressSetSub => 'Workout, Gewicht, Kalorien und Monat in einem Widget';

  @override
  String get widgetFoodSub => 'Mahlzeit eintragen, diktieren oder die KI fragen';

  @override
  String get widgetWorkoutSub => 'Starten, Sätze eintragen, auslassen oder verschieben';

  @override
  String get widgetStatistics => 'Statistik';

  @override
  String get widgetStatisticsSub => 'Eine Übung, Gewicht, Kalorien oder Rekorde';

  @override
  String get widgetMonthSub => 'Tage im Ziel und Workouts';

  @override
  String get widgetMuscles => 'Muskelbalance';

  @override
  String get widgetMusclesSub => 'Sätze pro Muskel in den letzten 7 Tagen';

  @override
  String get widgetPickStat => 'Was soll es zeigen?';

  @override
  String get widgetPickFood => 'Knopf in der kleinsten Größe';

  @override
  String widgetUnitLeft(String unit) {
    return '$unit übrig';
  }

  @override
  String widgetUnitOver(String unit) {
    return '$unit drüber';
  }

  @override
  String get widgetLeft => 'übrig';

  @override
  String get widgetOver => 'drüber';

  @override
  String get widgetLogged => 'Eingetragen';

  @override
  String get widgetUndo => 'Rückgängig';

  @override
  String widgetSkipQ(String name) {
    return '$name auslassen?';
  }

  @override
  String get widgetKeep => 'Behalten';

  @override
  String get widgetTomorrow => 'Morgen';

  @override
  String get widgetOtherDay => 'Anderer Tag';

  @override
  String get widgetOrderStays => 'Die Reihenfolge deines Plans bleibt gleich.';

  @override
  String get widgetAfterThat => 'Danach';

  @override
  String widgetSetOf(String n, String total) {
    return 'Satz $n von $total';
  }

  @override
  String get widgetLogSet => 'Satz eintragen';

  @override
  String get widgetDoneToday => 'Heute erledigt';

  @override
  String widgetNextNamed(String name, String day) {
    return 'Danach: $name · $day';
  }

  @override
  String get widgetStartEarly => 'Jetzt starten';

  @override
  String get widgetOpenApp => 'App öffnen';

  @override
  String get widgetBodyWeight => 'Körpergewicht';

  @override
  String widgetAverage(String unit) {
    return 'Ø $unit';
  }

  @override
  String get widgetBalance => 'Energiebilanz';

  @override
  String get widgetBalanceShort => 'Bilanz';

  @override
  String get widgetLatestRecord => 'Neuester Rekord';

  @override
  String get widget3Months => '3 Monate';

  @override
  String get widget7Days => '7 Tage';

  @override
  String get widget8Weeks => '8 Wochen';

  @override
  String get widgetBestVolume => 'Bestes Volumen';

  @override
  String get widgetLastDone => 'Zuletzt';

  @override
  String get widgetTarget => 'Ziel';

  @override
  String get widgetToGo => 'Noch';

  @override
  String get widgetPerWeek => 'Pro Woche';

  @override
  String get widgetHighest => 'Höchster Wert';

  @override
  String get widgetLowest => 'Tiefster Wert';

  @override
  String get widgetWeighIns => 'Messungen';

  @override
  String get widgetOnTarget => 'Im Ziel';

  @override
  String get widgetOverTarget => 'Darüber';

  @override
  String get widgetUnderTarget => 'Darunter';

  @override
  String widgetOfDays(String n, String total) {
    return '$n von $total';
  }

  @override
  String get widgetEaten => 'Gegessen';

  @override
  String get widgetWeekTotal => 'Woche';

  @override
  String get widgetFromWorkouts => 'Durch Workouts';

  @override
  String get widgetDaysBelow => 'Tage im Minus';

  @override
  String get widgetBestWeek => 'Beste Woche';

  @override
  String get widgetThisMonth => 'Dieser Monat';

  @override
  String get widgetThisYear => 'Dieses Jahr';

  @override
  String get widgetNoData => 'Noch keine Daten';

  @override
  String get widgetLast7Days => 'Letzte 7 Tage';

  @override
  String get widgetMusclesWeek => 'Muskeln, letzte 7 Tage';

  @override
  String get widgetLeastTrained => 'Am wenigsten trainiert';

  @override
  String get widgetLeast => 'Wenigste';

  @override
  String get widgetFront => 'Körper von vorn';

  @override
  String get widgetBack => 'Körper von hinten';

  @override
  String widgetMore(String what) {
    return 'Mehr $what';
  }

  @override
  String widgetLess(String what) {
    return 'Weniger $what';
  }

  @override
  String get muscleChest => 'Brust';

  @override
  String get muscleShoulders => 'Schultern';

  @override
  String get muscleTriceps => 'Trizeps';

  @override
  String get muscleBiceps => 'Bizeps';

  @override
  String get muscleForearms => 'Unterarme';

  @override
  String get muscleAbs => 'Bauch';

  @override
  String get muscleObliques => 'Seitlicher Bauch';

  @override
  String get muscleQuads => 'Quadrizeps';

  @override
  String get muscleHamstrings => 'Beinbeuger';

  @override
  String get muscleGlutes => 'Gesäß';

  @override
  String get muscleCalves => 'Waden';

  @override
  String get muscleBack => 'Rücken';

  @override
  String get muscleTraps => 'Trapez';

  @override
  String get muscleLowerBack => 'Unterer Rücken';
}
