import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_profile.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

class FirebaseAuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  FirebaseAuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  User? get currentFirebaseUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<UserProfile?> loadCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _fetchOrCreateProfile(user);
  }

  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw const AuthException('Unable to sign in right now. Please try again.');
      }
      return _fetchOrCreateProfile(user);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e));
    }
  }

  Future<UserProfile> signUp({
    required String displayName,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw const AuthException('Unable to create account right now.');
      }
      final trimmedName = displayName.trim();
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
      }
      return _fetchOrCreateProfile(user, fallbackName: trimmedName);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e));
    }
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('You must be signed in to update your profile.');
    }
    if (profile.displayName.isNotEmpty &&
        profile.displayName != user.displayName) {
      await user.updateDisplayName(profile.displayName);
    }
    final authEmail = (user.email ?? '').trim();
    final effectiveEmail = authEmail.isNotEmpty ? authEmail : profile.email.trim();
    try {
      await _firestore.collection('users').doc(user.uid).set(
        {
          'uid': user.uid,
          'display_name': profile.displayName,
          'email': effectiveEmail,
          'role_label': profile.roleLabel,
          'avatar_initials': profile.avatarInitials,
          'preferences': _preferencesToMap(profile.preferences),
          'updated_at': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } on FirebaseException catch (e) {
      throw AuthException(
        e.message ?? 'Unable to save your profile right now. Please try again.',
      );
    }
  }

  Future<void> updatePreferences(UserPreferences preferences) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore.collection('users').doc(user.uid).set(
      {
        'preferences': _preferencesToMap(preferences),
        'updated_at': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<UserProfile> _fetchOrCreateProfile(
    User user, {
    String? fallbackName,
  }) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final snap = await docRef.get();
    final data = snap.data();

    final email = (data?['email'] as String?)?.trim().isNotEmpty == true
        ? data!['email'] as String
        : (user.email ?? '');

    final rawName = (data?['display_name'] as String?)?.trim().isNotEmpty == true
        ? data!['display_name'] as String
        : (fallbackName?.trim().isNotEmpty == true
            ? fallbackName!.trim()
            : (user.displayName?.trim().isNotEmpty == true
                ? user.displayName!.trim()
                : _nameFromEmail(email)));

    final roleLabel = (data?['role_label'] as String?)?.trim().isNotEmpty == true
        ? data!['role_label'] as String
        : 'Parallel Member';

    final prefsMap = data?['preferences'] as Map<String, dynamic>?;
    final prefs = prefsMap != null
        ? UserPreferences(
            decisionReminders: prefsMap['decisionReminders'] as bool? ?? true,
            weeklyReflectionDigest:
                prefsMap['weeklyReflectionDigest'] as bool? ?? false,
            scenarioDepthMode: prefsMap['scenarioDepthMode'] as bool? ?? true,
            localHistoryRetention:
                prefsMap['localHistoryRetention'] as bool? ?? true,
            analyticsConsent: prefsMap['analyticsConsent'] as bool? ?? false,
          )
        : const UserPreferences();

    final initials = _deriveInitials(rawName);
    final profile = UserProfile(
      id: user.uid,
      displayName: rawName,
      email: email,
      roleLabel: roleLabel,
      avatarInitials: initials,
      preferences: prefs,
    );

    if (!snap.exists) {
      await docRef.set(
        {
          'uid': user.uid,
          'display_name': profile.displayName,
          'email': profile.email,
          'role_label': profile.roleLabel,
          'avatar_initials': profile.avatarInitials,
          'preferences': _preferencesToMap(profile.preferences),
          'created_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }

    return profile;
  }

  static Map<String, dynamic> _preferencesToMap(UserPreferences p) => {
        'decisionReminders': p.decisionReminders,
        'weeklyReflectionDigest': p.weeklyReflectionDigest,
        'scenarioDepthMode': p.scenarioDepthMode,
        'localHistoryRetention': p.localHistoryRetention,
        'analyticsConsent': p.analyticsConsent,
      };

  static String _nameFromEmail(String email) {
    final local = email.split('@').first.replaceAll(RegExp(r'[._-]+'), ' ').trim();
    if (local.isEmpty) return 'Parallel Explorer';
    return local
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static String _deriveInitials(String name) {
    final letters = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    return letters.isEmpty ? 'PE' : letters;
  }

  static String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Please choose a stronger password (at least 6 characters).';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
