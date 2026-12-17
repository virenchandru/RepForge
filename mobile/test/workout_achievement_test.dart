import 'package:flutter_test/flutter_test.dart';
import 'package:repforge_mobile/data/auth_api.dart';
import 'package:repforge_mobile/models/workout_achievement.dart';

WorkoutSessionRecord workout({
  required int id,
  required List<WorkoutSessionEntry> entries,
}) {
  return WorkoutSessionRecord(
    id: id,
    title: 'Leg day',
    photoUrl: null,
    publishedAt: DateTime(2026, 12, 17),
    entries: entries,
  );
}

WorkoutSessionEntry squat({required int reps, required double weight}) {
  return WorkoutSessionEntry(
    exerciseName: 'Squat',
    setNumber: 1,
    reps: reps,
    weightKg: weight,
  );
}

void main() {
  test(
    'awards volume and estimated 1RM when reps improve at the same weight',
    () {
      final previous = workout(id: 1, entries: [squat(reps: 10, weight: 15)]);
      final current = workout(id: 2, entries: [squat(reps: 12, weight: 15)]);

      final achievements = detectWorkoutAchievements(
        workout: current,
        history: [current, previous],
      );

      expect(achievements.map((achievement) => achievement.type), [
        WorkoutAchievementType.bestVolume,
        WorkoutAchievementType.bestOneRepMax,
      ]);
      expect(achievements[0].value, 180);
      expect(achievements[1].value, closeTo(21, 0.001));
      expect(achievements[1].formattedValue, '21 kg');
    },
  );

  test('awards all three achievements for a heavier, higher-volume set', () {
    final previous = workout(id: 1, entries: [squat(reps: 10, weight: 15)]);
    final current = workout(id: 2, entries: [squat(reps: 10, weight: 20)]);

    final achievements = detectWorkoutAchievements(
      workout: current,
      history: [previous],
    );

    expect(achievements, hasLength(3));
    expect(achievements.map((achievement) => achievement.type), [
      WorkoutAchievementType.bestWeight,
      WorkoutAchievementType.bestVolume,
      WorkoutAchievementType.bestOneRepMax,
    ]);
  });

  test('does not award unchanged records or unweighted exercises', () {
    final previous = workout(
      id: 1,
      entries: [
        squat(reps: 10, weight: 15),
        const WorkoutSessionEntry(
          exerciseName: 'Plank',
          setNumber: 1,
          reps: 30,
          weightKg: null,
        ),
      ],
    );
    final current = workout(id: 2, entries: [squat(reps: 10, weight: 15)]);

    expect(
      detectWorkoutAchievements(workout: current, history: [previous]),
      isEmpty,
    );
  });
}
