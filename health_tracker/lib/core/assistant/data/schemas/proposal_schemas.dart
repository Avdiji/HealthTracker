/// JSON schemas of the `propose_*` tool inputs. Validation itself happens in `ProposalPayloads.normalize`.
abstract final class ProposalSchemas {
  static const _handoff = {
    'type': 'string',
    'description': 'The hand-off id from the user\'s message (e.g. "H-a1b2c3"), if there is one.',
  };

  static const _date = {'type': 'string', 'description': 'YYYY-MM-DD, local date'};
  static const _time = {'type': 'string', 'description': 'HH:mm, local time'};

  static const foodAmount = {
    'type': 'object',
    'required': ['name', 'grams'],
    'properties': {
      'name': {'type': 'string'},
      'grams': {'type': 'number', 'description': 'Amount in grams'},
      'food_id': {'type': 'integer', 'description': 'Id of a matching existing food from search_foods, if any'},
      'kcal_per_100g': {'type': 'number'},
      'protein_per_100g': {'type': 'number'},
      'carbs_per_100g': {'type': 'number'},
      'fat_per_100g': {'type': 'number'},
      'kcal': {'type': 'number', 'description': 'Alternative to kcal_per_100g: total kcal of this amount'},
      'protein_g': {'type': 'number', 'description': 'Alternative: total protein of this amount'},
      'carbs_g': {'type': 'number'},
      'fat_g': {'type': 'number'},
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
      'default_rest_sec': {'type': 'integer'},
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
            'rest_sec': {'type': 'integer'},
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
    'required': ['meal', 'items'],
    'properties': {
      'meal': {
        'type': 'string',
        'enum': ['breakfast', 'lunch', 'dinner', 'snack'],
      },
      'title': {'type': 'string', 'description': 'Short name of the meal, e.g. "Chicken rice bowl"'},
      'day': _date,
      'time': _time,
      'items': {'type': 'array', 'items': foodAmount},
    },
  });

  static final food = withHandoff({
    'type': 'object',
    'required': ['name', 'kcal_per_100g'],
    'properties': {
      'name': {'type': 'string'},
      'brand': {'type': 'string'},
      'barcode': {'type': 'string'},
      'kcal_per_100g': {'type': 'number'},
      'protein_per_100g': {'type': 'number'},
      'carbs_per_100g': {'type': 'number'},
      'fat_per_100g': {'type': 'number'},
      'servings': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['label', 'grams'],
          'properties': {
            'label': {'type': 'string'},
            'grams': {'type': 'number'},
          },
        },
      },
    },
  });

  static final dish = withHandoff({
    'type': 'object',
    'required': ['name', 'ingredients'],
    'properties': {
      'name': {'type': 'string'},
      'servings': {'type': 'number'},
      'notes': {'type': 'string'},
      'ingredients': {'type': 'array', 'items': foodAmount},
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

  static final plan = withHandoff({
    'type': 'object',
    'required': ['name', 'days'],
    'properties': {
      'name': {'type': 'string'},
      'goal': {'type': 'string'},
      'weeks': {'type': 'integer', 'description': '1 – 52'},
      'start_date': _date,
      'make_active': {'type': 'boolean', 'description': 'Default true'},
      'workouts': {'type': 'array', 'items': workout, 'description': 'New workout templates used by the plan'},
      'days': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['weekday'],
          'properties': {
            'weekday': {'type': 'integer', 'description': '1 = Monday … 7 = Sunday'},
            'workout': {'type': 'string', 'description': 'Name of a workout in "workouts" or an existing template'},
            'workout_id': {'type': 'integer', 'description': 'Id of an existing template (list_workouts)'},
            'time': _time,
          },
        },
      },
    },
  });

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
            'duration_min': {'type': 'integer'},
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
