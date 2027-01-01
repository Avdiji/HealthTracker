import '../../exercises/domain/exercise_entity.dart';

/// The muscles of the body figure in the muscle balance widget (F-HW-05).
enum Muscle {
  chest,
  shoulders,
  triceps,
  biceps,
  forearms,
  abs,
  obliques,
  quads,
  hamstrings,
  glutes,
  calves,
  back,
  traps,
  lowerBack,
}

/// Beginnings of words that name a muscle, in the five languages of the app and without accents. Users (and the AI)
/// write muscle groups as free text. The first match wins, so the more exact ones come first ("lower back" before
/// "back").
const _words = <(Muscle, List<String>)>[
  (
    Muscle.lowerBack,
    [
      'lower back',
      'unterer rucken',
      'unteren rucken',
      'lumbar',
      'lombair',
      'lombar',
      'erector',
      'ruckenstrecker',
      'bas du dos',
      'espalda baja',
    ],
  ),
  (Muscle.obliques, ['obliqu', 'oblicu', 'seitliche', 'schrage']),
  (
    Muscle.hamstrings,
    ['hamstring', 'beinbeuger', 'beinbizeps', 'ischio', 'isquio', 'femoral', 'biceps femoris', 'posterior thigh'],
  ),
  (Muscle.quads, ['quad', 'cuadricep', 'beinstrecker', 'vorderer oberschenkel']),
  (Muscle.glutes, ['glut', 'gesass', 'fess', 'hip thrust', 'hufte']),
  (Muscle.calves, ['cal', 'wade', 'mollet', 'gemel', 'pantorrilla', 'polpacc', 'soleus', 'gastrocnemius']),
  (Muscle.traps, ['trap', 'nacken', 'neck']),
  (
    Muscle.forearms,
    ['forearm', 'unterarm', 'avant-bras', 'avant bras', 'antebrazo', 'avambracc', 'grip', 'griff', 'brachioradialis'],
  ),
  (Muscle.triceps, ['tricep', 'trizeps', 'tricip']),
  (Muscle.biceps, ['bicep', 'bizeps', 'bicip', 'brachialis']),
  (Muscle.shoulders, ['shoulder', 'schulter', 'epaule', 'hombro', 'spall', 'delt']),
  (Muscle.chest, ['chest', 'pec', 'brust', 'poitrine', 'petto', 'torac']),
  (Muscle.abs, ['abs', 'abdom', 'abdo', 'bauch', 'addom', 'core', 'rumpf']),
  (
    Muscle.back,
    ['back', 'rucken', 'lat', 'dos', 'espalda', 'schiena', 'dorsal', 'dorso', 'rhomb', 'rhomboid', 'romboid'],
  ),
];

/// Groups that name several muscles at once.
const _groups = <(List<String>, List<Muscle>)>[
  (
    ['leg', 'bein', 'jambe', 'pierna', 'gamb', 'thigh', 'oberschenkel', 'cuisse', 'muslo', 'coscia'],
    [Muscle.quads, Muscle.hamstrings, Muscle.glutes],
  ),
  (['arm', 'bras', 'brazo', 'bracci'], [Muscle.biceps, Muscle.triceps]),
];

const _byCategory = {
  ExerciseCategory.legs: [Muscle.quads, Muscle.hamstrings, Muscle.glutes],
  ExerciseCategory.push: [Muscle.chest, Muscle.shoulders, Muscle.triceps],
  ExerciseCategory.pull: [Muscle.back, Muscle.biceps],
  ExerciseCategory.core: [Muscle.abs],
};

/// The muscle a free text names, or none.
List<Muscle> musclesNamed(String text) {
  final t = _plain(text).trim();
  if (t == 'po') return const [Muscle.glutes];
  bool has(List<String> words) => words.any((w) => RegExp('(^|[^a-z])${RegExp.escape(w)}').hasMatch(t));
  for (final (m, words) in _words) {
    if (has(words)) return [m];
  }
  for (final (words, m) in _groups) {
    if (has(words)) return m;
  }
  return const [];
}

/// What an exercise trains: its muscle groups, or what its category usually trains when none of them is known.
Set<Muscle> musclesOf(Exercise e) {
  final named = {for (final g in e.muscleGroups) ...musclesNamed(g)};
  return named.isNotEmpty ? named : {...?_byCategory[e.category]};
}

String _plain(String s) {
  const from = 'äàáâãöòóôõüùúûëèéêïìíîçñ', to = 'aaaaaooooouuuueeeeiiiicn';
  return s.toLowerCase().replaceAll('ß', 'ss').split('').map((c) {
    final i = from.indexOf(c);
    return i < 0 ? c : to[i];
  }).join();
}
