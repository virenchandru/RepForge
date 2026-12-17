import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:repforge_mobile/data/exercise_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('loads the open exercise illustration catalog', () async {
    final exercises = await loadExerciseCatalog();

    expect(exercises, hasLength(415));
    expect(exercises.first.name, 'Ab Wheel Rollout');

    final exercisesWithImages = exercises
        .where((exercise) => exercise.imageAsset != null)
        .toList();
    expect(exercisesWithImages, hasLength(415));

    for (final exercise in exercisesWithImages) {
      await rootBundle.load(exercise.imageAsset!);
      expect(exercise.primaryMuscles, isNotEmpty);
    }

    expect(
      exercises
          .where((exercise) => exercise.name == 'Barbell Bench Press')
          .single
          .imageAsset,
      'assets/exercises/bench-press-start.webp',
    );
    expect(
      exercises.where((exercise) => exercise.name == 'Plank').single.imageAsset,
      'assets/exercises/plank-hold.webp',
    );
  });
}
