import 'dart:convert';

class WorkoutTemplateExercise {
  const WorkoutTemplateExercise({
    this.id,
    required this.exerciseName,
    required this.position,
    required this.targetSets,
    required this.targetReps,
    this.targetWeightKg,
  });

  final int? id;
  final String exerciseName;
  final int position;
  final int targetSets;
  final int targetReps;
  final double? targetWeightKg;

  factory WorkoutTemplateExercise.fromJson(Map<String, dynamic> json) {
    final rawWeight = json['target_weight_kg'];
    return WorkoutTemplateExercise(
      id: json['id'] as int?,
      exerciseName: json['exercise_name'] as String,
      position: json['position'] as int,
      targetSets: json['target_sets'] as int,
      targetReps: json['target_reps'] as int,
      targetWeightKg: rawWeight == null
          ? null
          : rawWeight is num
          ? rawWeight.toDouble()
          : double.parse(rawWeight as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'exercise_name': exerciseName,
    'target_sets': targetSets,
    'target_reps': targetReps,
    'target_weight_kg': targetWeightKg,
  };
}

class WorkoutTemplate {
  const WorkoutTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.exercises,
  });

  final int id;
  final String name;
  final String? description;
  final List<WorkoutTemplateExercise> exercises;

  factory WorkoutTemplate.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'] as List<dynamic>? ?? const [];
    return WorkoutTemplate(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      exercises: rawExercises
          .map(
            (exercise) => WorkoutTemplateExercise.fromJson(
              exercise as Map<String, dynamic>,
            ),
          )
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'exercises': exercises.map((exercise) => exercise.toJson()).toList(),
  };
}

class ProgramDay {
  const ProgramDay({required this.day, required this.label, this.templateId});

  final int day;
  final String label;
  final int? templateId;

  factory ProgramDay.fromJson(Map<String, dynamic> json) => ProgramDay(
    day: json['day'] as int,
    label: json['label'] as String,
    templateId: json['template_id'] as int?,
  );

  Map<String, dynamic> toJson() => {
    'day': day,
    'label': label,
    'template_id': templateId,
  };
}

class UserTrainingProgram {
  const UserTrainingProgram({
    required this.id,
    required this.programKey,
    required this.schedule,
    required this.isActive,
    required this.startsOn,
  });

  final int id;
  final String programKey;
  final List<ProgramDay> schedule;
  final bool isActive;
  final DateTime startsOn;

  factory UserTrainingProgram.fromJson(Map<String, dynamic> json) {
    final rawSchedule = json['schedule'];
    final schedule = rawSchedule is String
        ? _decodeScheduleString(rawSchedule)
        : (rawSchedule as List<dynamic>? ?? const [])
              .map((day) => ProgramDay.fromJson(day as Map<String, dynamic>))
              .toList(growable: false);
    final startsOn = json['starts_on'];
    return UserTrainingProgram(
      id: json['id'] as int,
      programKey: json['program_key'] as String,
      schedule: schedule,
      isActive: json['is_active'] as bool,
      startsOn: DateTime.parse(startsOn as String),
    );
  }

  static List<ProgramDay> _decodeScheduleString(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Invalid training schedule.');
    }
    return decoded
        .map((day) => ProgramDay.fromJson(day as Map<String, dynamic>))
        .toList(growable: false);
  }
}

class TrainingProgramDefinition {
  const TrainingProgramDefinition({
    required this.key,
    required this.name,
    required this.description,
    required this.frequency,
    required this.level,
    required this.schedule,
  });

  final String key;
  final String name;
  final String description;
  final String frequency;
  final String level;
  final List<ProgramDay> schedule;
}

const trainingProgramCatalog = [
  TrainingProgramDefinition(
    key: 'push_pull_legs',
    name: 'Push Pull Legs',
    description: 'Separate push, pull, and leg training for balanced volume.',
    frequency: '6 days / week',
    level: 'Intermediate',
    schedule: [
      ProgramDay(day: 1, label: 'Push'),
      ProgramDay(day: 2, label: 'Pull'),
      ProgramDay(day: 3, label: 'Legs'),
      ProgramDay(day: 4, label: 'Push'),
      ProgramDay(day: 5, label: 'Pull'),
      ProgramDay(day: 6, label: 'Legs'),
    ],
  ),
  TrainingProgramDefinition(
    key: 'upper_lower',
    name: 'Upper Lower',
    description: 'A practical balance of upper- and lower-body strength.',
    frequency: '4 days / week',
    level: 'Beginner to intermediate',
    schedule: [
      ProgramDay(day: 1, label: 'Upper Body'),
      ProgramDay(day: 2, label: 'Lower Body'),
      ProgramDay(day: 4, label: 'Upper Body'),
      ProgramDay(day: 5, label: 'Lower Body'),
    ],
  ),
  TrainingProgramDefinition(
    key: 'arnold_split',
    name: 'Arnold Split',
    description: 'Classic paired muscle-group sessions with high volume.',
    frequency: '6 days / week',
    level: 'Intermediate to advanced',
    schedule: [
      ProgramDay(day: 1, label: 'Chest & Back'),
      ProgramDay(day: 2, label: 'Shoulders & Arms'),
      ProgramDay(day: 3, label: 'Legs'),
      ProgramDay(day: 4, label: 'Chest & Back'),
      ProgramDay(day: 5, label: 'Shoulders & Arms'),
      ProgramDay(day: 6, label: 'Legs'),
    ],
  ),
  TrainingProgramDefinition(
    key: 'bro_split',
    name: 'Bro Split',
    description: 'Focus on one main muscle group in each workout.',
    frequency: '5 days / week',
    level: 'Intermediate',
    schedule: [
      ProgramDay(day: 1, label: 'Chest'),
      ProgramDay(day: 2, label: 'Back'),
      ProgramDay(day: 3, label: 'Shoulders'),
      ProgramDay(day: 4, label: 'Arms'),
      ProgramDay(day: 5, label: 'Legs'),
    ],
  ),
  TrainingProgramDefinition(
    key: 'full_body',
    name: 'Full Body',
    description: 'Train major movement patterns across the whole body.',
    frequency: '3 days / week',
    level: 'Beginner friendly',
    schedule: [
      ProgramDay(day: 1, label: 'Full Body A'),
      ProgramDay(day: 3, label: 'Full Body B'),
      ProgramDay(day: 5, label: 'Full Body C'),
    ],
  ),
  TrainingProgramDefinition(
    key: 'phul',
    name: 'PHUL',
    description: 'Pair power-focused days with hypertrophy training.',
    frequency: '4 days / week',
    level: 'Intermediate',
    schedule: [
      ProgramDay(day: 1, label: 'Upper Power'),
      ProgramDay(day: 2, label: 'Lower Power'),
      ProgramDay(day: 4, label: 'Upper Hypertrophy'),
      ProgramDay(day: 5, label: 'Lower Hypertrophy'),
    ],
  ),
];

TrainingProgramDefinition? trainingProgramForKey(String key) {
  for (final program in trainingProgramCatalog) {
    if (program.key == key) return program;
  }
  return null;
}
