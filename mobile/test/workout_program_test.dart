import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge_mobile/models/workout_planning.dart';
import 'package:repforge_mobile/screens/workout_home_screen.dart';

void main() {
  testWidgets('adopted program remains visible in the workout list', (
    tester,
  ) async {
    final definition = trainingProgramCatalog.first;
    UserTrainingProgram? adoptedProgram;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WorkoutHomeScreen(
            onStartEmpty: () {},
            onStartTemplate: (_) {},
            onStartProgramDay: (_, _, _) {},
            loadTemplates: () async => [],
            saveTemplate: (template) async => template,
            deleteTemplate: (_) async {},
            duplicateTemplate: (_) async => throw UnimplementedError(),
            loadPrograms: () async =>
                adoptedProgram == null ? [] : [adoptedProgram!],
            adoptProgram: (programKey, schedule) async {
              adoptedProgram = UserTrainingProgram(
                id: 7,
                programKey: programKey,
                schedule: schedule,
                isActive: false,
                startsOn: DateTime(2026, 12, 13),
              );
              return adoptedProgram!;
            },
            updateProgram: (_, {schedule, isActive}) async => adoptedProgram!,
            loadHistory: () async => [],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(definition.name));
    await tester.pumpAndSettle();
    await tester.tap(find.text(definition.name));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adopt this program'));
    await tester.pumpAndSettle();
    expect(find.text('Your program is ready'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Adopted'), findsOneWidget);
  });

  testWidgets('adopting a built-in program exposes a usable workout day', (
    tester,
  ) async {
    final definition = trainingProgramCatalog.first;
    final adoptedProgram = UserTrainingProgram(
      id: 7,
      programKey: definition.key,
      schedule: definition.schedule,
      isActive: false,
      startsOn: DateTime(2026, 12, 13),
    );
    var startedProgramId = 0;
    ProgramDay? startedDay;
    UserTrainingProgram? visibleProgram;

    await tester.pumpWidget(
      MaterialApp(
        home: ProgramDetailsScreen(
          definition: definition,
          adopted: null,
          templates: const [],
          loadHistory: () async => [],
          onAdopt: (_, schedule) async => UserTrainingProgram(
            id: adoptedProgram.id,
            programKey: adoptedProgram.programKey,
            schedule: schedule,
            isActive: adoptedProgram.isActive,
            startsOn: adoptedProgram.startsOn,
          ),
          onUpdate: (_, {schedule, isActive}) async => adoptedProgram,
          onStartDay: (program, day, template) {
            startedProgramId = program.id;
            startedDay = day;
          },
          onProgramChanged: (program) => visibleProgram = program,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Adopt this program'));
    await tester.pumpAndSettle();

    expect(find.text('Your program is ready'), findsOneWidget);
    expect(visibleProgram?.id, adoptedProgram.id);
    expect(find.text('No template · starts empty'), findsNWidgets(2));
    expect(find.byTooltip('Start empty Push workout'), findsOneWidget);

    await tester.tap(find.byTooltip('Start empty Push workout'));
    expect(startedProgramId, adoptedProgram.id);
    expect(startedDay?.label, 'Push');
  });
}
