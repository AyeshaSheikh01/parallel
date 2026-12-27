class UserPreferences {
  final bool decisionReminders;
  final bool weeklyReflectionDigest;
  final bool scenarioDepthMode;
  final bool localHistoryRetention;
  final bool analyticsConsent;

  const UserPreferences({
    this.decisionReminders = true,
    this.weeklyReflectionDigest = false,
    this.scenarioDepthMode = true,
    this.localHistoryRetention = true,
    this.analyticsConsent = false,
  });

  UserPreferences copyWith({
    bool? decisionReminders,
    bool? weeklyReflectionDigest,
    bool? scenarioDepthMode,
    bool? localHistoryRetention,
    bool? analyticsConsent,
  }) {
    return UserPreferences(
      decisionReminders: decisionReminders ?? this.decisionReminders,
      weeklyReflectionDigest:
          weeklyReflectionDigest ?? this.weeklyReflectionDigest,
      scenarioDepthMode: scenarioDepthMode ?? this.scenarioDepthMode,
      localHistoryRetention:
          localHistoryRetention ?? this.localHistoryRetention,
      analyticsConsent: analyticsConsent ?? this.analyticsConsent,
    );
  }
}

class UserProfile {
  final String id;
  final String displayName;
  final String email;
  final String roleLabel;
  final String avatarInitials;
  final UserPreferences preferences;

  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.roleLabel,
    required this.avatarInitials,
    this.preferences = const UserPreferences(),
  });

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? email,
    String? roleLabel,
    String? avatarInitials,
    UserPreferences? preferences,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      roleLabel: roleLabel ?? this.roleLabel,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      preferences: preferences ?? this.preferences,
    );
  }
}
