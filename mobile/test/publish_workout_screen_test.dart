import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge_mobile/data/auth_api.dart';
import 'package:repforge_mobile/models/workout_session.dart';
import 'package:repforge_mobile/screens/publish_workout_screen.dart';

void main() {
  testWidgets('publishes reps and weight entered with surrounding spaces', (
    tester,
  ) async {
    final session = WorkoutSession();
    addTearDown(session.dispose);
    final exercise = session.addExercise('Squat')!;
    session.updateSet(exercise.sets.single, reps: ' 8 ', weightKg: ' 40 ');
    WorkoutSetPayload? publishedEntry;

    await tester.pumpWidget(
      MaterialApp(
        home: PublishWorkoutScreen(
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
                publishedEntry = entries.single;
                return WorkoutSessionRecord(
                  id: 1,
                  title: title,
                  photoUrl: null,
                  publishedAt: DateTime(2026),
                  entries: const [],
                );
              },
        ),
      ),
    );

    await tester.tap(find.text('Publish workout'));
    await tester.pumpAndSettle();

    expect(publishedEntry?.reps, 8);
    expect(publishedEntry?.weightKg, 40);
    expect(find.byKey(const ValueKey<String>('publish-error')), findsNothing);
  });

  testWidgets('keeps publication errors visible and allows retry', (
    tester,
  ) async {
    final session = WorkoutSession();
    addTearDown(session.dispose);
    final exercise = session.addExercise('Squat')!;
    session.updateSet(exercise.sets.single, reps: '8');

    await tester.pumpWidget(
      MaterialApp(
        home: PublishWorkoutScreen(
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
                throw const AuthApiException('Server rejected the workout.');
              },
        ),
      ),
    );

    await tester.tap(find.text('Publish workout'));
    await tester.pumpAndSettle();

    expect(find.text('Server rejected the workout.'), findsNWidgets(2));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Publish workout'), findsOneWidget);
  });

  testWidgets('shows an actionable message for invalid reps', (tester) async {
    final session = WorkoutSession();
    addTearDown(session.dispose);
    session.addExercise('Squat');

    await tester.pumpWidget(
      MaterialApp(
        home: PublishWorkoutScreen(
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
                throw StateError('Should not publish invalid reps.');
              },
        ),
      ),
    );

    await tester.tap(find.text('Publish workout'));
    await tester.pumpAndSettle();

    expect(find.text('Periksa reps: isi angka 1–1000.'), findsNWidgets(2));
    expect(find.text('Publish workout'), findsOneWidget);
  });

  testWidgets('shows why publishing cannot proceed without a title', (
    tester,
  ) async {
    final session = WorkoutSession();
    addTearDown(session.dispose);
    final exercise = session.addExercise('Squat')!;
    session.updateSet(exercise.sets.single, reps: '8');
    var publishCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: PublishWorkoutScreen(
          session: session,
          onPublish:
              ({
                required title,
                required entries,
                photo,
                workoutTemplateId,
                userTrainingProgramId,
                programDay,
              }) async {
                publishCalled = true;
                throw StateError('Should not publish without a title.');
              },
        ),
      ),
    );

    await tester.tap(find.text('Publish workout'));
    await tester.pumpAndSettle();

    expect(find.text('Judul workout wajib diisi.'), findsNWidgets(3));
    expect(find.byKey(const ValueKey<String>('publish-error')), findsOneWidget);
    final errorText = tester.widget<Text>(
      find.text('Judul workout wajib diisi.').first,
    );
    expect(
      errorText.style?.color,
      Theme.of(tester.element(find.byType(Form))).colorScheme.error,
    );
    expect(publishCalled, isFalse);
  });
}
