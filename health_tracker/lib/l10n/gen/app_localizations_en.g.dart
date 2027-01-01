// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.g.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get dateDayLong => 'EEE, d MMM';

  @override
  String get dateDayMonth => 'd MMM';

  @override
  String get dateFull => 'dd/MM/yyyy';

  @override
  String dateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get dateHint => 'dd/mm/yyyy';

  @override
  String relativeDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days ago', one: 'yesterday', zero: 'today');
    return '$_temp0';
  }

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Done';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get discard => 'Discard';

  @override
  String get edit => 'Edit';

  @override
  String get rename => 'Rename';

  @override
  String get change => 'Change';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get now => 'now';

  @override
  String get newItem => 'New';

  @override
  String get noMatch => 'No match.';

  @override
  String get name => 'Name';

  @override
  String get notes => 'Notes';

  @override
  String get notesOptional => 'Notes · optional';

  @override
  String get noteOptional => 'Note · optional';

  @override
  String get all => 'All';

  @override
  String get day => 'Day';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get today => 'Today';

  @override
  String deleteQuestion(String what) {
    return 'Delete $what?';
  }

  @override
  String deleteThing(String what) {
    return 'Delete $what';
  }

  @override
  String removeQuestion(String what) {
    return 'Remove $what?';
  }

  @override
  String get notEnoughData => 'Not enough data yet';

  @override
  String kcalValue(String value) {
    return '$value kcal';
  }

  @override
  String gramsProtein(String grams) {
    return '$grams g protein';
  }

  @override
  String get unitGramsProtein => 'g protein';

  @override
  String get perDay => 'per day';

  @override
  String get navToday => 'Today';

  @override
  String get navTrain => 'Train';

  @override
  String get navFood => 'Food';

  @override
  String get navMe => 'Me';

  @override
  String runningNamed(String name) {
    return '$name · running';
  }

  @override
  String get resume => 'Resume';

  @override
  String get resumeArrow => 'Resume →';

  @override
  String get languageTitle => 'Choose your language';

  @override
  String get languageSub => 'You can change it any time in Me → Settings.';

  @override
  String get next => 'Next';

  @override
  String get startTracking => 'Start tracking';

  @override
  String get testKeyStart => 'Test key & start';

  @override
  String get aboutYou => 'About you';

  @override
  String get aboutYouSub => 'Used to estimate the calories you burn. It stays on this phone.';

  @override
  String get activityGoal => 'Activity & goal';

  @override
  String get onboardingAiSub =>
      'Optional. It logs meals from a photo, reads files and answers questions. Change it any time in Me.';

  @override
  String get yourTargets => 'Your daily targets';

  @override
  String get yourTargetsSub => 'Suggested from your profile. Change anything you like.';

  @override
  String bmrTimes(String bmr, String factor) {
    return '$bmr BMR × $factor';
  }

  @override
  String minusForCut(String kcal) {
    return '− $kcal for the cut';
  }

  @override
  String plusForBulk(String kcal) {
    return '+ $kcal for the bulk';
  }

  @override
  String dailyUnit(String unit) {
    return 'Daily $unit';
  }

  @override
  String proteinPerKg(String ratio) {
    return 'g protein · $ratio g / kg';
  }

  @override
  String get carbsOptional => 'Carbs · optional';

  @override
  String get carbsTarget => 'Carbs target';

  @override
  String get birthDate => 'Birth date';

  @override
  String ageShort(String years) {
    return '$years y';
  }

  @override
  String get sex => 'Sex';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get height => 'Height';

  @override
  String get weight => 'Weight';

  @override
  String get dayToDay => 'Day to day, without workouts';

  @override
  String get goal => 'Goal';

  @override
  String get targetWeight => 'Target weight';

  @override
  String get rate => 'Rate';

  @override
  String get ratePerWeek => 'Rate per week';

  @override
  String unitPerWeek(String unit) {
    return '$unit / week';
  }

  @override
  String get activitySedentary => 'Mostly sitting';

  @override
  String get activitySedentaryHint => 'desk job, little walking';

  @override
  String get activityModerate => 'Moderately active';

  @override
  String get activityModerateHint => 'on your feet some of the day';

  @override
  String get activityVery => 'Very active';

  @override
  String get activityVeryHint => 'physical job';

  @override
  String get goalCut => 'Cut';

  @override
  String get goalMaintain => 'Maintain';

  @override
  String get goalBulk => 'Bulk';

  @override
  String goalInline(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {'cut': 'cut', 'maintain': 'maintain', 'other': 'bulk'});
    return '$_temp0';
  }

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get auto => 'Auto';

  @override
  String get energy => 'Energy';

  @override
  String get length => 'Length';

  @override
  String get showFat => 'Show fat';

  @override
  String get showFatSub => 'In the food log and macros';

  @override
  String appFooter(String app, String version) {
    return '$app $version · all data stays on this phone';
  }

  @override
  String get progress => 'Progress';

  @override
  String get progressSub => 'Exercises, records, energy';

  @override
  String get body => 'Body';

  @override
  String get bodySub => 'Weight and measurements';

  @override
  String get dailyTargets => 'Daily targets';

  @override
  String get notSet => 'not set';

  @override
  String get profile => 'Profile';

  @override
  String get profileSub => 'Used to estimate burned energy';

  @override
  String get profileWeightSub => 'Weight comes from your latest weigh-in when there is one.';

  @override
  String get askAi => 'Ask AI';

  @override
  String get askAiArrow => 'Ask AI →';

  @override
  String get askAiSub => 'Questions and changes to your data';

  @override
  String get fromAi => 'From AI';

  @override
  String get fromAiInline => 'from AI';

  @override
  String get nothingWaiting => 'Nothing waiting';

  @override
  String waitingForReview(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n waiting for review');
    return '$_temp0';
  }

  @override
  String get aiAssistant => 'AI assistant';

  @override
  String get optionalOff => 'Optional · off';

  @override
  String get setUp => 'Set up';

  @override
  String get backupImport => 'Backup & import';

  @override
  String get backupImportSub => 'JSON export, CSV and file import';

  @override
  String get settingsSub => 'Language, units, theme';

  @override
  String get saveTargets => 'Save targets';

  @override
  String suggestedKcal(String kcal) {
    return 'suggested $kcal';
  }

  @override
  String get carbs => 'Carbs';

  @override
  String get carbsShort => 'Carbs';

  @override
  String get protein => 'Protein';

  @override
  String get fat => 'Fat';

  @override
  String get fatOptional => 'Fat · optional';

  @override
  String get suggestionFromProfile => 'Suggestion from your profile';

  @override
  String suggestionLine(String bmr, String tdee, String energy, String protein) {
    return 'BMR $bmr · TDEE $tdee → $energy, $protein g protein.';
  }

  @override
  String suggestionLineGoal(String bmr, String tdee, String adjustment, String energy, String protein) {
    return 'BMR $bmr · TDEE $tdee · $adjustment for your goal → $energy, $protein g protein.';
  }

  @override
  String get useSuggestion => 'Use suggestion';

  @override
  String get suggestTargetsForMe => 'Suggest daily targets for me';

  @override
  String get onTargetHint => '“On target” means within ±10 % of the kcal target.';

  @override
  String get nothingSavedUntil => 'Nothing is saved until you approve it.';

  @override
  String get nothingWaitingDot => 'Nothing waiting.';

  @override
  String get recent => 'Recent';

  @override
  String get review => 'Review';

  @override
  String get approved => 'approved';

  @override
  String get rejected => 'rejected';

  @override
  String get cantBeUndone => 'This can’t be undone.';

  @override
  String get reject => 'Reject';

  @override
  String get approve => 'Approve';

  @override
  String get dishesHint => 'Each dish becomes its own entry. Tap one to change it, the dot to leave it out.';

  @override
  String get alreadyInLibrary => 'already in library';

  @override
  String get newExerciseInline => 'new exercise';

  @override
  String get dailyKcal => 'Daily kcal';

  @override
  String get workoutName => 'Workout name';

  @override
  String get changeAmount => 'Change amount · values follow';

  @override
  String get changeEnergy => 'Change energy';

  @override
  String get changeProtein => 'Change protein';

  @override
  String get saveForLater => 'Save for later';

  @override
  String recordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n records', one: '1 record');
    return '$_temp0';
  }

  @override
  String get kindMeal => 'Meal';

  @override
  String get kindExercises => 'Exercises';

  @override
  String get kindWorkout => 'Workout';

  @override
  String get kindWorkoutLog => 'Workout log';

  @override
  String get kindBody => 'Body';

  @override
  String get kindTargets => 'Targets';

  @override
  String get kindEdit => 'Change';

  @override
  String get kindDelete => 'Delete';

  @override
  String dishesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n dishes', one: '1 dish');
    return '$_temp0';
  }

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n exercises', one: '1 exercise');
    return '$_temp0';
  }

  @override
  String workoutsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n workouts', one: '1 workout');
    return '$_temp0';
  }

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n sets', one: '1 set');
    return '$_temp0';
  }

  @override
  String entriesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n entries', one: '1 entry');
    return '$_temp0';
  }

  @override
  String rowsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n rows', one: '1 row');
    return '$_temp0';
  }

  @override
  String servingsCount(int n, String value) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$value servings', one: '$value serving');
    return '$_temp0';
  }

  @override
  String get bodyMeasurements => 'Body measurements';

  @override
  String weightValue(String weight) {
    return 'Weight $weight';
  }

  @override
  String targetsValue(String energy) {
    return 'Targets $energy';
  }

  @override
  String changeThing(String what) {
    return 'Change $what';
  }

  @override
  String recordKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'foodEntry': 'Food entry',
      'activity': 'Activity',
      'exercise': 'Exercise',
      'workout': 'Workout',
      'session': 'Logged workout',
      'other': 'Body entry',
    });
    return '$_temp0';
  }

  @override
  String recordKindCount(String type, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n food entries', one: '1 food entry');
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n activities', one: '1 activity');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n exercises', one: '1 exercise');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n workouts', one: '1 workout');
    String _temp4 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n logged workouts', one: '1 logged workout');
    String _temp5 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n body entries', one: '1 body entry');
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
    return 'Body · $date';
  }

  @override
  String effectSets(String sets, String workouts) {
    return 'Also deletes $sets from $workouts in your history.';
  }

  @override
  String effectWorkouts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'It is taken out of $n saved workouts.',
      one: 'It is taken out of 1 saved workout.',
    );
    return '$_temp0';
  }

  @override
  String get fieldTime => 'Time';

  @override
  String get fieldMeal => 'Meal';

  @override
  String get fieldAmountG => 'Amount (g)';

  @override
  String get fieldEnergyKcal => 'Energy (kcal)';

  @override
  String get fieldProteinG => 'Protein (g)';

  @override
  String get fieldCarbsG => 'Carbs (g)';

  @override
  String get fieldFatG => 'Fat (g)';

  @override
  String get fieldNote => 'Note';

  @override
  String get fieldMuscles => 'Muscles';

  @override
  String get fieldStart => 'Start';

  @override
  String get fieldBurnedKcal => 'Burned (kcal)';

  @override
  String fieldWithUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String commitExercises(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Added $n exercises', one: 'Added 1 exercise');
    return '$_temp0';
  }

  @override
  String commitWorkout(String name) {
    return 'Saved workout $name';
  }

  @override
  String commitSessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Saved $n workouts', one: 'Saved 1 workout');
    return '$_temp0';
  }

  @override
  String commitBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Saved $n body entries',
      one: 'Saved 1 body entry',
    );
    return '$_temp0';
  }

  @override
  String get commitTargets => 'Targets updated';

  @override
  String commitMeal(int n, String toMeal) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Logged $n dishes $toMeal',
      one: 'Logged 1 dish $toMeal',
    );
    return '$_temp0';
  }

  @override
  String commitKept(String text, int n) {
    return '$text, saved $n for later';
  }

  @override
  String commitChanged(String what) {
    return 'Changed $what';
  }

  @override
  String commitDeleted(String what) {
    return 'Deleted $what';
  }

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Snack';

  @override
  String mealTabs(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Breakfast',
      'lunch': 'Lunch',
      'dinner': 'Dinner',
      'other': 'Snack',
    });
    return '$_temp0';
  }

  @override
  String toMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'to breakfast',
      'lunch': 'to lunch',
      'dinner': 'to dinner',
      'other': 'to snack',
    });
    return '$_temp0';
  }

  @override
  String addToMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Add to breakfast',
      'lunch': 'Add to lunch',
      'dinner': 'Add to dinner',
      'other': 'Add to snack',
    });
    return '$_temp0';
  }

  @override
  String addToMealShort(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Add to breakfast',
      'lunch': 'Add to lunch',
      'dinner': 'Add to dinner',
      'other': 'Add to snack',
    });
    return '$_temp0';
  }

  @override
  String forMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'for breakfast',
      'lunch': 'for lunch',
      'dinner': 'for dinner',
      'other': 'for snack',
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
    return 'F $grams';
  }

  @override
  String get activity => 'Activity';

  @override
  String get activityInline => 'activity';

  @override
  String get clear => 'Clear';

  @override
  String get storedOnPhone => 'Stored on this phone only.';

  @override
  String get noRequests => 'No requests yet.';

  @override
  String get toolRead => 'read';

  @override
  String get toolProposal => 'proposal';

  @override
  String get toolRequest => 'request';

  @override
  String get errorTag => 'error';

  @override
  String tokensUsed(String input, String output) {
    return '$input tokens in, $output out';
  }

  @override
  String get aiActivity => 'Activity';

  @override
  String get noAi => 'No AI';

  @override
  String get noAiHint => 'Everything else works without it';

  @override
  String get ollamaHint => 'Your own server at home, or ollama.com';

  @override
  String get ownKeyHint => 'With your own API key';

  @override
  String get serverAddress => 'Server address';

  @override
  String providerApiKey(String provider) {
    return '$provider API key';
  }

  @override
  String get apiKeyOllama => 'API key · only for ollama.com';

  @override
  String get createKey => 'Create a key →';

  @override
  String aiCostNote(String provider) {
    return 'You pay $provider for what you use; a $provider subscription does not include API use. When you ask something, your question, photos and the data it needs go straight to $provider. The key stays on this phone and is never part of a backup.';
  }

  @override
  String get aiServerNote =>
      'A plain http address is not encrypted, so only use it in your home network. When you ask something, your question, photos and the data it needs go straight to this server. The key stays on this phone and is never part of a backup.';

  @override
  String get testConnect => 'Test & connect';

  @override
  String get chooseAi => 'Choose your AI';

  @override
  String get chooseAiSub => 'It can log meals from a photo, read files, answer questions and suggest changes.';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseGallery => 'Choose from gallery';

  @override
  String get chooseFile => 'Choose a file';

  @override
  String get askExample1 => 'How much protein did I eat on average this week?';

  @override
  String get askExample2 => 'Yesterday’s lunch was only half the portion';

  @override
  String get askExample3 => 'Which exercise am I stalling on?';

  @override
  String get addPhotoFile => 'Add a photo or file';

  @override
  String get fileKinds => 'PDF, web page, CSV, text or picture';

  @override
  String get photo => 'Photo';

  @override
  String get photoOptional => 'Photo · optional';

  @override
  String get questionOrChange => 'Question or change';

  @override
  String get whatToKnow => 'What do you want to know?';

  @override
  String get changesPrepared => 'Changes are only prepared. You review each one before it is saved.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get you => 'You';

  @override
  String get thinking => 'Thinking …';

  @override
  String get preparingProposal => 'Preparing a proposal …';

  @override
  String get readingData => 'Reading your data …';

  @override
  String get noAnswer => 'No answer. Try to ask differently.';

  @override
  String providerModel(String provider) {
    return '$provider model';
  }

  @override
  String get recommended => 'Recommended';

  @override
  String get aiSettingsSub => 'Optional. Switch whenever you like; every key is kept until you remove it.';

  @override
  String get off => 'Off';

  @override
  String get notSetUp => 'Not set up';

  @override
  String get model => 'Model';

  @override
  String get serverAndKey => 'Server & API key';

  @override
  String get apiKey => 'API key';

  @override
  String get savedOnPhone => 'Saved on this phone';

  @override
  String get forgetsServer => 'Forgets the server and key';

  @override
  String get deletesKey => 'Deletes the key from this phone';

  @override
  String get keyDeleted => 'The key is deleted from this phone. Your data stays.';

  @override
  String get whatAiReads => 'What the AI may read';

  @override
  String get allowProposals => 'Allow proposals';

  @override
  String get allowProposalsSub => 'New entries, changes and deletions. You approve each one.';

  @override
  String get activityLogSub => 'Every request and what the AI read';

  @override
  String get categoryProfile => 'Profile & targets';

  @override
  String get categoryTraining => 'Training';

  @override
  String get categoryNutrition => 'Nutrition';

  @override
  String get categoryBody => 'Body & measurements';

  @override
  String get addFood => 'Add food';

  @override
  String get workout => 'Workout';

  @override
  String get workouts => 'Workouts';

  @override
  String get workoutInline => 'workout';

  @override
  String workoutsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'workouts', one: 'workout');
    return '$_temp0';
  }

  @override
  String eatenUnit(String unit) {
    return '$unit eaten';
  }

  @override
  String unitLeftOf(String unit, String total) {
    return '$unit left of $total';
  }

  @override
  String unitOver(String unit, String total) {
    return '$unit over $total';
  }

  @override
  String leftOf(String total) {
    return 'left of $total';
  }

  @override
  String overTotal(String total) {
    return 'over $total';
  }

  @override
  String burnedBalance(String burned, String balance) {
    return 'burned ≈ $burned · balance $balance';
  }

  @override
  String proposalsWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n proposals waiting',
      one: '1 proposal waiting',
    );
    return '$_temp0';
  }

  @override
  String get ai => 'AI';

  @override
  String get nothingOnDay => 'Nothing logged on this day.';

  @override
  String sinceDate(String unit, String date) {
    return '$unit since $date';
  }

  @override
  String weightNow(String weight) {
    return '$weight now';
  }

  @override
  String get onTarget => 'on target';

  @override
  String get over => 'over';

  @override
  String get under => 'under';

  @override
  String get daysOnTarget => 'days on target';

  @override
  String get avgProtein => 'avg protein';

  @override
  String averagePerDay(String unit) {
    return 'average $unit per day';
  }

  @override
  String targetValue(String value) {
    return 'target $value';
  }

  @override
  String get legendBreakfast => 'breakfast';

  @override
  String get legendLunch => 'lunch';

  @override
  String get legendDinnerSnacks => 'dinner & snacks';

  @override
  String unitThisWeek(String unit) {
    return '$unit this week';
  }

  @override
  String get library => 'Library';

  @override
  String get noSetsInRange => 'No sets logged in this range.';

  @override
  String metricLastSession(String metric) {
    return '$metric · last session';
  }

  @override
  String changeInRange(String change, String range) {
    return '$change in $range';
  }

  @override
  String changeOverall(String change) {
    return '$change overall';
  }

  @override
  String get bestSet => 'Best set';

  @override
  String get maxReps => 'Max reps';

  @override
  String get bestVolumeWorkout => 'Best volume in one workout';

  @override
  String get mostInWorkout => 'Most in one workout';

  @override
  String get repMaxes => 'Rep maxes';

  @override
  String get repMaxesHint => 'Your heaviest weight for at least this many reps.';

  @override
  String atLeastReps(int n) {
    return '$n+ reps';
  }

  @override
  String totalsIn(String range) {
    return 'Totals · $range';
  }

  @override
  String get perWeekInline => 'per week';

  @override
  String get lastTimeInline => 'last time';

  @override
  String volumeInline(String unit) {
    return '$unit volume';
  }

  @override
  String get totalTimeInline => 'total time';

  @override
  String get recordHistory => 'Record history';

  @override
  String sessionsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'sessions', one: 'session');
    return '$_temp0';
  }

  @override
  String get personalRecord => 'personal record';

  @override
  String get reps => 'Reps';

  @override
  String get repsUnit => 'reps';

  @override
  String repsValue(String value) {
    return '$value reps';
  }

  @override
  String get metricMax => 'Max';

  @override
  String get metricVolume => 'Volume';

  @override
  String get range1w => '1W';

  @override
  String get range1m => '1M';

  @override
  String get range3m => '3M';

  @override
  String get range1y => '1Y';

  @override
  String get editExercise => 'Edit exercise';

  @override
  String get editExerciseArrow => 'Edit exercise →';

  @override
  String get newExercise => 'New exercise';

  @override
  String get deleteExercise => 'Delete exercise';

  @override
  String get exerciseDeleteNote => 'All its logged sets are deleted too.';

  @override
  String usedIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Used in $n workouts · changes apply to all of them',
      one: 'Used in 1 workout · changes apply there too',
    );
    return '$_temp0';
  }

  @override
  String get muscleGroups => 'Muscle groups';

  @override
  String get muscleHint => 'quads, glutes';

  @override
  String get equipment => 'Equipment';

  @override
  String get equipmentHint => 'barbell';

  @override
  String get trackedAs => 'Tracked as';

  @override
  String get category => 'Category';

  @override
  String get trackRepsWeight => 'reps × kg';

  @override
  String get trackTime => 'time';

  @override
  String get trackDistance => 'distance';

  @override
  String get catLegs => 'Legs';

  @override
  String get catPush => 'Push';

  @override
  String get catPull => 'Pull';

  @override
  String get catCore => 'Core';

  @override
  String get catCardio => 'Cardio';

  @override
  String get catOther => 'Other';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get swapExercise => 'Swap exercise';

  @override
  String get noExercisesYetNoAi => 'No exercises yet. Add one to get started.';

  @override
  String get noExercisesYetLong => 'No exercises yet. Add one, or import a routine under Train → Workouts.';

  @override
  String get searchExercises => 'Search exercises';

  @override
  String get nutritionLabel => 'Nutrition label';

  @override
  String get whatIAte => 'What I ate';

  @override
  String get estimate => 'Estimate';

  @override
  String get dish => 'Dish';

  @override
  String get photographLabel => 'Photograph the label';

  @override
  String get whatDidYouEat => 'What did you eat?';

  @override
  String labelSub(String forMeal) {
    return 'The AI reads the label and proposes one serving $forMeal.';
  }

  @override
  String dishSub(String forMeal) {
    return 'Describe it, add a photo, or both. The AI estimates each dish and proposes it $forMeal.';
  }

  @override
  String get description => 'Description';

  @override
  String get labelNoteHint => 'I had half the pack';

  @override
  String get dishHint => '2 eggs, toast with butter, a latte';

  @override
  String get photoAdded => 'Photo added';

  @override
  String get nothingLoggedUntil => 'Nothing is logged until you approve it.';

  @override
  String lookingUp(String code) {
    return 'Looking up $code …';
  }

  @override
  String get scanSaved => 'saved';

  @override
  String get scanNotFound => 'not found, enter the values';

  @override
  String get scanBarcode => 'Scan barcode';

  @override
  String get enterManually => 'Enter manually';

  @override
  String get scanHint => 'Point the camera at the barcode. Looked up on Open Food Facts, no account needed.';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get readWithAiTitle => 'Read this file with AI?';

  @override
  String readWithAiBody(String file) {
    return '$file can’t be read directly. Your AI can turn it into a proposal you review before anything is saved.';
  }

  @override
  String get readFile => 'Read file';

  @override
  String importNamed(String file) {
    return 'Import $file';
  }

  @override
  String backupFrom(String date, String rows) {
    return 'Backup from $date · $rows';
  }

  @override
  String backupUndated(String rows) {
    return 'Backup without a date · $rows';
  }

  @override
  String get merge => 'Merge';

  @override
  String get replaceEverything => 'Replace everything';

  @override
  String get mergeSub => 'Adds what is missing, keeps your current data';

  @override
  String get replaceSub => 'Deletes the data on this phone first';

  @override
  String get replaceTitle => 'Replace all data?';

  @override
  String get replaceBody => 'Everything on this phone is replaced by the backup.';

  @override
  String get replace => 'Replace';

  @override
  String importedRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Imported $n rows', one: 'Imported 1 row');
    return '$_temp0';
  }

  @override
  String get backupSub => 'Your data lives only on this phone. Export a backup now and then.';

  @override
  String get backup => 'Backup';

  @override
  String get saveBackup => 'Save backup file';

  @override
  String get neverExported => 'Never exported';

  @override
  String lastExport(String date) {
    return 'Last $date';
  }

  @override
  String get shareBackup => 'Share backup';

  @override
  String get shareBackupSub => 'To Drive, mail, another phone …';

  @override
  String get importTitle => 'Import';

  @override
  String get importVerb => 'Import';

  @override
  String get importFile => 'Import a file';

  @override
  String get importFileSub => 'Backup, workout log CSV (Strong, Hevy …), body CSV, workout JSON';

  @override
  String get importNote =>
      'PDF, web pages and photos (e.g. a routine from your coach) are read by your AI when it is set up. API keys are never part of a backup.';

  @override
  String andMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '… and $n more');
    return '$_temp0';
  }

  @override
  String get unknownExercises => 'Unknown exercises are created; known ones are matched by name.';

  @override
  String warnSkippedRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rows without date or exercise were skipped.',
      one: '1 row without date or exercise was skipped.',
    );
    return '$_temp0';
  }

  @override
  String get warnPounds => 'Weights in lb were not converted; check the preview.';

  @override
  String get addTo => 'Add to';

  @override
  String get barcode => 'Barcode';

  @override
  String get newEntry => 'New entry';

  @override
  String get searchSaved => 'Search saved';

  @override
  String get savedEmptyHint => 'Nothing saved yet. Switch on “Save for later” on an entry to find it here next time.';

  @override
  String get savedNoMatch => 'No match in Saved. Add it as a new entry or scan the barcode.';

  @override
  String get saved => 'Saved';

  @override
  String burnedLine(String total, String parts) {
    return 'Burned ≈ $total · $parts';
  }

  @override
  String burnedWorkouts(String energy) {
    return 'workouts $energy';
  }

  @override
  String burnedActivities(String energy) {
    return 'activities $energy';
  }

  @override
  String get burnedBase => 'BMR + everyday';

  @override
  String get nothingYet => 'nothing yet';

  @override
  String get entriesKeepValues => 'Logged entries keep their values.';

  @override
  String get savedItem => 'Saved item';

  @override
  String get newSavedItem => 'New saved item';

  @override
  String get deleteSavedItem => 'Delete saved item';

  @override
  String get entryNameHint => 'Pasta at Luca’s';

  @override
  String get amountOptional => 'Amount · optional';

  @override
  String get noteHint => 'What was in it';

  @override
  String get saveForLaterSub => 'Keeps a copy in Saved, so you can log it again.';

  @override
  String get favorite => 'Favorite';

  @override
  String get entryStandsAlone => 'Every entry stands alone: changing it later never touches Saved.';

  @override
  String get changeServings => 'Change servings';

  @override
  String get changeGrams => 'Change grams';

  @override
  String get moveToMeal => 'Move to another meal';

  @override
  String get servings => 'Servings';

  @override
  String get servingsUnit => 'servings';

  @override
  String get grams => 'Grams';

  @override
  String get moveTo => 'Move to';

  @override
  String savedForLater(String name) {
    return 'Saved $name for later';
  }

  @override
  String get measureWaist => 'Waist';

  @override
  String get measureChest => 'Chest';

  @override
  String get measureArm => 'Arm';

  @override
  String get measureHips => 'Hips';

  @override
  String measureInline(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'weight': 'weight',
      'waist': 'waist',
      'chest': 'chest',
      'arm': 'arm',
      'other': 'hips',
    });
    return '$_temp0';
  }

  @override
  String logMeasure(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'weight': 'Log weight',
      'waist': 'Log waist',
      'chest': 'Log chest',
      'arm': 'Log arm',
      'other': 'Log hips',
    });
    return '$_temp0';
  }

  @override
  String measureToday(String measure) {
    return '$measure today';
  }

  @override
  String get log => 'Log';

  @override
  String get latest => 'latest';

  @override
  String changeInDays(String change, int n) {
    return '$change in ${n}d';
  }

  @override
  String get twoEntriesNeeded => 'Log at least two entries to see a trend.';

  @override
  String get sevenDayAverage => '7-day average';

  @override
  String get weighIns => 'weigh-ins';

  @override
  String get entries => 'Entries';

  @override
  String entryOf(String date) {
    return 'entry of $date';
  }

  @override
  String sourceInline(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'ai': 'from AI',
      'claude': 'from AI',
      'import': 'imported',
      'other': 'from $source',
    });
    return '$_temp0';
  }

  @override
  String get exercises => 'Exercises';

  @override
  String get records => 'Records';

  @override
  String get trendsEmpty => 'Log some workouts to see trends.';

  @override
  String ofTotal(String total) {
    return 'of $total';
  }

  @override
  String gotStronger(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'exercises got stronger',
      one: 'exercise got stronger',
    );
    return '$_temp0';
  }

  @override
  String bestOn(String date) {
    return 'best · $date';
  }

  @override
  String get noChange => 'no change';

  @override
  String get recordsEmpty => 'No records yet. A set that beats every earlier one is a PR.';

  @override
  String recordsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'records', one: 'record');
    return '$_temp0';
  }

  @override
  String personalRecordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n records', one: '1 record');
    return '$_temp0';
  }

  @override
  String lastExercise(String name) {
    return 'last: $name';
  }

  @override
  String sinceDay(String date) {
    return 'since $date';
  }

  @override
  String get averageBalance => 'average daily balance · 4 weeks';

  @override
  String perWeekApprox(String weight) {
    return '≈ $weight / week';
  }

  @override
  String get eaten => 'eaten';

  @override
  String get burnedEstimate => 'burned (estimate)';

  @override
  String get avgEaten => 'avg eaten';

  @override
  String get avgBurned => 'avg burned';

  @override
  String daysLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'days logged', one: 'day logged');
    return '$_temp0';
  }

  @override
  String get burnedExplained =>
      'Burned = BMR × activity + workouts + logged activities. An estimate, not a measurement.';

  @override
  String get enterValues => 'Enter values';

  @override
  String get addedToToday => 'Added to today';

  @override
  String get search => 'Search';

  @override
  String get savedListEmpty =>
      'Nothing saved yet. Switch on “Save for later” when you log something, or add it with ＋ New.';

  @override
  String newRecordToast(String exercise) {
    return 'New personal record · $exercise';
  }

  @override
  String get finishWorkoutQ => 'Finish workout?';

  @override
  String get finish => 'Finish';

  @override
  String get discardWorkout => 'Discard workout';

  @override
  String get discardWorkoutQ => 'Discard this workout?';

  @override
  String get allSetsDeleted => 'All logged sets are deleted.';

  @override
  String get addAnExercise => 'Add an exercise';

  @override
  String logSet(String number) {
    return 'Log set $number';
  }

  @override
  String get emptyWorkout => 'Empty workout. Add the exercises as you go.';

  @override
  String positionOf(String position, String total) {
    return '$position of $total';
  }

  @override
  String lastTime(String sets) {
    return 'Last time  $sets';
  }

  @override
  String setNumber(String number) {
    return 'Set $number';
  }

  @override
  String setNumberInline(String number) {
    return 'set $number';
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
  String get minSec => 'min:sec';

  @override
  String get seconds => 'Seconds';

  @override
  String get secUnit => 'sec';

  @override
  String get distance => 'Distance';

  @override
  String get timeOptional => 'time · optional';

  @override
  String get minutes => 'Minutes';

  @override
  String setsProgress(String done, String target) {
    return '$done / $target sets';
  }

  @override
  String get deleteLoggedWorkout => 'Delete logged workout';

  @override
  String get itsSetsDeleted => 'Its logged sets are deleted too.';

  @override
  String get workoutDone => 'Workout done';

  @override
  String setsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'sets', one: 'set');
    return '$_temp0';
  }

  @override
  String unitVolume(String unit) {
    return '$unit volume';
  }

  @override
  String get burnedByYou => 'Burned · set by you';

  @override
  String get burnedFromSets => 'Burned · estimated from your sets';

  @override
  String get burned => 'Burned';

  @override
  String get noSetsLogged => 'No sets logged.';

  @override
  String get editNotes => 'Edit notes';

  @override
  String get reestimate => 'Re-estimate burned energy';

  @override
  String get activitySub => 'Burned outside logged workouts, e.g. a long walk or a bike ride.';

  @override
  String get what => 'What';

  @override
  String get activityHint => 'Walk 45 min';

  @override
  String get addActivity => 'Add activity';

  @override
  String get history => 'History';

  @override
  String get runningNow => 'Running now';

  @override
  String setsLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n sets logged', one: '1 set logged');
    return '$_temp0';
  }

  @override
  String get readyToStart => 'Ready to start';

  @override
  String lastWorkoutWhen(String when) {
    return 'Last workout · $when';
  }

  @override
  String get start => 'Start';

  @override
  String get moreWorkouts => 'More workouts';

  @override
  String get noWorkoutsYetNoAi => 'No workouts yet. Create one to get started.';

  @override
  String get noWorkoutsYet => 'No workouts yet. Create one, import a routine or ask the AI.';

  @override
  String newTarget(String target) {
    return 'New target  $target';
  }

  @override
  String get checkTraining => 'Check progress';

  @override
  String get checkTrainingRequest => 'Check my training and calorie targets and suggest what should change';

  @override
  String checkTrainingTooEarly(int n) {
    return 'Not enough data yet. Log an exercise in at least $n workouts first.';
  }

  @override
  String get autoCheckTraining => 'Check training automatically';

  @override
  String autoCheckTrainingSub(int days) {
    return 'After a workout, at most every $days days: exercises and calorie targets. Uses your API key. You approve every suggestion.';
  }

  @override
  String get startEmpty => 'Start empty';

  @override
  String get importRoutine => 'Import routine';

  @override
  String get whatShouldWorkoutDo => 'What should the workout do?';

  @override
  String get workoutRequestHint => 'Upper body, dumbbells only, 5 exercises';

  @override
  String get historyEmpty => 'Nothing logged yet. Start a workout or add an activity.';

  @override
  String get sameAsBefore => 'same as the week before';

  @override
  String vsWeekBefore(String diff) {
    return '$diff vs. week before';
  }

  @override
  String get nothingInWeek => 'Nothing logged in this week.';

  @override
  String get thisWeek => 'This week';

  @override
  String weekOf(String date) {
    return 'Week of $date';
  }

  @override
  String aDay(String energy) {
    return '$energy a day';
  }

  @override
  String get noExercisesYet => 'No exercises yet';

  @override
  String get metricSets => 'Sets';

  @override
  String get discardChangesQ => 'Discard changes?';

  @override
  String get editsNotSaved => 'Your edits to this workout are not saved.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get newWorkout => 'New workout';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get deleteWorkout => 'Delete workout';

  @override
  String get nameWorkout => 'Name this workout';

  @override
  String get workoutNotesHint => 'Warm-up, cues, focus …';

  @override
  String get editorEmpty => 'Add exercises from your library. Drag ⋮⋮ to reorder.';

  @override
  String copyName(String name) {
    return '$name (copy)';
  }

  @override
  String savedCopy(String name) {
    return 'Saved a copy of $name';
  }

  @override
  String get workoutsStay => 'Logged workouts stay in your history.';

  @override
  String get durationSeconds => 'Duration in seconds';

  @override
  String get removeFromWorkout => 'Remove from workout';

  @override
  String get swap => 'Swap';

  @override
  String unitOptional(String unit) {
    return '$unit · optional';
  }

  @override
  String get tapNumber => 'Tap a number to type it.';

  @override
  String get notifChannel => 'AI proposals';

  @override
  String get notifChannelSub => 'Suggestions from the AI that wait for your approval';

  @override
  String notifTitle(String title) {
    return 'Ready for review: $title';
  }

  @override
  String notifBody(String summary) {
    return '$summary · tap to review';
  }

  @override
  String get errNoConnection => 'No connection. Check your network and try again.';

  @override
  String get errInvalidData => 'The data is invalid or incomplete.';

  @override
  String errUnknown(String detail) {
    return 'Something went wrong: $detail';
  }

  @override
  String get errServerUrlMissing => 'Enter the address of your Ollama server.';

  @override
  String get errServerUrlInvalid => 'That does not look like a server address.';

  @override
  String errKeyMissing(String provider) {
    return 'Paste your $provider API key.';
  }

  @override
  String get errKeyInvalid => 'That does not look like an API key. Copy it again.';

  @override
  String errProviderNotSetUp(String provider) {
    return '$provider is not set up yet.';
  }

  @override
  String get errNoAi => 'No AI is set up. Choose one in Me → AI assistant.';

  @override
  String errKeyLost(String provider) {
    return 'The $provider API key is missing. Enter it again in Me → AI assistant.';
  }

  @override
  String get errTooManySteps => 'Stopped: the AI needed too many steps. Try a smaller request.';

  @override
  String get errUnrealistic => 'Please enter a realistic value.';

  @override
  String get errValueMissing => 'Enter at least one value.';

  @override
  String get errExerciseName => 'An exercise needs a name.';

  @override
  String errExerciseExists(String name) {
    return 'There already is an exercise called “$name”.';
  }

  @override
  String get errNameMissing => 'Give it a name.';

  @override
  String get errNegative => 'Values can not be negative.';

  @override
  String get errGrams => 'Enter an amount above 0 g.';

  @override
  String errKcalTarget(String min, String max) {
    return 'The kcal target must be $min – $max.';
  }

  @override
  String get errProteinTarget => 'The protein target must be 0 – 500 g.';

  @override
  String get errBurnedMissing => 'Enter the kcal burned.';

  @override
  String get errWorkoutName => 'A workout needs a name.';

  @override
  String get errNothingSelected => 'Nothing selected.';

  @override
  String errRecordGone(String name) {
    return '$name no longer exists. Leave it out or reject this.';
  }

  @override
  String errRecordChanged(String name) {
    return '$name has changed since this was proposed. Leave it out or ask again.';
  }

  @override
  String get errNoValueLeft => 'No value would be left. Delete the entry instead.';

  @override
  String get errCsvEmpty => 'The CSV file has no data rows.';

  @override
  String get errCsvNoBody => 'No dated weight or measurement values found.';

  @override
  String get errCsvNoWorkouts => 'No workouts found. The file needs a date and an exercise column.';

  @override
  String get errJsonUnknown => 'Unknown JSON structure.';

  @override
  String get errJsonInvalid => 'This file is not valid JSON.';

  @override
  String get errImportFormat => 'This file format is not supported for direct import.';

  @override
  String get errNotBackup => 'This is not a HealthTracker backup.';

  @override
  String get errBackupNewer => 'This backup was made by a newer version of the app. Update the app first.';

  @override
  String get errFileUnreadable => 'The file could not be read.';

  @override
  String errFileNamedUnreadable(String file) {
    return '$file could not be read.';
  }

  @override
  String get errPdfTooLarge => 'This PDF is too large (30 MB at most).';

  @override
  String errFileFormat(String file) {
    return '$file is not a format the AI can read. Use a PDF, photo, web page or text file.';
  }

  @override
  String errFileEmpty(String file) {
    return '$file is empty.';
  }

  @override
  String errFileTooLong(String file) {
    return '$file is too long for the AI.';
  }

  @override
  String get errCancelled => 'Cancelled.';

  @override
  String errAnswerUnreadable(String provider) {
    return '$provider sent an answer the app can’t read. Check the server address.';
  }

  @override
  String errAnswerUnusable(String provider) {
    return '$provider sent an unusable answer. Try again.';
  }

  @override
  String errDeclined(String provider) {
    return '$provider declined this request.';
  }

  @override
  String errTimeout(String provider) {
    return '$provider took too long to answer. Try again.';
  }

  @override
  String errUnreachable(String provider) {
    return '$provider is not reachable. Check your connection.';
  }

  @override
  String errNoCredit(String provider) {
    return 'Your $provider account has no credit left. Top it up on their website.';
  }

  @override
  String errKeyRejected(String provider) {
    return '$provider did not accept the API key.';
  }

  @override
  String errKeyForbidden(String detail) {
    return 'This API key is not allowed to do that. $detail';
  }

  @override
  String errModelUnknown(String provider, String detail) {
    return '$provider does not know this model or address. $detail';
  }

  @override
  String errFileTooLargeFor(String provider) {
    return 'The file is too large for $provider.';
  }

  @override
  String errRateLimited(String provider) {
    return '$provider is limiting requests right now. Wait a moment and try again.';
  }

  @override
  String errProviderDown(String provider) {
    return '$provider is having problems right now. Try again later.';
  }

  @override
  String errRefused(String provider, String detail) {
    return '$provider refused the request. $detail';
  }

  @override
  String get errCutOff => 'The answer was too long and got cut off. Try a smaller request.';

  @override
  String get errOllamaNoModels => 'No models on this server yet. Install one with \"ollama pull\" first.';

  @override
  String get errOllamaPdf => 'Ollama can’t read PDFs. Use photos of the pages, or switch to another AI for this.';

  @override
  String errModelNoVision(String model) {
    return '$model can’t see photos. Pick a vision model in Me → AI assistant.';
  }

  @override
  String get dictate => 'Dictate';

  @override
  String get stopDictation => 'Stop dictation';

  @override
  String get listening => 'Listening …';

  @override
  String get dictationNote =>
      'The microphone uses the speech recognition of your phone. Depending on the phone, what you say is sent to its provider, usually Google. The AI only gets the text you send.';

  @override
  String get errMicDenied => 'HealthTracker may not use the microphone. Allow it in the Android settings of the app.';

  @override
  String get errSpeechUnavailable => 'This phone has no speech recognition.';

  @override
  String errSpeechLanguage(String language) {
    return 'The speech recognition of this phone doesn’t know this language: $language. You can add it in the Android settings for voice input.';
  }

  @override
  String get errSpeechOffline => 'The speech recognition has no connection right now.';

  @override
  String get errSpeechFailed => 'Dictation didn’t work. Please try again.';

  @override
  String get errOffUnreachable => 'Open Food Facts is not reachable right now.';

  @override
  String removeThing(String what) {
    return 'Remove $what';
  }

  @override
  String get appName => 'HealthTracker';

  @override
  String get languageName => 'English';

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
    return '“$field” must not be empty.';
  }

  @override
  String errFieldMissing(String field) {
    return '“$field” is missing.';
  }

  @override
  String errFieldNumber(String field) {
    return '“$field” must be a number.';
  }

  @override
  String errFieldRange(String field) {
    return '“$field” is out of range.';
  }

  @override
  String errFieldOneOf(String field, String allowed) {
    return '“$field” must be one of: $allowed.';
  }

  @override
  String errFieldList(String field) {
    return '“$field” must be a list of entries.';
  }

  @override
  String errFieldDate(String value) {
    return '“$value” is not a valid date. Use the form 2026-12-31.';
  }

  @override
  String errFieldTime(String field) {
    return '“$field” must be a time like 18:30.';
  }

  @override
  String errFieldFixed(String field) {
    return '“$field” can’t be changed here.';
  }

  @override
  String errDishKcal(String field) {
    return '“$field” is missing. Give the total kcal, or kcal per 100 g together with the grams.';
  }

  @override
  String get errExerciseSets => 'Every exercise needs at least one set.';

  @override
  String get plan => 'Plan';

  @override
  String get planWeekdays => 'Weekdays';

  @override
  String get planInterval => 'Interval';

  @override
  String get planOrder => 'Order';

  @override
  String get planInOrder => 'In order';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Every $n days', one: 'Every day');
    return '$_temp0';
  }

  @override
  String daysUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'days', one: 'day');
    return '$_temp0';
  }

  @override
  String get planOffHint => 'Not planned. Start it whenever you like.';

  @override
  String get planWeekdaysHint => 'Suggested on these days, every week.';

  @override
  String get planIntervalHint => 'Counted from the first day, also after a missed one.';

  @override
  String get planOrderHint =>
      'One entry per day, then it starts over. It waits at a missed workout, so the order always stays the same. Tap an entry to make it the next one.';

  @override
  String get planFirstDay => 'First day';

  @override
  String planNextOn(String name) {
    return 'Next: $name';
  }

  @override
  String get restDay => 'Rest day';

  @override
  String get addWorkout => 'Add workout';

  @override
  String get addRestDay => 'Add rest day';

  @override
  String get plannedToday => 'Planned for today';

  @override
  String get missed => 'Missed';

  @override
  String nextPlannedOn(String day) {
    return 'Next planned · $day';
  }

  @override
  String missedOn(String day) {
    return 'Missed · $day';
  }

  @override
  String get skip => 'Skip';

  @override
  String get move => 'Move';

  @override
  String skippedNamed(String name) {
    return '$name skipped';
  }

  @override
  String movedNamed(String name, String day) {
    return '$name moved to $day';
  }

  @override
  String moveNamedTo(String name) {
    return 'Move $name to';
  }

  @override
  String planOf(String name) {
    return 'Plan: $name';
  }

  @override
  String plansCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n plans', one: '1 plan');
    return '$_temp0';
  }

  @override
  String planFrom(String day) {
    return 'from $day';
  }

  @override
  String planReplaces(String names) {
    return 'Replaces the own plan of $names.';
  }

  @override
  String commitPlans(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n plans updated', one: 'Plan updated');
    return '$_temp0';
  }

  @override
  String get errPlanNoDay => 'Pick at least one day.';

  @override
  String get errPlanNoWorkout => 'The order needs at least one workout.';

  @override
  String errPlanWorkoutUnknown(String name) {
    return 'There is no workout called $name. If it waits for your approval, approve it first.';
  }

  @override
  String get notifMissedChannel => 'Missed workouts';

  @override
  String get notifMissedChannelSub => 'The morning after a planned workout you did not do';

  @override
  String notifMissedTitle(String names) {
    return 'Missed yesterday: $names';
  }

  @override
  String get notifMissedBody => 'Skip it or move it to another day.';

  @override
  String get widgets => 'Widgets';

  @override
  String get widgetsSub => 'Food, workouts and progress on your home screen';

  @override
  String get widgetsHint =>
      'Add one here, or hold an empty spot on your home screen and pick Widgets. Every widget can be resized.';

  @override
  String get widgetsPrivacy => 'Widgets show your data to everyone who sees your home screen.';

  @override
  String get widgetsNoPin =>
      'Your launcher can’t add widgets from here. Hold an empty spot on your home screen and pick Widgets.';

  @override
  String get widgetAdd => 'Add';

  @override
  String get widgetSets => 'Whole pages';

  @override
  String get widgetSingle => 'Single widgets';

  @override
  String get widgetDaySet => 'Day page';

  @override
  String get widgetDaySetSub => 'Food, workout, muscles and one statistic in one widget';

  @override
  String get widgetProgressSet => 'Progress page';

  @override
  String get widgetProgressSetSub => 'Workout, weight, calories and month in one widget';

  @override
  String get widgetFoodSub => 'Log a meal, dictate or ask the AI';

  @override
  String get widgetWorkoutSub => 'Start, log sets, skip or move';

  @override
  String get widgetStatistics => 'Statistics';

  @override
  String get widgetStatisticsSub => 'An exercise, weight, calories or records';

  @override
  String get widgetMonthSub => 'Days on target and workouts';

  @override
  String get widgetMuscles => 'Muscle balance';

  @override
  String get widgetMusclesSub => 'Sets per muscle in the last 7 days';

  @override
  String get widgetPickStat => 'What should it show?';

  @override
  String get widgetPickFood => 'Button of the smallest size';

  @override
  String widgetUnitLeft(String unit) {
    return '$unit left';
  }

  @override
  String widgetUnitOver(String unit) {
    return '$unit over';
  }

  @override
  String get widgetLeft => 'left';

  @override
  String get widgetOver => 'over';

  @override
  String get widgetLogged => 'Logged';

  @override
  String get widgetUndo => 'Undo';

  @override
  String widgetSkipQ(String name) {
    return 'Skip $name?';
  }

  @override
  String get widgetKeep => 'Keep';

  @override
  String get widgetTomorrow => 'Tomorrow';

  @override
  String get widgetOtherDay => 'Other day';

  @override
  String get widgetOrderStays => 'The order of your plan stays the same.';

  @override
  String get widgetAfterThat => 'After that';

  @override
  String widgetSetOf(String n, String total) {
    return 'Set $n of $total';
  }

  @override
  String get widgetLogSet => 'Log set';

  @override
  String get widgetDoneToday => 'Done today';

  @override
  String widgetNextNamed(String name, String day) {
    return 'Next: $name · $day';
  }

  @override
  String get widgetStartEarly => 'Start early';

  @override
  String get widgetOpenApp => 'Open app';

  @override
  String get widgetBodyWeight => 'Body weight';

  @override
  String widgetAverage(String unit) {
    return 'Average $unit';
  }

  @override
  String get widgetBalance => 'Energy balance';

  @override
  String get widgetBalanceShort => 'Balance';

  @override
  String get widgetLatestRecord => 'Latest record';

  @override
  String get widget3Months => '3 months';

  @override
  String get widget7Days => '7 days';

  @override
  String get widget8Weeks => '8 weeks';

  @override
  String get widgetBestVolume => 'Best volume';

  @override
  String get widgetLastDone => 'Last done';

  @override
  String get widgetTarget => 'Target';

  @override
  String get widgetToGo => 'To go';

  @override
  String get widgetPerWeek => 'Per week';

  @override
  String get widgetHighest => 'Highest';

  @override
  String get widgetLowest => 'Lowest';

  @override
  String get widgetWeighIns => 'Weigh-ins';

  @override
  String get widgetOnTarget => 'On target';

  @override
  String get widgetOverTarget => 'Over';

  @override
  String get widgetUnderTarget => 'Under';

  @override
  String widgetOfDays(String n, String total) {
    return '$n of $total';
  }

  @override
  String get widgetEaten => 'Eaten';

  @override
  String get widgetWeekTotal => 'Week';

  @override
  String get widgetFromWorkouts => 'From workouts';

  @override
  String get widgetDaysBelow => 'Days below zero';

  @override
  String get widgetBestWeek => 'Best week';

  @override
  String get widgetThisMonth => 'This month';

  @override
  String get widgetThisYear => 'This year';

  @override
  String get widgetNoData => 'No data yet';

  @override
  String get widgetLast7Days => 'Last 7 days';

  @override
  String get widgetMusclesWeek => 'Muscles, last 7 days';

  @override
  String get widgetLeastTrained => 'Least trained';

  @override
  String get widgetLeast => 'Least';

  @override
  String get widgetFront => 'Front of the body';

  @override
  String get widgetBack => 'Back of the body';

  @override
  String widgetMore(String what) {
    return 'More $what';
  }

  @override
  String widgetLess(String what) {
    return 'Less $what';
  }

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleForearms => 'Forearms';

  @override
  String get muscleAbs => 'Abs';

  @override
  String get muscleObliques => 'Obliques';

  @override
  String get muscleQuads => 'Quads';

  @override
  String get muscleHamstrings => 'Hamstrings';

  @override
  String get muscleGlutes => 'Glutes';

  @override
  String get muscleCalves => 'Calves';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleTraps => 'Traps';

  @override
  String get muscleLowerBack => 'Lower back';
}
