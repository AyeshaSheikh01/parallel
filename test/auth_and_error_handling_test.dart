import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallel/data/repositories/decision_repository.dart';
import 'package:parallel/data/services/firebase_auth_service.dart';
import 'package:parallel/features/profile/screens/sign_in_screen.dart';
import 'package:parallel/features/profile/screens/sign_up_screen.dart';
import 'package:parallel/main.dart';
import 'package:parallel/models/decision_session.dart';
import 'package:parallel/models/user_profile.dart';

class _FakeDecisionRepository implements DecisionRepository {
  @override
  Future<void> deleteSession(String id) async {}

  @override
  Future<List<DecisionSession>> fetchSessions() async => const [];

  @override
  Future<DecisionSession> saveSession(DecisionSession session) async => session;
}

class _FakeAuthService implements FirebaseAuthService {
  final _controller = StreamController<User?>.broadcast();
  bool shouldFailProfileUpdate = false;
  bool shouldFailPreferencesUpdate = false;
  UserProfile? lastSavedProfile;
  UserPreferences? lastSavedPreferences;

  @override
  Stream<User?> authStateChanges() => _controller.stream;

  @override
  User? get currentFirebaseUser => null;

  @override
  Future<UserProfile?> loadCurrentUserProfile() async => null;

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    return UserProfile(
      id: 'u1',
      displayName: 'Test User',
      email: email,
      roleLabel: 'Parallel Member',
      avatarInitials: 'TU',
    );
  }

  @override
  Future<void> signOut() async {
    _controller.add(null);
  }

  @override
  Future<UserProfile> signUp({
    required String displayName,
    required String email,
    required String password,
  }) async {
    return UserProfile(
      id: 'u1',
      displayName: displayName,
      email: email,
      roleLabel: 'Parallel Member',
      avatarInitials: 'TU',
    );
  }

  @override
  Future<void> updatePreferences(UserPreferences preferences) async {
    if (shouldFailPreferencesUpdate) {
      throw const AuthException('Network error saving preferences.');
    }
    lastSavedPreferences = preferences;
  }

  @override
  Future<void> updateUserProfile(UserProfile profile) async {
    if (shouldFailProfileUpdate) {
      throw const AuthException('Network error updating profile.');
    }
    lastSavedProfile = profile;
  }

  Future<void> dispose() => _controller.close();
}

void main() {
  testWidgets('FirebaseInitErrorApp renders user-friendly error screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const FirebaseInitErrorApp(errorDetails: 'Missing Android config'),
    );

    expect(find.text('Unable to start Parallel'), findsOneWidget);
    expect(find.textContaining('Firebase could not be initialized'), findsOneWidget);
    expect(find.text('Missing Android config'), findsOneWidget);
  });

  testWidgets('SignInScreen has no demo credentials or frontend demo wording', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SignInScreen()),
    );

    expect(find.text('ayesha@parallel.local'), findsNothing);
    expect(find.textContaining('frontend demo'), findsNothing);
    expect(find.textContaining('saved decisions'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  testWidgets('SignUpScreen has no frontend demo wording and validates input', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SignUpScreen()),
    );

    expect(find.textContaining('frontend demo'), findsNothing);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your display name'), findsOneWidget);
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  group('ParallelAppController profile & preferences error handling', () {
    late _FakeAuthService fakeAuth;
    late ParallelAppController controller;

    setUp(() async {
      fakeAuth = _FakeAuthService();
      controller = ParallelAppController(
        repository: _FakeDecisionRepository(),
        authService: fakeAuth,
        useMockDefaults: false,
      );
      await controller.signInWithEmail(
        email: 'user@example.com',
        password: 'password123',
      );
    });

    tearDown(() async {
      controller.dispose();
      await fakeAuth.dispose();
    });

    test('updateProfile rolls back and sets errorMessage on failure', () async {
      fakeAuth.shouldFailProfileUpdate = true;

      await expectLater(
        () => controller.updateProfile(
          displayName: 'New Name',
          email: 'user@example.com',
          roleLabel: 'Engineer',
        ),
        throwsA(isA<AuthException>()),
      );

      expect(controller.currentUser?.displayName, 'Test User');
      expect(controller.errorMessage, 'Network error updating profile.');
    });

    test('updateProfile persists changes on success', () async {
      await controller.updateProfile(
        displayName: 'Updated Name',
        email: 'user@example.com',
        roleLabel: 'Founder',
      );

      expect(controller.currentUser?.displayName, 'Updated Name');
      expect(controller.currentUser?.roleLabel, 'Founder');
      expect(fakeAuth.lastSavedProfile?.displayName, 'Updated Name');
      expect(controller.errorMessage, isNull);
    });

    test('updatePreferences rolls back and sets errorMessage on failure', () async {
      fakeAuth.shouldFailPreferencesUpdate = true;
      const updatedPrefs = UserPreferences(decisionReminders: false);

      await expectLater(
        () => controller.updatePreferences(updatedPrefs),
        throwsA(isA<AuthException>()),
      );

      expect(controller.currentUser?.preferences.decisionReminders, isTrue);
      expect(controller.errorMessage, 'Network error saving preferences.');
    });
  });
}
