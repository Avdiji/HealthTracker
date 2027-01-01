// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.g.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get dateDayLong => 'EEE d MMM';

  @override
  String get dateDayMonth => 'd MMM';

  @override
  String get dateFull => 'dd/MM/yyyy';

  @override
  String dateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get dateHint => 'gg/mm/aaaa';

  @override
  String relativeDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n giorni fa', one: 'ieri', zero: 'oggi');
    return '$_temp0';
  }

  @override
  String get back => 'Indietro';

  @override
  String get cancel => 'Annulla';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Fatto';

  @override
  String get save => 'Salva';

  @override
  String get delete => 'Elimina';

  @override
  String get remove => 'Rimuovi';

  @override
  String get discard => 'Scarta';

  @override
  String get edit => 'Modifica';

  @override
  String get rename => 'Rinomina';

  @override
  String get change => 'Cambia';

  @override
  String get copy => 'Copia';

  @override
  String get copied => 'Copiato';

  @override
  String get now => 'adesso';

  @override
  String get newItem => 'Aggiungi';

  @override
  String get noMatch => 'Nessun risultato.';

  @override
  String get name => 'Nome';

  @override
  String get notes => 'Note';

  @override
  String get notesOptional => 'Note · facoltativo';

  @override
  String get noteOptional => 'Nota · facoltativo';

  @override
  String get all => 'Tutto';

  @override
  String get day => 'Giorno';

  @override
  String get week => 'Settimana';

  @override
  String get month => 'Mese';

  @override
  String get today => 'Oggi';

  @override
  String deleteQuestion(String what) {
    return 'Eliminare $what?';
  }

  @override
  String deleteThing(String what) {
    return 'Elimina $what';
  }

  @override
  String removeQuestion(String what) {
    return 'Rimuovere $what?';
  }

  @override
  String get notEnoughData => 'Dati ancora insufficienti';

  @override
  String kcalValue(String value) {
    return '$value kcal';
  }

  @override
  String gramsProtein(String grams) {
    return '$grams g di proteine';
  }

  @override
  String get unitGramsProtein => 'g di proteine';

  @override
  String get perDay => 'al giorno';

  @override
  String get navToday => 'Oggi';

  @override
  String get navTrain => 'Training';

  @override
  String get navFood => 'Cibo';

  @override
  String get navMe => 'Io';

  @override
  String runningNamed(String name) {
    return '$name · in corso';
  }

  @override
  String get resume => 'Riprendi';

  @override
  String get resumeArrow => 'Riprendi →';

  @override
  String get languageTitle => 'Scegli la lingua';

  @override
  String get languageSub => 'Puoi cambiarla quando vuoi in Io → Impostazioni.';

  @override
  String get next => 'Avanti';

  @override
  String get startTracking => 'Inizia';

  @override
  String get testKeyStart => 'Verifica chiave e inizia';

  @override
  String get aboutYou => 'Su di te';

  @override
  String get aboutYouSub => 'Serve a stimare le calorie che consumi. Resta su questo telefono.';

  @override
  String get activityGoal => 'Attività e obiettivo';

  @override
  String get onboardingAiSub =>
      'Facoltativo. Registra i pasti da una foto, legge file e risponde alle domande. Puoi cambiarlo quando vuoi in Io.';

  @override
  String get yourTargets => 'I tuoi obiettivi giornalieri';

  @override
  String get yourTargetsSub => 'Calcolati dal tuo profilo. Cambia quello che vuoi.';

  @override
  String bmrTimes(String bmr, String factor) {
    return '$bmr metabolismo basale × $factor';
  }

  @override
  String minusForCut(String kcal) {
    return '− $kcal per perdere peso';
  }

  @override
  String plusForBulk(String kcal) {
    return '+ $kcal per la massa';
  }

  @override
  String dailyUnit(String unit) {
    return '$unit al giorno';
  }

  @override
  String proteinPerKg(String ratio) {
    return 'g di proteine · $ratio g / kg';
  }

  @override
  String get carbsOptional => 'Carboidrati · facoltativo';

  @override
  String get carbsTarget => 'Obiettivo carboidrati';

  @override
  String get birthDate => 'Data di nascita';

  @override
  String ageShort(String years) {
    return '$years anni';
  }

  @override
  String get sex => 'Sesso';

  @override
  String get male => 'Uomo';

  @override
  String get female => 'Donna';

  @override
  String get height => 'Altezza';

  @override
  String get weight => 'Peso';

  @override
  String get dayToDay => 'Nella vita quotidiana, senza allenamenti';

  @override
  String get goal => 'Obiettivo';

  @override
  String get targetWeight => 'Peso obiettivo';

  @override
  String get rate => 'Ritmo';

  @override
  String get ratePerWeek => 'Ritmo settimanale';

  @override
  String unitPerWeek(String unit) {
    return '$unit / settimana';
  }

  @override
  String get activitySedentary => 'Per lo più seduto';

  @override
  String get activitySedentaryHint => 'lavoro d’ufficio, poco movimento';

  @override
  String get activityModerate => 'Moderatamente attivo';

  @override
  String get activityModerateHint => 'in piedi per parte della giornata';

  @override
  String get activityVery => 'Molto attivo';

  @override
  String get activityVeryHint => 'lavoro fisico';

  @override
  String get goalCut => 'Dimagrire';

  @override
  String get goalMaintain => 'Mantenere';

  @override
  String get goalBulk => 'Massa';

  @override
  String goalInline(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {'cut': 'dimagrimento', 'maintain': 'mantenimento', 'other': 'massa'});
    return '$_temp0';
  }

  @override
  String get settings => 'Impostazioni';

  @override
  String get language => 'Lingua';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get auto => 'Auto';

  @override
  String get energy => 'Energia';

  @override
  String get length => 'Lunghezza';

  @override
  String get showFat => 'Mostra i grassi';

  @override
  String get showFatSub => 'Nel diario dei pasti e nei macro';

  @override
  String appFooter(String app, String version) {
    return '$app $version · tutti i dati restano su questo telefono';
  }

  @override
  String get progress => 'Progressi';

  @override
  String get progressSub => 'Esercizi, record, energia';

  @override
  String get body => 'Corpo';

  @override
  String get bodySub => 'Peso e misure';

  @override
  String get dailyTargets => 'Obiettivi giornalieri';

  @override
  String get notSet => 'non impostato';

  @override
  String get profile => 'Profilo';

  @override
  String get profileSub => 'Serve a stimare l’energia consumata';

  @override
  String get profileWeightSub => 'Il peso viene dalla tua ultima pesata, se c’è.';

  @override
  String get askAi => 'Chiedi all’IA';

  @override
  String get askAiArrow => 'Chiedi all’IA →';

  @override
  String get askAiSub => 'Domande e modifiche ai tuoi dati';

  @override
  String get fromAi => 'Dall’IA';

  @override
  String get fromAiInline => 'dall’IA';

  @override
  String get nothingWaiting => 'Niente in attesa';

  @override
  String waitingForReview(int n) {
    return '$n da controllare';
  }

  @override
  String get aiAssistant => 'Assistente IA';

  @override
  String get optionalOff => 'Facoltativo · disattivato';

  @override
  String get setUp => 'Configura';

  @override
  String get backupImport => 'Backup e importazione';

  @override
  String get backupImportSub => 'Esporta JSON, importa CSV e file';

  @override
  String get settingsSub => 'Lingua, unità, tema';

  @override
  String get saveTargets => 'Salva obiettivi';

  @override
  String suggestedKcal(String kcal) {
    return 'suggerito $kcal';
  }

  @override
  String get carbs => 'Carboidrati';

  @override
  String get carbsShort => 'Carbo';

  @override
  String get protein => 'Proteine';

  @override
  String get fat => 'Grassi';

  @override
  String get fatOptional => 'Grassi · facoltativo';

  @override
  String get suggestionFromProfile => 'Suggerimento dal tuo profilo';

  @override
  String suggestionLine(String bmr, String tdee, String energy, String protein) {
    return 'Metabolismo basale $bmr · consumo totale $tdee → $energy, $protein g di proteine.';
  }

  @override
  String suggestionLineGoal(String bmr, String tdee, String adjustment, String energy, String protein) {
    return 'Metabolismo basale $bmr · consumo totale $tdee · $adjustment per il tuo obiettivo → $energy, $protein g di proteine.';
  }

  @override
  String get useSuggestion => 'Usa il suggerimento';

  @override
  String get suggestTargetsForMe => 'Suggeriscimi obiettivi giornalieri';

  @override
  String get onTargetHint => '«In obiettivo» significa entro ±10 % dell’obiettivo di kcal.';

  @override
  String get nothingSavedUntil => 'Niente viene salvato finché non approvi.';

  @override
  String get nothingWaitingDot => 'Niente in attesa.';

  @override
  String get recent => 'Recenti';

  @override
  String get review => 'Controlla';

  @override
  String get approved => 'approvata';

  @override
  String get rejected => 'rifiutata';

  @override
  String get cantBeUndone => 'Non si può annullare.';

  @override
  String get reject => 'Rifiuta';

  @override
  String get approve => 'Approva';

  @override
  String get dishesHint => 'Ogni piatto diventa una voce a sé. Tocane uno per modificarlo, il pallino per escluderlo.';

  @override
  String get alreadyInLibrary => 'già in libreria';

  @override
  String get newExerciseInline => 'nuovo esercizio';

  @override
  String get dailyKcal => 'Kcal al giorno';

  @override
  String get workoutName => 'Nome dell’allenamento';

  @override
  String get changeAmount => 'Cambia quantità · i valori si adeguano';

  @override
  String get changeEnergy => 'Cambia energia';

  @override
  String get changeProtein => 'Cambia proteine';

  @override
  String get saveForLater => 'Salva per dopo';

  @override
  String recordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n elementi', one: '$n elemento');
    return '$_temp0';
  }

  @override
  String get kindMeal => 'Pasto';

  @override
  String get kindExercises => 'Esercizi';

  @override
  String get kindWorkout => 'Allenamento';

  @override
  String get kindWorkoutLog => 'Diario allenamenti';

  @override
  String get kindBody => 'Corpo';

  @override
  String get kindTargets => 'Obiettivi';

  @override
  String get kindEdit => 'Modifica';

  @override
  String get kindDelete => 'Eliminazione';

  @override
  String dishesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n piatti', one: '$n piatto');
    return '$_temp0';
  }

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n esercizi', one: '$n esercizio');
    return '$_temp0';
  }

  @override
  String workoutsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n allenamenti', one: '$n allenamento');
    return '$_temp0';
  }

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n serie', one: '$n serie');
    return '$_temp0';
  }

  @override
  String entriesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n voci', one: '$n voce');
    return '$_temp0';
  }

  @override
  String rowsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n righe', one: '$n riga');
    return '$_temp0';
  }

  @override
  String servingsCount(int n, String value) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$value porzioni', one: '$value porzione');
    return '$_temp0';
  }

  @override
  String get bodyMeasurements => 'Misure corporee';

  @override
  String weightValue(String weight) {
    return 'Peso $weight';
  }

  @override
  String targetsValue(String energy) {
    return 'Obiettivi $energy';
  }

  @override
  String changeThing(String what) {
    return 'Modifica $what';
  }

  @override
  String recordKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'foodEntry': 'Voce del diario pasti',
      'activity': 'Attività',
      'exercise': 'Esercizio',
      'workout': 'Allenamento',
      'session': 'Allenamento svolto',
      'other': 'Misura',
    });
    return '$_temp0';
  }

  @override
  String recordKindCount(String type, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n voci del diario pasti',
      one: '$n voce del diario pasti',
    );
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n attività', one: '$n attività');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n esercizi', one: '$n esercizio');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n allenamenti', one: '$n allenamento');
    String _temp4 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allenamenti svolti',
      one: '$n allenamento svolto',
    );
    String _temp5 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n misure', one: '$n misura');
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
    return 'Corpo · $date';
  }

  @override
  String effectSets(String sets, String workouts) {
    return 'Elimina anche $sets da $workouts nella tua cronologia.';
  }

  @override
  String effectWorkouts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Viene tolto da $n allenamenti salvati.',
      one: 'Viene tolto da $n allenamento salvato.',
    );
    return '$_temp0';
  }

  @override
  String get fieldTime => 'Ora';

  @override
  String get fieldMeal => 'Pasto';

  @override
  String get fieldAmountG => 'Quantità (g)';

  @override
  String get fieldEnergyKcal => 'Energia (kcal)';

  @override
  String get fieldProteinG => 'Proteine (g)';

  @override
  String get fieldCarbsG => 'Carboidrati (g)';

  @override
  String get fieldFatG => 'Grassi (g)';

  @override
  String get fieldNote => 'Nota';

  @override
  String get fieldMuscles => 'Muscoli';

  @override
  String get fieldStart => 'Inizio';

  @override
  String get fieldBurnedKcal => 'Consumo (kcal)';

  @override
  String fieldWithUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String commitExercises(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n esercizi aggiunti',
      one: '$n esercizio aggiunto',
    );
    return '$_temp0';
  }

  @override
  String commitWorkout(String name) {
    return 'Allenamento $name salvato';
  }

  @override
  String commitSessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allenamenti salvati',
      one: '$n allenamento salvato',
    );
    return '$_temp0';
  }

  @override
  String commitBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n misure salvate', one: '$n misura salvata');
    return '$_temp0';
  }

  @override
  String get commitTargets => 'Obiettivi aggiornati';

  @override
  String commitMeal(int n, String toMeal) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n piatti aggiunti $toMeal',
      one: '$n piatto aggiunto $toMeal',
    );
    return '$_temp0';
  }

  @override
  String commitKept(String text, int n) {
    return '$text, per dopo: $n';
  }

  @override
  String commitChanged(String what) {
    return 'Modificato: $what';
  }

  @override
  String commitDeleted(String what) {
    return 'Eliminato: $what';
  }

  @override
  String get mealBreakfast => 'Colazione';

  @override
  String get mealLunch => 'Pranzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get mealSnack => 'Spuntino';

  @override
  String mealTabs(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Colazione',
      'lunch': 'Pranzo',
      'dinner': 'Cena',
      'other': 'Spuntino',
    });
    return '$_temp0';
  }

  @override
  String toMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'alla colazione',
      'lunch': 'al pranzo',
      'dinner': 'alla cena',
      'other': 'agli spuntini',
    });
    return '$_temp0';
  }

  @override
  String addToMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Aggiungi alla colazione',
      'lunch': 'Aggiungi al pranzo',
      'dinner': 'Aggiungi alla cena',
      'other': 'Aggiungi agli spuntini',
    });
    return '$_temp0';
  }

  @override
  String addToMealShort(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Alla colazione',
      'lunch': 'Al pranzo',
      'dinner': 'Alla cena',
      'other': 'Agli spuntini',
    });
    return '$_temp0';
  }

  @override
  String forMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'per la colazione',
      'lunch': 'per il pranzo',
      'dinner': 'per la cena',
      'other': 'come spuntino',
    });
    return '$_temp0';
  }

  @override
  String macroProtein(String grams) {
    return 'P $grams';
  }

  @override
  String macroCarbs(String grams) {
    return 'C $grams';
  }

  @override
  String macroFat(String grams) {
    return 'G $grams';
  }

  @override
  String get activity => 'Attività';

  @override
  String get activityInline => 'attività';

  @override
  String get clear => 'Svuota';

  @override
  String get storedOnPhone => 'Salvato solo su questo telefono.';

  @override
  String get noRequests => 'Ancora nessuna richiesta.';

  @override
  String get toolRead => 'lettura';

  @override
  String get toolProposal => 'proposta';

  @override
  String get toolRequest => 'richiesta';

  @override
  String get errorTag => 'errore';

  @override
  String tokensUsed(String input, String output) {
    return '$input token in ingresso, $output in uscita';
  }

  @override
  String get aiActivity => 'Attività';

  @override
  String get noAi => 'Senza IA';

  @override
  String get noAiHint => 'Tutto il resto funziona anche senza';

  @override
  String get ollamaHint => 'Il tuo server a casa oppure ollama.com';

  @override
  String get ownKeyHint => 'Con la tua chiave API';

  @override
  String get serverAddress => 'Indirizzo del server';

  @override
  String providerApiKey(String provider) {
    return 'Chiave API di $provider';
  }

  @override
  String get apiKeyOllama => 'Chiave API · solo per ollama.com';

  @override
  String get createKey => 'Crea una chiave →';

  @override
  String aiCostNote(String provider) {
    return 'Paghi a $provider quello che usi; un abbonamento a $provider non include l’uso dell’API. Quando chiedi qualcosa, la domanda, le foto e i dati necessari vanno direttamente a $provider. La chiave resta su questo telefono e non fa mai parte di un backup.';
  }

  @override
  String get aiServerNote =>
      'Un semplice indirizzo http non è cifrato: usalo solo nella tua rete di casa. Quando chiedi qualcosa, la domanda, le foto e i dati necessari vanno direttamente a questo server. La chiave resta su questo telefono e non fa mai parte di un backup.';

  @override
  String get testConnect => 'Verifica e connetti';

  @override
  String get chooseAi => 'Scegli la tua IA';

  @override
  String get chooseAiSub =>
      'Può registrare i pasti da una foto, leggere file, rispondere alle domande e proporre modifiche.';

  @override
  String get takePhoto => 'Scatta una foto';

  @override
  String get chooseGallery => 'Scegli dalla galleria';

  @override
  String get chooseFile => 'Scegli un file';

  @override
  String get askExample1 => 'Quante proteine ho mangiato in media questa settimana?';

  @override
  String get askExample2 => 'Il pranzo di ieri era solo mezza porzione';

  @override
  String get askExample3 => 'In quale esercizio sono fermo?';

  @override
  String get addPhotoFile => 'Aggiungi una foto o un file';

  @override
  String get fileKinds => 'PDF, pagina web, CSV, testo o immagine';

  @override
  String get photo => 'Foto';

  @override
  String get photoOptional => 'Foto · facoltativa';

  @override
  String get questionOrChange => 'Domanda o modifica';

  @override
  String get whatToKnow => 'Che cosa vuoi sapere?';

  @override
  String get changesPrepared =>
      'Le modifiche vengono solo preparate. Le controlli una per una prima che siano salvate.';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get you => 'Tu';

  @override
  String get thinking => 'Sto pensando …';

  @override
  String get preparingProposal => 'Preparo una proposta …';

  @override
  String get readingData => 'Leggo i tuoi dati …';

  @override
  String get noAnswer => 'Nessuna risposta. Prova a chiedere in un altro modo.';

  @override
  String providerModel(String provider) {
    return 'Modello di $provider';
  }

  @override
  String get recommended => 'Consigliato';

  @override
  String get aiSettingsSub => 'Facoltativo. Cambia quando vuoi; ogni chiave resta finché non la rimuovi.';

  @override
  String get off => 'Disattivato';

  @override
  String get notSetUp => 'Non configurato';

  @override
  String get model => 'Modello';

  @override
  String get serverAndKey => 'Server e chiave API';

  @override
  String get apiKey => 'Chiave API';

  @override
  String get savedOnPhone => 'Salvata su questo telefono';

  @override
  String get forgetsServer => 'Dimentica il server e la chiave';

  @override
  String get deletesKey => 'Elimina la chiave da questo telefono';

  @override
  String get keyDeleted => 'La chiave viene eliminata da questo telefono. I tuoi dati restano.';

  @override
  String get whatAiReads => 'Che cosa può leggere l’IA';

  @override
  String get allowProposals => 'Consenti proposte';

  @override
  String get allowProposalsSub => 'Nuove voci, modifiche ed eliminazioni. Le approvi una per una.';

  @override
  String get activityLogSub => 'Ogni richiesta e che cosa ha letto l’IA';

  @override
  String get categoryProfile => 'Profilo e obiettivi';

  @override
  String get categoryTraining => 'Allenamento';

  @override
  String get categoryNutrition => 'Alimentazione';

  @override
  String get categoryBody => 'Corpo e misure';

  @override
  String get addFood => 'Aggiungi cibo';

  @override
  String get workout => 'Allenamento';

  @override
  String get workouts => 'Allenamenti';

  @override
  String get workoutInline => 'allenamento';

  @override
  String workoutsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'allenamenti', one: 'allenamento');
    return '$_temp0';
  }

  @override
  String eatenUnit(String unit) {
    return '$unit di apporto';
  }

  @override
  String unitLeftOf(String unit, String total) {
    return '$unit disponibili su $total';
  }

  @override
  String unitOver(String unit, String total) {
    return '$unit oltre $total';
  }

  @override
  String leftOf(String total) {
    return 'disponibili su $total';
  }

  @override
  String overTotal(String total) {
    return 'oltre $total';
  }

  @override
  String burnedBalance(String burned, String balance) {
    return 'consumo ≈ $burned · bilancio $balance';
  }

  @override
  String proposalsWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n proposte in attesa',
      one: '$n proposta in attesa',
    );
    return '$_temp0';
  }

  @override
  String get ai => 'IA';

  @override
  String get nothingOnDay => 'Niente registrato in questo giorno.';

  @override
  String sinceDate(String unit, String date) {
    return '$unit da $date';
  }

  @override
  String weightNow(String weight) {
    return '$weight adesso';
  }

  @override
  String get onTarget => 'in obiettivo';

  @override
  String get over => 'sopra';

  @override
  String get under => 'sotto';

  @override
  String get daysOnTarget => 'giorni in obiettivo';

  @override
  String get avgProtein => 'proteine (media)';

  @override
  String averagePerDay(String unit) {
    return '$unit al giorno in media';
  }

  @override
  String targetValue(String value) {
    return 'obiettivo $value';
  }

  @override
  String get legendBreakfast => 'colazione';

  @override
  String get legendLunch => 'pranzo';

  @override
  String get legendDinnerSnacks => 'cena e spuntini';

  @override
  String unitThisWeek(String unit) {
    return '$unit questa settimana';
  }

  @override
  String get library => 'Libreria';

  @override
  String get noSetsInRange => 'Nessuna serie registrata in questo periodo.';

  @override
  String metricLastSession(String metric) {
    return '$metric · ultima sessione';
  }

  @override
  String changeInRange(String change, String range) {
    return '$change in $range';
  }

  @override
  String changeOverall(String change) {
    return '$change in totale';
  }

  @override
  String get bestSet => 'Serie migliore';

  @override
  String get maxReps => 'Max ripetizioni';

  @override
  String get bestVolumeWorkout => 'Volume massimo in un allenamento';

  @override
  String get mostInWorkout => 'Massimo in un allenamento';

  @override
  String get repMaxes => 'Carichi massimi per ripetizioni';

  @override
  String get repMaxesHint => 'Il tuo carico più alto per almeno queste ripetizioni.';

  @override
  String atLeastReps(int n) {
    return '$n+ rip.';
  }

  @override
  String totalsIn(String range) {
    return 'Totali · $range';
  }

  @override
  String get perWeekInline => 'a settimana';

  @override
  String get lastTimeInline => 'ultima volta';

  @override
  String volumeInline(String unit) {
    return '$unit di volume';
  }

  @override
  String get totalTimeInline => 'tempo totale';

  @override
  String get recordHistory => 'Storico dei record';

  @override
  String sessionsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'sessioni', one: 'sessione');
    return '$_temp0';
  }

  @override
  String get personalRecord => 'record personale';

  @override
  String get reps => 'Ripetizioni';

  @override
  String get repsUnit => 'ripetizioni';

  @override
  String repsValue(String value) {
    return '$value rip.';
  }

  @override
  String get metricMax => 'Max';

  @override
  String get metricVolume => 'Volume';

  @override
  String get range1w => '1S';

  @override
  String get range1m => '1M';

  @override
  String get range3m => '3M';

  @override
  String get range1y => '1A';

  @override
  String get editExercise => 'Modifica esercizio';

  @override
  String get editExerciseArrow => 'Modifica esercizio →';

  @override
  String get newExercise => 'Nuovo esercizio';

  @override
  String get deleteExercise => 'Elimina esercizio';

  @override
  String get exerciseDeleteNote => 'Vengono eliminate anche tutte le sue serie registrate.';

  @override
  String usedIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Usato in $n allenamenti · le modifiche valgono per tutti',
      one: 'Usato in $n allenamento · le modifiche valgono anche lì',
    );
    return '$_temp0';
  }

  @override
  String get muscleGroups => 'Gruppi muscolari';

  @override
  String get muscleHint => 'quadricipiti, glutei';

  @override
  String get equipment => 'Attrezzatura';

  @override
  String get equipmentHint => 'bilanciere';

  @override
  String get trackedAs => 'Si registra come';

  @override
  String get category => 'Categoria';

  @override
  String get trackRepsWeight => 'rip. × kg';

  @override
  String get trackTime => 'tempo';

  @override
  String get trackDistance => 'distanza';

  @override
  String get catLegs => 'Gambe';

  @override
  String get catPush => 'Spinta';

  @override
  String get catPull => 'Trazione';

  @override
  String get catCore => 'Core';

  @override
  String get catCardio => 'Cardio';

  @override
  String get catOther => 'Altro';

  @override
  String get addExercise => 'Aggiungi esercizio';

  @override
  String get swapExercise => 'Sostituisci esercizio';

  @override
  String get noExercisesYetNoAi => 'Ancora nessun esercizio. Aggiungine uno per iniziare.';

  @override
  String get noExercisesYetLong =>
      'Ancora nessun esercizio. Aggiungine uno o importa una scheda in Training → Allenamenti.';

  @override
  String get searchExercises => 'Cerca esercizi';

  @override
  String get nutritionLabel => 'Etichetta nutrizionale';

  @override
  String get whatIAte => 'Cosa ho mangiato';

  @override
  String get estimate => 'Stima';

  @override
  String get dish => 'Piatto';

  @override
  String get photographLabel => 'Fotografa l’etichetta';

  @override
  String get whatDidYouEat => 'Che cosa hai mangiato?';

  @override
  String labelSub(String forMeal) {
    return 'L’IA legge l’etichetta e propone una porzione $forMeal.';
  }

  @override
  String dishSub(String forMeal) {
    return 'Descrivilo, aggiungi una foto o entrambe le cose. L’IA stima ogni piatto e lo propone $forMeal.';
  }

  @override
  String get description => 'Descrizione';

  @override
  String get labelNoteHint => 'Ho mangiato mezza confezione';

  @override
  String get dishHint => '2 uova, pane tostato con burro, un caffellatte';

  @override
  String get photoAdded => 'Foto aggiunta';

  @override
  String get nothingLoggedUntil => 'Niente viene registrato finché non approvi.';

  @override
  String lookingUp(String code) {
    return 'Cerco $code …';
  }

  @override
  String get scanSaved => 'salvato';

  @override
  String get scanNotFound => 'non trovato, inserisci i valori';

  @override
  String get scanBarcode => 'Scansiona codice a barre';

  @override
  String get enterManually => 'Inserisci a mano';

  @override
  String get scanHint => 'Inquadra il codice a barre. La ricerca avviene su Open Food Facts, senza account.';

  @override
  String get backupSaved => 'Backup salvato';

  @override
  String get readWithAiTitle => 'Leggere questo file con l’IA?';

  @override
  String readWithAiBody(String file) {
    return '$file non può essere letto direttamente. La tua IA può farne una proposta che controlli prima che qualcosa venga salvato.';
  }

  @override
  String get readFile => 'Leggi il file';

  @override
  String importNamed(String file) {
    return 'Importa $file';
  }

  @override
  String backupFrom(String date, String rows) {
    return 'Backup: $date · $rows';
  }

  @override
  String backupUndated(String rows) {
    return 'Backup senza data · $rows';
  }

  @override
  String get merge => 'Unisci';

  @override
  String get replaceEverything => 'Sostituisci tutto';

  @override
  String get mergeSub => 'Aggiunge ciò che manca, mantiene i dati attuali';

  @override
  String get replaceSub => 'Prima elimina i dati su questo telefono';

  @override
  String get replaceTitle => 'Sostituire tutti i dati?';

  @override
  String get replaceBody => 'Tutto ciò che è su questo telefono viene sostituito dal backup.';

  @override
  String get replace => 'Sostituisci';

  @override
  String importedRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n righe importate', one: '$n riga importata');
    return '$_temp0';
  }

  @override
  String get backupSub => 'I tuoi dati sono solo su questo telefono. Esporta un backup ogni tanto.';

  @override
  String get backup => 'Backup';

  @override
  String get saveBackup => 'Salva file di backup';

  @override
  String get neverExported => 'Mai esportato';

  @override
  String lastExport(String date) {
    return 'Ultimo: $date';
  }

  @override
  String get shareBackup => 'Condividi backup';

  @override
  String get shareBackupSub => 'Su Drive, via e-mail, su un altro telefono …';

  @override
  String get importTitle => 'Importazione';

  @override
  String get importVerb => 'Importa';

  @override
  String get importFile => 'Importa un file';

  @override
  String get importFileSub => 'Backup, CSV di allenamenti (Strong, Hevy …), CSV di misure, JSON di allenamento';

  @override
  String get importNote =>
      'PDF, pagine web e foto (ad es. la scheda del tuo coach) vengono letti dalla tua IA, se configurata. Le chiavi API non fanno mai parte di un backup.';

  @override
  String andMore(int n) {
    return '… e altri $n';
  }

  @override
  String get unknownExercises => 'Gli esercizi sconosciuti vengono creati; quelli noti sono riconosciuti dal nome.';

  @override
  String warnSkippedRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n righe senza data o esercizio sono state saltate.',
      one: '$n riga senza data o esercizio è stata saltata.',
    );
    return '$_temp0';
  }

  @override
  String get warnPounds => 'I pesi in lb non sono stati convertiti; controlla l’anteprima.';

  @override
  String get addTo => 'Aggiungi a';

  @override
  String get barcode => 'Codice a barre';

  @override
  String get newEntry => 'Nuova voce';

  @override
  String get searchSaved => 'Cerca nei salvati';

  @override
  String get savedEmptyHint => 'Ancora niente di salvato. Attiva «Salva per dopo» su una voce per ritrovarla qui.';

  @override
  String get savedNoMatch => 'Nessun risultato in «Salvati». Crea una nuova voce o scansiona il codice a barre.';

  @override
  String get saved => 'Salvati';

  @override
  String burnedLine(String total, String parts) {
    return 'Consumo ≈ $total · $parts';
  }

  @override
  String burnedWorkouts(String energy) {
    return 'allenamenti $energy';
  }

  @override
  String burnedActivities(String energy) {
    return 'attività $energy';
  }

  @override
  String get burnedBase => 'metabolismo + quotidiano';

  @override
  String get nothingYet => 'ancora niente';

  @override
  String get entriesKeepValues => 'Le voci già registrate mantengono i loro valori.';

  @override
  String get savedItem => 'Elemento salvato';

  @override
  String get newSavedItem => 'Nuovo elemento salvato';

  @override
  String get deleteSavedItem => 'Elimina elemento salvato';

  @override
  String get entryNameHint => 'Pasta da Luca';

  @override
  String get amountOptional => 'Quantità · facoltativa';

  @override
  String get noteHint => 'Che cosa c’era dentro';

  @override
  String get saveForLaterSub => 'Tiene una copia in «Salvati», così puoi registrarla di nuovo.';

  @override
  String get favorite => 'Preferito';

  @override
  String get entryStandsAlone => 'Ogni voce è indipendente: modificarla in seguito non cambia mai «Salvati».';

  @override
  String get changeServings => 'Cambia porzioni';

  @override
  String get changeGrams => 'Cambia grammi';

  @override
  String get moveToMeal => 'Sposta in un altro pasto';

  @override
  String get servings => 'Porzioni';

  @override
  String get servingsUnit => 'porzioni';

  @override
  String get grams => 'Grammi';

  @override
  String get moveTo => 'Sposta in';

  @override
  String savedForLater(String name) {
    return 'Salvato per dopo: $name';
  }

  @override
  String get measureWaist => 'Vita';

  @override
  String get measureChest => 'Torace';

  @override
  String get measureArm => 'Braccio';

  @override
  String get measureHips => 'Fianchi';

  @override
  String measureInline(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'weight': 'peso',
      'waist': 'vita',
      'chest': 'torace',
      'arm': 'braccio',
      'other': 'fianchi',
    });
    return '$_temp0';
  }

  @override
  String logMeasure(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'weight': 'Registra peso',
      'waist': 'Registra vita',
      'chest': 'Registra torace',
      'arm': 'Registra braccio',
      'other': 'Registra fianchi',
    });
    return '$_temp0';
  }

  @override
  String measureToday(String measure) {
    return '$measure oggi';
  }

  @override
  String get log => 'Registra';

  @override
  String get latest => 'attuale';

  @override
  String changeInDays(String change, int n) {
    return '$change in $n gg';
  }

  @override
  String get twoEntriesNeeded => 'Registra almeno due valori per vedere una tendenza.';

  @override
  String get sevenDayAverage => 'Media di 7 giorni';

  @override
  String get weighIns => 'pesate';

  @override
  String get entries => 'Voci';

  @override
  String entryOf(String date) {
    return 'la voce ($date)';
  }

  @override
  String sourceInline(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'ai': 'dall’IA',
      'claude': 'dall’IA',
      'import': 'importato',
      'other': 'fonte: $source',
    });
    return '$_temp0';
  }

  @override
  String get exercises => 'Esercizi';

  @override
  String get records => 'Record';

  @override
  String get trendsEmpty => 'Registra qualche allenamento per vedere le tendenze.';

  @override
  String ofTotal(String total) {
    return 'su $total';
  }

  @override
  String gotStronger(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'esercizi in progresso',
      one: 'esercizio in progresso',
    );
    return '$_temp0';
  }

  @override
  String bestOn(String date) {
    return 'migliore · $date';
  }

  @override
  String get noChange => 'invariato';

  @override
  String get recordsEmpty => 'Ancora nessun record. Una serie che batte tutte le precedenti è un PR.';

  @override
  String recordsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'record', one: 'record');
    return '$_temp0';
  }

  @override
  String personalRecordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n record', one: '$n record');
    return '$_temp0';
  }

  @override
  String lastExercise(String name) {
    return 'ultimo: $name';
  }

  @override
  String sinceDay(String date) {
    return 'da $date';
  }

  @override
  String get averageBalance => 'bilancio giornaliero medio · 4 settimane';

  @override
  String perWeekApprox(String weight) {
    return '≈ $weight / settimana';
  }

  @override
  String get eaten => 'apporto';

  @override
  String get burnedEstimate => 'consumo (stimato)';

  @override
  String get avgEaten => 'apporto medio';

  @override
  String get avgBurned => 'consumo medio';

  @override
  String daysLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'giorni registrati', one: 'giorno registrato');
    return '$_temp0';
  }

  @override
  String get burnedExplained =>
      'Consumo = metabolismo basale × attività + allenamenti + attività registrate. Una stima, non una misurazione.';

  @override
  String get enterValues => 'Inserisci i valori';

  @override
  String get addedToToday => 'Aggiunto a oggi';

  @override
  String get search => 'Cerca';

  @override
  String get savedListEmpty =>
      'Ancora niente di salvato. Attiva «Salva per dopo» quando registri qualcosa oppure usa ＋ Aggiungi.';

  @override
  String newRecordToast(String exercise) {
    return 'Nuovo record personale · $exercise';
  }

  @override
  String get finishWorkoutQ => 'Terminare l’allenamento?';

  @override
  String get finish => 'Termina';

  @override
  String get discardWorkout => 'Scarta allenamento';

  @override
  String get discardWorkoutQ => 'Scartare questo allenamento?';

  @override
  String get allSetsDeleted => 'Tutte le serie registrate vengono eliminate.';

  @override
  String get addAnExercise => 'Aggiungi un esercizio';

  @override
  String logSet(String number) {
    return 'Registra serie $number';
  }

  @override
  String get emptyWorkout => 'Allenamento vuoto. Aggiungi gli esercizi man mano.';

  @override
  String positionOf(String position, String total) {
    return '$position di $total';
  }

  @override
  String lastTime(String sets) {
    return 'Ultima volta  $sets';
  }

  @override
  String setNumber(String number) {
    return 'Serie $number';
  }

  @override
  String setNumberInline(String number) {
    return 'la serie $number';
  }

  @override
  String get prTag => 'PR';

  @override
  String prCount(int n) {
    return '$n PR';
  }

  @override
  String prsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'PR', one: 'PR');
    return '$_temp0';
  }

  @override
  String get minSec => 'min:s';

  @override
  String get seconds => 'Secondi';

  @override
  String get secUnit => 's';

  @override
  String get distance => 'Distanza';

  @override
  String get timeOptional => 'tempo · facoltativo';

  @override
  String get minutes => 'Minuti';

  @override
  String setsProgress(String done, String target) {
    return '$done / $target serie';
  }

  @override
  String get deleteLoggedWorkout => 'Elimina allenamento svolto';

  @override
  String get itsSetsDeleted => 'Vengono eliminate anche le sue serie registrate.';

  @override
  String get workoutDone => 'Allenamento terminato';

  @override
  String setsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'serie', one: 'serie');
    return '$_temp0';
  }

  @override
  String unitVolume(String unit) {
    return '$unit di volume';
  }

  @override
  String get burnedByYou => 'Consumo · inserito da te';

  @override
  String get burnedFromSets => 'Consumo · stimato dalle tue serie';

  @override
  String get burned => 'Consumo';

  @override
  String get noSetsLogged => 'Nessuna serie registrata.';

  @override
  String get editNotes => 'Modifica note';

  @override
  String get reestimate => 'Ricalcola l’energia consumata';

  @override
  String get activitySub => 'Energia consumata fuori dagli allenamenti, ad es. una lunga camminata o un giro in bici.';

  @override
  String get what => 'Che cosa';

  @override
  String get activityHint => 'Camminata 45 min';

  @override
  String get addActivity => 'Aggiungi attività';

  @override
  String get history => 'Cronologia';

  @override
  String get runningNow => 'In corso';

  @override
  String setsLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n serie registrate',
      one: '$n serie registrata',
    );
    return '$_temp0';
  }

  @override
  String get readyToStart => 'Pronto per iniziare';

  @override
  String lastWorkoutWhen(String when) {
    return 'Ultimo allenamento · $when';
  }

  @override
  String get start => 'Inizia';

  @override
  String get moreWorkouts => 'Altri allenamenti';

  @override
  String get noWorkoutsYetNoAi => 'Ancora nessun allenamento. Creane uno per iniziare.';

  @override
  String get noWorkoutsYet => 'Ancora nessun allenamento. Creane uno, importa una scheda o chiedi all’IA.';

  @override
  String newTarget(String target) {
    return 'Nuovo obiettivo  $target';
  }

  @override
  String get checkTraining => 'Controlla i progressi';

  @override
  String get checkTrainingRequest => 'Controlla il mio allenamento e i miei obiettivi calorici e proponi cosa cambiare';

  @override
  String checkTrainingTooEarly(int n) {
    return 'Dati ancora insufficienti. Registra prima un esercizio in almeno $n allenamenti.';
  }

  @override
  String get autoCheckTraining => 'Controlla l’allenamento automaticamente';

  @override
  String autoCheckTrainingSub(int days) {
    return 'Dopo un allenamento, al massimo ogni $days giorni: esercizi e obiettivi calorici. Usa la tua chiave API. Approvi tu ogni proposta.';
  }

  @override
  String get startEmpty => 'Inizia vuoto';

  @override
  String get importRoutine => 'Importa scheda';

  @override
  String get whatShouldWorkoutDo => 'A che cosa deve servire l’allenamento?';

  @override
  String get workoutRequestHint => 'Parte superiore, solo manubri, 5 esercizi';

  @override
  String get historyEmpty => 'Ancora niente registrato. Inizia un allenamento o aggiungi un’attività.';

  @override
  String get sameAsBefore => 'come la settimana precedente';

  @override
  String vsWeekBefore(String diff) {
    return '$diff vs settimana prec.';
  }

  @override
  String get nothingInWeek => 'Niente registrato in questa settimana.';

  @override
  String get thisWeek => 'Questa settimana';

  @override
  String weekOf(String date) {
    return 'Settimana: $date';
  }

  @override
  String aDay(String energy) {
    return '$energy al giorno';
  }

  @override
  String get noExercisesYet => 'Ancora nessun esercizio';

  @override
  String get metricSets => 'Serie';

  @override
  String get discardChangesQ => 'Scartare le modifiche?';

  @override
  String get editsNotSaved => 'Le modifiche a questo allenamento non sono salvate.';

  @override
  String get keepEditing => 'Continua a modificare';

  @override
  String get newWorkout => 'Nuovo allenamento';

  @override
  String get duplicate => 'Duplica';

  @override
  String get deleteWorkout => 'Elimina allenamento';

  @override
  String get nameWorkout => 'Dai un nome all’allenamento';

  @override
  String get workoutNotesHint => 'Riscaldamento, indicazioni, focus …';

  @override
  String get editorEmpty => 'Aggiungi esercizi dalla tua libreria. Trascina ⋮⋮ per riordinarli.';

  @override
  String copyName(String name) {
    return '$name (copia)';
  }

  @override
  String savedCopy(String name) {
    return 'Copia di $name salvata';
  }

  @override
  String get workoutsStay => 'Gli allenamenti svolti restano nella tua cronologia.';

  @override
  String get durationSeconds => 'Durata in secondi';

  @override
  String get removeFromWorkout => 'Rimuovi dall’allenamento';

  @override
  String get swap => 'Sostituisci';

  @override
  String unitOptional(String unit) {
    return '$unit · facoltativo';
  }

  @override
  String get tapNumber => 'Tocca un numero per scriverlo.';

  @override
  String get notifChannel => 'Proposte dell’IA';

  @override
  String get notifChannelSub => 'Suggerimenti dell’IA in attesa della tua approvazione';

  @override
  String notifTitle(String title) {
    return 'Da controllare: $title';
  }

  @override
  String notifBody(String summary) {
    return '$summary · tocca per controllare';
  }

  @override
  String get errNoConnection => 'Nessuna connessione. Controlla la rete e riprova.';

  @override
  String get errInvalidData => 'I dati non sono validi o sono incompleti.';

  @override
  String errUnknown(String detail) {
    return 'Qualcosa è andato storto: $detail';
  }

  @override
  String get errServerUrlMissing => 'Inserisci l’indirizzo del tuo server Ollama.';

  @override
  String get errServerUrlInvalid => 'Non sembra un indirizzo di server.';

  @override
  String errKeyMissing(String provider) {
    return 'Incolla la tua chiave API di $provider.';
  }

  @override
  String get errKeyInvalid => 'Non sembra una chiave API. Copiala di nuovo.';

  @override
  String errProviderNotSetUp(String provider) {
    return '$provider non è ancora configurato.';
  }

  @override
  String get errNoAi => 'Nessuna IA è configurata. Scegline una in Io → Assistente IA.';

  @override
  String errKeyLost(String provider) {
    return 'Manca la chiave API di $provider. Inseriscila di nuovo in Io → Assistente IA.';
  }

  @override
  String get errTooManySteps =>
      'Interrotto: l’IA aveva bisogno di troppi passaggi. Prova con una richiesta più semplice.';

  @override
  String get errUnrealistic => 'Inserisci un valore realistico.';

  @override
  String get errValueMissing => 'Inserisci almeno un valore.';

  @override
  String get errExerciseName => 'L’esercizio ha bisogno di un nome.';

  @override
  String errExerciseExists(String name) {
    return 'Esiste già un esercizio chiamato «$name».';
  }

  @override
  String get errNameMissing => 'Dagli un nome.';

  @override
  String get errNegative => 'I valori non possono essere negativi.';

  @override
  String get errGrams => 'Inserisci una quantità superiore a 0 g.';

  @override
  String errKcalTarget(String min, String max) {
    return 'L’obiettivo di kcal deve essere tra $min e $max.';
  }

  @override
  String get errProteinTarget => 'L’obiettivo di proteine deve essere tra 0 e 500 g.';

  @override
  String get errBurnedMissing => 'Inserisci le kcal consumate.';

  @override
  String get errWorkoutName => 'L’allenamento ha bisogno di un nome.';

  @override
  String get errNothingSelected => 'Niente di selezionato.';

  @override
  String errRecordGone(String name) {
    return '$name non esiste più. Escludilo o rifiuta la proposta.';
  }

  @override
  String errRecordChanged(String name) {
    return '$name è cambiato dopo questa proposta. Escludilo o chiedi di nuovo.';
  }

  @override
  String get errNoValueLeft => 'Non resterebbe nessun valore. Elimina piuttosto la voce.';

  @override
  String get errCsvEmpty => 'Il file CSV non contiene righe di dati.';

  @override
  String get errCsvNoBody => 'Nessun peso o misura con data trovato.';

  @override
  String get errCsvNoWorkouts =>
      'Nessun allenamento trovato. Il file deve avere una colonna data e una colonna esercizio.';

  @override
  String get errJsonUnknown => 'Struttura JSON sconosciuta.';

  @override
  String get errJsonInvalid => 'Questo file non è un JSON valido.';

  @override
  String get errImportFormat => 'Questo formato di file non può essere importato direttamente.';

  @override
  String get errNotBackup => 'Questo non è un backup di HealthTracker.';

  @override
  String get errBackupNewer =>
      'Questo backup è stato creato con una versione più recente dell’app. Aggiorna prima l’app.';

  @override
  String get errFileUnreadable => 'Impossibile leggere il file.';

  @override
  String errFileNamedUnreadable(String file) {
    return 'Impossibile leggere $file.';
  }

  @override
  String get errPdfTooLarge => 'Questo PDF è troppo grande (massimo 30 MB).';

  @override
  String errFileFormat(String file) {
    return 'L’IA non può leggere il formato di $file. Usa un PDF, una foto, una pagina web o un file di testo.';
  }

  @override
  String errFileEmpty(String file) {
    return '$file è vuoto.';
  }

  @override
  String errFileTooLong(String file) {
    return '$file è troppo lungo per l’IA.';
  }

  @override
  String get errCancelled => 'Annullato.';

  @override
  String errAnswerUnreadable(String provider) {
    return '$provider ha inviato una risposta che l’app non riesce a leggere. Controlla l’indirizzo del server.';
  }

  @override
  String errAnswerUnusable(String provider) {
    return '$provider ha inviato una risposta inutilizzabile. Riprova.';
  }

  @override
  String errDeclined(String provider) {
    return '$provider ha declinato questa richiesta.';
  }

  @override
  String errTimeout(String provider) {
    return '$provider ha impiegato troppo tempo a rispondere. Riprova.';
  }

  @override
  String errUnreachable(String provider) {
    return '$provider non è raggiungibile. Controlla la connessione.';
  }

  @override
  String errNoCredit(String provider) {
    return 'Il tuo account $provider non ha più credito. Ricaricalo sul loro sito.';
  }

  @override
  String errKeyRejected(String provider) {
    return '$provider non ha accettato la chiave API.';
  }

  @override
  String errKeyForbidden(String detail) {
    return 'Questa chiave API non ha i permessi necessari. $detail';
  }

  @override
  String errModelUnknown(String provider, String detail) {
    return '$provider non conosce questo modello o indirizzo. $detail';
  }

  @override
  String errFileTooLargeFor(String provider) {
    return 'Il file è troppo grande per $provider.';
  }

  @override
  String errRateLimited(String provider) {
    return '$provider sta limitando le richieste. Aspetta un momento e riprova.';
  }

  @override
  String errProviderDown(String provider) {
    return '$provider ha dei problemi al momento. Riprova più tardi.';
  }

  @override
  String errRefused(String provider, String detail) {
    return '$provider ha rifiutato la richiesta. $detail';
  }

  @override
  String get errCutOff => 'La risposta era troppo lunga ed è stata troncata. Prova con una richiesta più semplice.';

  @override
  String get errOllamaNoModels => 'Ancora nessun modello su questo server. Installane uno con «ollama pull».';

  @override
  String get errOllamaPdf => 'Ollama non può leggere i PDF. Usa foto delle pagine o passa a un’altra IA.';

  @override
  String errModelNoVision(String model) {
    return '$model non può vedere le foto. Scegli un modello con visione in Io → Assistente IA.';
  }

  @override
  String get dictate => 'Detta';

  @override
  String get stopDictation => 'Termina la dettatura';

  @override
  String get listening => 'In ascolto …';

  @override
  String get dictationNote =>
      'Il microfono usa il riconoscimento vocale del tuo telefono. A seconda del telefono, ciò che dici viene inviato al suo fornitore, di solito Google. L’IA riceve solo il testo che invii.';

  @override
  String get errMicDenied =>
      'HealthTracker non può usare il microfono. Consentilo nelle impostazioni Android dell’app.';

  @override
  String get errSpeechUnavailable => 'Questo telefono non ha il riconoscimento vocale.';

  @override
  String errSpeechLanguage(String language) {
    return 'Il riconoscimento vocale di questo telefono non conosce questa lingua: $language. Puoi aggiungerla nelle impostazioni Android dell’inserimento vocale.';
  }

  @override
  String get errSpeechOffline => 'Il riconoscimento vocale non ha connessione al momento.';

  @override
  String get errSpeechFailed => 'La dettatura non ha funzionato. Riprova.';

  @override
  String get errOffUnreachable => 'Open Food Facts non è raggiungibile al momento.';

  @override
  String removeThing(String what) {
    return 'Rimuovi $what';
  }

  @override
  String get appName => 'HealthTracker';

  @override
  String get languageName => 'Italiano';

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
    return '«$field» non può essere vuoto.';
  }

  @override
  String errFieldMissing(String field) {
    return 'Manca «$field».';
  }

  @override
  String errFieldNumber(String field) {
    return '«$field» deve essere un numero.';
  }

  @override
  String errFieldRange(String field) {
    return '«$field» è fuori dall’intervallo consentito.';
  }

  @override
  String errFieldOneOf(String field, String allowed) {
    return '«$field» deve essere uno di questi valori: $allowed.';
  }

  @override
  String errFieldList(String field) {
    return '«$field» deve essere un elenco di voci.';
  }

  @override
  String errFieldDate(String value) {
    return '«$value» non è una data valida. Usa il formato 2026-12-31.';
  }

  @override
  String errFieldTime(String field) {
    return '«$field» deve essere un orario come 18:30.';
  }

  @override
  String errFieldFixed(String field) {
    return '«$field» non può essere modificato qui.';
  }

  @override
  String errDishKcal(String field) {
    return 'Manca «$field». Indica le kcal totali oppure le kcal per 100 g insieme ai grammi.';
  }

  @override
  String get errExerciseSets => 'Ogni esercizio ha bisogno di almeno una serie.';

  @override
  String get plan => 'Piano';

  @override
  String get planWeekdays => 'Giorni fissi';

  @override
  String get planInterval => 'Intervallo';

  @override
  String get planOrder => 'Ordine';

  @override
  String get planInOrder => 'Nell’ordine';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Ogni $n giorni', one: 'Ogni giorno');
    return '$_temp0';
  }

  @override
  String daysUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'giorni', one: 'giorno');
    return '$_temp0';
  }

  @override
  String get planOffHint => 'Non pianificato. Inizialo quando vuoi.';

  @override
  String get planWeekdaysHint => 'Proposto in questi giorni, ogni settimana.';

  @override
  String get planIntervalHint => 'Contato dal primo giorno, anche se ne salti uno.';

  @override
  String get planOrderHint =>
      'Una voce al giorno, poi si ricomincia. Se salti un allenamento aspetta, così l’ordine resta sempre lo stesso. Tocca una voce per renderla la prossima.';

  @override
  String get planFirstDay => 'Primo giorno';

  @override
  String planNextOn(String name) {
    return 'Prossimo: $name';
  }

  @override
  String get restDay => 'Giorno di riposo';

  @override
  String get addWorkout => 'Aggiungi allenamento';

  @override
  String get addRestDay => 'Aggiungi giorno di riposo';

  @override
  String get plannedToday => 'In programma oggi';

  @override
  String get missed => 'Saltato';

  @override
  String nextPlannedOn(String day) {
    return 'Prossimo in programma · $day';
  }

  @override
  String missedOn(String day) {
    return 'Saltato · $day';
  }

  @override
  String get skip => 'Salta';

  @override
  String get move => 'Sposta';

  @override
  String skippedNamed(String name) {
    return '$name: saltato';
  }

  @override
  String movedNamed(String name, String day) {
    return '$name: spostato a $day';
  }

  @override
  String moveNamedTo(String name) {
    return 'Sposta $name a';
  }

  @override
  String planOf(String name) {
    return 'Piano: $name';
  }

  @override
  String plansCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n piani', one: '$n piano');
    return '$_temp0';
  }

  @override
  String planFrom(String day) {
    return 'da $day';
  }

  @override
  String planReplaces(String names) {
    return 'Sostituisce il piano proprio di $names.';
  }

  @override
  String commitPlans(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n piani aggiornati', one: 'Piano aggiornato');
    return '$_temp0';
  }

  @override
  String get errPlanNoDay => 'Scegli almeno un giorno.';

  @override
  String get errPlanNoWorkout => 'L’ordine ha bisogno di almeno un allenamento.';

  @override
  String errPlanWorkoutUnknown(String name) {
    return 'Non c’è nessun allenamento chiamato $name. Se aspetta la tua approvazione, approvalo prima.';
  }

  @override
  String get notifMissedChannel => 'Allenamenti saltati';

  @override
  String get notifMissedChannelSub => 'La mattina dopo un allenamento in programma che non hai fatto';

  @override
  String notifMissedTitle(String names) {
    return 'Saltato ieri: $names';
  }

  @override
  String get notifMissedBody => 'Saltalo o spostalo a un altro giorno.';

  @override
  String get widgets => 'Widget';

  @override
  String get widgetsSub => 'Pasti, allenamenti e progressi nella schermata Home';

  @override
  String get widgetsHint =>
      'Aggiungine uno qui, oppure tieni premuto un punto vuoto della schermata Home e scegli Widget. Tutti si possono ridimensionare.';

  @override
  String get widgetsPrivacy => 'I widget mostrano i tuoi dati a chiunque veda la schermata Home.';

  @override
  String get widgetsNoPin =>
      'Il tuo launcher non può aggiungere widget da qui. Tieni premuto un punto vuoto della schermata Home e scegli Widget.';

  @override
  String get widgetAdd => 'Aggiungi';

  @override
  String get widgetSets => 'Pagine intere';

  @override
  String get widgetSingle => 'Widget singoli';

  @override
  String get widgetDaySet => 'Pagina del giorno';

  @override
  String get widgetDaySetSub => 'Pasti, allenamento, muscoli e una statistica in un widget';

  @override
  String get widgetProgressSet => 'Pagina dei progressi';

  @override
  String get widgetProgressSetSub => 'Allenamento, peso, calorie e mese in un widget';

  @override
  String get widgetFoodSub => 'Registra un pasto, detta o chiedi all’IA';

  @override
  String get widgetWorkoutSub => 'Inizia, registra le serie, salta o sposta';

  @override
  String get widgetStatistics => 'Statistiche';

  @override
  String get widgetStatisticsSub => 'Un esercizio, peso, calorie o record';

  @override
  String get widgetMonthSub => 'Giorni in obiettivo e allenamenti';

  @override
  String get widgetMuscles => 'Equilibrio muscolare';

  @override
  String get widgetMusclesSub => 'Serie per muscolo negli ultimi 7 giorni';

  @override
  String get widgetPickStat => 'Cosa deve mostrare?';

  @override
  String get widgetPickFood => 'Pulsante della misura più piccola';

  @override
  String widgetUnitLeft(String unit) {
    return '$unit rimaste';
  }

  @override
  String widgetUnitOver(String unit) {
    return '$unit in più';
  }

  @override
  String get widgetLeft => 'rimaste';

  @override
  String get widgetOver => 'in più';

  @override
  String get widgetLogged => 'Registrato';

  @override
  String get widgetUndo => 'Annulla';

  @override
  String widgetSkipQ(String name) {
    return 'Saltare $name?';
  }

  @override
  String get widgetKeep => 'Mantieni';

  @override
  String get widgetTomorrow => 'Domani';

  @override
  String get widgetOtherDay => 'Altro giorno';

  @override
  String get widgetOrderStays => 'L’ordine del tuo piano non cambia.';

  @override
  String get widgetAfterThat => 'Dopo';

  @override
  String widgetSetOf(String n, String total) {
    return 'Serie $n di $total';
  }

  @override
  String get widgetLogSet => 'Registra serie';

  @override
  String get widgetDoneToday => 'Fatto oggi';

  @override
  String widgetNextNamed(String name, String day) {
    return 'Prossimo: $name · $day';
  }

  @override
  String get widgetStartEarly => 'Inizia ora';

  @override
  String get widgetOpenApp => 'Apri app';

  @override
  String get widgetBodyWeight => 'Peso corporeo';

  @override
  String widgetAverage(String unit) {
    return '$unit in media';
  }

  @override
  String get widgetBalance => 'Bilancio energetico';

  @override
  String get widgetBalanceShort => 'Bilancio';

  @override
  String get widgetLatestRecord => 'Ultimo record';

  @override
  String get widget3Months => '3 mesi';

  @override
  String get widget7Days => '7 giorni';

  @override
  String get widget8Weeks => '8 settimane';

  @override
  String get widgetBestVolume => 'Volume massimo';

  @override
  String get widgetLastDone => 'Ultima volta';

  @override
  String get widgetTarget => 'Obiettivo';

  @override
  String get widgetToGo => 'Mancano';

  @override
  String get widgetPerWeek => 'A settimana';

  @override
  String get widgetHighest => 'Massimo';

  @override
  String get widgetLowest => 'Minimo';

  @override
  String get widgetWeighIns => 'Pesate';

  @override
  String get widgetOnTarget => 'In obiettivo';

  @override
  String get widgetOverTarget => 'Sopra';

  @override
  String get widgetUnderTarget => 'Sotto';

  @override
  String widgetOfDays(String n, String total) {
    return '$n di $total';
  }

  @override
  String get widgetEaten => 'Apporto';

  @override
  String get widgetWeekTotal => 'Settimana';

  @override
  String get widgetFromWorkouts => 'Da allenamenti';

  @override
  String get widgetDaysBelow => 'Giorni in negativo';

  @override
  String get widgetBestWeek => 'Settimana migliore';

  @override
  String get widgetThisMonth => 'Questo mese';

  @override
  String get widgetThisYear => 'Quest’anno';

  @override
  String get widgetNoData => 'Ancora nessun dato';

  @override
  String get widgetLast7Days => 'Ultimi 7 giorni';

  @override
  String get widgetMusclesWeek => 'Muscoli, ultimi 7 giorni';

  @override
  String get widgetLeastTrained => 'Meno allenato';

  @override
  String get widgetLeast => 'Meno';

  @override
  String get widgetFront => 'Corpo davanti';

  @override
  String get widgetBack => 'Corpo dietro';

  @override
  String widgetMore(String what) {
    return 'Più $what';
  }

  @override
  String widgetLess(String what) {
    return 'Meno $what';
  }

  @override
  String get muscleChest => 'Petto';

  @override
  String get muscleShoulders => 'Spalle';

  @override
  String get muscleTriceps => 'Tricipiti';

  @override
  String get muscleBiceps => 'Bicipiti';

  @override
  String get muscleForearms => 'Avambracci';

  @override
  String get muscleAbs => 'Addominali';

  @override
  String get muscleObliques => 'Obliqui';

  @override
  String get muscleQuads => 'Quadricipiti';

  @override
  String get muscleHamstrings => 'Femorali';

  @override
  String get muscleGlutes => 'Glutei';

  @override
  String get muscleCalves => 'Polpacci';

  @override
  String get muscleBack => 'Schiena';

  @override
  String get muscleTraps => 'Trapezi';

  @override
  String get muscleLowerBack => 'Lombari';
}
