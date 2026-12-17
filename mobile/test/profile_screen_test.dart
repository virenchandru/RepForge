import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge_mobile/data/auth_api.dart';
import 'package:repforge_mobile/screens/profile_screen.dart';

void main() {
  const user = AppUser(name: 'Test Athlete', email: 'test@example.com');

  testWidgets('offers system, light, and dark appearance preferences', (
    tester,
  ) async {
    ThemeMode? selectedMode;
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          user: user,
          onUpdateProfile: (name) async =>
              AppUser(name: name, email: user.email),
          onLogout: () async {},
          loadWorkoutHistory: () async => [],
          isDarkMode: false,
          onThemeChanged: (_) {},
          onThemeModeChanged: (mode) async {
            selectedMode = mode;
          },
          themeMode: ThemeMode.system,
          profilePhoto: null,
          onProfilePhotoChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    expect(find.text('System default'), findsWidgets);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(selectedMode, ThemeMode.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saves profile name and closes editor without widget errors', (
    tester,
  ) async {
    String? savedName;
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          user: user,
          onUpdateProfile: (name) async {
            savedName = name;
            return AppUser(name: name, email: user.email);
          },
          onLogout: () async {},
          loadWorkoutHistory: () async => [],
          isDarkMode: false,
          onThemeChanged: (_) {},
          profilePhoto: null,
          onProfilePhotoChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit profile').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Display name',
      ),
      'New Athlete',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(savedName, 'New Athlete');
    expect(find.text('New Athlete'), findsOneWidget);
    expect(find.text('Edit profile'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps editor open and displays profile save errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          user: user,
          onUpdateProfile: (_) async {
            throw const AuthApiException('Could not update profile.');
          },
          onLogout: () async {},
          loadWorkoutHistory: () async => [],
          isDarkMode: false,
          onThemeChanged: (_) {},
          profilePhoto: null,
          onProfilePhotoChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit profile').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Display name',
      ),
      'New Athlete',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Could not update profile.'), findsOneWidget);
    expect(find.text('Edit profile'), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not save a blank display name', (tester) async {
    var saveCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          user: user,
          onUpdateProfile: (name) async {
            saveCalls++;
            return AppUser(name: name, email: user.email);
          },
          onLogout: () async {},
          loadWorkoutHistory: () async => [],
          isDarkMode: false,
          onThemeChanged: (_) {},
          profilePhoto: null,
          onProfilePhotoChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit profile').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Display name',
      ),
      '   ',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(saveCalls, 0);
    expect(find.text('Display name cannot be empty.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'shows unique exercise count instead of duplicate session stats',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(
            user: user,
            onUpdateProfile: (name) async =>
                AppUser(name: name, email: user.email),
            onLogout: () async {},
            loadWorkoutHistory: () async => [
              WorkoutSessionRecord(
                id: 1,
                title: 'Push day',
                photoUrl: null,
                publishedAt: DateTime(2026),
                entries: const [
                  WorkoutSessionEntry(
                    exerciseName: 'Bench Press',
                    setNumber: 1,
                    reps: 8,
                    weightKg: 40,
                  ),
                  WorkoutSessionEntry(
                    exerciseName: 'bench press',
                    setNumber: 2,
                    reps: 6,
                    weightKg: 45,
                  ),
                  WorkoutSessionEntry(
                    exerciseName: 'Shoulder Press',
                    setNumber: 1,
                    reps: 10,
                    weightKg: 20,
                  ),
                ],
              ),
            ],
            isDarkMode: false,
            onThemeChanged: (_) {},
            profilePhoto: null,
            onProfilePhotoChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1'), findsWidgets);
      expect(find.text('2'), findsWidgets);
      expect(find.text('Workouts'), findsOneWidget);
      expect(find.text('Exercises'), findsOneWidget);
      expect(find.text('Training sessions'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
