import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/auth_api.dart';
import '../data/exercise_catalog.dart';
import '../models/exercise.dart';
import '../models/profile_photo.dart';
import '../models/workout_planning.dart';
import '../models/workout_session.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';
import 'workout_home_screen.dart';
import 'workout_session_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    required this.user,
    required this.onUpdateProfile,
    required this.onLogout,
    required this.onPublishWorkout,
    required this.onLoadWorkoutHistory,
    required this.onLoadPreviousPerformance,
    required this.onLoadTemplates,
    required this.onSaveTemplate,
    required this.onDeleteTemplate,
    required this.onDuplicateTemplate,
    required this.onLoadPrograms,
    required this.onAdoptProgram,
    required this.onUpdateProgram,
    this.loadExercises = loadExerciseCatalog,
    this.isDarkMode = false,
    this.onThemeChanged = _ignoreThemeChange,
    this.themeMode,
    this.onThemeModeChanged,
    this.themePreferenceError,
    super.key,
  });

  final AppUser user;
  final Future<AppUser> Function(String name) onUpdateProfile;
  final Future<void> Function() onLogout;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final ThemeMode? themeMode;
  final Future<void> Function(ThemeMode)? onThemeModeChanged;
  final String? themePreferenceError;
  final Future<WorkoutSessionRecord> Function({
    required String title,
    required List<WorkoutSetPayload> entries,
    XFile? photo,
    int? workoutTemplateId,
    int? userTrainingProgramId,
    int? programDay,
  })
  onPublishWorkout;
  final Future<List<WorkoutSessionRecord>> Function() onLoadWorkoutHistory;
  final Future<PreviousPerformance?> Function({required String exerciseName})
  onLoadPreviousPerformance;
  final Future<List<WorkoutTemplate>> Function() onLoadTemplates;
  final Future<WorkoutTemplate> Function(WorkoutTemplate) onSaveTemplate;
  final Future<void> Function(int) onDeleteTemplate;
  final Future<WorkoutTemplate> Function(int) onDuplicateTemplate;
  final Future<List<UserTrainingProgram>> Function() onLoadPrograms;
  final Future<UserTrainingProgram> Function(String, List<ProgramDay>)
  onAdoptProgram;
  final Future<UserTrainingProgram> Function(
    int, {
    List<ProgramDay>? schedule,
    bool? isActive,
  })
  onUpdateProgram;
  final Future<List<Exercise>> Function() loadExercises;

  @override
  State<AppShell> createState() => _AppShellState();
}

void _ignoreThemeChange(bool _) {}

class _AppShellState extends State<AppShell> {
  final WorkoutSession _session = WorkoutSession();
  final _homeKey = GlobalKey<HomeScreenState>();
  final _progressKey = GlobalKey<ProgressScreenState>();
  ProfilePhoto? _profilePhoto;
  String? _workoutTitle;
  int? _workoutTemplateId;
  int? _userTrainingProgramId;
  int? _programDay;
  int _selectedIndex = 0;

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  Future<void> _launchWorkout({
    WorkoutTemplate? template,
    int? userTrainingProgramId,
    int? programDay,
    String? title,
  }) async {
    if (_session.hasUnsavedSets) {
      final shouldDiscard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard current workout?'),
          content: const Text(
            'Starting another session will clear the unsaved workout.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Start new'),
            ),
          ],
        ),
      );
      if (shouldDiscard != true || !mounted) return;
    }

    if (template == null) {
      _session.reset();
    } else {
      _session.loadTemplate(template);
    }
    setState(() {
      _workoutTitle = title ?? template?.name;
      _workoutTemplateId = template?.id;
      _userTrainingProgramId = userTrainingProgramId;
      _programDay = programDay;
      _selectedIndex = 1;
    });
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => WorkoutSessionScreen(
          session: _session,
          onPublish: widget.onPublishWorkout,
          onWorkoutPublished: _onWorkoutPublished,
          onLoadPreviousPerformance: widget.onLoadPreviousPerformance,
          loadWorkoutHistory: widget.onLoadWorkoutHistory,
          loadExercises: widget.loadExercises,
          initialTitle: _workoutTitle,
          workoutTemplateId: _workoutTemplateId,
          userTrainingProgramId: _userTrainingProgramId,
          programDay: _programDay,
        ),
      ),
    );
  }

  void _onWorkoutPublished() {
    setState(() => _selectedIndex = 2);
    Navigator.of(context).popUntil((route) => route.isFirst);
    unawaited(
      Future.wait([
        _progressKey.currentState?.load() ?? Future<void>.value(),
        _homeKey.currentState?.refresh() ?? Future<void>.value(),
      ]),
    );
  }

  void _onProfilePhotoChanged(ProfilePhoto photo) {
    setState(() => _profilePhoto = photo);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        key: _homeKey,
        user: widget.user,
        profilePhoto: _profilePhoto,
        onAddWorkout: () => _launchWorkout(),
        onOpenProfile: () => setState(() => _selectedIndex = 3),
        onSeeAll: () => setState(() => _selectedIndex = 2),
        loadWorkoutHistory: widget.onLoadWorkoutHistory,
      ),
      WorkoutHomeScreen(
        onStartEmpty: () => _launchWorkout(),
        onStartTemplate: (template) => _launchWorkout(template: template),
        onStartProgramDay: (program, day, template) => _launchWorkout(
          template: template,
          userTrainingProgramId: program.id,
          programDay: day.day,
          title: template?.name ?? day.label,
        ),
        loadTemplates: widget.onLoadTemplates,
        saveTemplate: widget.onSaveTemplate,
        deleteTemplate: widget.onDeleteTemplate,
        duplicateTemplate: widget.onDuplicateTemplate,
        loadPrograms: widget.onLoadPrograms,
        adoptProgram: widget.onAdoptProgram,
        updateProgram: widget.onUpdateProgram,
        loadHistory: widget.onLoadWorkoutHistory,
      ),
      ProgressScreen(
        key: _progressKey,
        loadHistory: widget.onLoadWorkoutHistory,
      ),
      ProfileScreen(
        user: widget.user,
        onUpdateProfile: widget.onUpdateProfile,
        profilePhoto: _profilePhoto,
        onProfilePhotoChanged: _onProfilePhotoChanged,
        onLogout: widget.onLogout,
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        themePreferenceError: widget.themePreferenceError,
        loadWorkoutHistory: widget.onLoadWorkoutHistory,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        top: false,
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center_rounded),
            label: 'Workout',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
