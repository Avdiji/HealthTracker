/// JSON schemas of the `propose_*` tool inputs. Validation itself happens in `ProposalPayloads.normalize`.
abstract final class ProposalSchemas {
  static const _handoff = {
    'type': 'string',
    'description': 'The hand-off id from the user\'s message (e.g. "H-a1b2c3"), if there is one.',
  };

  static const _date = {'type': 'string', 'description': 'YYYY-MM-DD, local date'};
  static const _time = {'type': 'string', 'description': 'HH:mm, local time'};

  /// One dish as eaten: totals for the whole portion. Ingredients are plain text only.
  static const dish = {
    'type': 'object',
    'required': ['name', 'kcal'],
    'properties': {
      'name': {'type': 'string', 'description': 'What it is, e.g. "Chicken rice bowl"'},
      'grams': {'type': 'number', 'description': 'Estimated weight of the portion, if known'},
      'kcal': {'type': 'number', 'description': 'Total kcal of the portion'},
      'protein_g': {'type': 'number', 'description': 'Total protein of the portion'},
      'carbs_g': {'type': 'number'},
      'fat_g': {'type': 'number'},
      'ingredients': {
        'type': 'string',
        'description': 'Optional plain-text note of what is in it, e.g. "rice ~150 g, chicken ~120 g, teriyaki sauce"',
      },
    },
  };

  static const exercise = {
    'type': 'object',
    'required': ['name'],
    'properties': {
      'exercise_id': {'type': 'integer', 'description': 'Id from list_exercises when it already exists'},
      'name': {'type': 'string'},
      'muscle_groups': {
        'type': 'array',
        'items': {'type': 'string'},
      },
      'equipment': {'type': 'string', 'description': 'barbell, dumbbells, machine, bodyweight, …'},
      'category': {
        'type': 'string',
        'enum': ['legs', 'push', 'pull', 'core', 'cardio', 'other'],
      },
      'tracking_type': {
        'type': 'string',
        'enum': ['repsWeight', 'reps', 'time', 'distance'],
      },
      'notes': {'type': 'string'},
    },
  };

  static final workout = <String, dynamic>{
    'type': 'object',
    'required': ['name', 'exercises'],
    'properties': {
      'name': {'type': 'string'},
      'notes': {'type': 'string'},
      'exercises': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['name'],
          'properties': {
            ...(exercise['properties'] as Map<String, Object>),
            'sets': {'type': 'integer'},
            'reps': {'type': 'integer'},
            'weight_kg': {'type': 'number'},
            'duration_sec': {'type': 'integer'},
            'distance': {'type': 'number', 'description': 'km'},
          },
        },
      },
    },
  };

  static Map<String, dynamic> withHandoff(Map<String, dynamic> schema) => {
    ...schema,
    'properties': {...(schema['properties'] as Map), 'handoff_id': _handoff},
  };

  static final mealLog = withHandoff({
    'type': 'object',
    'required': ['meal', 'dishes'],
    'properties': {
      'meal': {
        'type': 'string',
        'enum': ['breakfast', 'lunch', 'dinner', 'snack'],
      },
      'day': _date,
      'time': _time,
      'dishes': {
        'type': 'array',
        'description': 'One element per dish or drink on the plate/photo, never one per ingredient',
        'items': dish,
      },
    },
  });

  static final exercises = withHandoff({
    'type': 'object',
    'required': ['exercises'],
    'properties': {
      'exercises': {'type': 'array', 'items': exercise},
    },
  });

  static final workoutTool = withHandoff(workout);

  static final sessionLog = withHandoff({
    'type': 'object',
    'required': ['sessions'],
    'properties': {
      'sessions': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['started_at', 'exercises'],
          'properties': {
            'name': {'type': 'string'},
            'started_at': {'type': 'string', 'description': 'ISO 8601 date-time'},
            'notes': {'type': 'string'},
            'kcal_burned': {'type': 'number'},
            'exercises': {
              'type': 'array',
              'items': {
                'type': 'object',
                'required': ['name', 'sets'],
                'properties': {
                  ...(exercise['properties'] as Map<String, Object>),
                  'sets': {
                    'type': 'array',
                    'items': {
                      'type': 'object',
                      'properties': {
                        'weight_kg': {'type': 'number'},
                        'reps': {'type': 'integer'},
                        'duration_sec': {'type': 'integer'},
                        'distance': {'type': 'number'},
                      },
                    },
                  },
                },
              },
            },
          },
        },
      },
    },
  });

  static final bodyEntry = withHandoff({
    'type': 'object',
    'required': ['entries'],
    'properties': {
      'entries': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['date'],
          'properties': {
            'date': _date,
            'weight_kg': {'type': 'number'},
            'waist_cm': {'type': 'number'},
            'chest_cm': {'type': 'number'},
            'arm_cm': {'type': 'number'},
            'hips_cm': {'type': 'number'},
            'note': {'type': 'string'},
          },
        },
      },
    },
  });

  static final intakeTargets = withHandoff({
    'type': 'object',
    'required': ['kcal', 'protein_g'],
    'properties': {
      'kcal': {'type': 'number'},
      'protein_g': {'type': 'number'},
      'carbs_g': {'type': 'number'},
      'rationale': {'type': 'string', 'description': 'One or two sentences shown to the user'},
    },
  });
}
