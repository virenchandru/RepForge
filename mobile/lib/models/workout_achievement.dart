import '../data/auth_api.dart';

enum WorkoutAchievementType { bestWeight, bestVolume, bestOneRepMax }

class WorkoutAchievement {
  const WorkoutAchievement({
    required this.type,
    required this.exerciseName,
    required this.value,
  });

  final WorkoutAchievementType type;
  final String exerciseName;
  final double value;

  String get label => switch (type) {
    WorkoutAchievementType.bestWeight => 'Best weight',
    WorkoutAchievementType.bestVolume => 'Best volume',
    WorkoutAchievementType.bestOneRepMax => 'Best estimated 1RM',
  };

  String get formattedValue {
    final number = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
    return switch (type) {
      WorkoutAchievementType.bestWeight => '$number kg',
      WorkoutAchievementType.bestVolume => '$number kg·reps',
      WorkoutAchievementType.bestOneRepMax => '$number kg',
    };
  }
}

List<WorkoutAchievement> detectWorkoutAchievements({
  required WorkoutSessionRecord workout,
  required List<WorkoutSessionRecord> history,
}) {
  final current = _sessionMetrics(workout);
  final previous = <String, _ExerciseMetrics>{};

  for (final session in history) {
    if (identical(session, workout) || session.id == workout.id) continue;
    for (final entry in _sessionMetrics(session).entries) {
      final existing = previous[entry.key];
      previous[entry.key] = existing == null
          ? entry.value
          : existing.maximum(entry.value);
    }
  }

  final achievements = <WorkoutAchievement>[];
  for (final entry in current.entries) {
    final oldBest = previous[entry.key];
    final currentBest = entry.value;
    if (currentBest.weight > (oldBest?.weight ?? 0)) {
      achievements.add(
        WorkoutAchievement(
          type: WorkoutAchievementType.bestWeight,
          exerciseName: entry.key,
          value: currentBest.weight,
        ),
      );
    }
    if (currentBest.volume > (oldBest?.volume ?? 0)) {
      achievements.add(
        WorkoutAchievement(
          type: WorkoutAchievementType.bestVolume,
          exerciseName: entry.key,
          value: currentBest.volume,
        ),
      );
    }
    if (currentBest.oneRepMax > (oldBest?.oneRepMax ?? 0)) {
      achievements.add(
        WorkoutAchievement(
          type: WorkoutAchievementType.bestOneRepMax,
          exerciseName: entry.key,
          value: currentBest.oneRepMax,
        ),
      );
    }
  }
  return achievements;
}

Map<String, _ExerciseMetrics> _sessionMetrics(WorkoutSessionRecord session) {
  final metrics = <String, _ExerciseMetrics>{};
  for (final entry in session.entries) {
    final weight = entry.weightKg;
    if (weight == null || weight <= 0 || entry.reps <= 0) continue;

    final current = metrics.putIfAbsent(
      entry.exerciseName,
      _ExerciseMetrics.new,
    );
    current
      ..weight = current.weight > weight ? current.weight : weight
      ..volume += weight * entry.reps;
    final estimatedOneRepMax = weight * (1 + entry.reps / 30);
    if (estimatedOneRepMax > current.oneRepMax) {
      current.oneRepMax = estimatedOneRepMax;
    }
  }
  return metrics;
}

class _ExerciseMetrics {
  double weight = 0;
  double volume = 0;
  double oneRepMax = 0;

  _ExerciseMetrics maximum(_ExerciseMetrics other) => _ExerciseMetrics()
    ..weight = weight > other.weight ? weight : other.weight
    ..volume = volume > other.volume ? volume : other.volume
    ..oneRepMax = oneRepMax > other.oneRepMax ? oneRepMax : other.oneRepMax;
}
