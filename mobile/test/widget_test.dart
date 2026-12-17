import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge_mobile/data/auth_api.dart';
import 'package:repforge_mobile/data/auth_token_store.dart';
import 'package:repforge_mobile/data/theme_preference_store.dart';
import 'package:repforge_mobile/main.dart';

class _MemoryThemePreferenceStore extends ThemePreferenceStore {
  @override
  Future<ThemeMode> readThemeMode() async => ThemeMode.system;

  @override
  Future<void> writeThemeMode(ThemeMode mode) async {}
}

class _EmptyTokenStore implements AuthTokenStore {
  @override
  Future<void> deleteToken() async {}

  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> writeToken(String token) async {}
}

void main() {
  testWidgets('shows the RepForge authentication screen without a session', (
    tester,
  ) async {
    await tester.pumpWidget(
      RepForgeApp(
        authApi: AuthApi(),
        tokenStore: _EmptyTokenStore(),
        themePreferenceStore: _MemoryThemePreferenceStore(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
