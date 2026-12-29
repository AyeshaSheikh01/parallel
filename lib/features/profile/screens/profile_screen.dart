import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/parallel_button.dart';
import '../../../core/widgets/parallel_card.dart';
import '../../../core/widgets/parallel_text_field.dart';
import '../../../data/repositories/decision_repository.dart';
import '../../../models/user_profile.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showEditProfileSheet(
    BuildContext context,
    UserProfile user,
  ) async {
    final nameCtrl = TextEditingController(text: user.displayName);
    final emailCtrl = TextEditingController(text: user.email);
    final roleCtrl = TextEditingController(text: user.roleLabel);
    final controller = ParallelControllerScope.of(context);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit profile',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ParallelTextField(
              controller: nameCtrl,
              label: 'Display name',
              hintText: 'Your name',
            ),
            const SizedBox(height: 12),
            ParallelTextField(
              controller: emailCtrl,
              label: 'Email',
              hintText: 'you@example.com',
              readOnly: !controller.isUsingMockBackend,
            ),
            const SizedBox(height: 12),
            ParallelTextField(
              controller: roleCtrl,
              label: 'Focus / Role',
              hintText: 'Student, designer, founder...',
            ),
            const SizedBox(height: 20),
            ParallelButton(
              label: 'Save Changes',
              fullWidth: true,
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(ctx);
                try {
                  await controller.updateProfile(
                    displayName: nameCtrl.text,
                    email: emailCtrl.text,
                    roleLabel: roleCtrl.text,
                  );
                  if (navigator.canPop()) navigator.pop();
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        controller.isUsingMockBackend
                            ? 'Profile updated locally.'
                            : 'Profile updated.',
                      ),
                    ),
                  );
                } catch (e) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('Could not update profile: $e')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ParallelControllerScope.of(context);
    final user = controller.currentUser;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: user == null
                ? _GuestProfileView()
                : _AuthenticatedProfileView(
                    user: user,
                    onEditProfile: () => _showEditProfileSheet(context, user),
                    onUpdatePreferences: (prefs) async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await controller.updatePreferences(prefs);
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('Could not save preferences: $e'),
                          ),
                        );
                      }
                    },
                    onSignOut: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await controller.signOut();
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(content: Text('Could not sign out: $e')),
                        );
                      }
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _GuestProfileView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profile',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        ParallelCard(
          highlighted: true,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome to Parallel',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Sign in or create an account to keep your decision reports, preferences, and scenario comparisons synced.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              ParallelButton(
                label: 'Sign In',
                fullWidth: true,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SignInScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              ParallelButton(
                label: 'Create Account',
                variant: ParallelButtonVariant.secondary,
                fullWidth: true,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SignUpScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ParallelCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Benefits of an account',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
              SizedBox(height: 12),
              _BenefitRow(
                icon: Icons.bookmark_outline_rounded,
                title: 'Save final decision reports',
                subtitle: 'Revisit your trade-offs whenever priorities evolve.',
              ),
              SizedBox(height: 12),
              _BenefitRow(
                icon: Icons.insights_outlined,
                title: 'Personal decision patterns',
                subtitle:
                    'Spot recurring themes across education, career, and life choices.',
              ),
              SizedBox(height: 12),
              _BenefitRow(
                icon: Icons.tune_rounded,
                title: 'Tailored scenario depth',
                subtitle:
                    'Customize reflection reminders and privacy preferences.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _BenefitRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primaryAccent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primaryAccent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AuthenticatedProfileView extends StatelessWidget {
  final UserProfile user;
  final VoidCallback onEditProfile;
  final ValueChanged<UserPreferences> onUpdatePreferences;
  final VoidCallback onSignOut;

  const _AuthenticatedProfileView({
    required this.user,
    required this.onEditProfile,
    required this.onUpdatePreferences,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final prefs = user.preferences;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profile',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        ParallelCard(
          highlighted: true,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                ),
                child: Center(
                  child: Text(
                    user.avatarInitials,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.roleLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEditProfile,
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit profile',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ParallelCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Preferences',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Deep scenario analysis'),
                subtitle: const Text(
                  'Include short-term & long-term branch breakdowns',
                  style: TextStyle(fontSize: 12.5, color: AppColors.secondaryText),
                ),
                value: prefs.scenarioDepthMode,
                activeThumbColor: AppColors.primaryAccent,
                onChanged: (val) => onUpdatePreferences(
                  prefs.copyWith(scenarioDepthMode: val),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ParallelCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notification settings',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Decision check-in reminders'),
                subtitle: const Text(
                  'Gentle nudges to revisit open choices',
                  style: TextStyle(fontSize: 12.5, color: AppColors.secondaryText),
                ),
                value: prefs.decisionReminders,
                activeThumbColor: AppColors.primaryAccent,
                onChanged: (val) => onUpdatePreferences(
                  prefs.copyWith(decisionReminders: val),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Weekly reflection digest'),
                subtitle: const Text(
                  'Summary of explored futures each Sunday',
                  style: TextStyle(fontSize: 12.5, color: AppColors.secondaryText),
                ),
                value: prefs.weeklyReflectionDigest,
                activeThumbColor: AppColors.primaryAccent,
                onChanged: (val) => onUpdatePreferences(
                  prefs.copyWith(weeklyReflectionDigest: val),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ParallelCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy settings',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Keep local session history'),
                subtitle: const Text(
                  'Retain decision conversations on this device',
                  style: TextStyle(fontSize: 12.5, color: AppColors.secondaryText),
                ),
                value: prefs.localHistoryRetention,
                activeThumbColor: AppColors.primaryAccent,
                onChanged: (val) => onUpdatePreferences(
                  prefs.copyWith(localHistoryRetention: val),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Anonymous product insights'),
                subtitle: const Text(
                  'Disabled by default for maximum privacy',
                  style: TextStyle(fontSize: 12.5, color: AppColors.secondaryText),
                ),
                value: prefs.analyticsConsent,
                activeThumbColor: AppColors.primaryAccent,
                onChanged: (val) => onUpdatePreferences(
                  prefs.copyWith(analyticsConsent: val),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ParallelButton(
          label: 'Sign Out',
          variant: ParallelButtonVariant.danger,
          icon: Icons.logout_rounded,
          fullWidth: true,
          onPressed: onSignOut,
        ),
      ],
    );
  }
}
