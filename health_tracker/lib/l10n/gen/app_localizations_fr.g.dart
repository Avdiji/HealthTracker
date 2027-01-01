// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.g.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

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
  String get dateHint => 'jj/mm/aaaa';

  @override
  String relativeDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'il y a $n jours',
      one: 'hier',
      zero: 'aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get back => 'Retour';

  @override
  String get cancel => 'Annuler';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Terminé';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get remove => 'Retirer';

  @override
  String get discard => 'Abandonner';

  @override
  String get edit => 'Modifier';

  @override
  String get rename => 'Renommer';

  @override
  String get change => 'Modifier';

  @override
  String get copy => 'Copier';

  @override
  String get copied => 'Copié';

  @override
  String get now => 'maintenant';

  @override
  String get newItem => 'Ajouter';

  @override
  String get noMatch => 'Aucun résultat.';

  @override
  String get name => 'Nom';

  @override
  String get notes => 'Notes';

  @override
  String get notesOptional => 'Notes · facultatif';

  @override
  String get noteOptional => 'Note · facultatif';

  @override
  String get all => 'Tout';

  @override
  String get day => 'Jour';

  @override
  String get week => 'Semaine';

  @override
  String get month => 'Mois';

  @override
  String get today => 'Aujourd’hui';

  @override
  String deleteQuestion(String what) {
    return 'Supprimer $what ?';
  }

  @override
  String deleteThing(String what) {
    return 'Supprimer $what';
  }

  @override
  String removeQuestion(String what) {
    return 'Retirer $what ?';
  }

  @override
  String get notEnoughData => 'Pas encore assez de données';

  @override
  String kcalValue(String value) {
    return '$value kcal';
  }

  @override
  String gramsProtein(String grams) {
    return '$grams g de protéines';
  }

  @override
  String get unitGramsProtein => 'g de protéines';

  @override
  String get perDay => 'par jour';

  @override
  String get navToday => 'Aujourd’hui';

  @override
  String get navTrain => 'Sport';

  @override
  String get navFood => 'Repas';

  @override
  String get navMe => 'Moi';

  @override
  String runningNamed(String name) {
    return '$name · en cours';
  }

  @override
  String get resume => 'Reprendre';

  @override
  String get resumeArrow => 'Reprendre →';

  @override
  String get languageTitle => 'Choisis ta langue';

  @override
  String get languageSub => 'Tu peux la changer à tout moment dans Moi → Réglages.';

  @override
  String get next => 'Suivant';

  @override
  String get startTracking => 'C’est parti';

  @override
  String get testKeyStart => 'Tester la clé et démarrer';

  @override
  String get aboutYou => 'À propos de toi';

  @override
  String get aboutYouSub => 'Sert à estimer les calories que tu dépenses. Tout reste sur ce téléphone.';

  @override
  String get activityGoal => 'Activité et objectif';

  @override
  String get onboardingAiSub =>
      'Facultatif. Elle note tes repas à partir d’une photo, lit des fichiers et répond à tes questions. Modifiable à tout moment dans Moi.';

  @override
  String get yourTargets => 'Tes objectifs quotidiens';

  @override
  String get yourTargetsSub => 'Calculés à partir de ton profil. Modifie ce que tu veux.';

  @override
  String bmrTimes(String bmr, String factor) {
    return '$bmr métabolisme de base × $factor';
  }

  @override
  String minusForCut(String kcal) {
    return '− $kcal pour la perte de poids';
  }

  @override
  String plusForBulk(String kcal) {
    return '+ $kcal pour la prise de masse';
  }

  @override
  String dailyUnit(String unit) {
    return '$unit par jour';
  }

  @override
  String proteinPerKg(String ratio) {
    return 'g de protéines · $ratio g / kg';
  }

  @override
  String get carbsOptional => 'Glucides · facultatif';

  @override
  String get carbsTarget => 'Objectif de glucides';

  @override
  String get birthDate => 'Date de naissance';

  @override
  String ageShort(String years) {
    return '$years ans';
  }

  @override
  String get sex => 'Sexe';

  @override
  String get male => 'Homme';

  @override
  String get female => 'Femme';

  @override
  String get height => 'Taille';

  @override
  String get weight => 'Poids';

  @override
  String get dayToDay => 'Au quotidien, hors séances';

  @override
  String get goal => 'Objectif';

  @override
  String get targetWeight => 'Poids visé';

  @override
  String get rate => 'Rythme';

  @override
  String get ratePerWeek => 'Rythme par semaine';

  @override
  String unitPerWeek(String unit) {
    return '$unit / semaine';
  }

  @override
  String get activitySedentary => 'Surtout assis';

  @override
  String get activitySedentaryHint => 'travail de bureau, peu de marche';

  @override
  String get activityModerate => 'Modérément actif';

  @override
  String get activityModerateHint => 'debout une partie de la journée';

  @override
  String get activityVery => 'Très actif';

  @override
  String get activityVeryHint => 'travail physique';

  @override
  String get goalCut => 'Perdre';

  @override
  String get goalMaintain => 'Maintenir';

  @override
  String get goalBulk => 'Prendre';

  @override
  String goalInline(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'cut': 'perte de poids',
      'maintain': 'maintien',
      'other': 'prise de masse',
    });
    return '$_temp0';
  }

  @override
  String get settings => 'Réglages';

  @override
  String get language => 'Langue';

  @override
  String get theme => 'Thème';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get auto => 'Auto';

  @override
  String get energy => 'Énergie';

  @override
  String get length => 'Longueur';

  @override
  String get showFat => 'Afficher les lipides';

  @override
  String get showFatSub => 'Dans le journal des repas et les macros';

  @override
  String appFooter(String app, String version) {
    return '$app $version · toutes les données restent sur ce téléphone';
  }

  @override
  String get progress => 'Progrès';

  @override
  String get progressSub => 'Exercices, records, énergie';

  @override
  String get body => 'Corps';

  @override
  String get bodySub => 'Poids et mensurations';

  @override
  String get dailyTargets => 'Objectifs quotidiens';

  @override
  String get notSet => 'non défini';

  @override
  String get profile => 'Profil';

  @override
  String get profileSub => 'Sert à estimer l’énergie dépensée';

  @override
  String get profileWeightSub => 'Le poids vient de ta dernière pesée, s’il y en a une.';

  @override
  String get askAi => 'Demander à l’IA';

  @override
  String get askAiArrow => 'Demander à l’IA →';

  @override
  String get askAiSub => 'Questions et modifications de tes données';

  @override
  String get fromAi => 'Proposé par l’IA';

  @override
  String get fromAiInline => 'par l’IA';

  @override
  String get nothingWaiting => 'Rien en attente';

  @override
  String waitingForReview(int n) {
    return '$n à vérifier';
  }

  @override
  String get aiAssistant => 'Assistant IA';

  @override
  String get optionalOff => 'Facultatif · désactivé';

  @override
  String get setUp => 'Configurer';

  @override
  String get backupImport => 'Sauvegarde et import';

  @override
  String get backupImportSub => 'Export JSON, import CSV et fichiers';

  @override
  String get settingsSub => 'Langue, unités, thème';

  @override
  String get saveTargets => 'Enregistrer les objectifs';

  @override
  String suggestedKcal(String kcal) {
    return 'suggéré $kcal';
  }

  @override
  String get carbs => 'Glucides';

  @override
  String get carbsShort => 'Glucides';

  @override
  String get protein => 'Protéines';

  @override
  String get fat => 'Lipides';

  @override
  String get fatOptional => 'Lipides · facultatif';

  @override
  String get suggestionFromProfile => 'Suggestion selon ton profil';

  @override
  String suggestionLine(String bmr, String tdee, String energy, String protein) {
    return 'Métabolisme de base $bmr · dépense totale $tdee → $energy, $protein g de protéines.';
  }

  @override
  String suggestionLineGoal(String bmr, String tdee, String adjustment, String energy, String protein) {
    return 'Métabolisme de base $bmr · dépense totale $tdee · $adjustment pour ton objectif → $energy, $protein g de protéines.';
  }

  @override
  String get useSuggestion => 'Utiliser la suggestion';

  @override
  String get suggestTargetsForMe => 'Propose-moi des objectifs quotidiens';

  @override
  String get onTargetHint => '« Atteint » signifie à ±10 % de l’objectif de kcal.';

  @override
  String get nothingSavedUntil => 'Rien n’est enregistré sans ton accord.';

  @override
  String get nothingWaitingDot => 'Rien en attente.';

  @override
  String get recent => 'Récent';

  @override
  String get review => 'Vérifier';

  @override
  String get approved => 'approuvée';

  @override
  String get rejected => 'refusée';

  @override
  String get cantBeUndone => 'Cette action est irréversible.';

  @override
  String get reject => 'Refuser';

  @override
  String get approve => 'Approuver';

  @override
  String get dishesHint => 'Chaque plat devient une entrée. Touche un plat pour le modifier, le point pour l’exclure.';

  @override
  String get alreadyInLibrary => 'déjà dans la bibliothèque';

  @override
  String get newExerciseInline => 'nouvel exercice';

  @override
  String get dailyKcal => 'Kcal par jour';

  @override
  String get workoutName => 'Nom de la séance';

  @override
  String get changeAmount => 'Changer la quantité · les valeurs suivent';

  @override
  String get changeEnergy => 'Changer l’énergie';

  @override
  String get changeProtein => 'Changer les protéines';

  @override
  String get saveForLater => 'Garder pour plus tard';

  @override
  String recordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n éléments', one: '$n élément');
    return '$_temp0';
  }

  @override
  String get kindMeal => 'Repas';

  @override
  String get kindExercises => 'Exercices';

  @override
  String get kindWorkout => 'Séance';

  @override
  String get kindWorkoutLog => 'Journal des séances';

  @override
  String get kindBody => 'Corps';

  @override
  String get kindTargets => 'Objectifs';

  @override
  String get kindEdit => 'Modification';

  @override
  String get kindDelete => 'Suppression';

  @override
  String dishesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n plats', one: '$n plat');
    return '$_temp0';
  }

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n exercices', one: '$n exercice');
    return '$_temp0';
  }

  @override
  String workoutsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n séances', one: '$n séance');
    return '$_temp0';
  }

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n séries', one: '$n série');
    return '$_temp0';
  }

  @override
  String entriesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n entrées', one: '$n entrée');
    return '$_temp0';
  }

  @override
  String rowsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n lignes', one: '$n ligne');
    return '$_temp0';
  }

  @override
  String servingsCount(int n, String value) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$value portions', one: '$value portion');
    return '$_temp0';
  }

  @override
  String get bodyMeasurements => 'Mensurations';

  @override
  String weightValue(String weight) {
    return 'Poids $weight';
  }

  @override
  String targetsValue(String energy) {
    return 'Objectifs $energy';
  }

  @override
  String changeThing(String what) {
    return 'Modifier $what';
  }

  @override
  String recordKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'foodEntry': 'Repas noté',
      'activity': 'Activité',
      'exercise': 'Exercice',
      'workout': 'Séance',
      'session': 'Séance effectuée',
      'other': 'Mesure',
    });
    return '$_temp0';
  }

  @override
  String recordKindCount(String type, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n repas notés', one: '$n repas noté');
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n activités', one: '$n activité');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n exercices', one: '$n exercice');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n séances', one: '$n séance');
    String _temp4 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n séances effectuées',
      one: '$n séance effectuée',
    );
    String _temp5 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n mesures', one: '$n mesure');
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
    return 'Corps · $date';
  }

  @override
  String effectSets(String sets, String workouts) {
    return 'Supprime aussi $sets dans $workouts de ton historique.';
  }

  @override
  String effectWorkouts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Il est retiré de $n séances enregistrées.',
      one: 'Il est retiré de $n séance enregistrée.',
    );
    return '$_temp0';
  }

  @override
  String get fieldTime => 'Heure';

  @override
  String get fieldMeal => 'Repas';

  @override
  String get fieldAmountG => 'Quantité (g)';

  @override
  String get fieldEnergyKcal => 'Énergie (kcal)';

  @override
  String get fieldProteinG => 'Protéines (g)';

  @override
  String get fieldCarbsG => 'Glucides (g)';

  @override
  String get fieldFatG => 'Lipides (g)';

  @override
  String get fieldNote => 'Note';

  @override
  String get fieldMuscles => 'Muscles';

  @override
  String get fieldStart => 'Début';

  @override
  String get fieldBurnedKcal => 'Dépense (kcal)';

  @override
  String fieldWithUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String commitExercises(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n exercices ajoutés',
      one: '$n exercice ajouté',
    );
    return '$_temp0';
  }

  @override
  String commitWorkout(String name) {
    return 'Séance $name enregistrée';
  }

  @override
  String commitSessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n séances enregistrées',
      one: '$n séance enregistrée',
    );
    return '$_temp0';
  }

  @override
  String commitBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mesures enregistrées',
      one: '$n mesure enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get commitTargets => 'Objectifs mis à jour';

  @override
  String commitMeal(int n, String toMeal) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n plats ajoutés $toMeal',
      one: '$n plat ajouté $toMeal',
    );
    return '$_temp0';
  }

  @override
  String commitKept(String text, int n) {
    return '$text, pour plus tard : $n';
  }

  @override
  String commitChanged(String what) {
    return 'Modifié : $what';
  }

  @override
  String commitDeleted(String what) {
    return 'Supprimé : $what';
  }

  @override
  String get mealBreakfast => 'Petit-déjeuner';

  @override
  String get mealLunch => 'Déjeuner';

  @override
  String get mealDinner => 'Dîner';

  @override
  String get mealSnack => 'Collation';

  @override
  String mealTabs(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Matin',
      'lunch': 'Midi',
      'dinner': 'Soir',
      'other': 'Collation',
    });
    return '$_temp0';
  }

  @override
  String toMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'au petit-déjeuner',
      'lunch': 'au déjeuner',
      'dinner': 'au dîner',
      'other': 'aux collations',
    });
    return '$_temp0';
  }

  @override
  String addToMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Ajouter au petit-déjeuner',
      'lunch': 'Ajouter au déjeuner',
      'dinner': 'Ajouter au dîner',
      'other': 'Ajouter aux collations',
    });
    return '$_temp0';
  }

  @override
  String addToMealShort(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Au petit-déjeuner',
      'lunch': 'Au déjeuner',
      'dinner': 'Au dîner',
      'other': 'Aux collations',
    });
    return '$_temp0';
  }

  @override
  String forMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'pour le petit-déjeuner',
      'lunch': 'pour le déjeuner',
      'dinner': 'pour le dîner',
      'other': 'en collation',
    });
    return '$_temp0';
  }

  @override
  String macroProtein(String grams) {
    return 'P $grams';
  }

  @override
  String macroCarbs(String grams) {
    return 'G $grams';
  }

  @override
  String macroFat(String grams) {
    return 'L $grams';
  }

  @override
  String get activity => 'Activité';

  @override
  String get activityInline => 'activité';

  @override
  String get clear => 'Effacer';

  @override
  String get storedOnPhone => 'Enregistré uniquement sur ce téléphone.';

  @override
  String get noRequests => 'Aucune requête pour l’instant.';

  @override
  String get toolRead => 'lecture';

  @override
  String get toolProposal => 'proposition';

  @override
  String get toolRequest => 'requête';

  @override
  String get errorTag => 'erreur';

  @override
  String tokensUsed(String input, String output) {
    return '$input jetons en entrée, $output en sortie';
  }

  @override
  String get aiActivity => 'Activité';

  @override
  String get noAi => 'Sans IA';

  @override
  String get noAiHint => 'Tout le reste fonctionne sans elle';

  @override
  String get ollamaHint => 'Ton propre serveur à la maison, ou ollama.com';

  @override
  String get ownKeyHint => 'Avec ta propre clé API';

  @override
  String get serverAddress => 'Adresse du serveur';

  @override
  String providerApiKey(String provider) {
    return 'Clé API $provider';
  }

  @override
  String get apiKeyOllama => 'Clé API · seulement pour ollama.com';

  @override
  String get createKey => 'Créer une clé →';

  @override
  String aiCostNote(String provider) {
    return 'Tu paies à $provider ce que tu utilises ; un abonnement $provider n’inclut pas l’API. Quand tu poses une question, celle-ci, tes photos et les données nécessaires vont directement à $provider. La clé reste sur ce téléphone et ne fait jamais partie d’une sauvegarde.';
  }

  @override
  String get aiServerNote =>
      'Une simple adresse http n’est pas chiffrée : utilise-la uniquement sur ton réseau domestique. Quand tu poses une question, celle-ci, tes photos et les données nécessaires vont directement à ce serveur. La clé reste sur ce téléphone et ne fait jamais partie d’une sauvegarde.';

  @override
  String get testConnect => 'Tester et connecter';

  @override
  String get chooseAi => 'Choisis ton IA';

  @override
  String get chooseAiSub =>
      'Elle peut noter tes repas à partir d’une photo, lire des fichiers, répondre à tes questions et proposer des modifications.';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseGallery => 'Choisir dans la galerie';

  @override
  String get chooseFile => 'Choisir un fichier';

  @override
  String get askExample1 => 'Combien de protéines ai-je mangé en moyenne cette semaine ?';

  @override
  String get askExample2 => 'Hier midi, je n’ai mangé que la moitié de la portion';

  @override
  String get askExample3 => 'Sur quel exercice est-ce que je stagne ?';

  @override
  String get addPhotoFile => 'Ajouter une photo ou un fichier';

  @override
  String get fileKinds => 'PDF, page web, CSV, texte ou image';

  @override
  String get photo => 'Photo';

  @override
  String get photoOptional => 'Photo · facultatif';

  @override
  String get questionOrChange => 'Question ou modification';

  @override
  String get whatToKnow => 'Que veux-tu savoir ?';

  @override
  String get changesPrepared =>
      'Les modifications sont seulement préparées. Tu vérifies chacune avant qu’elle soit enregistrée.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get you => 'Toi';

  @override
  String get thinking => 'Réflexion …';

  @override
  String get preparingProposal => 'Préparation d’une proposition …';

  @override
  String get readingData => 'Lecture de tes données …';

  @override
  String get noAnswer => 'Pas de réponse. Essaie de formuler autrement.';

  @override
  String providerModel(String provider) {
    return 'Modèle $provider';
  }

  @override
  String get recommended => 'Recommandé';

  @override
  String get aiSettingsSub =>
      'Facultatif. Change quand tu veux ; chaque clé est conservée jusqu’à ce que tu la retires.';

  @override
  String get off => 'Désactivé';

  @override
  String get notSetUp => 'Non configuré';

  @override
  String get model => 'Modèle';

  @override
  String get serverAndKey => 'Serveur et clé API';

  @override
  String get apiKey => 'Clé API';

  @override
  String get savedOnPhone => 'Enregistrée sur ce téléphone';

  @override
  String get forgetsServer => 'Oublie le serveur et la clé';

  @override
  String get deletesKey => 'Supprime la clé de ce téléphone';

  @override
  String get keyDeleted => 'La clé est supprimée de ce téléphone. Tes données restent.';

  @override
  String get whatAiReads => 'Ce que l’IA peut lire';

  @override
  String get allowProposals => 'Autoriser les propositions';

  @override
  String get allowProposalsSub => 'Nouvelles entrées, modifications et suppressions. Tu approuves chacune.';

  @override
  String get activityLogSub => 'Chaque requête et ce que l’IA a lu';

  @override
  String get categoryProfile => 'Profil et objectifs';

  @override
  String get categoryTraining => 'Entraînement';

  @override
  String get categoryNutrition => 'Alimentation';

  @override
  String get categoryBody => 'Corps et mensurations';

  @override
  String get addFood => 'Ajouter un repas';

  @override
  String get workout => 'Séance';

  @override
  String get workouts => 'Séances';

  @override
  String get workoutInline => 'séance';

  @override
  String workoutsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'séances', one: 'séance');
    return '$_temp0';
  }

  @override
  String eatenUnit(String unit) {
    return '$unit d’apport';
  }

  @override
  String unitLeftOf(String unit, String total) {
    return '$unit disponibles sur $total';
  }

  @override
  String unitOver(String unit, String total) {
    return '$unit au-dessus de $total';
  }

  @override
  String leftOf(String total) {
    return 'disponibles sur $total';
  }

  @override
  String overTotal(String total) {
    return 'au-dessus de $total';
  }

  @override
  String burnedBalance(String burned, String balance) {
    return 'dépense ≈ $burned · bilan $balance';
  }

  @override
  String proposalsWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n propositions en attente',
      one: '$n proposition en attente',
    );
    return '$_temp0';
  }

  @override
  String get ai => 'IA';

  @override
  String get nothingOnDay => 'Rien de noté ce jour-là.';

  @override
  String sinceDate(String unit, String date) {
    return '$unit depuis le $date';
  }

  @override
  String weightNow(String weight) {
    return '$weight actuellement';
  }

  @override
  String get onTarget => 'atteint';

  @override
  String get over => 'au-dessus';

  @override
  String get under => 'en dessous';

  @override
  String get daysOnTarget => 'jours atteints';

  @override
  String get avgProtein => 'protéines (moy.)';

  @override
  String averagePerDay(String unit) {
    return '$unit par jour en moyenne';
  }

  @override
  String targetValue(String value) {
    return 'objectif $value';
  }

  @override
  String get legendBreakfast => 'petit-déjeuner';

  @override
  String get legendLunch => 'déjeuner';

  @override
  String get legendDinnerSnacks => 'dîner et collations';

  @override
  String unitThisWeek(String unit) {
    return '$unit cette semaine';
  }

  @override
  String get library => 'Bibliothèque';

  @override
  String get noSetsInRange => 'Aucune série notée sur cette période.';

  @override
  String metricLastSession(String metric) {
    return '$metric · dernière séance';
  }

  @override
  String changeInRange(String change, String range) {
    return '$change en $range';
  }

  @override
  String changeOverall(String change) {
    return '$change au total';
  }

  @override
  String get bestSet => 'Meilleure série';

  @override
  String get maxReps => 'Max de répétitions';

  @override
  String get bestVolumeWorkout => 'Plus gros volume en une séance';

  @override
  String get mostInWorkout => 'Maximum en une séance';

  @override
  String get repMaxes => 'Charges max par répétitions';

  @override
  String get repMaxesHint => 'Ta charge la plus lourde pour au moins ce nombre de répétitions.';

  @override
  String atLeastReps(int n) {
    return '$n+ rép.';
  }

  @override
  String totalsIn(String range) {
    return 'Totaux · $range';
  }

  @override
  String get perWeekInline => 'par semaine';

  @override
  String get lastTimeInline => 'dernière fois';

  @override
  String volumeInline(String unit) {
    return '$unit de volume';
  }

  @override
  String get totalTimeInline => 'temps total';

  @override
  String get recordHistory => 'Historique des records';

  @override
  String sessionsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'séances', one: 'séance');
    return '$_temp0';
  }

  @override
  String get personalRecord => 'record personnel';

  @override
  String get reps => 'Répétitions';

  @override
  String get repsUnit => 'répétitions';

  @override
  String repsValue(String value) {
    return '$value rép.';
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
  String get editExercise => 'Modifier l’exercice';

  @override
  String get editExerciseArrow => 'Modifier l’exercice →';

  @override
  String get newExercise => 'Nouvel exercice';

  @override
  String get deleteExercise => 'Supprimer l’exercice';

  @override
  String get exerciseDeleteNote => 'Toutes ses séries notées sont aussi supprimées.';

  @override
  String usedIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Utilisé dans $n séances · les modifications s’appliquent à toutes',
      one: 'Utilisé dans $n séance · les modifications s’y appliquent aussi',
    );
    return '$_temp0';
  }

  @override
  String get muscleGroups => 'Groupes musculaires';

  @override
  String get muscleHint => 'quadriceps, fessiers';

  @override
  String get equipment => 'Matériel';

  @override
  String get equipmentHint => 'barre';

  @override
  String get trackedAs => 'Suivi en';

  @override
  String get category => 'Catégorie';

  @override
  String get trackRepsWeight => 'rép. × kg';

  @override
  String get trackTime => 'temps';

  @override
  String get trackDistance => 'distance';

  @override
  String get catLegs => 'Jambes';

  @override
  String get catPush => 'Poussée';

  @override
  String get catPull => 'Tirage';

  @override
  String get catCore => 'Gainage';

  @override
  String get catCardio => 'Cardio';

  @override
  String get catOther => 'Autre';

  @override
  String get addExercise => 'Ajouter un exercice';

  @override
  String get swapExercise => 'Remplacer l’exercice';

  @override
  String get noExercisesYetNoAi => 'Pas encore d’exercices. Ajoutes-en un pour commencer.';

  @override
  String get noExercisesYetLong =>
      'Pas encore d’exercices. Ajoutes-en un ou importe un programme dans Sport → Séances.';

  @override
  String get searchExercises => 'Rechercher un exercice';

  @override
  String get nutritionLabel => 'Étiquette nutritionnelle';

  @override
  String get whatIAte => 'Mon repas';

  @override
  String get estimate => 'Estimer';

  @override
  String get dish => 'Plat';

  @override
  String get photographLabel => 'Photographier l’étiquette';

  @override
  String get whatDidYouEat => 'Qu’as-tu mangé ?';

  @override
  String labelSub(String forMeal) {
    return 'L’IA lit l’étiquette et propose une portion $forMeal.';
  }

  @override
  String dishSub(String forMeal) {
    return 'Décris-le, ajoute une photo, ou les deux. L’IA estime chaque plat et le propose $forMeal.';
  }

  @override
  String get description => 'Description';

  @override
  String get labelNoteHint => 'J’ai mangé la moitié du paquet';

  @override
  String get dishHint => '2 œufs, pain grillé au beurre, un café au lait';

  @override
  String get photoAdded => 'Photo ajoutée';

  @override
  String get nothingLoggedUntil => 'Rien n’est noté sans ton accord.';

  @override
  String lookingUp(String code) {
    return 'Recherche de $code …';
  }

  @override
  String get scanSaved => 'enregistré';

  @override
  String get scanNotFound => 'introuvable, saisis les valeurs';

  @override
  String get scanBarcode => 'Scanner le code-barres';

  @override
  String get enterManually => 'Saisir à la main';

  @override
  String get scanHint => 'Dirige l’appareil photo vers le code-barres. Recherche sur Open Food Facts, sans compte.';

  @override
  String get backupSaved => 'Sauvegarde enregistrée';

  @override
  String get readWithAiTitle => 'Lire ce fichier avec l’IA ?';

  @override
  String readWithAiBody(String file) {
    return '$file ne peut pas être lu directement. Ton IA peut en faire une proposition que tu vérifies avant tout enregistrement.';
  }

  @override
  String get readFile => 'Lire le fichier';

  @override
  String importNamed(String file) {
    return 'Importer $file';
  }

  @override
  String backupFrom(String date, String rows) {
    return 'Sauvegarde du $date · $rows';
  }

  @override
  String backupUndated(String rows) {
    return 'Sauvegarde sans date · $rows';
  }

  @override
  String get merge => 'Fusionner';

  @override
  String get replaceEverything => 'Tout remplacer';

  @override
  String get mergeSub => 'Ajoute ce qui manque, garde tes données actuelles';

  @override
  String get replaceSub => 'Supprime d’abord les données de ce téléphone';

  @override
  String get replaceTitle => 'Remplacer toutes les données ?';

  @override
  String get replaceBody => 'Tout ce qui est sur ce téléphone est remplacé par la sauvegarde.';

  @override
  String get replace => 'Remplacer';

  @override
  String importedRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lignes importées',
      one: '$n ligne importée',
    );
    return '$_temp0';
  }

  @override
  String get backupSub => 'Tes données n’existent que sur ce téléphone. Exporte une sauvegarde de temps en temps.';

  @override
  String get backup => 'Sauvegarde';

  @override
  String get saveBackup => 'Enregistrer la sauvegarde';

  @override
  String get neverExported => 'Jamais exportée';

  @override
  String lastExport(String date) {
    return 'Dernière : $date';
  }

  @override
  String get shareBackup => 'Partager la sauvegarde';

  @override
  String get shareBackupSub => 'Vers Drive, par e-mail, un autre téléphone …';

  @override
  String get importTitle => 'Import';

  @override
  String get importVerb => 'Importer';

  @override
  String get importFile => 'Importer un fichier';

  @override
  String get importFileSub => 'Sauvegarde, CSV de séances (Strong, Hevy …), CSV de mensurations, JSON de séance';

  @override
  String get importNote =>
      'Les PDF, pages web et photos (par ex. le programme de ton coach) sont lus par ton IA si elle est configurée. Les clés API ne font jamais partie d’une sauvegarde.';

  @override
  String andMore(int n) {
    return '… et $n de plus';
  }

  @override
  String get unknownExercises => 'Les exercices inconnus sont créés ; les autres sont reconnus par leur nom.';

  @override
  String warnSkippedRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lignes sans date ou exercice ont été ignorées.',
      one: '$n ligne sans date ou exercice a été ignorée.',
    );
    return '$_temp0';
  }

  @override
  String get warnPounds => 'Les poids en lb n’ont pas été convertis ; vérifie l’aperçu.';

  @override
  String get addTo => 'Ajouter à';

  @override
  String get barcode => 'Code-barres';

  @override
  String get newEntry => 'Nouvelle entrée';

  @override
  String get searchSaved => 'Rechercher dans Enregistrés';

  @override
  String get savedEmptyHint =>
      'Rien d’enregistré pour l’instant. Active « Garder pour plus tard » sur une entrée pour la retrouver ici.';

  @override
  String get savedNoMatch => 'Aucun résultat dans « Enregistrés ». Crée une nouvelle entrée ou scanne le code-barres.';

  @override
  String get saved => 'Enregistrés';

  @override
  String burnedLine(String total, String parts) {
    return 'Dépense ≈ $total · $parts';
  }

  @override
  String burnedWorkouts(String energy) {
    return 'séances $energy';
  }

  @override
  String burnedActivities(String energy) {
    return 'activités $energy';
  }

  @override
  String get burnedBase => 'métabolisme + quotidien';

  @override
  String get nothingYet => 'encore rien';

  @override
  String get entriesKeepValues => 'Les entrées déjà notées gardent leurs valeurs.';

  @override
  String get savedItem => 'Élément enregistré';

  @override
  String get newSavedItem => 'Nouvel élément enregistré';

  @override
  String get deleteSavedItem => 'Supprimer l’élément enregistré';

  @override
  String get entryNameHint => 'Pâtes chez Luca';

  @override
  String get amountOptional => 'Quantité · facultatif';

  @override
  String get noteHint => 'Ce qu’il y avait dedans';

  @override
  String get saveForLaterSub => 'Garde une copie dans « Enregistrés » pour pouvoir la noter à nouveau.';

  @override
  String get favorite => 'Favori';

  @override
  String get entryStandsAlone =>
      'Chaque entrée est indépendante : la modifier plus tard ne change jamais « Enregistrés ».';

  @override
  String get changeServings => 'Changer les portions';

  @override
  String get changeGrams => 'Changer les grammes';

  @override
  String get moveToMeal => 'Déplacer vers un autre repas';

  @override
  String get servings => 'Portions';

  @override
  String get servingsUnit => 'portions';

  @override
  String get grams => 'Grammes';

  @override
  String get moveTo => 'Déplacer vers';

  @override
  String savedForLater(String name) {
    return 'Gardé pour plus tard : $name';
  }

  @override
  String get measureWaist => 'Taille';

  @override
  String get measureChest => 'Poitrine';

  @override
  String get measureArm => 'Bras';

  @override
  String get measureHips => 'Hanches';

  @override
  String measureInline(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'weight': 'poids',
      'waist': 'taille',
      'chest': 'poitrine',
      'arm': 'bras',
      'other': 'hanches',
    });
    return '$_temp0';
  }

  @override
  String logMeasure(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'weight': 'Noter le poids',
      'waist': 'Noter la taille',
      'chest': 'Noter la poitrine',
      'arm': 'Noter le bras',
      'other': 'Noter les hanches',
    });
    return '$_temp0';
  }

  @override
  String measureToday(String measure) {
    return '$measure aujourd’hui';
  }

  @override
  String get log => 'Noter';

  @override
  String get latest => 'actuel';

  @override
  String changeInDays(String change, int n) {
    return '$change en $n j';
  }

  @override
  String get twoEntriesNeeded => 'Note au moins deux valeurs pour voir une tendance.';

  @override
  String get sevenDayAverage => 'Moyenne sur 7 jours';

  @override
  String get weighIns => 'pesées';

  @override
  String get entries => 'Entrées';

  @override
  String entryOf(String date) {
    return 'l’entrée du $date';
  }

  @override
  String sourceInline(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'ai': 'par l’IA',
      'claude': 'par l’IA',
      'import': 'importé',
      'other': 'source : $source',
    });
    return '$_temp0';
  }

  @override
  String get exercises => 'Exercices';

  @override
  String get records => 'Records';

  @override
  String get trendsEmpty => 'Note quelques séances pour voir des tendances.';

  @override
  String ofTotal(String total) {
    return 'sur $total';
  }

  @override
  String gotStronger(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'exercices en progrès',
      one: 'exercice en progrès',
    );
    return '$_temp0';
  }

  @override
  String bestOn(String date) {
    return 'record · $date';
  }

  @override
  String get noChange => 'inchangé';

  @override
  String get recordsEmpty => 'Pas encore de records. Une série qui bat toutes les précédentes est un RP.';

  @override
  String recordsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'records', one: 'record');
    return '$_temp0';
  }

  @override
  String personalRecordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n records', one: '$n record');
    return '$_temp0';
  }

  @override
  String lastExercise(String name) {
    return 'dernier : $name';
  }

  @override
  String sinceDay(String date) {
    return 'depuis le $date';
  }

  @override
  String get averageBalance => 'bilan quotidien moyen · 4 semaines';

  @override
  String perWeekApprox(String weight) {
    return '≈ $weight / semaine';
  }

  @override
  String get eaten => 'apport';

  @override
  String get burnedEstimate => 'dépense (estimée)';

  @override
  String get avgEaten => 'apport moyen';

  @override
  String get avgBurned => 'dépense moyenne';

  @override
  String daysLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'jours notés', one: 'jour noté');
    return '$_temp0';
  }

  @override
  String get burnedExplained =>
      'Dépense = métabolisme de base × activité + séances + activités notées. Une estimation, pas une mesure.';

  @override
  String get enterValues => 'Saisir les valeurs';

  @override
  String get addedToToday => 'Ajouté à aujourd’hui';

  @override
  String get search => 'Rechercher';

  @override
  String get savedListEmpty =>
      'Rien d’enregistré pour l’instant. Active « Garder pour plus tard » quand tu notes un repas, ou utilise ＋ Ajouter.';

  @override
  String newRecordToast(String exercise) {
    return 'Nouveau record personnel · $exercise';
  }

  @override
  String get finishWorkoutQ => 'Terminer la séance ?';

  @override
  String get finish => 'Terminer';

  @override
  String get discardWorkout => 'Abandonner la séance';

  @override
  String get discardWorkoutQ => 'Abandonner cette séance ?';

  @override
  String get allSetsDeleted => 'Toutes les séries notées sont supprimées.';

  @override
  String get addAnExercise => 'Ajouter un exercice';

  @override
  String logSet(String number) {
    return 'Noter la série $number';
  }

  @override
  String get emptyWorkout => 'Séance vide. Ajoute les exercices au fur et à mesure.';

  @override
  String positionOf(String position, String total) {
    return '$position sur $total';
  }

  @override
  String lastTime(String sets) {
    return 'Dernière fois  $sets';
  }

  @override
  String setNumber(String number) {
    return 'Série $number';
  }

  @override
  String setNumberInline(String number) {
    return 'la série $number';
  }

  @override
  String get prTag => 'RP';

  @override
  String prCount(int n) {
    return '$n RP';
  }

  @override
  String prsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'RP', one: 'RP');
    return '$_temp0';
  }

  @override
  String get minSec => 'min:s';

  @override
  String get seconds => 'Secondes';

  @override
  String get secUnit => 's';

  @override
  String get distance => 'Distance';

  @override
  String get timeOptional => 'temps · facultatif';

  @override
  String get minutes => 'Minutes';

  @override
  String setsProgress(String done, String target) {
    return '$done / $target séries';
  }

  @override
  String get deleteLoggedWorkout => 'Supprimer la séance effectuée';

  @override
  String get itsSetsDeleted => 'Ses séries notées sont aussi supprimées.';

  @override
  String get workoutDone => 'Séance terminée';

  @override
  String setsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'séries', one: 'série');
    return '$_temp0';
  }

  @override
  String unitVolume(String unit) {
    return '$unit de volume';
  }

  @override
  String get burnedByYou => 'Dépense · saisie par toi';

  @override
  String get burnedFromSets => 'Dépense · estimée d’après tes séries';

  @override
  String get burned => 'Dépense';

  @override
  String get noSetsLogged => 'Aucune série notée.';

  @override
  String get editNotes => 'Modifier les notes';

  @override
  String get reestimate => 'Réestimer l’énergie dépensée';

  @override
  String get activitySub => 'Énergie dépensée hors séances, par ex. une longue marche ou une sortie à vélo.';

  @override
  String get what => 'Quoi';

  @override
  String get activityHint => 'Marche 45 min';

  @override
  String get addActivity => 'Ajouter une activité';

  @override
  String get history => 'Historique';

  @override
  String get runningNow => 'En cours';

  @override
  String setsLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n séries notées', one: '$n série notée');
    return '$_temp0';
  }

  @override
  String get readyToStart => 'Prête à démarrer';

  @override
  String lastWorkoutWhen(String when) {
    return 'Dernière séance · $when';
  }

  @override
  String get start => 'Démarrer';

  @override
  String get moreWorkouts => 'Autres séances';

  @override
  String get noWorkoutsYetNoAi => 'Pas encore de séances. Crée-en une pour commencer.';

  @override
  String get noWorkoutsYet => 'Pas encore de séances. Crée-en une, importe un programme ou demande à l’IA.';

  @override
  String newTarget(String target) {
    return 'Nouvel objectif  $target';
  }

  @override
  String get checkTraining => 'Vérifier les progrès';

  @override
  String get checkTrainingRequest =>
      'Analyse mon entraînement et mes objectifs caloriques et propose ce qui devrait changer';

  @override
  String checkTrainingTooEarly(int n) {
    return 'Pas encore assez de données. Enregistre d’abord un exercice dans au moins $n séances.';
  }

  @override
  String get autoCheckTraining => 'Analyser l’entraînement automatiquement';

  @override
  String autoCheckTrainingSub(int days) {
    return 'Après une séance, au plus tous les $days jours : exercices et objectifs caloriques. Utilise ta clé API. Tu approuves chaque proposition.';
  }

  @override
  String get startEmpty => 'Séance vide';

  @override
  String get importRoutine => 'Importer un programme';

  @override
  String get whatShouldWorkoutDo => 'À quoi doit servir la séance ?';

  @override
  String get workoutRequestHint => 'Haut du corps, haltères uniquement, 5 exercices';

  @override
  String get historyEmpty => 'Encore rien de noté. Démarre une séance ou ajoute une activité.';

  @override
  String get sameAsBefore => 'comme la semaine précédente';

  @override
  String vsWeekBefore(String diff) {
    return '$diff vs semaine préc.';
  }

  @override
  String get nothingInWeek => 'Rien de noté cette semaine-là.';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String weekOf(String date) {
    return 'Semaine du $date';
  }

  @override
  String aDay(String energy) {
    return '$energy par jour';
  }

  @override
  String get noExercisesYet => 'Pas encore d’exercices';

  @override
  String get metricSets => 'Séries';

  @override
  String get discardChangesQ => 'Abandonner les modifications ?';

  @override
  String get editsNotSaved => 'Tes modifications de cette séance ne sont pas enregistrées.';

  @override
  String get keepEditing => 'Continuer';

  @override
  String get newWorkout => 'Nouvelle séance';

  @override
  String get duplicate => 'Dupliquer';

  @override
  String get deleteWorkout => 'Supprimer la séance';

  @override
  String get nameWorkout => 'Nomme cette séance';

  @override
  String get workoutNotesHint => 'Échauffement, consignes, focus …';

  @override
  String get editorEmpty => 'Ajoute des exercices de ta bibliothèque. Glisse ⋮⋮ pour les réordonner.';

  @override
  String copyName(String name) {
    return '$name (copie)';
  }

  @override
  String savedCopy(String name) {
    return 'Copie de $name enregistrée';
  }

  @override
  String get workoutsStay => 'Les séances effectuées restent dans ton historique.';

  @override
  String get durationSeconds => 'Durée en secondes';

  @override
  String get removeFromWorkout => 'Retirer de la séance';

  @override
  String get swap => 'Remplacer';

  @override
  String unitOptional(String unit) {
    return '$unit · facultatif';
  }

  @override
  String get tapNumber => 'Touche un nombre pour le saisir.';

  @override
  String get notifChannel => 'Propositions de l’IA';

  @override
  String get notifChannelSub => 'Suggestions de l’IA en attente de ton accord';

  @override
  String notifTitle(String title) {
    return 'À vérifier : $title';
  }

  @override
  String notifBody(String summary) {
    return '$summary · touche pour vérifier';
  }

  @override
  String get errNoConnection => 'Pas de connexion. Vérifie ton réseau et réessaie.';

  @override
  String get errInvalidData => 'Les données sont incorrectes ou incomplètes.';

  @override
  String errUnknown(String detail) {
    return 'Une erreur est survenue : $detail';
  }

  @override
  String get errServerUrlMissing => 'Saisis l’adresse de ton serveur Ollama.';

  @override
  String get errServerUrlInvalid => 'Cela ne ressemble pas à une adresse de serveur.';

  @override
  String errKeyMissing(String provider) {
    return 'Colle ta clé API $provider.';
  }

  @override
  String get errKeyInvalid => 'Cela ne ressemble pas à une clé API. Copie-la à nouveau.';

  @override
  String errProviderNotSetUp(String provider) {
    return '$provider n’est pas encore configuré.';
  }

  @override
  String get errNoAi => 'Aucune IA n’est configurée. Choisis-en une dans Moi → Assistant IA.';

  @override
  String errKeyLost(String provider) {
    return 'La clé API $provider est introuvable. Saisis-la à nouveau dans Moi → Assistant IA.';
  }

  @override
  String get errTooManySteps => 'Arrêté : l’IA avait besoin de trop d’étapes. Essaie une demande plus simple.';

  @override
  String get errUnrealistic => 'Saisis une valeur réaliste.';

  @override
  String get errValueMissing => 'Saisis au moins une valeur.';

  @override
  String get errExerciseName => 'Un exercice a besoin d’un nom.';

  @override
  String errExerciseExists(String name) {
    return 'Il existe déjà un exercice nommé « $name ».';
  }

  @override
  String get errNameMissing => 'Donne-lui un nom.';

  @override
  String get errNegative => 'Les valeurs ne peuvent pas être négatives.';

  @override
  String get errGrams => 'Saisis une quantité supérieure à 0 g.';

  @override
  String errKcalTarget(String min, String max) {
    return 'L’objectif de kcal doit être compris entre $min et $max.';
  }

  @override
  String get errProteinTarget => 'L’objectif de protéines doit être compris entre 0 et 500 g.';

  @override
  String get errBurnedMissing => 'Saisis les kcal dépensées.';

  @override
  String get errWorkoutName => 'Une séance a besoin d’un nom.';

  @override
  String get errNothingSelected => 'Rien n’est sélectionné.';

  @override
  String errRecordGone(String name) {
    return '$name n’existe plus. Exclus cet élément ou refuse la proposition.';
  }

  @override
  String errRecordChanged(String name) {
    return '$name a changé depuis cette proposition. Exclus cet élément ou redemande.';
  }

  @override
  String get errNoValueLeft => 'Il ne resterait aucune valeur. Supprime plutôt l’entrée.';

  @override
  String get errCsvEmpty => 'Le fichier CSV ne contient aucune ligne de données.';

  @override
  String get errCsvNoBody => 'Aucun poids ni mensuration avec une date.';

  @override
  String get errCsvNoWorkouts =>
      'Aucune séance trouvée. Le fichier doit avoir une colonne date et une colonne exercice.';

  @override
  String get errJsonUnknown => 'Structure JSON inconnue.';

  @override
  String get errJsonInvalid => 'Ce fichier n’est pas un JSON valide.';

  @override
  String get errImportFormat => 'Ce format de fichier ne peut pas être importé directement.';

  @override
  String get errNotBackup => 'Ce n’est pas une sauvegarde HealthTracker.';

  @override
  String get errBackupNewer => 'Cette sauvegarde vient d’une version plus récente de l’app. Mets d’abord l’app à jour.';

  @override
  String get errFileUnreadable => 'Le fichier n’a pas pu être lu.';

  @override
  String errFileNamedUnreadable(String file) {
    return '$file n’a pas pu être lu.';
  }

  @override
  String get errPdfTooLarge => 'Ce PDF est trop volumineux (30 Mo au maximum).';

  @override
  String errFileFormat(String file) {
    return 'L’IA ne peut pas lire le format de $file. Utilise un PDF, une photo, une page web ou un fichier texte.';
  }

  @override
  String errFileEmpty(String file) {
    return '$file est vide.';
  }

  @override
  String errFileTooLong(String file) {
    return '$file est trop long pour l’IA.';
  }

  @override
  String get errCancelled => 'Annulé.';

  @override
  String errAnswerUnreadable(String provider) {
    return '$provider a envoyé une réponse que l’app ne peut pas lire. Vérifie l’adresse du serveur.';
  }

  @override
  String errAnswerUnusable(String provider) {
    return '$provider a envoyé une réponse inutilisable. Réessaie.';
  }

  @override
  String errDeclined(String provider) {
    return '$provider a décliné cette demande.';
  }

  @override
  String errTimeout(String provider) {
    return '$provider a mis trop de temps à répondre. Réessaie.';
  }

  @override
  String errUnreachable(String provider) {
    return '$provider est injoignable. Vérifie ta connexion.';
  }

  @override
  String errNoCredit(String provider) {
    return 'Ton compte $provider n’a plus de crédit. Recharge-le sur leur site.';
  }

  @override
  String errKeyRejected(String provider) {
    return '$provider n’a pas accepté la clé API.';
  }

  @override
  String errKeyForbidden(String detail) {
    return 'Cette clé API n’a pas l’autorisation nécessaire. $detail';
  }

  @override
  String errModelUnknown(String provider, String detail) {
    return '$provider ne connaît pas ce modèle ou cette adresse. $detail';
  }

  @override
  String errFileTooLargeFor(String provider) {
    return 'Le fichier est trop volumineux pour $provider.';
  }

  @override
  String errRateLimited(String provider) {
    return '$provider limite les requêtes en ce moment. Attends un peu et réessaie.';
  }

  @override
  String errProviderDown(String provider) {
    return '$provider rencontre des problèmes en ce moment. Réessaie plus tard.';
  }

  @override
  String errRefused(String provider, String detail) {
    return '$provider a refusé la requête. $detail';
  }

  @override
  String get errCutOff => 'La réponse était trop longue et a été coupée. Essaie une demande plus simple.';

  @override
  String get errOllamaNoModels => 'Pas encore de modèle sur ce serveur. Installes-en un avec « ollama pull ».';

  @override
  String get errOllamaPdf => 'Ollama ne peut pas lire les PDF. Utilise des photos des pages ou passe à une autre IA.';

  @override
  String errModelNoVision(String model) {
    return '$model ne peut pas voir les photos. Choisis un modèle avec vision dans Moi → Assistant IA.';
  }

  @override
  String get dictate => 'Dicter';

  @override
  String get stopDictation => 'Arrêter la dictée';

  @override
  String get listening => 'À l’écoute …';

  @override
  String get dictationNote =>
      'Le micro utilise la reconnaissance vocale de ton téléphone. Selon le téléphone, ce que tu dis est envoyé à son fournisseur, le plus souvent Google. L’IA ne reçoit que le texte que tu envoies.';

  @override
  String get errMicDenied =>
      'HealthTracker ne peut pas utiliser le micro. Autorise-le dans les réglages Android de l’application.';

  @override
  String get errSpeechUnavailable => 'Ce téléphone n’a pas de reconnaissance vocale.';

  @override
  String errSpeechLanguage(String language) {
    return 'La reconnaissance vocale de ce téléphone ne connaît pas cette langue : $language. Tu peux l’ajouter dans les réglages Android de la saisie vocale.';
  }

  @override
  String get errSpeechOffline => 'La reconnaissance vocale n’a pas de connexion en ce moment.';

  @override
  String get errSpeechFailed => 'La dictée n’a pas fonctionné. Réessaie.';

  @override
  String get errOffUnreachable => 'Open Food Facts est injoignable en ce moment.';

  @override
  String removeThing(String what) {
    return 'Retirer $what';
  }

  @override
  String get appName => 'HealthTracker';

  @override
  String get languageName => 'Français';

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
    return '$value Ko';
  }

  @override
  String gramsOfGoal(String value, String goal) {
    return '$value / $goal g';
  }

  @override
  String errFieldEmpty(String field) {
    return '« $field » ne doit pas être vide.';
  }

  @override
  String errFieldMissing(String field) {
    return '« $field » est manquant.';
  }

  @override
  String errFieldNumber(String field) {
    return '« $field » doit être un nombre.';
  }

  @override
  String errFieldRange(String field) {
    return '« $field » est hors limites.';
  }

  @override
  String errFieldOneOf(String field, String allowed) {
    return '« $field » doit être l’une de ces valeurs : $allowed.';
  }

  @override
  String errFieldList(String field) {
    return '« $field » doit être une liste d’entrées.';
  }

  @override
  String errFieldDate(String value) {
    return '« $value » n’est pas une date valide. Utilise la forme 2026-12-31.';
  }

  @override
  String errFieldTime(String field) {
    return '« $field » doit être une heure comme 18:30.';
  }

  @override
  String errFieldFixed(String field) {
    return '« $field » ne peut pas être modifié ici.';
  }

  @override
  String errDishKcal(String field) {
    return '« $field » est manquant. Indique les kcal totales, ou les kcal pour 100 g avec les grammes.';
  }

  @override
  String get errExerciseSets => 'Chaque exercice a besoin d’au moins une série.';

  @override
  String get plan => 'Plan';

  @override
  String get planWeekdays => 'Jours fixes';

  @override
  String get planInterval => 'Intervalle';

  @override
  String get planOrder => 'Ordre';

  @override
  String get planInOrder => 'Dans l’ordre';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Tous les $n jours', one: 'Chaque jour');
    return '$_temp0';
  }

  @override
  String daysUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'jours', one: 'jour');
    return '$_temp0';
  }

  @override
  String get planOffHint => 'Pas planifiée. Lance-la quand tu veux.';

  @override
  String get planWeekdaysHint => 'Proposée ces jours-là, chaque semaine.';

  @override
  String get planIntervalHint => 'Compté à partir du premier jour, même après un oubli.';

  @override
  String get planOrderHint =>
      'Une entrée par jour, puis ça recommence. Il attend en cas de séance manquée, pour que l’ordre reste toujours le même. Touche une entrée pour en faire la prochaine.';

  @override
  String get planFirstDay => 'Premier jour';

  @override
  String planNextOn(String name) {
    return 'Prochaine entrée : $name';
  }

  @override
  String get restDay => 'Jour de repos';

  @override
  String get addWorkout => 'Ajouter une séance';

  @override
  String get addRestDay => 'Ajouter un jour de repos';

  @override
  String get plannedToday => 'Prévue aujourd’hui';

  @override
  String get missed => 'Manquée';

  @override
  String nextPlannedOn(String day) {
    return 'Prochaine séance prévue · $day';
  }

  @override
  String missedOn(String day) {
    return 'Manquée · $day';
  }

  @override
  String get skip => 'Passer';

  @override
  String get move => 'Déplacer';

  @override
  String skippedNamed(String name) {
    return '$name : passée';
  }

  @override
  String movedNamed(String name, String day) {
    return '$name : déplacée au $day';
  }

  @override
  String moveNamedTo(String name) {
    return 'Déplacer $name au';
  }

  @override
  String planOf(String name) {
    return 'Plan : $name';
  }

  @override
  String plansCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n plans', one: '$n plan');
    return '$_temp0';
  }

  @override
  String planFrom(String day) {
    return 'à partir du $day';
  }

  @override
  String planReplaces(String names) {
    return 'Remplace le plan propre de $names.';
  }

  @override
  String commitPlans(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n plans mis à jour', one: 'Plan mis à jour');
    return '$_temp0';
  }

  @override
  String get errPlanNoDay => 'Choisis au moins un jour.';

  @override
  String get errPlanNoWorkout => 'L’ordre a besoin d’au moins une séance.';

  @override
  String errPlanWorkoutUnknown(String name) {
    return 'Il n’y a pas de séance nommée $name. Si elle attend ta validation, valide-la d’abord.';
  }

  @override
  String get notifMissedChannel => 'Séances manquées';

  @override
  String get notifMissedChannelSub => 'Le matin après une séance prévue que tu n’as pas faite';

  @override
  String notifMissedTitle(String names) {
    return 'Manquée hier : $names';
  }

  @override
  String get notifMissedBody => 'Passe-la ou déplace-la à un autre jour.';

  @override
  String get widgets => 'Widgets';

  @override
  String get widgetsSub => 'Repas, séances et progrès sur l’écran d’accueil';

  @override
  String get widgetsHint =>
      'Ajoute-en un ici, ou appuie longuement sur un espace vide de l’écran d’accueil et choisis Widgets. Chaque widget est redimensionnable.';

  @override
  String get widgetsPrivacy => 'Les widgets montrent tes données à toute personne qui voit ton écran d’accueil.';

  @override
  String get widgetsNoPin =>
      'Ton lanceur ne permet pas d’ajouter des widgets d’ici. Appuie longuement sur un espace vide de l’écran d’accueil et choisis Widgets.';

  @override
  String get widgetAdd => 'Ajouter';

  @override
  String get widgetSets => 'Pages entières';

  @override
  String get widgetSingle => 'Widgets seuls';

  @override
  String get widgetDaySet => 'Page du jour';

  @override
  String get widgetDaySetSub => 'Repas, séance, muscles et une statistique en un widget';

  @override
  String get widgetProgressSet => 'Page des progrès';

  @override
  String get widgetProgressSetSub => 'Séance, poids, calories et mois en un widget';

  @override
  String get widgetFoodSub => 'Noter un repas, dicter ou demander à l’IA';

  @override
  String get widgetWorkoutSub => 'Démarrer, noter les séries, passer ou déplacer';

  @override
  String get widgetStatistics => 'Statistiques';

  @override
  String get widgetStatisticsSub => 'Un exercice, le poids, les calories ou les records';

  @override
  String get widgetMonthSub => 'Jours atteints et séances';

  @override
  String get widgetMuscles => 'Équilibre musculaire';

  @override
  String get widgetMusclesSub => 'Séries par muscle sur 7 jours';

  @override
  String get widgetPickStat => 'Que doit-il afficher ?';

  @override
  String get widgetPickFood => 'Bouton de la plus petite taille';

  @override
  String widgetUnitLeft(String unit) {
    return '$unit restants';
  }

  @override
  String widgetUnitOver(String unit) {
    return '$unit en trop';
  }

  @override
  String get widgetLeft => 'restants';

  @override
  String get widgetOver => 'en trop';

  @override
  String get widgetLogged => 'Noté';

  @override
  String get widgetUndo => 'Annuler';

  @override
  String widgetSkipQ(String name) {
    return 'Passer $name ?';
  }

  @override
  String get widgetKeep => 'Garder';

  @override
  String get widgetTomorrow => 'Demain';

  @override
  String get widgetOtherDay => 'Autre jour';

  @override
  String get widgetOrderStays => 'L’ordre de ton plan reste le même.';

  @override
  String get widgetAfterThat => 'Ensuite';

  @override
  String widgetSetOf(String n, String total) {
    return 'Série $n sur $total';
  }

  @override
  String get widgetLogSet => 'Noter la série';

  @override
  String get widgetDoneToday => 'Fait aujourd’hui';

  @override
  String widgetNextNamed(String name, String day) {
    return 'Ensuite : $name · $day';
  }

  @override
  String get widgetStartEarly => 'Démarrer déjà';

  @override
  String get widgetOpenApp => 'Ouvrir l’app';

  @override
  String get widgetBodyWeight => 'Poids du corps';

  @override
  String widgetAverage(String unit) {
    return '$unit en moyenne';
  }

  @override
  String get widgetBalance => 'Bilan énergétique';

  @override
  String get widgetBalanceShort => 'Bilan';

  @override
  String get widgetLatestRecord => 'Dernier record';

  @override
  String get widget3Months => '3 mois';

  @override
  String get widget7Days => '7 jours';

  @override
  String get widget8Weeks => '8 semaines';

  @override
  String get widgetBestVolume => 'Meilleur volume';

  @override
  String get widgetLastDone => 'Dernière fois';

  @override
  String get widgetTarget => 'Objectif';

  @override
  String get widgetToGo => 'Reste';

  @override
  String get widgetPerWeek => 'Par semaine';

  @override
  String get widgetHighest => 'Maximum';

  @override
  String get widgetLowest => 'Minimum';

  @override
  String get widgetWeighIns => 'Pesées';

  @override
  String get widgetOnTarget => 'Atteint';

  @override
  String get widgetOverTarget => 'Au-dessus';

  @override
  String get widgetUnderTarget => 'En dessous';

  @override
  String widgetOfDays(String n, String total) {
    return '$n sur $total';
  }

  @override
  String get widgetEaten => 'Apport';

  @override
  String get widgetWeekTotal => 'Semaine';

  @override
  String get widgetFromWorkouts => 'Par les séances';

  @override
  String get widgetDaysBelow => 'Jours négatifs';

  @override
  String get widgetBestWeek => 'Meilleure semaine';

  @override
  String get widgetThisMonth => 'Ce mois';

  @override
  String get widgetThisYear => 'Cette année';

  @override
  String get widgetNoData => 'Pas encore de données';

  @override
  String get widgetLast7Days => '7 derniers jours';

  @override
  String get widgetMusclesWeek => 'Muscles, 7 derniers jours';

  @override
  String get widgetLeastTrained => 'Le moins travaillé';

  @override
  String get widgetLeast => 'Le moins';

  @override
  String get widgetFront => 'Corps de face';

  @override
  String get widgetBack => 'Corps de dos';

  @override
  String widgetMore(String what) {
    return 'Plus : $what';
  }

  @override
  String widgetLess(String what) {
    return 'Moins : $what';
  }

  @override
  String get muscleChest => 'Pectoraux';

  @override
  String get muscleShoulders => 'Épaules';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleForearms => 'Avant-bras';

  @override
  String get muscleAbs => 'Abdos';

  @override
  String get muscleObliques => 'Obliques';

  @override
  String get muscleQuads => 'Quadriceps';

  @override
  String get muscleHamstrings => 'Ischios';

  @override
  String get muscleGlutes => 'Fessiers';

  @override
  String get muscleCalves => 'Mollets';

  @override
  String get muscleBack => 'Dos';

  @override
  String get muscleTraps => 'Trapèzes';

  @override
  String get muscleLowerBack => 'Lombaires';
}
