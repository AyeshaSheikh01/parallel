import { useState } from 'react';
import {
  ArrowLeft,
  Bookmark,
  Edit3,
  Eye,
  EyeOff,
  LogOut,
  Sliders,
  Sparkles,
} from 'lucide-react';
import { UserPreferences, UserProfile } from '../types/parallel';
import { ParallelLogo } from './ParallelLogo';

interface ProfileViewProps {
  user: UserProfile | null;
  onOpenSignIn: () => void;
  onOpenSignUp: () => void;
  onUpdateProfile: (displayName: string, email: string, roleLabel: string) => void;
  onUpdatePreferences: (prefs: UserPreferences) => void;
  onSignOut: () => void;
}

export function ProfileView({
  user,
  onOpenSignIn,
  onOpenSignUp,
  onUpdateProfile,
  onUpdatePreferences,
  onSignOut,
}: ProfileViewProps) {
  const [editing, setEditing] = useState(false);
  const [draftName, setDraftName] = useState(user?.displayName ?? '');
  const [draftEmail, setDraftEmail] = useState(user?.email ?? '');
  const [draftRole, setDraftRole] = useState(user?.roleLabel ?? '');

  if (!user) {
    return (
      <div className="space-y-5 pb-8 max-w-2xl">
        <h1 className="text-2xl font-bold text-white">Profile</h1>

        <section className="rounded-2xl bg-[#1A1930] border border-[#9275FF]/35 p-6 space-y-4">
          <div className="space-y-2">
            <h2 className="text-xl font-semibold text-white">
              Welcome to Parallel
            </h2>
            <p className="text-sm text-[#A5A3B5] leading-relaxed">
              Create a local profile preview to keep your decision reports, preferences, and scenario comparisons organized.
            </p>
          </div>

          <div className="flex flex-col sm:flex-row gap-3 pt-1">
            <button
              type="button"
              onClick={onOpenSignIn}
              className="flex-1 min-h-[46px] px-5 py-3 rounded-xl bg-gradient-to-r from-[#9275FF] to-[#6C8CFF] text-sm font-semibold text-white hover:brightness-105 transition-all"
            >
              Sign In
            </button>
            <button
              type="button"
              onClick={onOpenSignUp}
              className="flex-1 min-h-[46px] px-5 py-3 rounded-xl bg-[#21203B] border border-[#2A2945] text-sm font-semibold text-white hover:border-[#9275FF]/50 transition-colors"
            >
              Create Account
            </button>
          </div>
        </section>

        <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-6 space-y-4">
          <h3 className="text-base font-semibold text-white">
            Benefits of an account
          </h3>
          <div className="space-y-4">
            <div className="flex items-start gap-3">
              <div className="w-9 h-9 rounded-xl bg-[#9275FF]/15 flex items-center justify-center shrink-0">
                <Bookmark className="w-4 h-4 text-[#9275FF]" />
              </div>
              <div>
                <h4 className="text-sm font-semibold text-white">
                  Save final decision reports
                </h4>
                <p className="text-xs text-[#A5A3B5] mt-0.5">
                  Revisit your trade-offs whenever priorities evolve.
                </p>
              </div>
            </div>

            <div className="flex items-start gap-3">
              <div className="w-9 h-9 rounded-xl bg-[#9275FF]/15 flex items-center justify-center shrink-0">
                <Sparkles className="w-4 h-4 text-[#9275FF]" />
              </div>
              <div>
                <h4 className="text-sm font-semibold text-white">
                  Personal decision patterns
                </h4>
                <p className="text-xs text-[#A5A3B5] mt-0.5">
                  Spot recurring themes across education, career, and life choices.
                </p>
              </div>
            </div>

            <div className="flex items-start gap-3">
              <div className="w-9 h-9 rounded-xl bg-[#9275FF]/15 flex items-center justify-center shrink-0">
                <Sliders className="w-4 h-4 text-[#9275FF]" />
              </div>
              <div>
                <h4 className="text-sm font-semibold text-white">
                  Tailored scenario depth
                </h4>
                <p className="text-xs text-[#A5A3B5] mt-0.5">
                  Customize reflection reminders and privacy preferences.
                </p>
              </div>
            </div>
          </div>
        </section>
      </div>
    );
  }

  const prefs = user.preferences;

  const openEdit = () => {
    setDraftName(user.displayName);
    setDraftEmail(user.email);
    setDraftRole(user.roleLabel);
    setEditing(true);
  };

  return (
    <div className="space-y-5 pb-8 max-w-2xl">
      <h1 className="text-2xl font-bold text-white">Profile</h1>

      {/* User Card */}
      <section className="rounded-2xl bg-[#1A1930] border border-[#9275FF]/35 p-5 flex items-center gap-4">
        <div className="w-14 h-14 rounded-full bg-gradient-to-br from-[#9275FF] to-[#6C8CFF] flex items-center justify-center text-lg font-bold text-white shrink-0">
          {user.avatarInitials}
        </div>
        <div className="flex-1 min-w-0">
          <h2 className="text-lg font-semibold text-white truncate">
            {user.displayName}
          </h2>
          <p className="text-xs text-[#A5A3B5] truncate">{user.email}</p>
          <p className="text-xs font-semibold text-[#9275FF] mt-1">
            {user.roleLabel}
          </p>
        </div>
        <button
          type="button"
          onClick={openEdit}
          aria-label="Edit profile"
          className="w-10 h-10 rounded-xl bg-[#131322] border border-[#2A2945] flex items-center justify-center text-[#A5A3B5] hover:text-white hover:border-[#9275FF]/50 transition-colors shrink-0"
        >
          <Edit3 className="w-4 h-4" />
        </button>
      </section>

      {/* Preferences */}
      <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-4">
        <h3 className="text-sm font-semibold text-white">Preferences</h3>
        <ToggleRow
          title="Deep scenario analysis"
          subtitle="Include short-term & long-term branch breakdowns"
          checked={prefs.scenarioDepthMode}
          onChange={(val) =>
            onUpdatePreferences({ ...prefs, scenarioDepthMode: val })
          }
        />
      </section>

      {/* Notifications */}
      <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-4">
        <h3 className="text-sm font-semibold text-white">
          Notification settings
        </h3>
        <ToggleRow
          title="Decision check-in reminders"
          subtitle="Gentle nudges to revisit open choices"
          checked={prefs.decisionReminders}
          onChange={(val) =>
            onUpdatePreferences({ ...prefs, decisionReminders: val })
          }
        />
        <ToggleRow
          title="Weekly reflection digest"
          subtitle="Summary of explored futures each Sunday"
          checked={prefs.weeklyReflectionDigest}
          onChange={(val) =>
            onUpdatePreferences({ ...prefs, weeklyReflectionDigest: val })
          }
        />
      </section>

      {/* Privacy */}
      <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-4">
        <h3 className="text-sm font-semibold text-white">Privacy settings</h3>
        <ToggleRow
          title="Keep local session history"
          subtitle="Retain decision conversations on this device"
          checked={prefs.localHistoryRetention}
          onChange={(val) =>
            onUpdatePreferences({ ...prefs, localHistoryRetention: val })
          }
        />
        <ToggleRow
          title="Anonymous product insights"
          subtitle="Disabled by default for maximum privacy"
          checked={prefs.analyticsConsent}
          onChange={(val) =>
            onUpdatePreferences({ ...prefs, analyticsConsent: val })
          }
        />
      </section>

      <button
        type="button"
        onClick={onSignOut}
        className="w-full min-h-[48px] px-5 py-3 rounded-xl bg-[#F87171]/15 border border-[#F87171]/35 text-sm font-semibold text-[#F87171] hover:bg-[#F87171]/25 transition-colors inline-flex items-center justify-center gap-2"
      >
        <LogOut className="w-4 h-4" />
        <span>Sign Out</span>
      </button>

      {/* Edit Profile Modal */}
      {editing && (
        <div
          className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex items-center justify-center p-4"
          role="dialog"
          aria-modal="true"
        >
          <div className="w-full max-w-md rounded-2xl bg-[#1A1930] border border-[#2A2945] p-6 space-y-4">
            <h2 className="text-lg font-semibold text-white">Edit profile</h2>
            <div className="space-y-3">
              <div>
                <label className="block text-xs text-[#A5A3B5] mb-1.5">
                  Display name
                </label>
                <input
                  type="text"
                  value={draftName}
                  onChange={(e) => setDraftName(e.target.value)}
                  className="w-full min-h-[44px] px-3.5 rounded-xl bg-[#131322] border border-[#2A2945] text-sm text-white focus:outline-none focus:border-[#9275FF]"
                />
              </div>
              <div>
                <label className="block text-xs text-[#A5A3B5] mb-1.5">
                  Email
                </label>
                <input
                  type="email"
                  value={draftEmail}
                  onChange={(e) => setDraftEmail(e.target.value)}
                  className="w-full min-h-[44px] px-3.5 rounded-xl bg-[#131322] border border-[#2A2945] text-sm text-white focus:outline-none focus:border-[#9275FF]"
                />
              </div>
              <div>
                <label className="block text-xs text-[#A5A3B5] mb-1.5">
                  Focus / Role
                </label>
                <input
                  type="text"
                  value={draftRole}
                  onChange={(e) => setDraftRole(e.target.value)}
                  className="w-full min-h-[44px] px-3.5 rounded-xl bg-[#131322] border border-[#2A2945] text-sm text-white focus:outline-none focus:border-[#9275FF]"
                />
              </div>
            </div>
            <div className="flex items-center justify-end gap-2.5 pt-2">
              <button
                type="button"
                onClick={() => setEditing(false)}
                className="min-h-[42px] px-4 py-2 rounded-xl bg-[#131322] border border-[#2A2945] text-sm text-white"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={() => {
                  onUpdateProfile(draftName, draftEmail, draftRole);
                  setEditing(false);
                }}
                className="min-h-[42px] px-4 py-2 rounded-xl bg-gradient-to-r from-[#9275FF] to-[#6C8CFF] text-sm font-semibold text-white"
              >
                Save Changes
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

function ToggleRow({
  title,
  subtitle,
  checked,
  onChange,
}: {
  title: string;
  subtitle: string;
  checked: boolean;
  onChange: (val: boolean) => void;
}) {
  return (
    <div className="flex items-center justify-between gap-4">
      <div>
        <div className="text-sm font-medium text-white">{title}</div>
        <div className="text-xs text-[#A5A3B5]">{subtitle}</div>
      </div>
      <button
        type="button"
        role="switch"
        aria-checked={checked}
        onClick={() => onChange(!checked)}
        className={`w-12 h-7 rounded-full transition-colors p-1 shrink-0 ${
          checked ? 'bg-[#9275FF]' : 'bg-[#2A2945]'
        }`}
      >
        <span
          className={`block w-5 h-5 rounded-full bg-white transition-transform ${
            checked ? 'translate-x-5' : 'translate-x-0'
          }`}
        />
      </button>
    </div>
  );
}

interface AuthScreenProps {
  mode: 'signin' | 'signup';
  onBack: () => void;
  onSwitchMode: () => void;
  onSubmit: (email: string, displayName?: string) => void;
}

export function AuthScreen({
  mode,
  onBack,
  onSwitchMode,
  onSubmit,
}: AuthScreenProps) {
  const [name, setName] = useState('');
  const [email, setEmail] = useState(
    mode === 'signin' ? 'ayesha@parallel.local' : ''
  );
  const [password, setPassword] = useState(
    mode === 'signin' ? 'parallel2026' : ''
  );
  const [showPass, setShowPass] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!email.includes('@')) return;
    onSubmit(email, mode === 'signup' ? name : undefined);
  };

  return (
    <div className="max-w-md mx-auto space-y-6 py-4">
      <button
        type="button"
        onClick={onBack}
        className="inline-flex items-center gap-2 text-sm text-[#A5A3B5] hover:text-white min-h-[40px]"
      >
        <ArrowLeft className="w-4 h-4" />
        <span>Back to Profile</span>
      </button>

      <div className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-6 space-y-5">
        <ParallelLogo size={28} showWordmark />
        <div>
          <h1 className="text-2xl font-bold text-white">
            {mode === 'signin' ? 'Welcome back' : 'Create your Parallel space'}
          </h1>
          <p className="text-sm text-[#A5A3B5] mt-1">
            {mode === 'signin'
              ? 'Sign in to preview your personal decision profile (frontend demo).'
              : 'Save explored scenarios, track recurring priorities, and revisit reports (frontend demo).'}
          </p>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4">
          {mode === 'signup' && (
            <div>
              <label className="block text-xs text-[#A5A3B5] mb-1.5">
                Full name
              </label>
              <input
                type="text"
                required
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="Ayesha Tariq"
                className="w-full min-h-[46px] px-3.5 rounded-xl bg-[#131322] border border-[#2A2945] text-sm text-white placeholder-[#6E6C80] focus:outline-none focus:border-[#9275FF]"
              />
            </div>
          )}

          <div>
            <label className="block text-xs text-[#A5A3B5] mb-1.5">
              Email address
            </label>
            <input
              type="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="you@example.com"
              className="w-full min-h-[46px] px-3.5 rounded-xl bg-[#131322] border border-[#2A2945] text-sm text-white placeholder-[#6E6C80] focus:outline-none focus:border-[#9275FF]"
            />
          </div>

          <div>
            <label className="block text-xs text-[#A5A3B5] mb-1.5">
              Password
            </label>
            <div className="relative">
              <input
                type={showPass ? 'text' : 'password'}
                required
                minLength={6}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="At least 6 characters"
                className="w-full min-h-[46px] pl-3.5 pr-11 rounded-xl bg-[#131322] border border-[#2A2945] text-sm text-white placeholder-[#6E6C80] focus:outline-none focus:border-[#9275FF]"
              />
              <button
                type="button"
                onClick={() => setShowPass((v) => !v)}
                aria-label="Toggle password visibility"
                className="w-9 h-9 flex items-center justify-center text-[#A5A3B5] hover:text-white absolute right-1.5 top-1/2 -translate-y-1/2"
              >
                {showPass ? (
                  <EyeOff className="w-4 h-4" />
                ) : (
                  <Eye className="w-4 h-4" />
                )}
              </button>
            </div>
          </div>

          <button
            type="submit"
            className="w-full min-h-[48px] rounded-xl bg-gradient-to-r from-[#9275FF] to-[#6C8CFF] text-sm font-semibold text-white hover:brightness-105 transition-all"
          >
            {mode === 'signin' ? 'Sign In' : 'Create Account'}
          </button>
        </form>

        <div className="text-center text-xs text-[#A5A3B5]">
          {mode === 'signin'
            ? "Don't have an account? "
            : 'Already have an account? '}
          <button
            type="button"
            onClick={onSwitchMode}
            className="font-semibold text-[#9275FF] hover:text-white"
          >
            {mode === 'signin' ? 'Create Account' : 'Sign In'}
          </button>
        </div>
      </div>
    </div>
  );
}
