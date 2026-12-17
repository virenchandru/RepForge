import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge_mobile/data/auth_api.dart';
import 'package:repforge_mobile/screens/app_shell.dart';
import 'package:repforge_mobile/screens/progress_screen.dart';
import 'package:repforge_mobile/screens/workout_history_detail_screen.dart';
import 'package:repforge_mobile/widgets/exercise_thumbnail.dart';

void main() {
  final session = WorkoutSessionRecord(
    id: 1,
    title: 'Strength Day',
    photoUrl: null,
    publishedAt: DateTime(2026, 10, 20, 12),
    entries: const [
      WorkoutSessionEntry(
        exerciseName: 'Squat',
        setNumber: 1,
        reps: 8,
        weightKg: 40,
      ),
      WorkoutSessionEntry(
        exerciseName: 'Squat',
        setNumber: 2,
        reps: 6,
        weightKg: null,
      ),
      WorkoutSessionEntry(
        exerciseName: 'Bench Press',
        setNumber: 1,
        reps: 10,
        weightKg: 22.5,
      ),
    ],
  );

  Future<void> openHistory(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          user: const AppUser(name: 'Test Athlete', email: 'test@example.com'),
          onUpdateProfile: (name) async =>
              AppUser(name: name, email: 'test@example.com'),
          onLogout: () async {},
          onPublishWorkout:
              ({
                required title,
                required entries,
                photo,
                workoutTemplateId,
                userTrainingProgramId,
                programDay,
              }) async {
                return session;
              },
          onLoadWorkoutHistory: () async => [session],
          onLoadPreviousPerformance: ({required exerciseName}) async => null,
          onLoadTemplates: () async => [],
          onSaveTemplate: (template) async => template,
          onDeleteTemplate: (_) async {},
          onDuplicateTemplate: (_) async => throw UnimplementedError(),
          onLoadPrograms: () async => [],
          onAdoptProgram: (_, _) async => throw UnimplementedError(),
          onUpdateProgram: (_, {schedule, isActive}) async =>
              throw UnimplementedError(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
  }

  testWidgets('history cards show set previews and a tap indicator', (
    tester,
  ) async {
    await openHistory(tester);

    expect(find.text('Personal records'), findsNothing);
    expect(find.text('Recent workouts'), findsOneWidget);
    expect(find.text('TOTAL TRAINING VOLUME'), findsNothing);
    expect(find.textContaining('kg best'), findsNothing);
    await tester.scrollUntilVisible(find.text('Strength Day'), 300);
    expect(find.text('Strength Day'), findsOneWidget);
    final localDate = MaterialLocalizations.of(
      tester.element(find.text('Strength Day')),
    ).formatMediumDate(session.publishedAt.toLocal());
    expect(find.textContaining(localDate), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(find.text('Squat · 8 reps · 40 kg'), findsOneWidget);
  });

  testWidgets('tapping a history card opens the recorded workout details', (
    tester,
  ) async {
    await openHistory(tester);

    await tester.scrollUntilVisible(find.text('Strength Day'), 300);
    await tester.tap(find.text('Strength Day'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkoutHistoryDetailScreen), findsOneWidget);
    expect(find.text('Workout Details'), findsOneWidget);
    expect(find.text('Strength Day'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.byType(ExerciseThumbnail), findsNWidgets(2));
    expect(find.text('REPS'), findsNWidgets(2));
    expect(find.text('WEIGHT'), findsNWidgets(2));
    expect(find.text('40 kg'), findsOneWidget);
    expect(find.text('22.5 kg'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.textContaining('null kg'), findsNothing);
  });

  testWidgets('recent workouts show every session in newest-first order', (
    tester,
  ) async {
    final sessions = [
      for (var index = 1; index <= 12; index++)
        WorkoutSessionRecord(
          id: index,
          title: 'Workout $index',
          photoUrl: null,
          publishedAt: DateTime(2026, 10, index),
          entries: const [],
        ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProgressScreen(loadHistory: () async => sessions)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Workout 1'), 300);
    expect(find.text('Workout 1'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Workout 12'), -300);
    final newestPosition = tester.getTopLeft(find.text('Workout 12')).dy;
    final nextNewestPosition = tester.getTopLeft(find.text('Workout 11')).dy;
    expect(newestPosition, lessThan(nextNewestPosition));
  });
}
