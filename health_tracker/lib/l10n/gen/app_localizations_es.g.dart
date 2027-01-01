// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.g.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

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
  String get dateHint => 'dd/mm/aaaa';

  @override
  String relativeDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'hace $n días', one: 'ayer', zero: 'hoy');
    return '$_temp0';
  }

  @override
  String get back => 'Atrás';

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Listo';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get remove => 'Quitar';

  @override
  String get discard => 'Descartar';

  @override
  String get edit => 'Editar';

  @override
  String get rename => 'Cambiar nombre';

  @override
  String get change => 'Cambiar';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get now => 'ahora';

  @override
  String get newItem => 'Añadir';

  @override
  String get noMatch => 'Sin resultados.';

  @override
  String get name => 'Nombre';

  @override
  String get notes => 'Notas';

  @override
  String get notesOptional => 'Notas · opcional';

  @override
  String get noteOptional => 'Nota · opcional';

  @override
  String get all => 'Todo';

  @override
  String get day => 'Día';

  @override
  String get week => 'Semana';

  @override
  String get month => 'Mes';

  @override
  String get today => 'Hoy';

  @override
  String deleteQuestion(String what) {
    return '¿Eliminar $what?';
  }

  @override
  String deleteThing(String what) {
    return 'Eliminar $what';
  }

  @override
  String removeQuestion(String what) {
    return '¿Quitar $what?';
  }

  @override
  String get notEnoughData => 'Aún no hay datos suficientes';

  @override
  String kcalValue(String value) {
    return '$value kcal';
  }

  @override
  String gramsProtein(String grams) {
    return '$grams g de proteína';
  }

  @override
  String get unitGramsProtein => 'g de proteína';

  @override
  String get perDay => 'al día';

  @override
  String get navToday => 'Hoy';

  @override
  String get navTrain => 'Entrenar';

  @override
  String get navFood => 'Comida';

  @override
  String get navMe => 'Yo';

  @override
  String runningNamed(String name) {
    return '$name · en curso';
  }

  @override
  String get resume => 'Continuar';

  @override
  String get resumeArrow => 'Continuar →';

  @override
  String get languageTitle => 'Elige tu idioma';

  @override
  String get languageSub => 'Puedes cambiarlo cuando quieras en Yo → Ajustes.';

  @override
  String get next => 'Siguiente';

  @override
  String get startTracking => 'Empezar';

  @override
  String get testKeyStart => 'Probar clave y empezar';

  @override
  String get aboutYou => 'Sobre ti';

  @override
  String get aboutYouSub => 'Sirve para estimar las calorías que gastas. Se queda en este teléfono.';

  @override
  String get activityGoal => 'Actividad y objetivo';

  @override
  String get onboardingAiSub =>
      'Opcional. Registra comidas a partir de una foto, lee archivos y responde preguntas. Puedes cambiarlo cuando quieras en Yo.';

  @override
  String get yourTargets => 'Tus objetivos diarios';

  @override
  String get yourTargetsSub => 'Calculados a partir de tu perfil. Cambia lo que quieras.';

  @override
  String bmrTimes(String bmr, String factor) {
    return '$bmr metabolismo basal × $factor';
  }

  @override
  String minusForCut(String kcal) {
    return '− $kcal para perder peso';
  }

  @override
  String plusForBulk(String kcal) {
    return '+ $kcal para ganar masa';
  }

  @override
  String dailyUnit(String unit) {
    return '$unit al día';
  }

  @override
  String proteinPerKg(String ratio) {
    return 'g de proteína · $ratio g / kg';
  }

  @override
  String get carbsOptional => 'Carbohidratos · opcional';

  @override
  String get carbsTarget => 'Objetivo de carbohidratos';

  @override
  String get birthDate => 'Fecha de nacimiento';

  @override
  String ageShort(String years) {
    return '$years años';
  }

  @override
  String get sex => 'Sexo';

  @override
  String get male => 'Hombre';

  @override
  String get female => 'Mujer';

  @override
  String get height => 'Altura';

  @override
  String get weight => 'Peso';

  @override
  String get dayToDay => 'En el día a día, sin entrenamientos';

  @override
  String get goal => 'Objetivo';

  @override
  String get targetWeight => 'Peso objetivo';

  @override
  String get rate => 'Ritmo';

  @override
  String get ratePerWeek => 'Ritmo semanal';

  @override
  String unitPerWeek(String unit) {
    return '$unit / semana';
  }

  @override
  String get activitySedentary => 'Casi siempre sentado';

  @override
  String get activitySedentaryHint => 'trabajo de oficina, poco caminar';

  @override
  String get activityModerate => 'Moderadamente activo';

  @override
  String get activityModerateHint => 'de pie parte del día';

  @override
  String get activityVery => 'Muy activo';

  @override
  String get activityVeryHint => 'trabajo físico';

  @override
  String get goalCut => 'Perder';

  @override
  String get goalMaintain => 'Mantener';

  @override
  String get goalBulk => 'Ganar';

  @override
  String goalInline(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {'cut': 'perder peso', 'maintain': 'mantener', 'other': 'ganar masa'});
    return '$_temp0';
  }

  @override
  String get settings => 'Ajustes';

  @override
  String get language => 'Idioma';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get auto => 'Auto';

  @override
  String get energy => 'Energía';

  @override
  String get length => 'Longitud';

  @override
  String get showFat => 'Mostrar grasas';

  @override
  String get showFatSub => 'En el registro de comidas y los macros';

  @override
  String appFooter(String app, String version) {
    return '$app $version · todos los datos se quedan en este teléfono';
  }

  @override
  String get progress => 'Progreso';

  @override
  String get progressSub => 'Ejercicios, récords, energía';

  @override
  String get body => 'Cuerpo';

  @override
  String get bodySub => 'Peso y medidas';

  @override
  String get dailyTargets => 'Objetivos diarios';

  @override
  String get notSet => 'sin definir';

  @override
  String get profile => 'Perfil';

  @override
  String get profileSub => 'Sirve para estimar la energía gastada';

  @override
  String get profileWeightSub => 'El peso se toma de tu último pesaje, si lo hay.';

  @override
  String get askAi => 'Preguntar a la IA';

  @override
  String get askAiArrow => 'Preguntar a la IA →';

  @override
  String get askAiSub => 'Preguntas y cambios en tus datos';

  @override
  String get fromAi => 'De la IA';

  @override
  String get fromAiInline => 'de la IA';

  @override
  String get nothingWaiting => 'Nada pendiente';

  @override
  String waitingForReview(int n) {
    return '$n por revisar';
  }

  @override
  String get aiAssistant => 'Asistente de IA';

  @override
  String get optionalOff => 'Opcional · desactivado';

  @override
  String get setUp => 'Configurar';

  @override
  String get backupImport => 'Copia de seguridad e importación';

  @override
  String get backupImportSub => 'Exportar JSON, importar CSV y archivos';

  @override
  String get settingsSub => 'Idioma, unidades, tema';

  @override
  String get saveTargets => 'Guardar objetivos';

  @override
  String suggestedKcal(String kcal) {
    return 'sugerido $kcal';
  }

  @override
  String get carbs => 'Carbohidratos';

  @override
  String get carbsShort => 'Carbos';

  @override
  String get protein => 'Proteína';

  @override
  String get fat => 'Grasas';

  @override
  String get fatOptional => 'Grasas · opcional';

  @override
  String get suggestionFromProfile => 'Sugerencia según tu perfil';

  @override
  String suggestionLine(String bmr, String tdee, String energy, String protein) {
    return 'Metabolismo basal $bmr · gasto total $tdee → $energy, $protein g de proteína.';
  }

  @override
  String suggestionLineGoal(String bmr, String tdee, String adjustment, String energy, String protein) {
    return 'Metabolismo basal $bmr · gasto total $tdee · $adjustment por tu objetivo → $energy, $protein g de proteína.';
  }

  @override
  String get useSuggestion => 'Usar sugerencia';

  @override
  String get suggestTargetsForMe => 'Sugiéreme objetivos diarios';

  @override
  String get onTargetHint => '«En objetivo» significa dentro del ±10 % del objetivo de kcal.';

  @override
  String get nothingSavedUntil => 'No se guarda nada hasta que lo apruebes.';

  @override
  String get nothingWaitingDot => 'Nada pendiente.';

  @override
  String get recent => 'Reciente';

  @override
  String get review => 'Revisar';

  @override
  String get approved => 'aprobada';

  @override
  String get rejected => 'rechazada';

  @override
  String get cantBeUndone => 'No se puede deshacer.';

  @override
  String get reject => 'Rechazar';

  @override
  String get approve => 'Aprobar';

  @override
  String get dishesHint => 'Cada plato será una entrada propia. Toca uno para cambiarlo o el punto para dejarlo fuera.';

  @override
  String get alreadyInLibrary => 'ya en la biblioteca';

  @override
  String get newExerciseInline => 'ejercicio nuevo';

  @override
  String get dailyKcal => 'Kcal al día';

  @override
  String get workoutName => 'Nombre del entrenamiento';

  @override
  String get changeAmount => 'Cambiar cantidad · los valores se ajustan';

  @override
  String get changeEnergy => 'Cambiar energía';

  @override
  String get changeProtein => 'Cambiar proteína';

  @override
  String get saveForLater => 'Guardar para después';

  @override
  String recordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n registros', one: '$n registro');
    return '$_temp0';
  }

  @override
  String get kindMeal => 'Comida';

  @override
  String get kindExercises => 'Ejercicios';

  @override
  String get kindWorkout => 'Entrenamiento';

  @override
  String get kindWorkoutLog => 'Registro de entrenamientos';

  @override
  String get kindBody => 'Cuerpo';

  @override
  String get kindTargets => 'Objetivos';

  @override
  String get kindEdit => 'Cambio';

  @override
  String get kindDelete => 'Eliminación';

  @override
  String dishesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n platos', one: '$n plato');
    return '$_temp0';
  }

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n ejercicios', one: '$n ejercicio');
    return '$_temp0';
  }

  @override
  String workoutsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n entrenamientos', one: '$n entrenamiento');
    return '$_temp0';
  }

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n series', one: '$n serie');
    return '$_temp0';
  }

  @override
  String entriesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n entradas', one: '$n entrada');
    return '$_temp0';
  }

  @override
  String rowsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n filas', one: '$n fila');
    return '$_temp0';
  }

  @override
  String servingsCount(int n, String value) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$value raciones', one: '$value ración');
    return '$_temp0';
  }

  @override
  String get bodyMeasurements => 'Medidas corporales';

  @override
  String weightValue(String weight) {
    return 'Peso $weight';
  }

  @override
  String targetsValue(String energy) {
    return 'Objetivos $energy';
  }

  @override
  String changeThing(String what) {
    return 'Cambiar $what';
  }

  @override
  String recordKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'foodEntry': 'Comida registrada',
      'activity': 'Actividad',
      'exercise': 'Ejercicio',
      'workout': 'Entrenamiento',
      'session': 'Entrenamiento realizado',
      'other': 'Medida',
    });
    return '$_temp0';
  }

  @override
  String recordKindCount(String type, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n comidas registradas',
      one: '$n comida registrada',
    );
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n actividades', one: '$n actividad');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n ejercicios', one: '$n ejercicio');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n entrenamientos', one: '$n entrenamiento');
    String _temp4 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entrenamientos realizados',
      one: '$n entrenamiento realizado',
    );
    String _temp5 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n medidas', one: '$n medida');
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
    return 'Cuerpo · $date';
  }

  @override
  String effectSets(String sets, String workouts) {
    return 'También elimina $sets de $workouts de tu historial.';
  }

  @override
  String effectWorkouts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se quita de $n entrenamientos guardados.',
      one: 'Se quita de $n entrenamiento guardado.',
    );
    return '$_temp0';
  }

  @override
  String get fieldTime => 'Hora';

  @override
  String get fieldMeal => 'Comida';

  @override
  String get fieldAmountG => 'Cantidad (g)';

  @override
  String get fieldEnergyKcal => 'Energía (kcal)';

  @override
  String get fieldProteinG => 'Proteína (g)';

  @override
  String get fieldCarbsG => 'Carbohidratos (g)';

  @override
  String get fieldFatG => 'Grasas (g)';

  @override
  String get fieldNote => 'Nota';

  @override
  String get fieldMuscles => 'Músculos';

  @override
  String get fieldStart => 'Inicio';

  @override
  String get fieldBurnedKcal => 'Gasto (kcal)';

  @override
  String fieldWithUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String commitExercises(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ejercicios añadidos',
      one: '$n ejercicio añadido',
    );
    return '$_temp0';
  }

  @override
  String commitWorkout(String name) {
    return 'Entrenamiento $name guardado';
  }

  @override
  String commitSessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entrenamientos guardados',
      one: '$n entrenamiento guardado',
    );
    return '$_temp0';
  }

  @override
  String commitBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n medidas guardadas',
      one: '$n medida guardada',
    );
    return '$_temp0';
  }

  @override
  String get commitTargets => 'Objetivos actualizados';

  @override
  String commitMeal(int n, String toMeal) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n platos añadidos $toMeal',
      one: '$n plato añadido $toMeal',
    );
    return '$_temp0';
  }

  @override
  String commitKept(String text, int n) {
    return '$text, para después: $n';
  }

  @override
  String commitChanged(String what) {
    return 'Cambiado: $what';
  }

  @override
  String commitDeleted(String what) {
    return 'Eliminado: $what';
  }

  @override
  String get mealBreakfast => 'Desayuno';

  @override
  String get mealLunch => 'Almuerzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get mealSnack => 'Snack';

  @override
  String mealTabs(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Desayuno',
      'lunch': 'Almuerzo',
      'dinner': 'Cena',
      'other': 'Snack',
    });
    return '$_temp0';
  }

  @override
  String toMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'al desayuno',
      'lunch': 'al almuerzo',
      'dinner': 'a la cena',
      'other': 'a los snacks',
    });
    return '$_temp0';
  }

  @override
  String addToMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Añadir al desayuno',
      'lunch': 'Añadir al almuerzo',
      'dinner': 'Añadir a la cena',
      'other': 'Añadir a los snacks',
    });
    return '$_temp0';
  }

  @override
  String addToMealShort(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Al desayuno',
      'lunch': 'Al almuerzo',
      'dinner': 'A la cena',
      'other': 'A los snacks',
    });
    return '$_temp0';
  }

  @override
  String forMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'para el desayuno',
      'lunch': 'para el almuerzo',
      'dinner': 'para la cena',
      'other': 'como snack',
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
  String get activity => 'Actividad';

  @override
  String get activityInline => 'actividad';

  @override
  String get clear => 'Borrar';

  @override
  String get storedOnPhone => 'Guardado solo en este teléfono.';

  @override
  String get noRequests => 'Aún no hay solicitudes.';

  @override
  String get toolRead => 'lectura';

  @override
  String get toolProposal => 'propuesta';

  @override
  String get toolRequest => 'solicitud';

  @override
  String get errorTag => 'error';

  @override
  String tokensUsed(String input, String output) {
    return '$input tokens de entrada, $output de salida';
  }

  @override
  String get aiActivity => 'Actividad';

  @override
  String get noAi => 'Sin IA';

  @override
  String get noAiHint => 'Todo lo demás funciona sin ella';

  @override
  String get ollamaHint => 'Tu propio servidor en casa u ollama.com';

  @override
  String get ownKeyHint => 'Con tu propia clave API';

  @override
  String get serverAddress => 'Dirección del servidor';

  @override
  String providerApiKey(String provider) {
    return 'Clave API de $provider';
  }

  @override
  String get apiKeyOllama => 'Clave API · solo para ollama.com';

  @override
  String get createKey => 'Crear una clave →';

  @override
  String aiCostNote(String provider) {
    return 'Pagas a $provider por lo que usas; una suscripción a $provider no incluye el uso de la API. Cuando preguntas algo, tu pregunta, las fotos y los datos necesarios van directamente a $provider. La clave se queda en este teléfono y nunca forma parte de una copia de seguridad.';
  }

  @override
  String get aiServerNote =>
      'Una dirección http simple no está cifrada, así que úsala solo en tu red doméstica. Cuando preguntas algo, tu pregunta, las fotos y los datos necesarios van directamente a este servidor. La clave se queda en este teléfono y nunca forma parte de una copia de seguridad.';

  @override
  String get testConnect => 'Probar y conectar';

  @override
  String get chooseAi => 'Elige tu IA';

  @override
  String get chooseAiSub =>
      'Puede registrar comidas a partir de una foto, leer archivos, responder preguntas y sugerir cambios.';

  @override
  String get takePhoto => 'Hacer una foto';

  @override
  String get chooseGallery => 'Elegir de la galería';

  @override
  String get chooseFile => 'Elegir un archivo';

  @override
  String get askExample1 => '¿Cuánta proteína he comido de media esta semana?';

  @override
  String get askExample2 => 'El almuerzo de ayer fue solo media ración';

  @override
  String get askExample3 => '¿En qué ejercicio me he estancado?';

  @override
  String get addPhotoFile => 'Añadir una foto o un archivo';

  @override
  String get fileKinds => 'PDF, página web, CSV, texto o imagen';

  @override
  String get photo => 'Foto';

  @override
  String get photoOptional => 'Foto · opcional';

  @override
  String get questionOrChange => 'Pregunta o cambio';

  @override
  String get whatToKnow => '¿Qué quieres saber?';

  @override
  String get changesPrepared => 'Los cambios solo se preparan. Revisas cada uno antes de que se guarde.';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get you => 'Tú';

  @override
  String get thinking => 'Pensando …';

  @override
  String get preparingProposal => 'Preparando una propuesta …';

  @override
  String get readingData => 'Leyendo tus datos …';

  @override
  String get noAnswer => 'Sin respuesta. Prueba a preguntarlo de otra forma.';

  @override
  String providerModel(String provider) {
    return 'Modelo de $provider';
  }

  @override
  String get recommended => 'Recomendado';

  @override
  String get aiSettingsSub => 'Opcional. Cambia cuando quieras; cada clave se conserva hasta que la quites.';

  @override
  String get off => 'Desactivado';

  @override
  String get notSetUp => 'Sin configurar';

  @override
  String get model => 'Modelo';

  @override
  String get serverAndKey => 'Servidor y clave API';

  @override
  String get apiKey => 'Clave API';

  @override
  String get savedOnPhone => 'Guardada en este teléfono';

  @override
  String get forgetsServer => 'Olvida el servidor y la clave';

  @override
  String get deletesKey => 'Elimina la clave de este teléfono';

  @override
  String get keyDeleted => 'La clave se elimina de este teléfono. Tus datos se conservan.';

  @override
  String get whatAiReads => 'Lo que la IA puede leer';

  @override
  String get allowProposals => 'Permitir propuestas';

  @override
  String get allowProposalsSub => 'Entradas nuevas, cambios y eliminaciones. Tú apruebas cada una.';

  @override
  String get activityLogSub => 'Cada solicitud y lo que leyó la IA';

  @override
  String get categoryProfile => 'Perfil y objetivos';

  @override
  String get categoryTraining => 'Entrenamiento';

  @override
  String get categoryNutrition => 'Alimentación';

  @override
  String get categoryBody => 'Cuerpo y medidas';

  @override
  String get addFood => 'Añadir comida';

  @override
  String get workout => 'Entrenamiento';

  @override
  String get workouts => 'Rutinas';

  @override
  String get workoutInline => 'entrenamiento';

  @override
  String workoutsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'entrenamientos', one: 'entrenamiento');
    return '$_temp0';
  }

  @override
  String eatenUnit(String unit) {
    return '$unit de ingesta';
  }

  @override
  String unitLeftOf(String unit, String total) {
    return '$unit disponibles de $total';
  }

  @override
  String unitOver(String unit, String total) {
    return '$unit por encima de $total';
  }

  @override
  String leftOf(String total) {
    return 'disponibles de $total';
  }

  @override
  String overTotal(String total) {
    return 'por encima de $total';
  }

  @override
  String burnedBalance(String burned, String balance) {
    return 'gasto ≈ $burned · balance $balance';
  }

  @override
  String proposalsWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n propuestas pendientes',
      one: '$n propuesta pendiente',
    );
    return '$_temp0';
  }

  @override
  String get ai => 'IA';

  @override
  String get nothingOnDay => 'No hay nada registrado este día.';

  @override
  String sinceDate(String unit, String date) {
    return '$unit desde el $date';
  }

  @override
  String weightNow(String weight) {
    return '$weight ahora';
  }

  @override
  String get onTarget => 'en objetivo';

  @override
  String get over => 'por encima';

  @override
  String get under => 'por debajo';

  @override
  String get daysOnTarget => 'días en objetivo';

  @override
  String get avgProtein => 'proteína media';

  @override
  String averagePerDay(String unit) {
    return '$unit al día de media';
  }

  @override
  String targetValue(String value) {
    return 'objetivo $value';
  }

  @override
  String get legendBreakfast => 'desayuno';

  @override
  String get legendLunch => 'almuerzo';

  @override
  String get legendDinnerSnacks => 'cena y snacks';

  @override
  String unitThisWeek(String unit) {
    return '$unit esta semana';
  }

  @override
  String get library => 'Biblioteca';

  @override
  String get noSetsInRange => 'No hay series registradas en este periodo.';

  @override
  String metricLastSession(String metric) {
    return '$metric · última sesión';
  }

  @override
  String changeInRange(String change, String range) {
    return '$change en $range';
  }

  @override
  String changeOverall(String change) {
    return '$change en total';
  }

  @override
  String get bestSet => 'Mejor serie';

  @override
  String get maxReps => 'Máx. de repeticiones';

  @override
  String get bestVolumeWorkout => 'Mayor volumen en un entrenamiento';

  @override
  String get mostInWorkout => 'Máximo en un entrenamiento';

  @override
  String get repMaxes => 'Pesos máximos por repeticiones';

  @override
  String get repMaxesHint => 'Tu peso más alto con al menos estas repeticiones.';

  @override
  String atLeastReps(int n) {
    return '$n+ rep.';
  }

  @override
  String totalsIn(String range) {
    return 'Totales · $range';
  }

  @override
  String get perWeekInline => 'por semana';

  @override
  String get lastTimeInline => 'última vez';

  @override
  String volumeInline(String unit) {
    return '$unit de volumen';
  }

  @override
  String get totalTimeInline => 'tiempo total';

  @override
  String get recordHistory => 'Historial de récords';

  @override
  String sessionsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'sesiones', one: 'sesión');
    return '$_temp0';
  }

  @override
  String get personalRecord => 'récord personal';

  @override
  String get reps => 'Repeticiones';

  @override
  String get repsUnit => 'repeticiones';

  @override
  String repsValue(String value) {
    return '$value rep.';
  }

  @override
  String get metricMax => 'Máx.';

  @override
  String get metricVolume => 'Volumen';

  @override
  String get range1w => '1S';

  @override
  String get range1m => '1M';

  @override
  String get range3m => '3M';

  @override
  String get range1y => '1A';

  @override
  String get editExercise => 'Editar ejercicio';

  @override
  String get editExerciseArrow => 'Editar ejercicio →';

  @override
  String get newExercise => 'Nuevo ejercicio';

  @override
  String get deleteExercise => 'Eliminar ejercicio';

  @override
  String get exerciseDeleteNote => 'También se eliminan todas sus series registradas.';

  @override
  String usedIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se usa en $n entrenamientos · los cambios se aplican a todos',
      one: 'Se usa en $n entrenamiento · los cambios también se aplican allí',
    );
    return '$_temp0';
  }

  @override
  String get muscleGroups => 'Grupos musculares';

  @override
  String get muscleHint => 'cuádriceps, glúteos';

  @override
  String get equipment => 'Equipo';

  @override
  String get equipmentHint => 'barra';

  @override
  String get trackedAs => 'Se registra como';

  @override
  String get category => 'Categoría';

  @override
  String get trackRepsWeight => 'rep. × kg';

  @override
  String get trackTime => 'tiempo';

  @override
  String get trackDistance => 'distancia';

  @override
  String get catLegs => 'Piernas';

  @override
  String get catPush => 'Empuje';

  @override
  String get catPull => 'Tracción';

  @override
  String get catCore => 'Core';

  @override
  String get catCardio => 'Cardio';

  @override
  String get catOther => 'Otro';

  @override
  String get addExercise => 'Añadir ejercicio';

  @override
  String get swapExercise => 'Cambiar ejercicio';

  @override
  String get noExercisesYetNoAi => 'Aún no hay ejercicios. Añade uno para empezar.';

  @override
  String get noExercisesYetLong => 'Aún no hay ejercicios. Añade uno o importa una rutina en Entrenar → Rutinas.';

  @override
  String get searchExercises => 'Buscar ejercicios';

  @override
  String get nutritionLabel => 'Etiqueta nutricional';

  @override
  String get whatIAte => 'Lo que comí';

  @override
  String get estimate => 'Estimar';

  @override
  String get dish => 'Plato';

  @override
  String get photographLabel => 'Fotografiar la etiqueta';

  @override
  String get whatDidYouEat => '¿Qué has comido?';

  @override
  String labelSub(String forMeal) {
    return 'La IA lee la etiqueta y propone una ración $forMeal.';
  }

  @override
  String dishSub(String forMeal) {
    return 'Descríbelo, añade una foto o ambas cosas. La IA estima cada plato y lo propone $forMeal.';
  }

  @override
  String get description => 'Descripción';

  @override
  String get labelNoteHint => 'Comí medio paquete';

  @override
  String get dishHint => '2 huevos, tostada con mantequilla, un café con leche';

  @override
  String get photoAdded => 'Foto añadida';

  @override
  String get nothingLoggedUntil => 'No se registra nada hasta que lo apruebes.';

  @override
  String lookingUp(String code) {
    return 'Buscando $code …';
  }

  @override
  String get scanSaved => 'guardado';

  @override
  String get scanNotFound => 'no encontrado, introduce los valores';

  @override
  String get scanBarcode => 'Escanear código de barras';

  @override
  String get enterManually => 'Introducir a mano';

  @override
  String get scanHint => 'Apunta la cámara al código de barras. Se busca en Open Food Facts, sin cuenta.';

  @override
  String get backupSaved => 'Copia de seguridad guardada';

  @override
  String get readWithAiTitle => '¿Leer este archivo con la IA?';

  @override
  String readWithAiBody(String file) {
    return '$file no se puede leer directamente. Tu IA puede convertirlo en una propuesta que revisas antes de que se guarde nada.';
  }

  @override
  String get readFile => 'Leer archivo';

  @override
  String importNamed(String file) {
    return 'Importar $file';
  }

  @override
  String backupFrom(String date, String rows) {
    return 'Copia del $date · $rows';
  }

  @override
  String backupUndated(String rows) {
    return 'Copia sin fecha · $rows';
  }

  @override
  String get merge => 'Combinar';

  @override
  String get replaceEverything => 'Reemplazar todo';

  @override
  String get mergeSub => 'Añade lo que falta y conserva tus datos actuales';

  @override
  String get replaceSub => 'Primero elimina los datos de este teléfono';

  @override
  String get replaceTitle => '¿Reemplazar todos los datos?';

  @override
  String get replaceBody => 'Todo lo que hay en este teléfono se reemplaza por la copia de seguridad.';

  @override
  String get replace => 'Reemplazar';

  @override
  String importedRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n filas importadas',
      one: '$n fila importada',
    );
    return '$_temp0';
  }

  @override
  String get backupSub => 'Tus datos solo están en este teléfono. Exporta una copia de vez en cuando.';

  @override
  String get backup => 'Copia de seguridad';

  @override
  String get saveBackup => 'Guardar copia de seguridad';

  @override
  String get neverExported => 'Nunca exportada';

  @override
  String lastExport(String date) {
    return 'Última: $date';
  }

  @override
  String get shareBackup => 'Compartir copia de seguridad';

  @override
  String get shareBackupSub => 'A Drive, por correo, a otro teléfono …';

  @override
  String get importTitle => 'Importación';

  @override
  String get importVerb => 'Importar';

  @override
  String get importFile => 'Importar un archivo';

  @override
  String get importFileSub =>
      'Copia de seguridad, CSV de entrenamientos (Strong, Hevy …), CSV de medidas, JSON de entrenamiento';

  @override
  String get importNote =>
      'Tu IA lee los PDF, páginas web y fotos (p. ej., la rutina de tu entrenador) si está configurada. Las claves API nunca forman parte de una copia de seguridad.';

  @override
  String andMore(int n) {
    return '… y $n más';
  }

  @override
  String get unknownExercises => 'Los ejercicios desconocidos se crean; los conocidos se reconocen por el nombre.';

  @override
  String warnSkippedRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se omitieron $n filas sin fecha o ejercicio.',
      one: 'Se omitió $n fila sin fecha o ejercicio.',
    );
    return '$_temp0';
  }

  @override
  String get warnPounds => 'Los pesos en lb no se convirtieron; revisa la vista previa.';

  @override
  String get addTo => 'Añadir a';

  @override
  String get barcode => 'Código de barras';

  @override
  String get newEntry => 'Nueva entrada';

  @override
  String get searchSaved => 'Buscar en Guardados';

  @override
  String get savedEmptyHint =>
      'Aún no hay nada guardado. Activa «Guardar para después» en una entrada para encontrarla aquí la próxima vez.';

  @override
  String get savedNoMatch => 'Sin resultados en «Guardados». Crea una entrada nueva o escanea el código de barras.';

  @override
  String get saved => 'Guardados';

  @override
  String burnedLine(String total, String parts) {
    return 'Gasto ≈ $total · $parts';
  }

  @override
  String burnedWorkouts(String energy) {
    return 'entrenamientos $energy';
  }

  @override
  String burnedActivities(String energy) {
    return 'actividades $energy';
  }

  @override
  String get burnedBase => 'metabolismo + día a día';

  @override
  String get nothingYet => 'nada todavía';

  @override
  String get entriesKeepValues => 'Las entradas ya registradas conservan sus valores.';

  @override
  String get savedItem => 'Elemento guardado';

  @override
  String get newSavedItem => 'Nuevo elemento guardado';

  @override
  String get deleteSavedItem => 'Eliminar elemento guardado';

  @override
  String get entryNameHint => 'Pasta en casa de Luca';

  @override
  String get amountOptional => 'Cantidad · opcional';

  @override
  String get noteHint => 'Qué llevaba';

  @override
  String get saveForLaterSub => 'Guarda una copia en «Guardados» para poder registrarla de nuevo.';

  @override
  String get favorite => 'Favorito';

  @override
  String get entryStandsAlone => 'Cada entrada es independiente: cambiarla después nunca afecta a «Guardados».';

  @override
  String get changeServings => 'Cambiar raciones';

  @override
  String get changeGrams => 'Cambiar gramos';

  @override
  String get moveToMeal => 'Mover a otra comida';

  @override
  String get servings => 'Raciones';

  @override
  String get servingsUnit => 'raciones';

  @override
  String get grams => 'Gramos';

  @override
  String get moveTo => 'Mover a';

  @override
  String savedForLater(String name) {
    return 'Guardado para después: $name';
  }

  @override
  String get measureWaist => 'Cintura';

  @override
  String get measureChest => 'Pecho';

  @override
  String get measureArm => 'Brazo';

  @override
  String get measureHips => 'Cadera';

  @override
  String measureInline(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'weight': 'peso',
      'waist': 'cintura',
      'chest': 'pecho',
      'arm': 'brazo',
      'other': 'cadera',
    });
    return '$_temp0';
  }

  @override
  String logMeasure(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'weight': 'Anotar peso',
      'waist': 'Anotar cintura',
      'chest': 'Anotar pecho',
      'arm': 'Anotar brazo',
      'other': 'Anotar cadera',
    });
    return '$_temp0';
  }

  @override
  String measureToday(String measure) {
    return '$measure hoy';
  }

  @override
  String get log => 'Anotar';

  @override
  String get latest => 'actual';

  @override
  String changeInDays(String change, int n) {
    return '$change en $n d';
  }

  @override
  String get twoEntriesNeeded => 'Anota al menos dos valores para ver una tendencia.';

  @override
  String get sevenDayAverage => 'Media de 7 días';

  @override
  String get weighIns => 'pesajes';

  @override
  String get entries => 'Entradas';

  @override
  String entryOf(String date) {
    return 'la entrada del $date';
  }

  @override
  String sourceInline(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'ai': 'de la IA',
      'claude': 'de la IA',
      'import': 'importado',
      'other': 'fuente: $source',
    });
    return '$_temp0';
  }

  @override
  String get exercises => 'Ejercicios';

  @override
  String get records => 'Récords';

  @override
  String get trendsEmpty => 'Registra algunos entrenamientos para ver tendencias.';

  @override
  String ofTotal(String total) {
    return 'de $total';
  }

  @override
  String gotStronger(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ejercicios con progreso',
      one: 'ejercicio con progreso',
    );
    return '$_temp0';
  }

  @override
  String bestOn(String date) {
    return 'mejor · $date';
  }

  @override
  String get noChange => 'sin cambios';

  @override
  String get recordsEmpty => 'Aún no hay récords. Una serie que supera todas las anteriores es un RP.';

  @override
  String recordsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'récords', one: 'récord');
    return '$_temp0';
  }

  @override
  String personalRecordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n récords', one: '$n récord');
    return '$_temp0';
  }

  @override
  String lastExercise(String name) {
    return 'último: $name';
  }

  @override
  String sinceDay(String date) {
    return 'desde el $date';
  }

  @override
  String get averageBalance => 'balance diario medio · 4 semanas';

  @override
  String perWeekApprox(String weight) {
    return '≈ $weight / semana';
  }

  @override
  String get eaten => 'ingesta';

  @override
  String get burnedEstimate => 'gasto (estimado)';

  @override
  String get avgEaten => 'ingesta media';

  @override
  String get avgBurned => 'gasto medio';

  @override
  String daysLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'días registrados', one: 'día registrado');
    return '$_temp0';
  }

  @override
  String get burnedExplained =>
      'Gasto = metabolismo basal × actividad + entrenamientos + actividades registradas. Una estimación, no una medición.';

  @override
  String get enterValues => 'Introducir valores';

  @override
  String get addedToToday => 'Añadido a hoy';

  @override
  String get search => 'Buscar';

  @override
  String get savedListEmpty =>
      'Aún no hay nada guardado. Activa «Guardar para después» al registrar algo o usa ＋ Añadir.';

  @override
  String newRecordToast(String exercise) {
    return 'Nuevo récord personal · $exercise';
  }

  @override
  String get finishWorkoutQ => '¿Terminar el entrenamiento?';

  @override
  String get finish => 'Terminar';

  @override
  String get discardWorkout => 'Descartar entrenamiento';

  @override
  String get discardWorkoutQ => '¿Descartar este entrenamiento?';

  @override
  String get allSetsDeleted => 'Se eliminan todas las series registradas.';

  @override
  String get addAnExercise => 'Añadir un ejercicio';

  @override
  String logSet(String number) {
    return 'Anotar serie $number';
  }

  @override
  String get emptyWorkout => 'Entrenamiento vacío. Añade los ejercicios sobre la marcha.';

  @override
  String positionOf(String position, String total) {
    return '$position de $total';
  }

  @override
  String lastTime(String sets) {
    return 'Última vez  $sets';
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
  String get seconds => 'Segundos';

  @override
  String get secUnit => 's';

  @override
  String get distance => 'Distancia';

  @override
  String get timeOptional => 'tiempo · opcional';

  @override
  String get minutes => 'Minutos';

  @override
  String setsProgress(String done, String target) {
    return '$done / $target series';
  }

  @override
  String get deleteLoggedWorkout => 'Eliminar entrenamiento realizado';

  @override
  String get itsSetsDeleted => 'También se eliminan sus series registradas.';

  @override
  String get workoutDone => 'Entrenamiento terminado';

  @override
  String setsInline(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'series', one: 'serie');
    return '$_temp0';
  }

  @override
  String unitVolume(String unit) {
    return '$unit de volumen';
  }

  @override
  String get burnedByYou => 'Gasto · indicado por ti';

  @override
  String get burnedFromSets => 'Gasto · estimado según tus series';

  @override
  String get burned => 'Gasto';

  @override
  String get noSetsLogged => 'No hay series registradas.';

  @override
  String get editNotes => 'Editar notas';

  @override
  String get reestimate => 'Volver a estimar el gasto';

  @override
  String get activitySub =>
      'Energía gastada fuera de los entrenamientos, p. ej., una caminata larga o una salida en bici.';

  @override
  String get what => 'Qué';

  @override
  String get activityHint => 'Caminar 45 min';

  @override
  String get addActivity => 'Añadir actividad';

  @override
  String get history => 'Historial';

  @override
  String get runningNow => 'En curso';

  @override
  String setsLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n series registradas',
      one: '$n serie registrada',
    );
    return '$_temp0';
  }

  @override
  String get readyToStart => 'Listo para empezar';

  @override
  String lastWorkoutWhen(String when) {
    return 'Último entrenamiento · $when';
  }

  @override
  String get start => 'Empezar';

  @override
  String get moreWorkouts => 'Más entrenamientos';

  @override
  String get noWorkoutsYetNoAi => 'Aún no hay entrenamientos. Crea uno para empezar.';

  @override
  String get noWorkoutsYet => 'Aún no hay entrenamientos. Crea uno, importa una rutina o pregunta a la IA.';

  @override
  String newTarget(String target) {
    return 'Nuevo objetivo  $target';
  }

  @override
  String get checkTraining => 'Revisar progreso';

  @override
  String get checkTrainingRequest => 'Revisa mi entrenamiento y mis objetivos de calorías y propón qué debería cambiar';

  @override
  String checkTrainingTooEarly(int n) {
    return 'Aún no hay datos suficientes. Registra primero un ejercicio en al menos $n entrenamientos.';
  }

  @override
  String get autoCheckTraining => 'Revisar el entrenamiento automáticamente';

  @override
  String autoCheckTrainingSub(int days) {
    return 'Después de entrenar, como máximo cada $days días: ejercicios y objetivos de calorías. Usa tu clave API. Tú apruebas cada propuesta.';
  }

  @override
  String get startEmpty => 'Empezar vacío';

  @override
  String get importRoutine => 'Importar rutina';

  @override
  String get whatShouldWorkoutDo => '¿Qué debe lograr el entrenamiento?';

  @override
  String get workoutRequestHint => 'Tren superior, solo mancuernas, 5 ejercicios';

  @override
  String get historyEmpty => 'Aún no hay nada registrado. Empieza un entrenamiento o añade una actividad.';

  @override
  String get sameAsBefore => 'igual que la semana anterior';

  @override
  String vsWeekBefore(String diff) {
    return '$diff vs. semana anterior';
  }

  @override
  String get nothingInWeek => 'No hay nada registrado en esta semana.';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String weekOf(String date) {
    return 'Semana del $date';
  }

  @override
  String aDay(String energy) {
    return '$energy al día';
  }

  @override
  String get noExercisesYet => 'Aún no hay ejercicios';

  @override
  String get metricSets => 'Series';

  @override
  String get discardChangesQ => '¿Descartar los cambios?';

  @override
  String get editsNotSaved => 'Tus cambios en este entrenamiento no están guardados.';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get newWorkout => 'Nuevo entrenamiento';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get deleteWorkout => 'Eliminar entrenamiento';

  @override
  String get nameWorkout => 'Ponle un nombre al entrenamiento';

  @override
  String get workoutNotesHint => 'Calentamiento, indicaciones, enfoque …';

  @override
  String get editorEmpty => 'Añade ejercicios de tu biblioteca. Arrastra ⋮⋮ para reordenarlos.';

  @override
  String copyName(String name) {
    return '$name (copia)';
  }

  @override
  String savedCopy(String name) {
    return 'Copia de $name guardada';
  }

  @override
  String get workoutsStay => 'Los entrenamientos realizados siguen en tu historial.';

  @override
  String get durationSeconds => 'Duración en segundos';

  @override
  String get removeFromWorkout => 'Quitar del entrenamiento';

  @override
  String get swap => 'Cambiar';

  @override
  String unitOptional(String unit) {
    return '$unit · opcional';
  }

  @override
  String get tapNumber => 'Toca un número para escribirlo.';

  @override
  String get notifChannel => 'Propuestas de la IA';

  @override
  String get notifChannelSub => 'Sugerencias de la IA que esperan tu aprobación';

  @override
  String notifTitle(String title) {
    return 'Listo para revisar: $title';
  }

  @override
  String notifBody(String summary) {
    return '$summary · toca para revisar';
  }

  @override
  String get errNoConnection => 'Sin conexión. Comprueba tu red e inténtalo de nuevo.';

  @override
  String get errInvalidData => 'Los datos no son válidos o están incompletos.';

  @override
  String errUnknown(String detail) {
    return 'Algo ha salido mal: $detail';
  }

  @override
  String get errServerUrlMissing => 'Introduce la dirección de tu servidor Ollama.';

  @override
  String get errServerUrlInvalid => 'Eso no parece una dirección de servidor.';

  @override
  String errKeyMissing(String provider) {
    return 'Pega tu clave API de $provider.';
  }

  @override
  String get errKeyInvalid => 'Eso no parece una clave API. Cópiala de nuevo.';

  @override
  String errProviderNotSetUp(String provider) {
    return '$provider aún no está configurado.';
  }

  @override
  String get errNoAi => 'No hay ninguna IA configurada. Elige una en Yo → Asistente de IA.';

  @override
  String errKeyLost(String provider) {
    return 'Falta la clave API de $provider. Introdúcela de nuevo en Yo → Asistente de IA.';
  }

  @override
  String get errTooManySteps => 'Detenido: la IA necesitaba demasiados pasos. Prueba con una petición más sencilla.';

  @override
  String get errUnrealistic => 'Introduce un valor realista.';

  @override
  String get errValueMissing => 'Introduce al menos un valor.';

  @override
  String get errExerciseName => 'El ejercicio necesita un nombre.';

  @override
  String errExerciseExists(String name) {
    return 'Ya existe un ejercicio llamado «$name».';
  }

  @override
  String get errNameMissing => 'Ponle un nombre.';

  @override
  String get errNegative => 'Los valores no pueden ser negativos.';

  @override
  String get errGrams => 'Introduce una cantidad superior a 0 g.';

  @override
  String errKcalTarget(String min, String max) {
    return 'El objetivo de kcal debe estar entre $min y $max.';
  }

  @override
  String get errProteinTarget => 'El objetivo de proteína debe estar entre 0 y 500 g.';

  @override
  String get errBurnedMissing => 'Introduce las kcal gastadas.';

  @override
  String get errWorkoutName => 'El entrenamiento necesita un nombre.';

  @override
  String get errNothingSelected => 'No hay nada seleccionado.';

  @override
  String errRecordGone(String name) {
    return '$name ya no existe. Déjalo fuera o rechaza la propuesta.';
  }

  @override
  String errRecordChanged(String name) {
    return '$name ha cambiado desde esta propuesta. Déjalo fuera o pregunta de nuevo.';
  }

  @override
  String get errNoValueLeft => 'No quedaría ningún valor. Mejor elimina la entrada.';

  @override
  String get errCsvEmpty => 'El archivo CSV no tiene filas de datos.';

  @override
  String get errCsvNoBody => 'No se encontraron pesos ni medidas con fecha.';

  @override
  String get errCsvNoWorkouts =>
      'No se encontraron entrenamientos. El archivo necesita una columna de fecha y otra de ejercicio.';

  @override
  String get errJsonUnknown => 'Estructura JSON desconocida.';

  @override
  String get errJsonInvalid => 'Este archivo no es un JSON válido.';

  @override
  String get errImportFormat => 'Este formato de archivo no se puede importar directamente.';

  @override
  String get errNotBackup => 'Esto no es una copia de seguridad de HealthTracker.';

  @override
  String get errBackupNewer => 'Esta copia se creó con una versión más reciente de la app. Actualiza primero la app.';

  @override
  String get errFileUnreadable => 'No se pudo leer el archivo.';

  @override
  String errFileNamedUnreadable(String file) {
    return 'No se pudo leer $file.';
  }

  @override
  String get errPdfTooLarge => 'Este PDF es demasiado grande (30 MB como máximo).';

  @override
  String errFileFormat(String file) {
    return 'La IA no puede leer el formato de $file. Usa un PDF, una foto, una página web o un archivo de texto.';
  }

  @override
  String errFileEmpty(String file) {
    return '$file está vacío.';
  }

  @override
  String errFileTooLong(String file) {
    return '$file es demasiado largo para la IA.';
  }

  @override
  String get errCancelled => 'Cancelado.';

  @override
  String errAnswerUnreadable(String provider) {
    return '$provider envió una respuesta que la app no puede leer. Comprueba la dirección del servidor.';
  }

  @override
  String errAnswerUnusable(String provider) {
    return '$provider envió una respuesta que no sirve. Inténtalo de nuevo.';
  }

  @override
  String errDeclined(String provider) {
    return '$provider ha declinado esta solicitud.';
  }

  @override
  String errTimeout(String provider) {
    return '$provider tardó demasiado en responder. Inténtalo de nuevo.';
  }

  @override
  String errUnreachable(String provider) {
    return 'No se puede contactar con $provider. Comprueba tu conexión.';
  }

  @override
  String errNoCredit(String provider) {
    return 'Tu cuenta de $provider no tiene saldo. Recárgala en su sitio web.';
  }

  @override
  String errKeyRejected(String provider) {
    return '$provider no ha aceptado la clave API.';
  }

  @override
  String errKeyForbidden(String detail) {
    return 'Esta clave API no tiene permiso para eso. $detail';
  }

  @override
  String errModelUnknown(String provider, String detail) {
    return '$provider no conoce este modelo o esta dirección. $detail';
  }

  @override
  String errFileTooLargeFor(String provider) {
    return 'El archivo es demasiado grande para $provider.';
  }

  @override
  String errRateLimited(String provider) {
    return '$provider está limitando las solicitudes. Espera un momento e inténtalo de nuevo.';
  }

  @override
  String errProviderDown(String provider) {
    return '$provider tiene problemas en este momento. Inténtalo más tarde.';
  }

  @override
  String errRefused(String provider, String detail) {
    return '$provider ha rechazado la solicitud. $detail';
  }

  @override
  String get errCutOff => 'La respuesta era demasiado larga y se cortó. Prueba con una petición más sencilla.';

  @override
  String get errOllamaNoModels => 'Aún no hay modelos en este servidor. Instala uno con «ollama pull».';

  @override
  String get errOllamaPdf => 'Ollama no puede leer PDF. Usa fotos de las páginas o cambia a otra IA.';

  @override
  String errModelNoVision(String model) {
    return '$model no puede ver fotos. Elige un modelo con visión en Yo → Asistente de IA.';
  }

  @override
  String get dictate => 'Dictar';

  @override
  String get stopDictation => 'Terminar el dictado';

  @override
  String get listening => 'Escuchando …';

  @override
  String get dictationNote =>
      'El micrófono usa el reconocimiento de voz de tu móvil. Según el móvil, lo que dices se envía a su proveedor, normalmente Google. La IA solo recibe el texto que envías.';

  @override
  String get errMicDenied =>
      'HealthTracker no puede usar el micrófono. Permítelo en los ajustes de Android de la aplicación.';

  @override
  String get errSpeechUnavailable => 'Este móvil no tiene reconocimiento de voz.';

  @override
  String errSpeechLanguage(String language) {
    return 'El reconocimiento de voz de este móvil no conoce este idioma: $language. Puedes añadirlo en los ajustes de Android de la entrada de voz.';
  }

  @override
  String get errSpeechOffline => 'El reconocimiento de voz no tiene conexión en este momento.';

  @override
  String get errSpeechFailed => 'El dictado no ha funcionado. Inténtalo de nuevo.';

  @override
  String get errOffUnreachable => 'No se puede contactar con Open Food Facts en este momento.';

  @override
  String removeThing(String what) {
    return 'Quitar $what';
  }

  @override
  String get appName => 'HealthTracker';

  @override
  String get languageName => 'Español';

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
    return '«$field» no puede estar vacío.';
  }

  @override
  String errFieldMissing(String field) {
    return 'Falta «$field».';
  }

  @override
  String errFieldNumber(String field) {
    return '«$field» debe ser un número.';
  }

  @override
  String errFieldRange(String field) {
    return '«$field» está fuera del rango permitido.';
  }

  @override
  String errFieldOneOf(String field, String allowed) {
    return '«$field» debe ser uno de estos valores: $allowed.';
  }

  @override
  String errFieldList(String field) {
    return '«$field» debe ser una lista de entradas.';
  }

  @override
  String errFieldDate(String value) {
    return '«$value» no es una fecha válida. Usa el formato 2026-12-31.';
  }

  @override
  String errFieldTime(String field) {
    return '«$field» debe ser una hora como 18:30.';
  }

  @override
  String errFieldFixed(String field) {
    return '«$field» no se puede cambiar aquí.';
  }

  @override
  String errDishKcal(String field) {
    return 'Falta «$field». Indica las kcal totales o las kcal por 100 g junto con los gramos.';
  }

  @override
  String get errExerciseSets => 'Cada ejercicio necesita al menos una serie.';

  @override
  String get plan => 'Plan';

  @override
  String get planWeekdays => 'Días fijos';

  @override
  String get planInterval => 'Intervalo';

  @override
  String get planOrder => 'Orden';

  @override
  String get planInOrder => 'En el orden';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Cada $n días', one: 'Cada día');
    return '$_temp0';
  }

  @override
  String daysUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'días', one: 'día');
    return '$_temp0';
  }

  @override
  String get planOffHint => 'Sin planificar. Empiézalo cuando quieras.';

  @override
  String get planWeekdaysHint => 'Se propone estos días, cada semana.';

  @override
  String get planIntervalHint => 'Se cuenta desde el primer día, también si te saltas uno.';

  @override
  String get planOrderHint =>
      'Una entrada por día y vuelta a empezar. Si te pierdes un entrenamiento, espera, así el orden nunca cambia. Toca una entrada para que sea la siguiente.';

  @override
  String get planFirstDay => 'Primer día';

  @override
  String planNextOn(String name) {
    return 'Siguiente: $name';
  }

  @override
  String get restDay => 'Día de descanso';

  @override
  String get addWorkout => 'Añadir entrenamiento';

  @override
  String get addRestDay => 'Añadir día de descanso';

  @override
  String get plannedToday => 'Planificado para hoy';

  @override
  String get missed => 'Perdido';

  @override
  String nextPlannedOn(String day) {
    return 'Próximo planificado · $day';
  }

  @override
  String missedOn(String day) {
    return 'Perdido · $day';
  }

  @override
  String get skip => 'Omitir';

  @override
  String get move => 'Mover';

  @override
  String skippedNamed(String name) {
    return '$name: omitido';
  }

  @override
  String movedNamed(String name, String day) {
    return '$name: movido al $day';
  }

  @override
  String moveNamedTo(String name) {
    return 'Mover $name al';
  }

  @override
  String planOf(String name) {
    return 'Plan: $name';
  }

  @override
  String plansCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n planes', one: '$n plan');
    return '$_temp0';
  }

  @override
  String planFrom(String day) {
    return 'desde el $day';
  }

  @override
  String planReplaces(String names) {
    return 'Sustituye el plan propio de $names.';
  }

  @override
  String commitPlans(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n planes actualizados',
      one: 'Plan actualizado',
    );
    return '$_temp0';
  }

  @override
  String get errPlanNoDay => 'Elige al menos un día.';

  @override
  String get errPlanNoWorkout => 'El orden necesita al menos un entrenamiento.';

  @override
  String errPlanWorkoutUnknown(String name) {
    return 'No hay ningún entrenamiento llamado $name. Si espera tu aprobación, apruébalo primero.';
  }

  @override
  String get notifMissedChannel => 'Entrenamientos perdidos';

  @override
  String get notifMissedChannelSub => 'La mañana después de un entrenamiento planificado que no hiciste';

  @override
  String notifMissedTitle(String names) {
    return 'Ayer te perdiste: $names';
  }

  @override
  String get notifMissedBody => 'Omítelo o muévelo a otro día.';

  @override
  String get widgets => 'Widgets';

  @override
  String get widgetsSub => 'Comida, entrenamientos y progreso en la pantalla de inicio';

  @override
  String get widgetsHint =>
      'Añade uno aquí o mantén pulsado un hueco de la pantalla de inicio y elige Widgets. Todos se pueden redimensionar.';

  @override
  String get widgetsPrivacy => 'Los widgets muestran tus datos a quien vea tu pantalla de inicio.';

  @override
  String get widgetsNoPin =>
      'Tu launcher no permite añadir widgets desde aquí. Mantén pulsado un hueco de la pantalla de inicio y elige Widgets.';

  @override
  String get widgetAdd => 'Añadir';

  @override
  String get widgetSets => 'Páginas completas';

  @override
  String get widgetSingle => 'Widgets sueltos';

  @override
  String get widgetDaySet => 'Página del día';

  @override
  String get widgetDaySetSub => 'Comida, entrenamiento, músculos y una estadística en un widget';

  @override
  String get widgetProgressSet => 'Página de progreso';

  @override
  String get widgetProgressSetSub => 'Entrenamiento, peso, calorías y mes en un widget';

  @override
  String get widgetFoodSub => 'Registra una comida, dicta o pregunta a la IA';

  @override
  String get widgetWorkoutSub => 'Empieza, registra series, omite o mueve';

  @override
  String get widgetStatistics => 'Estadísticas';

  @override
  String get widgetStatisticsSub => 'Un ejercicio, peso, calorías o récords';

  @override
  String get widgetMonthSub => 'Días en objetivo y entrenamientos';

  @override
  String get widgetMuscles => 'Equilibrio muscular';

  @override
  String get widgetMusclesSub => 'Series por músculo en los últimos 7 días';

  @override
  String get widgetPickStat => '¿Qué debe mostrar?';

  @override
  String get widgetPickFood => 'Botón del tamaño más pequeño';

  @override
  String widgetUnitLeft(String unit) {
    return '$unit restantes';
  }

  @override
  String widgetUnitOver(String unit) {
    return '$unit de más';
  }

  @override
  String get widgetLeft => 'quedan';

  @override
  String get widgetOver => 'de más';

  @override
  String get widgetLogged => 'Registrado';

  @override
  String get widgetUndo => 'Deshacer';

  @override
  String widgetSkipQ(String name) {
    return '¿Omitir $name?';
  }

  @override
  String get widgetKeep => 'Mantener';

  @override
  String get widgetTomorrow => 'Mañana';

  @override
  String get widgetOtherDay => 'Otro día';

  @override
  String get widgetOrderStays => 'El orden de tu plan no cambia.';

  @override
  String get widgetAfterThat => 'Después';

  @override
  String widgetSetOf(String n, String total) {
    return 'Serie $n de $total';
  }

  @override
  String get widgetLogSet => 'Registrar serie';

  @override
  String get widgetDoneToday => 'Hecho hoy';

  @override
  String widgetNextNamed(String name, String day) {
    return 'Siguiente: $name · $day';
  }

  @override
  String get widgetStartEarly => 'Empezar ya';

  @override
  String get widgetOpenApp => 'Abrir app';

  @override
  String get widgetBodyWeight => 'Peso corporal';

  @override
  String widgetAverage(String unit) {
    return '$unit de media';
  }

  @override
  String get widgetBalance => 'Balance energético';

  @override
  String get widgetBalanceShort => 'Balance';

  @override
  String get widgetLatestRecord => 'Último récord';

  @override
  String get widget3Months => '3 meses';

  @override
  String get widget7Days => '7 días';

  @override
  String get widget8Weeks => '8 semanas';

  @override
  String get widgetBestVolume => 'Mejor volumen';

  @override
  String get widgetLastDone => 'Última vez';

  @override
  String get widgetTarget => 'Objetivo';

  @override
  String get widgetToGo => 'Falta';

  @override
  String get widgetPerWeek => 'Por semana';

  @override
  String get widgetHighest => 'Máximo';

  @override
  String get widgetLowest => 'Mínimo';

  @override
  String get widgetWeighIns => 'Pesajes';

  @override
  String get widgetOnTarget => 'En objetivo';

  @override
  String get widgetOverTarget => 'Por encima';

  @override
  String get widgetUnderTarget => 'Por debajo';

  @override
  String widgetOfDays(String n, String total) {
    return '$n de $total';
  }

  @override
  String get widgetEaten => 'Ingesta';

  @override
  String get widgetWeekTotal => 'Semana';

  @override
  String get widgetFromWorkouts => 'Por entrenar';

  @override
  String get widgetDaysBelow => 'Días en negativo';

  @override
  String get widgetBestWeek => 'Mejor semana';

  @override
  String get widgetThisMonth => 'Este mes';

  @override
  String get widgetThisYear => 'Este año';

  @override
  String get widgetNoData => 'Aún sin datos';

  @override
  String get widgetLast7Days => 'Últimos 7 días';

  @override
  String get widgetMusclesWeek => 'Músculos, últimos 7 días';

  @override
  String get widgetLeastTrained => 'Menos entrenado';

  @override
  String get widgetLeast => 'Menos';

  @override
  String get widgetFront => 'Cuerpo de frente';

  @override
  String get widgetBack => 'Cuerpo de espaldas';

  @override
  String widgetMore(String what) {
    return 'Más $what';
  }

  @override
  String widgetLess(String what) {
    return 'Menos $what';
  }

  @override
  String get muscleChest => 'Pecho';

  @override
  String get muscleShoulders => 'Hombros';

  @override
  String get muscleTriceps => 'Tríceps';

  @override
  String get muscleBiceps => 'Bíceps';

  @override
  String get muscleForearms => 'Antebrazos';

  @override
  String get muscleAbs => 'Abdominales';

  @override
  String get muscleObliques => 'Oblicuos';

  @override
  String get muscleQuads => 'Cuádriceps';

  @override
  String get muscleHamstrings => 'Isquios';

  @override
  String get muscleGlutes => 'Glúteos';

  @override
  String get muscleCalves => 'Gemelos';

  @override
  String get muscleBack => 'Espalda';

  @override
  String get muscleTraps => 'Trapecios';

  @override
  String get muscleLowerBack => 'Lumbares';
}
