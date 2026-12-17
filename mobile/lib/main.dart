import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'data/auth_api.dart';
import 'data/auth_token_store.dart';
import 'data/theme_preference_store.dart';
import 'models/workout_planning.dart';
import 'screens/auth_screen.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RepForgeApp());
}

class RepForgeApp extends StatefulWidget {
  const RepForgeApp({
    this.authApi,
    this.tokenStore,
    this.themePreferenceStore,
    super.key,
  });

  final AuthApi? authApi;
  final AuthTokenStore? tokenStore;
  final ThemePreferenceStore? themePreferenceStore;

  @override
  State<RepForgeApp> createState() => _RepForgeAppState();
}

class _RepForgeAppState extends State<RepForgeApp> {
  late final AuthApi _authApi = widget.authApi ?? AuthApi();
  late final AuthTokenStore _tokenStore =
      widget.tokenStore ?? SecureAuthTokenStore();
  late final ThemePreferenceStore _themePreferenceStore =
      widget.themePreferenceStore ?? ThemePreferenceStore();
  final _navigatorKey = GlobalKey<NavigatorState>();
  AppUser? _user;
  String? _token;
  bool _isRestoringSession = true;
  ThemeMode _themeMode = ThemeMode.system;
  String? _themePreferenceError;
  String? _restoreError;

  @override
  void initState() {
    super.initState();
    _restoreSession();
    _restoreThemePreference();
  }

  Future<void> _restoreThemePreference() async {
    try {
      final themeMode = await _themePreferenceStore.readThemeMode();
      if (mounted) setState(() => _themeMode = themeMode);
    } on PlatformException {
      if (mounted) {
        setState(
          () => _themePreferenceError =
              'Appearance preference could not be loaded.',
        );
      }
    }
  }

  Future<void> _onThemeModeChanged(ThemeMode themeMode) async {
    try {
      await _themePreferenceStore.writeThemeMode(themeMode);
      if (mounted) {
        setState(() {
          _themeMode = themeMode;
          _themePreferenceError = null;
        });
      }
    } on PlatformException {
      if (mounted) {
        setState(
          () => _themePreferenceError =
              'Appearance preference could not be saved.',
        );
      }
      rethrow;
    }
  }

  Future<void> _restoreSession() async {
    setState(() {
      _isRestoringSession = true;
      _restoreError = null;
    });
    try {
      final token = await _tokenStore.readToken();
      if (token == null || token.isEmpty) {
        if (mounted) setState(() => _isRestoringSession = false);
        return;
      }

      final user = await _authApi.getCurrentUser(token: token);
      if (!mounted) return;
      setState(() {
        _token = token;
        _user = user;
        _isRestoringSession = false;
      });
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) {
        try {
          await _tokenStore.deleteToken();
        } on PlatformException {
          if (mounted) {
            setState(() {
              _restoreError =
                  'Token tidak valid dan sesi tersimpan tidak dapat dihapus.';
              _isRestoringSession = false;
            });
          }
          return;
        }
        if (mounted) {
          setState(() {
            _token = null;
            _user = null;
            _isRestoringSession = false;
          });
        }
      } else if (mounted) {
        setState(() {
          _restoreError = error.message;
          _isRestoringSession = false;
        });
      }
    } on PlatformException {
      if (mounted) {
        setState(() {
          _restoreError = 'Sesi tersimpan tidak dapat dibaca dengan aman.';
          _isRestoringSession = false;
        });
      }
    }
  }

  Future<void> _onAuthenticated(AppUser user, String token) async {
    try {
      await _tokenStore.writeToken(token);
    } on PlatformException {
      throw const AuthApiException(
        'Sesi tidak dapat disimpan dengan aman. Coba lagi.',
      );
    }
    if (!mounted) return;
    setState(() {
      _user = user;
      _token = token;
    });
  }

  Future<void> _onLogout() async {
    final token = _token;
    try {
      if (token != null) await _authApi.logout(token);
    } on AuthApiException catch (error) {
      if (!error.isUnauthenticated) rethrow;
    } finally {
      try {
        await _tokenStore.deleteToken();
      } on PlatformException {
        if (mounted) _clearSessionState();
        throw const AuthApiException(
          'Sesi berakhir, tetapi token tersimpan tidak dapat dihapus.',
        );
      }
      if (mounted) _clearSessionState();
    }
  }

  Future<void> _expireSession() async {
    try {
      await _tokenStore.deleteToken();
    } on PlatformException {
      throw const AuthApiException(
        'Sesi berakhir, tetapi token tersimpan tidak dapat dihapus.',
      );
    } finally {
      if (mounted) _clearSessionState();
    }
  }

  void _clearSessionState() {
    setState(() {
      _user = null;
      _token = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    });
  }

  Future<WorkoutSessionRecord> _onWorkoutPublished({
    required String title,
    required List<WorkoutSetPayload> entries,
    XFile? photo,
    int? workoutTemplateId,
    int? userTrainingProgramId,
    int? programDay,
  }) async {
    final token = _token;
    if (token == null) {
      throw const AuthApiException(
        'Sesi berakhir. Masuk kembali untuk memublikasikan.',
      );
    }
    try {
      return await _authApi.publishWorkoutSession(
        token: token,
        title: title,
        entries: entries,
        photo: photo,
        workoutTemplateId: workoutTemplateId,
        userTrainingProgramId: userTrainingProgramId,
        programDay: programDay,
      );
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  Future<List<WorkoutSessionRecord>> _onLoadWorkoutHistory() async {
    final token = _token;
    if (token == null) {
      throw const AuthApiException(
        'Sesi berakhir. Masuk kembali untuk melihat riwayat.',
      );
    }
    try {
      return await _authApi.getWorkoutSessions(token: token);
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  Future<PreviousPerformance?> _onLoadPreviousPerformance({
    required String exerciseName,
  }) async {
    final token = _token;
    if (token == null) {
      throw const AuthApiException(
        'Sesi berakhir. Masuk kembali untuk melihat performa sebelumnya.',
      );
    }

    try {
      return await _authApi.getPreviousPerformance(
        token: token,
        exerciseName: exerciseName,
      );
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  Future<AppUser> _onUpdateProfile(String name) async {
    try {
      final user = await _authApi.updateProfile(
        token: _accessToken,
        name: name,
      );
      if (mounted) setState(() => _user = user);
      return user;
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  String get _accessToken {
    final token = _token;
    if (token == null) {
      throw const AuthApiException('Sesi berakhir. Masuk kembali.');
    }
    return token;
  }

  Future<List<WorkoutTemplate>> _onLoadTemplates() async {
    try {
      return await _authApi.getWorkoutTemplates(token: _accessToken);
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  Future<WorkoutTemplate> _onSaveTemplate(WorkoutTemplate template) async {
    try {
      return await _authApi.saveWorkoutTemplate(
        token: _accessToken,
        template: template,
      );
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  Future<void> _onDeleteTemplate(int templateId) async {
    try {
      await _authApi.deleteWorkoutTemplate(
        token: _accessToken,
        templateId: templateId,
      );
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  Future<WorkoutTemplate> _onDuplicateTemplate(int templateId) async {
    try {
      return await _authApi.duplicateWorkoutTemplate(
        token: _accessToken,
        templateId: templateId,
      );
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  Future<List<UserTrainingProgram>> _onLoadPrograms() async {
    try {
      return await _authApi.getTrainingPrograms(token: _accessToken);
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  Future<UserTrainingProgram> _onAdoptProgram(
    String programKey,
    List<ProgramDay> schedule,
  ) async {
    try {
      return await _authApi.adoptTrainingProgram(
        token: _accessToken,
        programKey: programKey,
        schedule: schedule,
      );
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  Future<UserTrainingProgram> _onUpdateProgram(
    int programId, {
    List<ProgramDay>? schedule,
    bool? isActive,
  }) async {
    try {
      return await _authApi.updateTrainingProgram(
        token: _accessToken,
        programId: programId,
        schedule: schedule,
        isActive: isActive,
      );
    } on AuthApiException catch (error) {
      if (error.isUnauthenticated) await _expireSession();
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'RepForge',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      themeAnimationDuration: const Duration(milliseconds: 220),
      themeAnimationCurve: Curves.easeInOutCubic,
      home: _isRestoringSession
          ? const _SessionLoadingScreen()
          : _restoreError != null
          ? _SessionRestoreError(
              message: _restoreError!,
              onRetry: _restoreSession,
            )
          : _user == null
          ? AuthScreen(api: _authApi, onAuthenticated: _onAuthenticated)
          : AppShell(
              user: _user!,
              onUpdateProfile: _onUpdateProfile,
              onLogout: _onLogout,
              isDarkMode: _themeMode == ThemeMode.dark,
              onThemeChanged: (isDarkMode) => _onThemeModeChanged(
                isDarkMode ? ThemeMode.dark : ThemeMode.light,
              ),
              themeMode: _themeMode,
              onThemeModeChanged: _onThemeModeChanged,
              themePreferenceError: _themePreferenceError,
              onPublishWorkout: _onWorkoutPublished,
              onLoadWorkoutHistory: _onLoadWorkoutHistory,
              onLoadPreviousPerformance: _onLoadPreviousPerformance,
              onLoadTemplates: _onLoadTemplates,
              onSaveTemplate: _onSaveTemplate,
              onDeleteTemplate: _onDeleteTemplate,
              onDuplicateTemplate: _onDuplicateTemplate,
              onLoadPrograms: _onLoadPrograms,
              onAdoptProgram: _onAdoptProgram,
              onUpdateProgram: _onUpdateProgram,
            ),
    );
  }
}

class _SessionLoadingScreen extends StatelessWidget {
  const _SessionLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  gradient: AppGradients.iridescent(context),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  Icons.fitness_center_rounded,
                  size: 34,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'REP FORGE',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Restoring your training space',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionRestoreError extends StatelessWidget {
  const _SessionRestoreError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off_rounded, color: colors.error, size: 34),
                  const SizedBox(height: 16),
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
