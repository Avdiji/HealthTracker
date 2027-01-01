import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.g.dart';
import 'app_localizations_en.g.dart';
import 'app_localizations_es.g.dart';
import 'app_localizations_fr.g.dart';
import 'app_localizations_it.g.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.g.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
  ];

  /// No description provided for @dateDayLong.
  ///
  /// In en, this message translates to:
  /// **'EEE, d MMM'**
  String get dateDayLong;

  /// No description provided for @dateDayMonth.
  ///
  /// In en, this message translates to:
  /// **'d MMM'**
  String get dateDayMonth;

  /// No description provided for @dateFull.
  ///
  /// In en, this message translates to:
  /// **'dd/MM/yyyy'**
  String get dateFull;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String dateRange(String from, String to);

  /// No description provided for @dateHint.
  ///
  /// In en, this message translates to:
  /// **'dd/mm/yyyy'**
  String get dateHint;

  /// No description provided for @relativeDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{today} =1{yesterday} other{{n} days ago}}'**
  String relativeDays(int n);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get now;

  /// No description provided for @newItem.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newItem;

  /// No description provided for @noMatch.
  ///
  /// In en, this message translates to:
  /// **'No match.'**
  String get noMatch;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes · optional'**
  String get notesOptional;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note · optional'**
  String get noteOptional;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @deleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete {what}?'**
  String deleteQuestion(String what);

  /// No description provided for @deleteThing.
  ///
  /// In en, this message translates to:
  /// **'Delete {what}'**
  String deleteThing(String what);

  /// No description provided for @removeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove {what}?'**
  String removeQuestion(String what);

  /// No description provided for @notEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet'**
  String get notEnoughData;

  /// No description provided for @kcalValue.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal'**
  String kcalValue(String value);

  /// No description provided for @gramsProtein.
  ///
  /// In en, this message translates to:
  /// **'{grams} g protein'**
  String gramsProtein(String grams);

  /// No description provided for @unitGramsProtein.
  ///
  /// In en, this message translates to:
  /// **'g protein'**
  String get unitGramsProtein;

  /// No description provided for @perDay.
  ///
  /// In en, this message translates to:
  /// **'per day'**
  String get perDay;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get navTrain;

  /// No description provided for @navFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get navFood;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @runningNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} · running'**
  String runningNamed(String name);

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @resumeArrow.
  ///
  /// In en, this message translates to:
  /// **'Resume →'**
  String get resumeArrow;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageTitle;

  /// No description provided for @languageSub.
  ///
  /// In en, this message translates to:
  /// **'You can change it any time in Me → Settings.'**
  String get languageSub;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @startTracking.
  ///
  /// In en, this message translates to:
  /// **'Start tracking'**
  String get startTracking;

  /// No description provided for @testKeyStart.
  ///
  /// In en, this message translates to:
  /// **'Test key & start'**
  String get testKeyStart;

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYou;

  /// No description provided for @aboutYouSub.
  ///
  /// In en, this message translates to:
  /// **'Used to estimate the calories you burn. It stays on this phone.'**
  String get aboutYouSub;

  /// No description provided for @activityGoal.
  ///
  /// In en, this message translates to:
  /// **'Activity & goal'**
  String get activityGoal;

  /// No description provided for @onboardingAiSub.
  ///
  /// In en, this message translates to:
  /// **'Optional. It logs meals from a photo, reads files and answers questions. Change it any time in Me.'**
  String get onboardingAiSub;

  /// No description provided for @yourTargets.
  ///
  /// In en, this message translates to:
  /// **'Your daily targets'**
  String get yourTargets;

  /// No description provided for @yourTargetsSub.
  ///
  /// In en, this message translates to:
  /// **'Suggested from your profile. Change anything you like.'**
  String get yourTargetsSub;

  /// No description provided for @bmrTimes.
  ///
  /// In en, this message translates to:
  /// **'{bmr} BMR × {factor}'**
  String bmrTimes(String bmr, String factor);

  /// No description provided for @minusForCut.
  ///
  /// In en, this message translates to:
  /// **'− {kcal} for the cut'**
  String minusForCut(String kcal);

  /// No description provided for @plusForBulk.
  ///
  /// In en, this message translates to:
  /// **'+ {kcal} for the bulk'**
  String plusForBulk(String kcal);

  /// No description provided for @dailyUnit.
  ///
  /// In en, this message translates to:
  /// **'Daily {unit}'**
  String dailyUnit(String unit);

  /// No description provided for @proteinPerKg.
  ///
  /// In en, this message translates to:
  /// **'g protein · {ratio} g / kg'**
  String proteinPerKg(String ratio);

  /// No description provided for @carbsOptional.
  ///
  /// In en, this message translates to:
  /// **'Carbs · optional'**
  String get carbsOptional;

  /// No description provided for @carbsTarget.
  ///
  /// In en, this message translates to:
  /// **'Carbs target'**
  String get carbsTarget;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth date'**
  String get birthDate;

  /// No description provided for @ageShort.
  ///
  /// In en, this message translates to:
  /// **'{years} y'**
  String ageShort(String years);

  /// No description provided for @sex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get sex;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @dayToDay.
  ///
  /// In en, this message translates to:
  /// **'Day to day, without workouts'**
  String get dayToDay;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @targetWeight.
  ///
  /// In en, this message translates to:
  /// **'Target weight'**
  String get targetWeight;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @ratePerWeek.
  ///
  /// In en, this message translates to:
  /// **'Rate per week'**
  String get ratePerWeek;

  /// No description provided for @unitPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{unit} / week'**
  String unitPerWeek(String unit);

  /// No description provided for @activitySedentary.
  ///
  /// In en, this message translates to:
  /// **'Mostly sitting'**
  String get activitySedentary;

  /// No description provided for @activitySedentaryHint.
  ///
  /// In en, this message translates to:
  /// **'desk job, little walking'**
  String get activitySedentaryHint;

  /// No description provided for @activityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderately active'**
  String get activityModerate;

  /// No description provided for @activityModerateHint.
  ///
  /// In en, this message translates to:
  /// **'on your feet some of the day'**
  String get activityModerateHint;

  /// No description provided for @activityVery.
  ///
  /// In en, this message translates to:
  /// **'Very active'**
  String get activityVery;

  /// No description provided for @activityVeryHint.
  ///
  /// In en, this message translates to:
  /// **'physical job'**
  String get activityVeryHint;

  /// No description provided for @goalCut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get goalCut;

  /// No description provided for @goalMaintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain'**
  String get goalMaintain;

  /// No description provided for @goalBulk.
  ///
  /// In en, this message translates to:
  /// **'Bulk'**
  String get goalBulk;

  /// No description provided for @goalInline.
  ///
  /// In en, this message translates to:
  /// **'{goal, select, cut{cut} maintain{maintain} other{bulk}}'**
  String goalInline(String goal);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get auto;

  /// No description provided for @energy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get energy;

  /// No description provided for @length.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get length;

  /// No description provided for @showFat.
  ///
  /// In en, this message translates to:
  /// **'Show fat'**
  String get showFat;

  /// No description provided for @showFatSub.
  ///
  /// In en, this message translates to:
  /// **'In the food log and macros'**
  String get showFatSub;

  /// No description provided for @appFooter.
  ///
  /// In en, this message translates to:
  /// **'{app} {version} · all data stays on this phone'**
  String appFooter(String app, String version);

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @progressSub.
  ///
  /// In en, this message translates to:
  /// **'Exercises, records, energy'**
  String get progressSub;

  /// No description provided for @body.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get body;

  /// No description provided for @bodySub.
  ///
  /// In en, this message translates to:
  /// **'Weight and measurements'**
  String get bodySub;

  /// No description provided for @dailyTargets.
  ///
  /// In en, this message translates to:
  /// **'Daily targets'**
  String get dailyTargets;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get notSet;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profileSub.
  ///
  /// In en, this message translates to:
  /// **'Used to estimate burned energy'**
  String get profileSub;

  /// No description provided for @profileWeightSub.
  ///
  /// In en, this message translates to:
  /// **'Weight comes from your latest weigh-in when there is one.'**
  String get profileWeightSub;

  /// No description provided for @askAi.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get askAi;

  /// No description provided for @askAiArrow.
  ///
  /// In en, this message translates to:
  /// **'Ask AI →'**
  String get askAiArrow;

  /// No description provided for @askAiSub.
  ///
  /// In en, this message translates to:
  /// **'Questions and changes to your data'**
  String get askAiSub;

  /// No description provided for @fromAi.
  ///
  /// In en, this message translates to:
  /// **'From AI'**
  String get fromAi;

  /// No description provided for @fromAiInline.
  ///
  /// In en, this message translates to:
  /// **'from AI'**
  String get fromAiInline;

  /// No description provided for @nothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get nothingWaiting;

  /// No description provided for @waitingForReview.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, other{{n} waiting for review}}'**
  String waitingForReview(int n);

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI assistant'**
  String get aiAssistant;

  /// No description provided for @optionalOff.
  ///
  /// In en, this message translates to:
  /// **'Optional · off'**
  String get optionalOff;

  /// No description provided for @setUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get setUp;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Backup & import'**
  String get backupImport;

  /// No description provided for @backupImportSub.
  ///
  /// In en, this message translates to:
  /// **'JSON export, CSV and file import'**
  String get backupImportSub;

  /// No description provided for @settingsSub.
  ///
  /// In en, this message translates to:
  /// **'Language, units, theme'**
  String get settingsSub;

  /// No description provided for @saveTargets.
  ///
  /// In en, this message translates to:
  /// **'Save targets'**
  String get saveTargets;

  /// No description provided for @suggestedKcal.
  ///
  /// In en, this message translates to:
  /// **'suggested {kcal}'**
  String suggestedKcal(String kcal);

  /// No description provided for @carbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get carbs;

  /// No description provided for @carbsShort.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get carbsShort;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @fat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get fat;

  /// No description provided for @fatOptional.
  ///
  /// In en, this message translates to:
  /// **'Fat · optional'**
  String get fatOptional;

  /// No description provided for @suggestionFromProfile.
  ///
  /// In en, this message translates to:
  /// **'Suggestion from your profile'**
  String get suggestionFromProfile;

  /// No description provided for @suggestionLine.
  ///
  /// In en, this message translates to:
  /// **'BMR {bmr} · TDEE {tdee} → {energy}, {protein} g protein.'**
  String suggestionLine(String bmr, String tdee, String energy, String protein);

  /// No description provided for @suggestionLineGoal.
  ///
  /// In en, this message translates to:
  /// **'BMR {bmr} · TDEE {tdee} · {adjustment} for your goal → {energy}, {protein} g protein.'**
  String suggestionLineGoal(String bmr, String tdee, String adjustment, String energy, String protein);

  /// No description provided for @useSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Use suggestion'**
  String get useSuggestion;

  /// No description provided for @suggestTargetsForMe.
  ///
  /// In en, this message translates to:
  /// **'Suggest daily targets for me'**
  String get suggestTargetsForMe;

  /// No description provided for @onTargetHint.
  ///
  /// In en, this message translates to:
  /// **'“On target” means within ±10 % of the kcal target.'**
  String get onTargetHint;

  /// No description provided for @nothingSavedUntil.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved until you approve it.'**
  String get nothingSavedUntil;

  /// No description provided for @nothingWaitingDot.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting.'**
  String get nothingWaitingDot;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'rejected'**
  String get rejected;

  /// No description provided for @cantBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This can’t be undone.'**
  String get cantBeUndone;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @dishesHint.
  ///
  /// In en, this message translates to:
  /// **'Each dish becomes its own entry. Tap one to change it, the dot to leave it out.'**
  String get dishesHint;

  /// No description provided for @alreadyInLibrary.
  ///
  /// In en, this message translates to:
  /// **'already in library'**
  String get alreadyInLibrary;

  /// No description provided for @newExerciseInline.
  ///
  /// In en, this message translates to:
  /// **'new exercise'**
  String get newExerciseInline;

  /// No description provided for @dailyKcal.
  ///
  /// In en, this message translates to:
  /// **'Daily kcal'**
  String get dailyKcal;

  /// No description provided for @workoutName.
  ///
  /// In en, this message translates to:
  /// **'Workout name'**
  String get workoutName;

  /// No description provided for @changeAmount.
  ///
  /// In en, this message translates to:
  /// **'Change amount · values follow'**
  String get changeAmount;

  /// No description provided for @changeEnergy.
  ///
  /// In en, this message translates to:
  /// **'Change energy'**
  String get changeEnergy;

  /// No description provided for @changeProtein.
  ///
  /// In en, this message translates to:
  /// **'Change protein'**
  String get changeProtein;

  /// No description provided for @saveForLater.
  ///
  /// In en, this message translates to:
  /// **'Save for later'**
  String get saveForLater;

  /// No description provided for @recordsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 record} other{{n} records}}'**
  String recordsCount(int n);

  /// No description provided for @kindMeal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get kindMeal;

  /// No description provided for @kindExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get kindExercises;

  /// No description provided for @kindWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get kindWorkout;

  /// No description provided for @kindWorkoutLog.
  ///
  /// In en, this message translates to:
  /// **'Workout log'**
  String get kindWorkoutLog;

  /// No description provided for @kindBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get kindBody;

  /// No description provided for @kindTargets.
  ///
  /// In en, this message translates to:
  /// **'Targets'**
  String get kindTargets;

  /// No description provided for @kindEdit.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get kindEdit;

  /// No description provided for @kindDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get kindDelete;

  /// No description provided for @dishesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 dish} other{{n} dishes}}'**
  String dishesCount(int n);

  /// No description provided for @exercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 exercise} other{{n} exercises}}'**
  String exercisesCount(int n);

  /// No description provided for @workoutsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 workout} other{{n} workouts}}'**
  String workoutsCount(int n);

  /// No description provided for @setsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 set} other{{n} sets}}'**
  String setsCount(int n);

  /// No description provided for @entriesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 entry} other{{n} entries}}'**
  String entriesCount(int n);

  /// No description provided for @rowsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 row} other{{n} rows}}'**
  String rowsCount(int n);

  /// No description provided for @servingsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{value} serving} other{{value} servings}}'**
  String servingsCount(int n, String value);

  /// No description provided for @bodyMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Body measurements'**
  String get bodyMeasurements;

  /// No description provided for @weightValue.
  ///
  /// In en, this message translates to:
  /// **'Weight {weight}'**
  String weightValue(String weight);

  /// No description provided for @targetsValue.
  ///
  /// In en, this message translates to:
  /// **'Targets {energy}'**
  String targetsValue(String energy);

  /// No description provided for @changeThing.
  ///
  /// In en, this message translates to:
  /// **'Change {what}'**
  String changeThing(String what);

  /// No description provided for @recordKind.
  ///
  /// In en, this message translates to:
  /// **'{type, select, foodEntry{Food entry} activity{Activity} exercise{Exercise} workout{Workout} session{Logged workout} other{Body entry}}'**
  String recordKind(String type);

  /// No description provided for @recordKindCount.
  ///
  /// In en, this message translates to:
  /// **'{type, select, foodEntry{{n, plural, one{1 food entry} other{{n} food entries}}} activity{{n, plural, one{1 activity} other{{n} activities}}} exercise{{n, plural, one{1 exercise} other{{n} exercises}}} workout{{n, plural, one{1 workout} other{{n} workouts}}} session{{n, plural, one{1 logged workout} other{{n} logged workouts}}} other{{n, plural, one{1 body entry} other{{n} body entries}}}}'**
  String recordKindCount(String type, int n);

  /// No description provided for @bodyOn.
  ///
  /// In en, this message translates to:
  /// **'Body · {date}'**
  String bodyOn(String date);

  /// No description provided for @effectSets.
  ///
  /// In en, this message translates to:
  /// **'Also deletes {sets} from {workouts} in your history.'**
  String effectSets(String sets, String workouts);

  /// No description provided for @effectWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{It is taken out of 1 saved workout.} other{It is taken out of {n} saved workouts.}}'**
  String effectWorkouts(int n);

  /// No description provided for @fieldTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get fieldTime;

  /// No description provided for @fieldMeal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get fieldMeal;

  /// No description provided for @fieldAmountG.
  ///
  /// In en, this message translates to:
  /// **'Amount (g)'**
  String get fieldAmountG;

  /// No description provided for @fieldEnergyKcal.
  ///
  /// In en, this message translates to:
  /// **'Energy (kcal)'**
  String get fieldEnergyKcal;

  /// No description provided for @fieldProteinG.
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get fieldProteinG;

  /// No description provided for @fieldCarbsG.
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get fieldCarbsG;

  /// No description provided for @fieldFatG.
  ///
  /// In en, this message translates to:
  /// **'Fat (g)'**
  String get fieldFatG;

  /// No description provided for @fieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get fieldNote;

  /// No description provided for @fieldMuscles.
  ///
  /// In en, this message translates to:
  /// **'Muscles'**
  String get fieldMuscles;

  /// No description provided for @fieldStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get fieldStart;

  /// No description provided for @fieldBurnedKcal.
  ///
  /// In en, this message translates to:
  /// **'Burned (kcal)'**
  String get fieldBurnedKcal;

  /// No description provided for @fieldWithUnit.
  ///
  /// In en, this message translates to:
  /// **'{label} ({unit})'**
  String fieldWithUnit(String label, String unit);

  /// No description provided for @commitExercises.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Added 1 exercise} other{Added {n} exercises}}'**
  String commitExercises(int n);

  /// No description provided for @commitWorkout.
  ///
  /// In en, this message translates to:
  /// **'Saved workout {name}'**
  String commitWorkout(String name);

  /// No description provided for @commitSessions.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Saved 1 workout} other{Saved {n} workouts}}'**
  String commitSessions(int n);

  /// No description provided for @commitBody.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Saved 1 body entry} other{Saved {n} body entries}}'**
  String commitBody(int n);

  /// No description provided for @commitTargets.
  ///
  /// In en, this message translates to:
  /// **'Targets updated'**
  String get commitTargets;

  /// No description provided for @commitMeal.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Logged 1 dish {toMeal}} other{Logged {n} dishes {toMeal}}}'**
  String commitMeal(int n, String toMeal);

  /// No description provided for @commitKept.
  ///
  /// In en, this message translates to:
  /// **'{text}, saved {n} for later'**
  String commitKept(String text, int n);

  /// No description provided for @commitChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed {what}'**
  String commitChanged(String what);

  /// No description provided for @commitDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted {what}'**
  String commitDeleted(String what);

  /// No description provided for @mealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealSnack;

  /// No description provided for @mealTabs.
  ///
  /// In en, this message translates to:
  /// **'{meal, select, breakfast{Breakfast} lunch{Lunch} dinner{Dinner} other{Snack}}'**
  String mealTabs(String meal);

  /// No description provided for @toMeal.
  ///
  /// In en, this message translates to:
  /// **'{meal, select, breakfast{to breakfast} lunch{to lunch} dinner{to dinner} other{to snack}}'**
  String toMeal(String meal);

  /// No description provided for @addToMeal.
  ///
  /// In en, this message translates to:
  /// **'{meal, select, breakfast{Add to breakfast} lunch{Add to lunch} dinner{Add to dinner} other{Add to snack}}'**
  String addToMeal(String meal);

  /// No description provided for @addToMealShort.
  ///
  /// In en, this message translates to:
  /// **'{meal, select, breakfast{Add to breakfast} lunch{Add to lunch} dinner{Add to dinner} other{Add to snack}}'**
  String addToMealShort(String meal);

  /// No description provided for @forMeal.
  ///
  /// In en, this message translates to:
  /// **'{meal, select, breakfast{for breakfast} lunch{for lunch} dinner{for dinner} other{for snack}}'**
  String forMeal(String meal);

  /// No description provided for @macroProtein.
  ///
  /// In en, this message translates to:
  /// **'P {grams}'**
  String macroProtein(String grams);

  /// No description provided for @macroCarbs.
  ///
  /// In en, this message translates to:
  /// **'C {grams}'**
  String macroCarbs(String grams);

  /// No description provided for @macroFat.
  ///
  /// In en, this message translates to:
  /// **'F {grams}'**
  String macroFat(String grams);

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @activityInline.
  ///
  /// In en, this message translates to:
  /// **'activity'**
  String get activityInline;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @storedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Stored on this phone only.'**
  String get storedOnPhone;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet.'**
  String get noRequests;

  /// No description provided for @toolRead.
  ///
  /// In en, this message translates to:
  /// **'read'**
  String get toolRead;

  /// No description provided for @toolProposal.
  ///
  /// In en, this message translates to:
  /// **'proposal'**
  String get toolProposal;

  /// No description provided for @toolRequest.
  ///
  /// In en, this message translates to:
  /// **'request'**
  String get toolRequest;

  /// No description provided for @errorTag.
  ///
  /// In en, this message translates to:
  /// **'error'**
  String get errorTag;

  /// No description provided for @tokensUsed.
  ///
  /// In en, this message translates to:
  /// **'{input} tokens in, {output} out'**
  String tokensUsed(String input, String output);

  /// No description provided for @aiActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get aiActivity;

  /// No description provided for @noAi.
  ///
  /// In en, this message translates to:
  /// **'No AI'**
  String get noAi;

  /// No description provided for @noAiHint.
  ///
  /// In en, this message translates to:
  /// **'Everything else works without it'**
  String get noAiHint;

  /// No description provided for @ollamaHint.
  ///
  /// In en, this message translates to:
  /// **'Your own server at home, or ollama.com'**
  String get ollamaHint;

  /// No description provided for @ownKeyHint.
  ///
  /// In en, this message translates to:
  /// **'With your own API key'**
  String get ownKeyHint;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddress;

  /// No description provided for @providerApiKey.
  ///
  /// In en, this message translates to:
  /// **'{provider} API key'**
  String providerApiKey(String provider);

  /// No description provided for @apiKeyOllama.
  ///
  /// In en, this message translates to:
  /// **'API key · only for ollama.com'**
  String get apiKeyOllama;

  /// No description provided for @createKey.
  ///
  /// In en, this message translates to:
  /// **'Create a key →'**
  String get createKey;

  /// No description provided for @aiCostNote.
  ///
  /// In en, this message translates to:
  /// **'You pay {provider} for what you use; a {provider} subscription does not include API use. When you ask something, your question, photos and the data it needs go straight to {provider}. The key stays on this phone and is never part of a backup.'**
  String aiCostNote(String provider);

  /// No description provided for @aiServerNote.
  ///
  /// In en, this message translates to:
  /// **'A plain http address is not encrypted, so only use it in your home network. When you ask something, your question, photos and the data it needs go straight to this server. The key stays on this phone and is never part of a backup.'**
  String get aiServerNote;

  /// No description provided for @testConnect.
  ///
  /// In en, this message translates to:
  /// **'Test & connect'**
  String get testConnect;

  /// No description provided for @chooseAi.
  ///
  /// In en, this message translates to:
  /// **'Choose your AI'**
  String get chooseAi;

  /// No description provided for @chooseAiSub.
  ///
  /// In en, this message translates to:
  /// **'It can log meals from a photo, read files, answer questions and suggest changes.'**
  String get chooseAiSub;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseGallery;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get chooseFile;

  /// No description provided for @askExample1.
  ///
  /// In en, this message translates to:
  /// **'How much protein did I eat on average this week?'**
  String get askExample1;

  /// No description provided for @askExample2.
  ///
  /// In en, this message translates to:
  /// **'Yesterday’s lunch was only half the portion'**
  String get askExample2;

  /// No description provided for @askExample3.
  ///
  /// In en, this message translates to:
  /// **'Which exercise am I stalling on?'**
  String get askExample3;

  /// No description provided for @addPhotoFile.
  ///
  /// In en, this message translates to:
  /// **'Add a photo or file'**
  String get addPhotoFile;

  /// No description provided for @fileKinds.
  ///
  /// In en, this message translates to:
  /// **'PDF, web page, CSV, text or picture'**
  String get fileKinds;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @photoOptional.
  ///
  /// In en, this message translates to:
  /// **'Photo · optional'**
  String get photoOptional;

  /// No description provided for @questionOrChange.
  ///
  /// In en, this message translates to:
  /// **'Question or change'**
  String get questionOrChange;

  /// No description provided for @whatToKnow.
  ///
  /// In en, this message translates to:
  /// **'What do you want to know?'**
  String get whatToKnow;

  /// No description provided for @changesPrepared.
  ///
  /// In en, this message translates to:
  /// **'Changes are only prepared. You review each one before it is saved.'**
  String get changesPrepared;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking …'**
  String get thinking;

  /// No description provided for @preparingProposal.
  ///
  /// In en, this message translates to:
  /// **'Preparing a proposal …'**
  String get preparingProposal;

  /// No description provided for @readingData.
  ///
  /// In en, this message translates to:
  /// **'Reading your data …'**
  String get readingData;

  /// No description provided for @noAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer. Try to ask differently.'**
  String get noAnswer;

  /// No description provided for @providerModel.
  ///
  /// In en, this message translates to:
  /// **'{provider} model'**
  String providerModel(String provider);

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @aiSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Optional. Switch whenever you like; every key is kept until you remove it.'**
  String get aiSettingsSub;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @notSetUp.
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get notSetUp;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @serverAndKey.
  ///
  /// In en, this message translates to:
  /// **'Server & API key'**
  String get serverAndKey;

  /// No description provided for @apiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get apiKey;

  /// No description provided for @savedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get savedOnPhone;

  /// No description provided for @forgetsServer.
  ///
  /// In en, this message translates to:
  /// **'Forgets the server and key'**
  String get forgetsServer;

  /// No description provided for @deletesKey.
  ///
  /// In en, this message translates to:
  /// **'Deletes the key from this phone'**
  String get deletesKey;

  /// No description provided for @keyDeleted.
  ///
  /// In en, this message translates to:
  /// **'The key is deleted from this phone. Your data stays.'**
  String get keyDeleted;

  /// No description provided for @whatAiReads.
  ///
  /// In en, this message translates to:
  /// **'What the AI may read'**
  String get whatAiReads;

  /// No description provided for @allowProposals.
  ///
  /// In en, this message translates to:
  /// **'Allow proposals'**
  String get allowProposals;

  /// No description provided for @allowProposalsSub.
  ///
  /// In en, this message translates to:
  /// **'New entries, changes and deletions. You approve each one.'**
  String get allowProposalsSub;

  /// No description provided for @activityLogSub.
  ///
  /// In en, this message translates to:
  /// **'Every request and what the AI read'**
  String get activityLogSub;

  /// No description provided for @categoryProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile & targets'**
  String get categoryProfile;

  /// No description provided for @categoryTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get categoryTraining;

  /// No description provided for @categoryNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get categoryNutrition;

  /// No description provided for @categoryBody.
  ///
  /// In en, this message translates to:
  /// **'Body & measurements'**
  String get categoryBody;

  /// No description provided for @addFood.
  ///
  /// In en, this message translates to:
  /// **'Add food'**
  String get addFood;

  /// No description provided for @workout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get workout;

  /// No description provided for @workouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get workouts;

  /// No description provided for @workoutInline.
  ///
  /// In en, this message translates to:
  /// **'workout'**
  String get workoutInline;

  /// No description provided for @workoutsInline.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{workout} other{workouts}}'**
  String workoutsInline(int n);

  /// No description provided for @eatenUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit} eaten'**
  String eatenUnit(String unit);

  /// No description provided for @unitLeftOf.
  ///
  /// In en, this message translates to:
  /// **'{unit} left of {total}'**
  String unitLeftOf(String unit, String total);

  /// No description provided for @unitOver.
  ///
  /// In en, this message translates to:
  /// **'{unit} over {total}'**
  String unitOver(String unit, String total);

  /// No description provided for @leftOf.
  ///
  /// In en, this message translates to:
  /// **'left of {total}'**
  String leftOf(String total);

  /// No description provided for @overTotal.
  ///
  /// In en, this message translates to:
  /// **'over {total}'**
  String overTotal(String total);

  /// No description provided for @burnedBalance.
  ///
  /// In en, this message translates to:
  /// **'burned ≈ {burned} · balance {balance}'**
  String burnedBalance(String burned, String balance);

  /// No description provided for @proposalsWaiting.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 proposal waiting} other{{n} proposals waiting}}'**
  String proposalsWaiting(int n);

  /// No description provided for @ai.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get ai;

  /// No description provided for @nothingOnDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged on this day.'**
  String get nothingOnDay;

  /// No description provided for @sinceDate.
  ///
  /// In en, this message translates to:
  /// **'{unit} since {date}'**
  String sinceDate(String unit, String date);

  /// No description provided for @weightNow.
  ///
  /// In en, this message translates to:
  /// **'{weight} now'**
  String weightNow(String weight);

  /// No description provided for @onTarget.
  ///
  /// In en, this message translates to:
  /// **'on target'**
  String get onTarget;

  /// No description provided for @over.
  ///
  /// In en, this message translates to:
  /// **'over'**
  String get over;

  /// No description provided for @under.
  ///
  /// In en, this message translates to:
  /// **'under'**
  String get under;

  /// No description provided for @daysOnTarget.
  ///
  /// In en, this message translates to:
  /// **'days on target'**
  String get daysOnTarget;

  /// No description provided for @avgProtein.
  ///
  /// In en, this message translates to:
  /// **'avg protein'**
  String get avgProtein;

  /// No description provided for @averagePerDay.
  ///
  /// In en, this message translates to:
  /// **'average {unit} per day'**
  String averagePerDay(String unit);

  /// No description provided for @targetValue.
  ///
  /// In en, this message translates to:
  /// **'target {value}'**
  String targetValue(String value);

  /// No description provided for @legendBreakfast.
  ///
  /// In en, this message translates to:
  /// **'breakfast'**
  String get legendBreakfast;

  /// No description provided for @legendLunch.
  ///
  /// In en, this message translates to:
  /// **'lunch'**
  String get legendLunch;

  /// No description provided for @legendDinnerSnacks.
  ///
  /// In en, this message translates to:
  /// **'dinner & snacks'**
  String get legendDinnerSnacks;

  /// No description provided for @unitThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{unit} this week'**
  String unitThisWeek(String unit);

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @noSetsInRange.
  ///
  /// In en, this message translates to:
  /// **'No sets logged in this range.'**
  String get noSetsInRange;

  /// No description provided for @metricLastSession.
  ///
  /// In en, this message translates to:
  /// **'{metric} · last session'**
  String metricLastSession(String metric);

  /// No description provided for @changeInRange.
  ///
  /// In en, this message translates to:
  /// **'{change} in {range}'**
  String changeInRange(String change, String range);

  /// No description provided for @changeOverall.
  ///
  /// In en, this message translates to:
  /// **'{change} overall'**
  String changeOverall(String change);

  /// No description provided for @bestSet.
  ///
  /// In en, this message translates to:
  /// **'Best set'**
  String get bestSet;

  /// No description provided for @maxReps.
  ///
  /// In en, this message translates to:
  /// **'Max reps'**
  String get maxReps;

  /// No description provided for @bestVolumeWorkout.
  ///
  /// In en, this message translates to:
  /// **'Best volume in one workout'**
  String get bestVolumeWorkout;

  /// No description provided for @mostInWorkout.
  ///
  /// In en, this message translates to:
  /// **'Most in one workout'**
  String get mostInWorkout;

  /// No description provided for @repMaxes.
  ///
  /// In en, this message translates to:
  /// **'Rep maxes'**
  String get repMaxes;

  /// No description provided for @repMaxesHint.
  ///
  /// In en, this message translates to:
  /// **'Your heaviest weight for at least this many reps.'**
  String get repMaxesHint;

  /// No description provided for @atLeastReps.
  ///
  /// In en, this message translates to:
  /// **'{n}+ reps'**
  String atLeastReps(int n);

  /// No description provided for @totalsIn.
  ///
  /// In en, this message translates to:
  /// **'Totals · {range}'**
  String totalsIn(String range);

  /// No description provided for @perWeekInline.
  ///
  /// In en, this message translates to:
  /// **'per week'**
  String get perWeekInline;

  /// No description provided for @lastTimeInline.
  ///
  /// In en, this message translates to:
  /// **'last time'**
  String get lastTimeInline;

  /// No description provided for @volumeInline.
  ///
  /// In en, this message translates to:
  /// **'{unit} volume'**
  String volumeInline(String unit);

  /// No description provided for @totalTimeInline.
  ///
  /// In en, this message translates to:
  /// **'total time'**
  String get totalTimeInline;

  /// No description provided for @recordHistory.
  ///
  /// In en, this message translates to:
  /// **'Record history'**
  String get recordHistory;

  /// No description provided for @sessionsInline.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{session} other{sessions}}'**
  String sessionsInline(int n);

  /// No description provided for @personalRecord.
  ///
  /// In en, this message translates to:
  /// **'personal record'**
  String get personalRecord;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @repsUnit.
  ///
  /// In en, this message translates to:
  /// **'reps'**
  String get repsUnit;

  /// No description provided for @repsValue.
  ///
  /// In en, this message translates to:
  /// **'{value} reps'**
  String repsValue(String value);

  /// No description provided for @metricMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get metricMax;

  /// No description provided for @metricVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get metricVolume;

  /// No description provided for @range1w.
  ///
  /// In en, this message translates to:
  /// **'1W'**
  String get range1w;

  /// No description provided for @range1m.
  ///
  /// In en, this message translates to:
  /// **'1M'**
  String get range1m;

  /// No description provided for @range3m.
  ///
  /// In en, this message translates to:
  /// **'3M'**
  String get range3m;

  /// No description provided for @range1y.
  ///
  /// In en, this message translates to:
  /// **'1Y'**
  String get range1y;

  /// No description provided for @editExercise.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise'**
  String get editExercise;

  /// No description provided for @editExerciseArrow.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise →'**
  String get editExerciseArrow;

  /// No description provided for @newExercise.
  ///
  /// In en, this message translates to:
  /// **'New exercise'**
  String get newExercise;

  /// No description provided for @deleteExercise.
  ///
  /// In en, this message translates to:
  /// **'Delete exercise'**
  String get deleteExercise;

  /// No description provided for @exerciseDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'All its logged sets are deleted too.'**
  String get exerciseDeleteNote;

  /// No description provided for @usedIn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Used in 1 workout · changes apply there too} other{Used in {n} workouts · changes apply to all of them}}'**
  String usedIn(int n);

  /// No description provided for @muscleGroups.
  ///
  /// In en, this message translates to:
  /// **'Muscle groups'**
  String get muscleGroups;

  /// No description provided for @muscleHint.
  ///
  /// In en, this message translates to:
  /// **'quads, glutes'**
  String get muscleHint;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @equipmentHint.
  ///
  /// In en, this message translates to:
  /// **'barbell'**
  String get equipmentHint;

  /// No description provided for @trackedAs.
  ///
  /// In en, this message translates to:
  /// **'Tracked as'**
  String get trackedAs;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @trackRepsWeight.
  ///
  /// In en, this message translates to:
  /// **'reps × kg'**
  String get trackRepsWeight;

  /// No description provided for @trackTime.
  ///
  /// In en, this message translates to:
  /// **'time'**
  String get trackTime;

  /// No description provided for @trackDistance.
  ///
  /// In en, this message translates to:
  /// **'distance'**
  String get trackDistance;

  /// No description provided for @catLegs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get catLegs;

  /// No description provided for @catPush.
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get catPush;

  /// No description provided for @catPull.
  ///
  /// In en, this message translates to:
  /// **'Pull'**
  String get catPull;

  /// No description provided for @catCore.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get catCore;

  /// No description provided for @catCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get catCardio;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get addExercise;

  /// No description provided for @swapExercise.
  ///
  /// In en, this message translates to:
  /// **'Swap exercise'**
  String get swapExercise;

  /// No description provided for @noExercisesYetNoAi.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet. Add one to get started.'**
  String get noExercisesYetNoAi;

  /// No description provided for @noExercisesYetLong.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet. Add one, or import a routine under Train → Workouts.'**
  String get noExercisesYetLong;

  /// No description provided for @searchExercises.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get searchExercises;

  /// No description provided for @nutritionLabel.
  ///
  /// In en, this message translates to:
  /// **'Nutrition label'**
  String get nutritionLabel;

  /// No description provided for @whatIAte.
  ///
  /// In en, this message translates to:
  /// **'What I ate'**
  String get whatIAte;

  /// No description provided for @estimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get estimate;

  /// No description provided for @dish.
  ///
  /// In en, this message translates to:
  /// **'Dish'**
  String get dish;

  /// No description provided for @photographLabel.
  ///
  /// In en, this message translates to:
  /// **'Photograph the label'**
  String get photographLabel;

  /// No description provided for @whatDidYouEat.
  ///
  /// In en, this message translates to:
  /// **'What did you eat?'**
  String get whatDidYouEat;

  /// No description provided for @labelSub.
  ///
  /// In en, this message translates to:
  /// **'The AI reads the label and proposes one serving {forMeal}.'**
  String labelSub(String forMeal);

  /// No description provided for @dishSub.
  ///
  /// In en, this message translates to:
  /// **'Describe it, add a photo, or both. The AI estimates each dish and proposes it {forMeal}.'**
  String dishSub(String forMeal);

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @labelNoteHint.
  ///
  /// In en, this message translates to:
  /// **'I had half the pack'**
  String get labelNoteHint;

  /// No description provided for @dishHint.
  ///
  /// In en, this message translates to:
  /// **'2 eggs, toast with butter, a latte'**
  String get dishHint;

  /// No description provided for @photoAdded.
  ///
  /// In en, this message translates to:
  /// **'Photo added'**
  String get photoAdded;

  /// No description provided for @nothingLoggedUntil.
  ///
  /// In en, this message translates to:
  /// **'Nothing is logged until you approve it.'**
  String get nothingLoggedUntil;

  /// No description provided for @lookingUp.
  ///
  /// In en, this message translates to:
  /// **'Looking up {code} …'**
  String lookingUp(String code);

  /// No description provided for @scanSaved.
  ///
  /// In en, this message translates to:
  /// **'saved'**
  String get scanSaved;

  /// No description provided for @scanNotFound.
  ///
  /// In en, this message translates to:
  /// **'not found, enter the values'**
  String get scanNotFound;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanBarcode;

  /// No description provided for @enterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get enterManually;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the barcode. Looked up on Open Food Facts, no account needed.'**
  String get scanHint;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @readWithAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Read this file with AI?'**
  String get readWithAiTitle;

  /// No description provided for @readWithAiBody.
  ///
  /// In en, this message translates to:
  /// **'{file} can’t be read directly. Your AI can turn it into a proposal you review before anything is saved.'**
  String readWithAiBody(String file);

  /// No description provided for @readFile.
  ///
  /// In en, this message translates to:
  /// **'Read file'**
  String get readFile;

  /// No description provided for @importNamed.
  ///
  /// In en, this message translates to:
  /// **'Import {file}'**
  String importNamed(String file);

  /// No description provided for @backupFrom.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date} · {rows}'**
  String backupFrom(String date, String rows);

  /// No description provided for @backupUndated.
  ///
  /// In en, this message translates to:
  /// **'Backup without a date · {rows}'**
  String backupUndated(String rows);

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @replaceEverything.
  ///
  /// In en, this message translates to:
  /// **'Replace everything'**
  String get replaceEverything;

  /// No description provided for @mergeSub.
  ///
  /// In en, this message translates to:
  /// **'Adds what is missing, keeps your current data'**
  String get mergeSub;

  /// No description provided for @replaceSub.
  ///
  /// In en, this message translates to:
  /// **'Deletes the data on this phone first'**
  String get replaceSub;

  /// No description provided for @replaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get replaceTitle;

  /// No description provided for @replaceBody.
  ///
  /// In en, this message translates to:
  /// **'Everything on this phone is replaced by the backup.'**
  String get replaceBody;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @importedRows.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Imported 1 row} other{Imported {n} rows}}'**
  String importedRows(int n);

  /// No description provided for @backupSub.
  ///
  /// In en, this message translates to:
  /// **'Your data lives only on this phone. Export a backup now and then.'**
  String get backupSub;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @saveBackup.
  ///
  /// In en, this message translates to:
  /// **'Save backup file'**
  String get saveBackup;

  /// No description provided for @neverExported.
  ///
  /// In en, this message translates to:
  /// **'Never exported'**
  String get neverExported;

  /// No description provided for @lastExport.
  ///
  /// In en, this message translates to:
  /// **'Last {date}'**
  String lastExport(String date);

  /// No description provided for @shareBackup.
  ///
  /// In en, this message translates to:
  /// **'Share backup'**
  String get shareBackup;

  /// No description provided for @shareBackupSub.
  ///
  /// In en, this message translates to:
  /// **'To Drive, mail, another phone …'**
  String get shareBackupSub;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importTitle;

  /// No description provided for @importVerb.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importVerb;

  /// No description provided for @importFile.
  ///
  /// In en, this message translates to:
  /// **'Import a file'**
  String get importFile;

  /// No description provided for @importFileSub.
  ///
  /// In en, this message translates to:
  /// **'Backup, workout log CSV (Strong, Hevy …), body CSV, workout JSON'**
  String get importFileSub;

  /// No description provided for @importNote.
  ///
  /// In en, this message translates to:
  /// **'PDF, web pages and photos (e.g. a routine from your coach) are read by your AI when it is set up. API keys are never part of a backup.'**
  String get importNote;

  /// No description provided for @andMore.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, other{… and {n} more}}'**
  String andMore(int n);

  /// No description provided for @unknownExercises.
  ///
  /// In en, this message translates to:
  /// **'Unknown exercises are created; known ones are matched by name.'**
  String get unknownExercises;

  /// No description provided for @warnSkippedRows.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 row without date or exercise was skipped.} other{{n} rows without date or exercise were skipped.}}'**
  String warnSkippedRows(int n);

  /// No description provided for @warnPounds.
  ///
  /// In en, this message translates to:
  /// **'Weights in lb were not converted; check the preview.'**
  String get warnPounds;

  /// No description provided for @addTo.
  ///
  /// In en, this message translates to:
  /// **'Add to'**
  String get addTo;

  /// No description provided for @barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// No description provided for @newEntry.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get newEntry;

  /// No description provided for @searchSaved.
  ///
  /// In en, this message translates to:
  /// **'Search saved'**
  String get searchSaved;

  /// No description provided for @savedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet. Switch on “Save for later” on an entry to find it here next time.'**
  String get savedEmptyHint;

  /// No description provided for @savedNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No match in Saved. Add it as a new entry or scan the barcode.'**
  String get savedNoMatch;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @burnedLine.
  ///
  /// In en, this message translates to:
  /// **'Burned ≈ {total} · {parts}'**
  String burnedLine(String total, String parts);

  /// No description provided for @burnedWorkouts.
  ///
  /// In en, this message translates to:
  /// **'workouts {energy}'**
  String burnedWorkouts(String energy);

  /// No description provided for @burnedActivities.
  ///
  /// In en, this message translates to:
  /// **'activities {energy}'**
  String burnedActivities(String energy);

  /// No description provided for @burnedBase.
  ///
  /// In en, this message translates to:
  /// **'BMR + everyday'**
  String get burnedBase;

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'nothing yet'**
  String get nothingYet;

  /// No description provided for @entriesKeepValues.
  ///
  /// In en, this message translates to:
  /// **'Logged entries keep their values.'**
  String get entriesKeepValues;

  /// No description provided for @savedItem.
  ///
  /// In en, this message translates to:
  /// **'Saved item'**
  String get savedItem;

  /// No description provided for @newSavedItem.
  ///
  /// In en, this message translates to:
  /// **'New saved item'**
  String get newSavedItem;

  /// No description provided for @deleteSavedItem.
  ///
  /// In en, this message translates to:
  /// **'Delete saved item'**
  String get deleteSavedItem;

  /// No description provided for @entryNameHint.
  ///
  /// In en, this message translates to:
  /// **'Pasta at Luca’s'**
  String get entryNameHint;

  /// No description provided for @amountOptional.
  ///
  /// In en, this message translates to:
  /// **'Amount · optional'**
  String get amountOptional;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'What was in it'**
  String get noteHint;

  /// No description provided for @saveForLaterSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps a copy in Saved, so you can log it again.'**
  String get saveForLaterSub;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @entryStandsAlone.
  ///
  /// In en, this message translates to:
  /// **'Every entry stands alone: changing it later never touches Saved.'**
  String get entryStandsAlone;

  /// No description provided for @changeServings.
  ///
  /// In en, this message translates to:
  /// **'Change servings'**
  String get changeServings;

  /// No description provided for @changeGrams.
  ///
  /// In en, this message translates to:
  /// **'Change grams'**
  String get changeGrams;

  /// No description provided for @moveToMeal.
  ///
  /// In en, this message translates to:
  /// **'Move to another meal'**
  String get moveToMeal;

  /// No description provided for @servings.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get servings;

  /// No description provided for @servingsUnit.
  ///
  /// In en, this message translates to:
  /// **'servings'**
  String get servingsUnit;

  /// No description provided for @grams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get grams;

  /// No description provided for @moveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get moveTo;

  /// No description provided for @savedForLater.
  ///
  /// In en, this message translates to:
  /// **'Saved {name} for later'**
  String savedForLater(String name);

  /// No description provided for @measureWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get measureWaist;

  /// No description provided for @measureChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get measureChest;

  /// No description provided for @measureArm.
  ///
  /// In en, this message translates to:
  /// **'Arm'**
  String get measureArm;

  /// No description provided for @measureHips.
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get measureHips;

  /// No description provided for @measureInline.
  ///
  /// In en, this message translates to:
  /// **'{measure, select, weight{weight} waist{waist} chest{chest} arm{arm} other{hips}}'**
  String measureInline(String measure);

  /// No description provided for @logMeasure.
  ///
  /// In en, this message translates to:
  /// **'{measure, select, weight{Log weight} waist{Log waist} chest{Log chest} arm{Log arm} other{Log hips}}'**
  String logMeasure(String measure);

  /// No description provided for @measureToday.
  ///
  /// In en, this message translates to:
  /// **'{measure} today'**
  String measureToday(String measure);

  /// No description provided for @log.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get log;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'latest'**
  String get latest;

  /// No description provided for @changeInDays.
  ///
  /// In en, this message translates to:
  /// **'{change} in {n}d'**
  String changeInDays(String change, int n);

  /// No description provided for @twoEntriesNeeded.
  ///
  /// In en, this message translates to:
  /// **'Log at least two entries to see a trend.'**
  String get twoEntriesNeeded;

  /// No description provided for @sevenDayAverage.
  ///
  /// In en, this message translates to:
  /// **'7-day average'**
  String get sevenDayAverage;

  /// No description provided for @weighIns.
  ///
  /// In en, this message translates to:
  /// **'weigh-ins'**
  String get weighIns;

  /// No description provided for @entries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get entries;

  /// No description provided for @entryOf.
  ///
  /// In en, this message translates to:
  /// **'entry of {date}'**
  String entryOf(String date);

  /// No description provided for @sourceInline.
  ///
  /// In en, this message translates to:
  /// **'{source, select, ai{from AI} claude{from AI} import{imported} other{from {source}}}'**
  String sourceInline(String source);

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @trendsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Log some workouts to see trends.'**
  String get trendsEmpty;

  /// No description provided for @ofTotal.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String ofTotal(String total);

  /// No description provided for @gotStronger.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{exercise got stronger} other{exercises got stronger}}'**
  String gotStronger(int n);

  /// No description provided for @bestOn.
  ///
  /// In en, this message translates to:
  /// **'best · {date}'**
  String bestOn(String date);

  /// No description provided for @noChange.
  ///
  /// In en, this message translates to:
  /// **'no change'**
  String get noChange;

  /// No description provided for @recordsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet. A set that beats every earlier one is a PR.'**
  String get recordsEmpty;

  /// No description provided for @recordsUnit.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{record} other{records}}'**
  String recordsUnit(int n);

  /// No description provided for @personalRecordsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 record} other{{n} records}}'**
  String personalRecordsCount(int n);

  /// No description provided for @lastExercise.
  ///
  /// In en, this message translates to:
  /// **'last: {name}'**
  String lastExercise(String name);

  /// No description provided for @sinceDay.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String sinceDay(String date);

  /// No description provided for @averageBalance.
  ///
  /// In en, this message translates to:
  /// **'average daily balance · 4 weeks'**
  String get averageBalance;

  /// No description provided for @perWeekApprox.
  ///
  /// In en, this message translates to:
  /// **'≈ {weight} / week'**
  String perWeekApprox(String weight);

  /// No description provided for @eaten.
  ///
  /// In en, this message translates to:
  /// **'eaten'**
  String get eaten;

  /// No description provided for @burnedEstimate.
  ///
  /// In en, this message translates to:
  /// **'burned (estimate)'**
  String get burnedEstimate;

  /// No description provided for @avgEaten.
  ///
  /// In en, this message translates to:
  /// **'avg eaten'**
  String get avgEaten;

  /// No description provided for @avgBurned.
  ///
  /// In en, this message translates to:
  /// **'avg burned'**
  String get avgBurned;

  /// No description provided for @daysLogged.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{day logged} other{days logged}}'**
  String daysLogged(int n);

  /// No description provided for @burnedExplained.
  ///
  /// In en, this message translates to:
  /// **'Burned = BMR × activity + workouts + logged activities. An estimate, not a measurement.'**
  String get burnedExplained;

  /// No description provided for @enterValues.
  ///
  /// In en, this message translates to:
  /// **'Enter values'**
  String get enterValues;

  /// No description provided for @addedToToday.
  ///
  /// In en, this message translates to:
  /// **'Added to today'**
  String get addedToToday;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @savedListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet. Switch on “Save for later” when you log something, or add it with ＋ New.'**
  String get savedListEmpty;

  /// No description provided for @newRecordToast.
  ///
  /// In en, this message translates to:
  /// **'New personal record · {exercise}'**
  String newRecordToast(String exercise);

  /// No description provided for @finishWorkoutQ.
  ///
  /// In en, this message translates to:
  /// **'Finish workout?'**
  String get finishWorkoutQ;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @discardWorkout.
  ///
  /// In en, this message translates to:
  /// **'Discard workout'**
  String get discardWorkout;

  /// No description provided for @discardWorkoutQ.
  ///
  /// In en, this message translates to:
  /// **'Discard this workout?'**
  String get discardWorkoutQ;

  /// No description provided for @allSetsDeleted.
  ///
  /// In en, this message translates to:
  /// **'All logged sets are deleted.'**
  String get allSetsDeleted;

  /// No description provided for @addAnExercise.
  ///
  /// In en, this message translates to:
  /// **'Add an exercise'**
  String get addAnExercise;

  /// No description provided for @logSet.
  ///
  /// In en, this message translates to:
  /// **'Log set {number}'**
  String logSet(String number);

  /// No description provided for @emptyWorkout.
  ///
  /// In en, this message translates to:
  /// **'Empty workout. Add the exercises as you go.'**
  String get emptyWorkout;

  /// No description provided for @positionOf.
  ///
  /// In en, this message translates to:
  /// **'{position} of {total}'**
  String positionOf(String position, String total);

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time  {sets}'**
  String lastTime(String sets);

  /// No description provided for @setNumber.
  ///
  /// In en, this message translates to:
  /// **'Set {number}'**
  String setNumber(String number);

  /// No description provided for @setNumberInline.
  ///
  /// In en, this message translates to:
  /// **'set {number}'**
  String setNumberInline(String number);

  /// No description provided for @prTag.
  ///
  /// In en, this message translates to:
  /// **'PR'**
  String get prTag;

  /// No description provided for @prCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, other{{n} PR}}'**
  String prCount(int n);

  /// No description provided for @prsInline.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{PR} other{PRs}}'**
  String prsInline(int n);

  /// No description provided for @minSec.
  ///
  /// In en, this message translates to:
  /// **'min:sec'**
  String get minSec;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get seconds;

  /// No description provided for @secUnit.
  ///
  /// In en, this message translates to:
  /// **'sec'**
  String get secUnit;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @timeOptional.
  ///
  /// In en, this message translates to:
  /// **'time · optional'**
  String get timeOptional;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @setsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {target} sets'**
  String setsProgress(String done, String target);

  /// No description provided for @deleteLoggedWorkout.
  ///
  /// In en, this message translates to:
  /// **'Delete logged workout'**
  String get deleteLoggedWorkout;

  /// No description provided for @itsSetsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Its logged sets are deleted too.'**
  String get itsSetsDeleted;

  /// No description provided for @workoutDone.
  ///
  /// In en, this message translates to:
  /// **'Workout done'**
  String get workoutDone;

  /// No description provided for @setsInline.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{set} other{sets}}'**
  String setsInline(int n);

  /// No description provided for @unitVolume.
  ///
  /// In en, this message translates to:
  /// **'{unit} volume'**
  String unitVolume(String unit);

  /// No description provided for @burnedByYou.
  ///
  /// In en, this message translates to:
  /// **'Burned · set by you'**
  String get burnedByYou;

  /// No description provided for @burnedFromSets.
  ///
  /// In en, this message translates to:
  /// **'Burned · estimated from your sets'**
  String get burnedFromSets;

  /// No description provided for @burned.
  ///
  /// In en, this message translates to:
  /// **'Burned'**
  String get burned;

  /// No description provided for @noSetsLogged.
  ///
  /// In en, this message translates to:
  /// **'No sets logged.'**
  String get noSetsLogged;

  /// No description provided for @editNotes.
  ///
  /// In en, this message translates to:
  /// **'Edit notes'**
  String get editNotes;

  /// No description provided for @reestimate.
  ///
  /// In en, this message translates to:
  /// **'Re-estimate burned energy'**
  String get reestimate;

  /// No description provided for @activitySub.
  ///
  /// In en, this message translates to:
  /// **'Burned outside logged workouts, e.g. a long walk or a bike ride.'**
  String get activitySub;

  /// No description provided for @what.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get what;

  /// No description provided for @activityHint.
  ///
  /// In en, this message translates to:
  /// **'Walk 45 min'**
  String get activityHint;

  /// No description provided for @addActivity.
  ///
  /// In en, this message translates to:
  /// **'Add activity'**
  String get addActivity;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @runningNow.
  ///
  /// In en, this message translates to:
  /// **'Running now'**
  String get runningNow;

  /// No description provided for @setsLogged.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 set logged} other{{n} sets logged}}'**
  String setsLogged(int n);

  /// No description provided for @readyToStart.
  ///
  /// In en, this message translates to:
  /// **'Ready to start'**
  String get readyToStart;

  /// No description provided for @lastWorkoutWhen.
  ///
  /// In en, this message translates to:
  /// **'Last workout · {when}'**
  String lastWorkoutWhen(String when);

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @moreWorkouts.
  ///
  /// In en, this message translates to:
  /// **'More workouts'**
  String get moreWorkouts;

  /// No description provided for @noWorkoutsYetNoAi.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet. Create one to get started.'**
  String get noWorkoutsYetNoAi;

  /// No description provided for @noWorkoutsYet.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet. Create one, import a routine or ask the AI.'**
  String get noWorkoutsYet;

  /// No description provided for @newTarget.
  ///
  /// In en, this message translates to:
  /// **'New target  {target}'**
  String newTarget(String target);

  /// No description provided for @checkTraining.
  ///
  /// In en, this message translates to:
  /// **'Check progress'**
  String get checkTraining;

  /// No description provided for @checkTrainingRequest.
  ///
  /// In en, this message translates to:
  /// **'Check my training and calorie targets and suggest what should change'**
  String get checkTrainingRequest;

  /// No description provided for @checkTrainingTooEarly.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet. Log an exercise in at least {n} workouts first.'**
  String checkTrainingTooEarly(int n);

  /// No description provided for @autoCheckTraining.
  ///
  /// In en, this message translates to:
  /// **'Check training automatically'**
  String get autoCheckTraining;

  /// No description provided for @autoCheckTrainingSub.
  ///
  /// In en, this message translates to:
  /// **'After a workout, at most every {days} days: exercises and calorie targets. Uses your API key. You approve every suggestion.'**
  String autoCheckTrainingSub(int days);

  /// No description provided for @startEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start empty'**
  String get startEmpty;

  /// No description provided for @importRoutine.
  ///
  /// In en, this message translates to:
  /// **'Import routine'**
  String get importRoutine;

  /// No description provided for @whatShouldWorkoutDo.
  ///
  /// In en, this message translates to:
  /// **'What should the workout do?'**
  String get whatShouldWorkoutDo;

  /// No description provided for @workoutRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Upper body, dumbbells only, 5 exercises'**
  String get workoutRequestHint;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet. Start a workout or add an activity.'**
  String get historyEmpty;

  /// No description provided for @sameAsBefore.
  ///
  /// In en, this message translates to:
  /// **'same as the week before'**
  String get sameAsBefore;

  /// No description provided for @vsWeekBefore.
  ///
  /// In en, this message translates to:
  /// **'{diff} vs. week before'**
  String vsWeekBefore(String diff);

  /// No description provided for @nothingInWeek.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged in this week.'**
  String get nothingInWeek;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @weekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String weekOf(String date);

  /// No description provided for @aDay.
  ///
  /// In en, this message translates to:
  /// **'{energy} a day'**
  String aDay(String energy);

  /// No description provided for @noExercisesYet.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet'**
  String get noExercisesYet;

  /// No description provided for @metricSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get metricSets;

  /// No description provided for @discardChangesQ.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesQ;

  /// No description provided for @editsNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your edits to this workout are not saved.'**
  String get editsNotSaved;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @newWorkout.
  ///
  /// In en, this message translates to:
  /// **'New workout'**
  String get newWorkout;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @deleteWorkout.
  ///
  /// In en, this message translates to:
  /// **'Delete workout'**
  String get deleteWorkout;

  /// No description provided for @nameWorkout.
  ///
  /// In en, this message translates to:
  /// **'Name this workout'**
  String get nameWorkout;

  /// No description provided for @workoutNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Warm-up, cues, focus …'**
  String get workoutNotesHint;

  /// No description provided for @editorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add exercises from your library. Drag ⋮⋮ to reorder.'**
  String get editorEmpty;

  /// No description provided for @copyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String copyName(String name);

  /// No description provided for @savedCopy.
  ///
  /// In en, this message translates to:
  /// **'Saved a copy of {name}'**
  String savedCopy(String name);

  /// No description provided for @workoutsStay.
  ///
  /// In en, this message translates to:
  /// **'Logged workouts stay in your history.'**
  String get workoutsStay;

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'Duration in seconds'**
  String get durationSeconds;

  /// No description provided for @removeFromWorkout.
  ///
  /// In en, this message translates to:
  /// **'Remove from workout'**
  String get removeFromWorkout;

  /// No description provided for @swap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get swap;

  /// No description provided for @unitOptional.
  ///
  /// In en, this message translates to:
  /// **'{unit} · optional'**
  String unitOptional(String unit);

  /// No description provided for @tapNumber.
  ///
  /// In en, this message translates to:
  /// **'Tap a number to type it.'**
  String get tapNumber;

  /// No description provided for @notifChannel.
  ///
  /// In en, this message translates to:
  /// **'AI proposals'**
  String get notifChannel;

  /// No description provided for @notifChannelSub.
  ///
  /// In en, this message translates to:
  /// **'Suggestions from the AI that wait for your approval'**
  String get notifChannelSub;

  /// No description provided for @notifTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for review: {title}'**
  String notifTitle(String title);

  /// No description provided for @notifBody.
  ///
  /// In en, this message translates to:
  /// **'{summary} · tap to review'**
  String notifBody(String summary);

  /// No description provided for @errNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your network and try again.'**
  String get errNoConnection;

  /// No description provided for @errInvalidData.
  ///
  /// In en, this message translates to:
  /// **'The data is invalid or incomplete.'**
  String get errInvalidData;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {detail}'**
  String errUnknown(String detail);

  /// No description provided for @errServerUrlMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the address of your Ollama server.'**
  String get errServerUrlMissing;

  /// No description provided for @errServerUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'That does not look like a server address.'**
  String get errServerUrlInvalid;

  /// No description provided for @errKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'Paste your {provider} API key.'**
  String errKeyMissing(String provider);

  /// No description provided for @errKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'That does not look like an API key. Copy it again.'**
  String get errKeyInvalid;

  /// No description provided for @errProviderNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'{provider} is not set up yet.'**
  String errProviderNotSetUp(String provider);

  /// No description provided for @errNoAi.
  ///
  /// In en, this message translates to:
  /// **'No AI is set up. Choose one in Me → AI assistant.'**
  String get errNoAi;

  /// No description provided for @errKeyLost.
  ///
  /// In en, this message translates to:
  /// **'The {provider} API key is missing. Enter it again in Me → AI assistant.'**
  String errKeyLost(String provider);

  /// No description provided for @errTooManySteps.
  ///
  /// In en, this message translates to:
  /// **'Stopped: the AI needed too many steps. Try a smaller request.'**
  String get errTooManySteps;

  /// No description provided for @errUnrealistic.
  ///
  /// In en, this message translates to:
  /// **'Please enter a realistic value.'**
  String get errUnrealistic;

  /// No description provided for @errValueMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one value.'**
  String get errValueMissing;

  /// No description provided for @errExerciseName.
  ///
  /// In en, this message translates to:
  /// **'An exercise needs a name.'**
  String get errExerciseName;

  /// No description provided for @errExerciseExists.
  ///
  /// In en, this message translates to:
  /// **'There already is an exercise called “{name}”.'**
  String errExerciseExists(String name);

  /// No description provided for @errNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give it a name.'**
  String get errNameMissing;

  /// No description provided for @errNegative.
  ///
  /// In en, this message translates to:
  /// **'Values can not be negative.'**
  String get errNegative;

  /// No description provided for @errGrams.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above 0 g.'**
  String get errGrams;

  /// No description provided for @errKcalTarget.
  ///
  /// In en, this message translates to:
  /// **'The kcal target must be {min} – {max}.'**
  String errKcalTarget(String min, String max);

  /// No description provided for @errProteinTarget.
  ///
  /// In en, this message translates to:
  /// **'The protein target must be 0 – 500 g.'**
  String get errProteinTarget;

  /// No description provided for @errBurnedMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the kcal burned.'**
  String get errBurnedMissing;

  /// No description provided for @errWorkoutName.
  ///
  /// In en, this message translates to:
  /// **'A workout needs a name.'**
  String get errWorkoutName;

  /// No description provided for @errNothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Nothing selected.'**
  String get errNothingSelected;

  /// No description provided for @errRecordGone.
  ///
  /// In en, this message translates to:
  /// **'{name} no longer exists. Leave it out or reject this.'**
  String errRecordGone(String name);

  /// No description provided for @errRecordChanged.
  ///
  /// In en, this message translates to:
  /// **'{name} has changed since this was proposed. Leave it out or ask again.'**
  String errRecordChanged(String name);

  /// No description provided for @errNoValueLeft.
  ///
  /// In en, this message translates to:
  /// **'No value would be left. Delete the entry instead.'**
  String get errNoValueLeft;

  /// No description provided for @errCsvEmpty.
  ///
  /// In en, this message translates to:
  /// **'The CSV file has no data rows.'**
  String get errCsvEmpty;

  /// No description provided for @errCsvNoBody.
  ///
  /// In en, this message translates to:
  /// **'No dated weight or measurement values found.'**
  String get errCsvNoBody;

  /// No description provided for @errCsvNoWorkouts.
  ///
  /// In en, this message translates to:
  /// **'No workouts found. The file needs a date and an exercise column.'**
  String get errCsvNoWorkouts;

  /// No description provided for @errJsonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown JSON structure.'**
  String get errJsonUnknown;

  /// No description provided for @errJsonInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not valid JSON.'**
  String get errJsonInvalid;

  /// No description provided for @errImportFormat.
  ///
  /// In en, this message translates to:
  /// **'This file format is not supported for direct import.'**
  String get errImportFormat;

  /// No description provided for @errNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This is not a HealthTracker backup.'**
  String get errNotBackup;

  /// No description provided for @errBackupNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Update the app first.'**
  String get errBackupNewer;

  /// No description provided for @errFileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read.'**
  String get errFileUnreadable;

  /// No description provided for @errFileNamedUnreadable.
  ///
  /// In en, this message translates to:
  /// **'{file} could not be read.'**
  String errFileNamedUnreadable(String file);

  /// No description provided for @errPdfTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This PDF is too large (30 MB at most).'**
  String get errPdfTooLarge;

  /// No description provided for @errFileFormat.
  ///
  /// In en, this message translates to:
  /// **'{file} is not a format the AI can read. Use a PDF, photo, web page or text file.'**
  String errFileFormat(String file);

  /// No description provided for @errFileEmpty.
  ///
  /// In en, this message translates to:
  /// **'{file} is empty.'**
  String errFileEmpty(String file);

  /// No description provided for @errFileTooLong.
  ///
  /// In en, this message translates to:
  /// **'{file} is too long for the AI.'**
  String errFileTooLong(String file);

  /// No description provided for @errCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get errCancelled;

  /// No description provided for @errAnswerUnreadable.
  ///
  /// In en, this message translates to:
  /// **'{provider} sent an answer the app can’t read. Check the server address.'**
  String errAnswerUnreadable(String provider);

  /// No description provided for @errAnswerUnusable.
  ///
  /// In en, this message translates to:
  /// **'{provider} sent an unusable answer. Try again.'**
  String errAnswerUnusable(String provider);

  /// No description provided for @errDeclined.
  ///
  /// In en, this message translates to:
  /// **'{provider} declined this request.'**
  String errDeclined(String provider);

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'{provider} took too long to answer. Try again.'**
  String errTimeout(String provider);

  /// No description provided for @errUnreachable.
  ///
  /// In en, this message translates to:
  /// **'{provider} is not reachable. Check your connection.'**
  String errUnreachable(String provider);

  /// No description provided for @errNoCredit.
  ///
  /// In en, this message translates to:
  /// **'Your {provider} account has no credit left. Top it up on their website.'**
  String errNoCredit(String provider);

  /// No description provided for @errKeyRejected.
  ///
  /// In en, this message translates to:
  /// **'{provider} did not accept the API key.'**
  String errKeyRejected(String provider);

  /// No description provided for @errKeyForbidden.
  ///
  /// In en, this message translates to:
  /// **'This API key is not allowed to do that. {detail}'**
  String errKeyForbidden(String detail);

  /// No description provided for @errModelUnknown.
  ///
  /// In en, this message translates to:
  /// **'{provider} does not know this model or address. {detail}'**
  String errModelUnknown(String provider, String detail);

  /// No description provided for @errFileTooLargeFor.
  ///
  /// In en, this message translates to:
  /// **'The file is too large for {provider}.'**
  String errFileTooLargeFor(String provider);

  /// No description provided for @errRateLimited.
  ///
  /// In en, this message translates to:
  /// **'{provider} is limiting requests right now. Wait a moment and try again.'**
  String errRateLimited(String provider);

  /// No description provided for @errProviderDown.
  ///
  /// In en, this message translates to:
  /// **'{provider} is having problems right now. Try again later.'**
  String errProviderDown(String provider);

  /// No description provided for @errRefused.
  ///
  /// In en, this message translates to:
  /// **'{provider} refused the request. {detail}'**
  String errRefused(String provider, String detail);

  /// No description provided for @errCutOff.
  ///
  /// In en, this message translates to:
  /// **'The answer was too long and got cut off. Try a smaller request.'**
  String get errCutOff;

  /// No description provided for @errOllamaNoModels.
  ///
  /// In en, this message translates to:
  /// **'No models on this server yet. Install one with \"ollama pull\" first.'**
  String get errOllamaNoModels;

  /// No description provided for @errOllamaPdf.
  ///
  /// In en, this message translates to:
  /// **'Ollama can’t read PDFs. Use photos of the pages, or switch to another AI for this.'**
  String get errOllamaPdf;

  /// No description provided for @errModelNoVision.
  ///
  /// In en, this message translates to:
  /// **'{model} can’t see photos. Pick a vision model in Me → AI assistant.'**
  String errModelNoVision(String model);

  /// No description provided for @dictate.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get dictate;

  /// No description provided for @stopDictation.
  ///
  /// In en, this message translates to:
  /// **'Stop dictation'**
  String get stopDictation;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening …'**
  String get listening;

  /// No description provided for @dictationNote.
  ///
  /// In en, this message translates to:
  /// **'The microphone uses the speech recognition of your phone. Depending on the phone, what you say is sent to its provider, usually Google. The AI only gets the text you send.'**
  String get dictationNote;

  /// No description provided for @errMicDenied.
  ///
  /// In en, this message translates to:
  /// **'HealthTracker may not use the microphone. Allow it in the Android settings of the app.'**
  String get errMicDenied;

  /// No description provided for @errSpeechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This phone has no speech recognition.'**
  String get errSpeechUnavailable;

  /// No description provided for @errSpeechLanguage.
  ///
  /// In en, this message translates to:
  /// **'The speech recognition of this phone doesn’t know this language: {language}. You can add it in the Android settings for voice input.'**
  String errSpeechLanguage(String language);

  /// No description provided for @errSpeechOffline.
  ///
  /// In en, this message translates to:
  /// **'The speech recognition has no connection right now.'**
  String get errSpeechOffline;

  /// No description provided for @errSpeechFailed.
  ///
  /// In en, this message translates to:
  /// **'Dictation didn’t work. Please try again.'**
  String get errSpeechFailed;

  /// No description provided for @errOffUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts is not reachable right now.'**
  String get errOffUnreachable;

  /// No description provided for @removeThing.
  ///
  /// In en, this message translates to:
  /// **'Remove {what}'**
  String removeThing(String what);

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'HealthTracker'**
  String get appName;

  /// No description provided for @languageName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// No description provided for @openFoodFacts.
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts'**
  String get openFoodFacts;

  /// No description provided for @serverAddressHint.
  ///
  /// In en, this message translates to:
  /// **'192.168.1.20:11434'**
  String get serverAddressHint;

  /// No description provided for @unitG.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get unitG;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitLb.
  ///
  /// In en, this message translates to:
  /// **'lb'**
  String get unitLb;

  /// No description provided for @unitKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get unitKm;

  /// No description provided for @unitCm.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get unitCm;

  /// No description provided for @unitIn.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get unitIn;

  /// No description provided for @unitKcal.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get unitKcal;

  /// No description provided for @unitKj.
  ///
  /// In en, this message translates to:
  /// **'kJ'**
  String get unitKj;

  /// No description provided for @valueWithUnit.
  ///
  /// In en, this message translates to:
  /// **'{value} {unit}'**
  String valueWithUnit(String value, String unit);

  /// No description provided for @gramsValue.
  ///
  /// In en, this message translates to:
  /// **'{value} g'**
  String gramsValue(String value);

  /// No description provided for @kgValue.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String kgValue(String value);

  /// No description provided for @cmValue.
  ///
  /// In en, this message translates to:
  /// **'{value} cm'**
  String cmValue(String value);

  /// No description provided for @kmValue.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String kmValue(String value);

  /// No description provided for @secondsValue.
  ///
  /// In en, this message translates to:
  /// **'{value} s'**
  String secondsValue(String value);

  /// No description provided for @kilobytesValue.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String kilobytesValue(String value);

  /// No description provided for @gramsOfGoal.
  ///
  /// In en, this message translates to:
  /// **'{value} / {goal} g'**
  String gramsOfGoal(String value, String goal);

  /// No description provided for @errFieldEmpty.
  ///
  /// In en, this message translates to:
  /// **'“{field}” must not be empty.'**
  String errFieldEmpty(String field);

  /// No description provided for @errFieldMissing.
  ///
  /// In en, this message translates to:
  /// **'“{field}” is missing.'**
  String errFieldMissing(String field);

  /// No description provided for @errFieldNumber.
  ///
  /// In en, this message translates to:
  /// **'“{field}” must be a number.'**
  String errFieldNumber(String field);

  /// No description provided for @errFieldRange.
  ///
  /// In en, this message translates to:
  /// **'“{field}” is out of range.'**
  String errFieldRange(String field);

  /// No description provided for @errFieldOneOf.
  ///
  /// In en, this message translates to:
  /// **'“{field}” must be one of: {allowed}.'**
  String errFieldOneOf(String field, String allowed);

  /// No description provided for @errFieldList.
  ///
  /// In en, this message translates to:
  /// **'“{field}” must be a list of entries.'**
  String errFieldList(String field);

  /// No description provided for @errFieldDate.
  ///
  /// In en, this message translates to:
  /// **'“{value}” is not a valid date. Use the form 2026-12-31.'**
  String errFieldDate(String value);

  /// No description provided for @errFieldTime.
  ///
  /// In en, this message translates to:
  /// **'“{field}” must be a time like 18:30.'**
  String errFieldTime(String field);

  /// No description provided for @errFieldFixed.
  ///
  /// In en, this message translates to:
  /// **'“{field}” can’t be changed here.'**
  String errFieldFixed(String field);

  /// No description provided for @errDishKcal.
  ///
  /// In en, this message translates to:
  /// **'“{field}” is missing. Give the total kcal, or kcal per 100 g together with the grams.'**
  String errDishKcal(String field);

  /// No description provided for @errExerciseSets.
  ///
  /// In en, this message translates to:
  /// **'Every exercise needs at least one set.'**
  String get errExerciseSets;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// No description provided for @planWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get planWeekdays;

  /// No description provided for @planInterval.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get planInterval;

  /// No description provided for @planOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get planOrder;

  /// No description provided for @planInOrder.
  ///
  /// In en, this message translates to:
  /// **'In order'**
  String get planInOrder;

  /// No description provided for @everyDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Every day} other{Every {n} days}}'**
  String everyDays(int n);

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{day} other{days}}'**
  String daysUnit(int n);

  /// No description provided for @planOffHint.
  ///
  /// In en, this message translates to:
  /// **'Not planned. Start it whenever you like.'**
  String get planOffHint;

  /// No description provided for @planWeekdaysHint.
  ///
  /// In en, this message translates to:
  /// **'Suggested on these days, every week.'**
  String get planWeekdaysHint;

  /// No description provided for @planIntervalHint.
  ///
  /// In en, this message translates to:
  /// **'Counted from the first day, also after a missed one.'**
  String get planIntervalHint;

  /// No description provided for @planOrderHint.
  ///
  /// In en, this message translates to:
  /// **'One entry per day, then it starts over. It waits at a missed workout, so the order always stays the same. Tap an entry to make it the next one.'**
  String get planOrderHint;

  /// No description provided for @planFirstDay.
  ///
  /// In en, this message translates to:
  /// **'First day'**
  String get planFirstDay;

  /// No description provided for @planNextOn.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String planNextOn(String name);

  /// No description provided for @restDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get restDay;

  /// No description provided for @addWorkout.
  ///
  /// In en, this message translates to:
  /// **'Add workout'**
  String get addWorkout;

  /// No description provided for @addRestDay.
  ///
  /// In en, this message translates to:
  /// **'Add rest day'**
  String get addRestDay;

  /// No description provided for @plannedToday.
  ///
  /// In en, this message translates to:
  /// **'Planned for today'**
  String get plannedToday;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @nextPlannedOn.
  ///
  /// In en, this message translates to:
  /// **'Next planned · {day}'**
  String nextPlannedOn(String day);

  /// No description provided for @missedOn.
  ///
  /// In en, this message translates to:
  /// **'Missed · {day}'**
  String missedOn(String day);

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @skippedNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} skipped'**
  String skippedNamed(String name);

  /// No description provided for @movedNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to {day}'**
  String movedNamed(String name, String day);

  /// No description provided for @moveNamedTo.
  ///
  /// In en, this message translates to:
  /// **'Move {name} to'**
  String moveNamedTo(String name);

  /// No description provided for @planOf.
  ///
  /// In en, this message translates to:
  /// **'Plan: {name}'**
  String planOf(String name);

  /// No description provided for @plansCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 plan} other{{n} plans}}'**
  String plansCount(int n);

  /// No description provided for @planFrom.
  ///
  /// In en, this message translates to:
  /// **'from {day}'**
  String planFrom(String day);

  /// No description provided for @planReplaces.
  ///
  /// In en, this message translates to:
  /// **'Replaces the own plan of {names}.'**
  String planReplaces(String names);

  /// No description provided for @commitPlans.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Plan updated} other{{n} plans updated}}'**
  String commitPlans(int n);

  /// No description provided for @errPlanNoDay.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day.'**
  String get errPlanNoDay;

  /// No description provided for @errPlanNoWorkout.
  ///
  /// In en, this message translates to:
  /// **'The order needs at least one workout.'**
  String get errPlanNoWorkout;

  /// No description provided for @errPlanWorkoutUnknown.
  ///
  /// In en, this message translates to:
  /// **'There is no workout called {name}. If it waits for your approval, approve it first.'**
  String errPlanWorkoutUnknown(String name);

  /// No description provided for @notifMissedChannel.
  ///
  /// In en, this message translates to:
  /// **'Missed workouts'**
  String get notifMissedChannel;

  /// No description provided for @notifMissedChannelSub.
  ///
  /// In en, this message translates to:
  /// **'The morning after a planned workout you did not do'**
  String get notifMissedChannelSub;

  /// No description provided for @notifMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'Missed yesterday: {names}'**
  String notifMissedTitle(String names);

  /// No description provided for @notifMissedBody.
  ///
  /// In en, this message translates to:
  /// **'Skip it or move it to another day.'**
  String get notifMissedBody;

  /// No description provided for @widgets.
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get widgets;

  /// No description provided for @widgetsSub.
  ///
  /// In en, this message translates to:
  /// **'Food, workouts and progress on your home screen'**
  String get widgetsSub;

  /// No description provided for @widgetsHint.
  ///
  /// In en, this message translates to:
  /// **'Add one here, or hold an empty spot on your home screen and pick Widgets. Every widget can be resized.'**
  String get widgetsHint;

  /// No description provided for @widgetsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Widgets show your data to everyone who sees your home screen.'**
  String get widgetsPrivacy;

  /// No description provided for @widgetsNoPin.
  ///
  /// In en, this message translates to:
  /// **'Your launcher can’t add widgets from here. Hold an empty spot on your home screen and pick Widgets.'**
  String get widgetsNoPin;

  /// No description provided for @widgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get widgetAdd;

  /// No description provided for @widgetSets.
  ///
  /// In en, this message translates to:
  /// **'Whole pages'**
  String get widgetSets;

  /// No description provided for @widgetSingle.
  ///
  /// In en, this message translates to:
  /// **'Single widgets'**
  String get widgetSingle;

  /// No description provided for @widgetDaySet.
  ///
  /// In en, this message translates to:
  /// **'Day page'**
  String get widgetDaySet;

  /// No description provided for @widgetDaySetSub.
  ///
  /// In en, this message translates to:
  /// **'Food, workout, muscles and one statistic in one widget'**
  String get widgetDaySetSub;

  /// No description provided for @widgetProgressSet.
  ///
  /// In en, this message translates to:
  /// **'Progress page'**
  String get widgetProgressSet;

  /// No description provided for @widgetProgressSetSub.
  ///
  /// In en, this message translates to:
  /// **'Workout, weight, calories and month in one widget'**
  String get widgetProgressSetSub;

  /// No description provided for @widgetFoodSub.
  ///
  /// In en, this message translates to:
  /// **'Log a meal, dictate or ask the AI'**
  String get widgetFoodSub;

  /// No description provided for @widgetWorkoutSub.
  ///
  /// In en, this message translates to:
  /// **'Start, log sets, skip or move'**
  String get widgetWorkoutSub;

  /// No description provided for @widgetStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get widgetStatistics;

  /// No description provided for @widgetStatisticsSub.
  ///
  /// In en, this message translates to:
  /// **'An exercise, weight, calories or records'**
  String get widgetStatisticsSub;

  /// No description provided for @widgetMonthSub.
  ///
  /// In en, this message translates to:
  /// **'Days on target and workouts'**
  String get widgetMonthSub;

  /// No description provided for @widgetMuscles.
  ///
  /// In en, this message translates to:
  /// **'Muscle balance'**
  String get widgetMuscles;

  /// No description provided for @widgetMusclesSub.
  ///
  /// In en, this message translates to:
  /// **'Sets per muscle in the last 7 days'**
  String get widgetMusclesSub;

  /// No description provided for @widgetPickStat.
  ///
  /// In en, this message translates to:
  /// **'What should it show?'**
  String get widgetPickStat;

  /// No description provided for @widgetPickFood.
  ///
  /// In en, this message translates to:
  /// **'Button of the smallest size'**
  String get widgetPickFood;

  /// No description provided for @widgetUnitLeft.
  ///
  /// In en, this message translates to:
  /// **'{unit} left'**
  String widgetUnitLeft(String unit);

  /// No description provided for @widgetUnitOver.
  ///
  /// In en, this message translates to:
  /// **'{unit} over'**
  String widgetUnitOver(String unit);

  /// No description provided for @widgetLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get widgetLeft;

  /// No description provided for @widgetOver.
  ///
  /// In en, this message translates to:
  /// **'over'**
  String get widgetOver;

  /// No description provided for @widgetLogged.
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get widgetLogged;

  /// No description provided for @widgetUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get widgetUndo;

  /// No description provided for @widgetSkipQ.
  ///
  /// In en, this message translates to:
  /// **'Skip {name}?'**
  String widgetSkipQ(String name);

  /// No description provided for @widgetKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get widgetKeep;

  /// No description provided for @widgetTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get widgetTomorrow;

  /// No description provided for @widgetOtherDay.
  ///
  /// In en, this message translates to:
  /// **'Other day'**
  String get widgetOtherDay;

  /// No description provided for @widgetOrderStays.
  ///
  /// In en, this message translates to:
  /// **'The order of your plan stays the same.'**
  String get widgetOrderStays;

  /// No description provided for @widgetAfterThat.
  ///
  /// In en, this message translates to:
  /// **'After that'**
  String get widgetAfterThat;

  /// No description provided for @widgetSetOf.
  ///
  /// In en, this message translates to:
  /// **'Set {n} of {total}'**
  String widgetSetOf(String n, String total);

  /// No description provided for @widgetLogSet.
  ///
  /// In en, this message translates to:
  /// **'Log set'**
  String get widgetLogSet;

  /// No description provided for @widgetDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get widgetDoneToday;

  /// No description provided for @widgetNextNamed.
  ///
  /// In en, this message translates to:
  /// **'Next: {name} · {day}'**
  String widgetNextNamed(String name, String day);

  /// No description provided for @widgetStartEarly.
  ///
  /// In en, this message translates to:
  /// **'Start early'**
  String get widgetStartEarly;

  /// No description provided for @widgetOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open app'**
  String get widgetOpenApp;

  /// No description provided for @widgetBodyWeight.
  ///
  /// In en, this message translates to:
  /// **'Body weight'**
  String get widgetBodyWeight;

  /// No description provided for @widgetAverage.
  ///
  /// In en, this message translates to:
  /// **'Average {unit}'**
  String widgetAverage(String unit);

  /// No description provided for @widgetBalance.
  ///
  /// In en, this message translates to:
  /// **'Energy balance'**
  String get widgetBalance;

  /// No description provided for @widgetBalanceShort.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get widgetBalanceShort;

  /// No description provided for @widgetLatestRecord.
  ///
  /// In en, this message translates to:
  /// **'Latest record'**
  String get widgetLatestRecord;

  /// No description provided for @widget3Months.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get widget3Months;

  /// No description provided for @widget7Days.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get widget7Days;

  /// No description provided for @widget8Weeks.
  ///
  /// In en, this message translates to:
  /// **'8 weeks'**
  String get widget8Weeks;

  /// No description provided for @widgetBestVolume.
  ///
  /// In en, this message translates to:
  /// **'Best volume'**
  String get widgetBestVolume;

  /// No description provided for @widgetLastDone.
  ///
  /// In en, this message translates to:
  /// **'Last done'**
  String get widgetLastDone;

  /// No description provided for @widgetTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get widgetTarget;

  /// No description provided for @widgetToGo.
  ///
  /// In en, this message translates to:
  /// **'To go'**
  String get widgetToGo;

  /// No description provided for @widgetPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Per week'**
  String get widgetPerWeek;

  /// No description provided for @widgetHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get widgetHighest;

  /// No description provided for @widgetLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get widgetLowest;

  /// No description provided for @widgetWeighIns.
  ///
  /// In en, this message translates to:
  /// **'Weigh-ins'**
  String get widgetWeighIns;

  /// No description provided for @widgetOnTarget.
  ///
  /// In en, this message translates to:
  /// **'On target'**
  String get widgetOnTarget;

  /// No description provided for @widgetOverTarget.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get widgetOverTarget;

  /// No description provided for @widgetUnderTarget.
  ///
  /// In en, this message translates to:
  /// **'Under'**
  String get widgetUnderTarget;

  /// No description provided for @widgetOfDays.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String widgetOfDays(String n, String total);

  /// No description provided for @widgetEaten.
  ///
  /// In en, this message translates to:
  /// **'Eaten'**
  String get widgetEaten;

  /// No description provided for @widgetWeekTotal.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get widgetWeekTotal;

  /// No description provided for @widgetFromWorkouts.
  ///
  /// In en, this message translates to:
  /// **'From workouts'**
  String get widgetFromWorkouts;

  /// No description provided for @widgetDaysBelow.
  ///
  /// In en, this message translates to:
  /// **'Days below zero'**
  String get widgetDaysBelow;

  /// No description provided for @widgetBestWeek.
  ///
  /// In en, this message translates to:
  /// **'Best week'**
  String get widgetBestWeek;

  /// No description provided for @widgetThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get widgetThisMonth;

  /// No description provided for @widgetThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get widgetThisYear;

  /// No description provided for @widgetNoData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get widgetNoData;

  /// No description provided for @widgetLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get widgetLast7Days;

  /// No description provided for @widgetMusclesWeek.
  ///
  /// In en, this message translates to:
  /// **'Muscles, last 7 days'**
  String get widgetMusclesWeek;

  /// No description provided for @widgetLeastTrained.
  ///
  /// In en, this message translates to:
  /// **'Least trained'**
  String get widgetLeastTrained;

  /// No description provided for @widgetLeast.
  ///
  /// In en, this message translates to:
  /// **'Least'**
  String get widgetLeast;

  /// No description provided for @widgetFront.
  ///
  /// In en, this message translates to:
  /// **'Front of the body'**
  String get widgetFront;

  /// No description provided for @widgetBack.
  ///
  /// In en, this message translates to:
  /// **'Back of the body'**
  String get widgetBack;

  /// No description provided for @widgetMore.
  ///
  /// In en, this message translates to:
  /// **'More {what}'**
  String widgetMore(String what);

  /// No description provided for @widgetLess.
  ///
  /// In en, this message translates to:
  /// **'Less {what}'**
  String widgetLess(String what);

  /// No description provided for @muscleChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get muscleChest;

  /// No description provided for @muscleShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get muscleShoulders;

  /// No description provided for @muscleTriceps.
  ///
  /// In en, this message translates to:
  /// **'Triceps'**
  String get muscleTriceps;

  /// No description provided for @muscleBiceps.
  ///
  /// In en, this message translates to:
  /// **'Biceps'**
  String get muscleBiceps;

  /// No description provided for @muscleForearms.
  ///
  /// In en, this message translates to:
  /// **'Forearms'**
  String get muscleForearms;

  /// No description provided for @muscleAbs.
  ///
  /// In en, this message translates to:
  /// **'Abs'**
  String get muscleAbs;

  /// No description provided for @muscleObliques.
  ///
  /// In en, this message translates to:
  /// **'Obliques'**
  String get muscleObliques;

  /// No description provided for @muscleQuads.
  ///
  /// In en, this message translates to:
  /// **'Quads'**
  String get muscleQuads;

  /// No description provided for @muscleHamstrings.
  ///
  /// In en, this message translates to:
  /// **'Hamstrings'**
  String get muscleHamstrings;

  /// No description provided for @muscleGlutes.
  ///
  /// In en, this message translates to:
  /// **'Glutes'**
  String get muscleGlutes;

  /// No description provided for @muscleCalves.
  ///
  /// In en, this message translates to:
  /// **'Calves'**
  String get muscleCalves;

  /// No description provided for @muscleBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get muscleBack;

  /// No description provided for @muscleTraps.
  ///
  /// In en, this message translates to:
  /// **'Traps'**
  String get muscleTraps;

  /// No description provided for @muscleLowerBack.
  ///
  /// In en, this message translates to:
  /// **'Lower back'**
  String get muscleLowerBack;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
