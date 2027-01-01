/// JSON schemas of the `propose_*` tool inputs. Validation itself happens in `ProposalPayloads.normalize`.
abstract final class ProposalSchemas {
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

  static const mealLog = <String, dynamic>{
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
  };

  static const exercises = <String, dynamic>{
    'type': 'object',
    'required': ['exercises'],
    'properties': {
      'exercises': {'type': 'array', 'items': exercise},
    },
  };

  static final sessionLog = <String, dynamic>{
    'type': 'object',
    'required': ['sessions'],
    'properties': {
      'sessions': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['started_at', 'exercises'],
          'properties': {
            'name': {'type': 'string', 'description': 'Leave out for a single exercise'},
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
  };

  static const workoutPlan = <String, dynamic>{
    'type': 'object',
    'required': ['plans'],
    'properties': {
      'plans': {
        'type': 'array',
        'description': 'One element per workout, or one of type "order" for the whole repeating order',
        'items': {
          'type': 'object',
          'required': ['type'],
          'properties': {
            'type': {
              'type': 'string',
              'enum': ['weekdays', 'interval', 'order', 'none'],
              'description': '"none" removes the plan of the workout',
            },
            'workout_id': {'type': 'integer', 'description': 'Id from list_workouts (not for "order")'},
            'name': {'type': 'string', 'description': 'Name of the workout when it has no id yet'},
            'weekdays': {
              'type': 'array',
              'items': {
                'type': 'string',
                'enum': ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'],
              },
            },
            'every_days': {'type': 'integer', 'description': 'For "interval": 1 – 60'},
            'start': {
              'type': 'string',
              'description': 'YYYY-MM-DD: first day of an interval, or of the first entry of the order. Default today',
            },
            'order': {
              'type': 'array',
              'description': 'For "order": workouts and rest days in sequence, one per day, then from the start again',
              'items': {
                'type': 'object',
                'properties': {
                  'workout_id': {'type': 'integer'},
                  'name': {'type': 'string'},
                  'rest': {'type': 'boolean', 'description': 'true for a rest day'},
                },
              },
            },
          },
        },
      },
    },
  };

  static const bodyEntry = <String, dynamic>{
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
  };

  static const intakeTargets = <String, dynamic>{
    'type': 'object',
    'required': ['kcal', 'protein_g'],
    'properties': {
      'kcal': {'type': 'number'},
      'protein_g': {'type': 'number'},
      'carbs_g': {'type': 'number'},
      'rationale': {'type': 'string', 'description': 'One or two sentences shown to the user'},
    },
  };

  static const _recordType = {
    'type': 'string',
    'enum': ['food_entry', 'exercise', 'workout', 'session', 'body_entry'],
  };

  static const _record = {
    'type': _recordType,
    'id': {'type': 'integer', 'description': 'Id from the read tools'},
  };

  static final edit = <String, dynamic>{
    'type': 'object',
    'required': ['changes'],
    'properties': {
      'rationale': {
        'type': 'string',
        'description': 'Why, briefly, shown to the user. One short sentence per changed exercise',
      },
      'changes': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['type', 'id', 'set'],
          'properties': {
            ..._record,
            'set': {
              'type': 'object',
              'description':
                  'Only the fields to change, named as in the read tools. food_entry: day, time, meal, name, grams, kcal, '
                  'protein_g, carbs_g, fat_g, note (totals for the portion: when grams change, give the new totals too). '
                  'exercise: name, muscle_groups, equipment, category, notes. '
                  'workout: name, notes, exercises. session: name, started_at, notes, kcal_burned, exercises (with all '
                  'sets). body_entry: weight_kg, waist_cm, chest_cm, arm_cm, hips_cm, note. '
                  '"exercises" replaces the whole list, so include the ones that stay.',
            },
          },
        },
      },
    },
  };

  static const delete = <String, dynamic>{
    'type': 'object',
    'required': ['items'],
    'properties': {
      'items': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['type', 'id'],
          'properties': _record,
        },
      },
    },
  };
}
