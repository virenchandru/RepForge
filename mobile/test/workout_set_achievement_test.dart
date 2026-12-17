import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge_mobile/data/auth_api.dart';
import 'package:repforge_mobile/models/workout_session.dart';
import 'package:repforge_mobile/screens/workout_session_screen.dart';

void main() {
  testWidgets('shows new PRs after workout is saved, not when set is checked', (
    tester,
  ) async {
    final session = WorkoutSession();
    addTearDown(session.dispose);
    final squat = session.addExercise('Squat')!;
    final set = squat.sets.single;
    session.updateSet(set, reps: '12', weightKg: '15');
    WorkoutSessionRecord? savedWorkout;

    tester.view.physicalSize = const Size(900, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorkoutSessionScreen(
            session: session,
            initialTitle: 'Leg day',
            onPublish:
                ({
                  required title,
                  required entries,
                  photo,
                  workoutTemplateId,
                  userTrainingProgramId,
                  programDay,
                }) async {
                  savedWorkout = WorkoutSessionRecord(
                    id: 2,
                    title: title,
                    photoUrl: null,
                    publishedAt: DateTime(2026, 12, 17),
                    entries: entries
                        .map(
                          (entry) => WorkoutSessionEntry(
                            exerciseName: entry.exerciseName,
                            setNumber: entry.setNumber,
                            reps: entry.reps,
                            weightKg: entry.weightKg,
                          ),
                        )
                        .toList(),
                  );
                  return savedWorkout!;
                },
            onWorkoutPublished: () {},
            onLoadPreviousPerformance: ({required exerciseName}) async => null,
            loadWorkoutHistory: () async => [
              savedWorkout!,
              WorkoutSessionRecord(
                id: 1,
                title: 'Previous leg day',
                photoUrl: null,
                publishedAt: DateTime(2026, 12, 16),
                entries: const [
                  WorkoutSessionEntry(
                    exerciseName: 'Squat',
                    setNumber: 1,
                    reps: 10,
                    weightKg: 15,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey<String>('complete-set-${set.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Workout personal records'), findsNothing);

    await tester.ensureVisible(find.text('End Workout'));
    await tester.tap(find.text('End Workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publish workout'));
    await tester.pumpAndSettle();

    expect(find.text('Workout personal records'), findsOneWidget);
    expect(find.text('Best volume'), findsOneWidget);
    expect(find.text('180 kg·reps'), findsOneWidget);
    expect(find.text('Best estimated 1RM'), findsOneWidget);
    expect(find.text('21 kg'), findsOneWidget);

    await tester.tap(find.text('Nice!'));
    await tester.pumpAndSettle();
  });
}
