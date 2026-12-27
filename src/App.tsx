import { useState } from 'react';
import {
  BarChart2,
  FileCode2,
  GitBranch,
  History,
  Home,
  User,
} from 'lucide-react';
import {
  buildReportForSession,
  buildScenariosForPrompt,
  generateLocalReply,
  INITIAL_SESSIONS,
  ISLAMABAD_SCENARIOS,
  SAMPLE_USER,
} from './data/mockData';
import {
  ActiveRoute,
  DecisionCategory,
  DecisionSession,
  MainTab,
  UserPreferences,
  UserProfile,
} from './types/parallel';
import { ParallelLogo } from './components/ParallelLogo';
import { HomeView } from './components/HomeView';
import { DecisionChatView } from './components/DecisionChatView';
import { FutureExplorationView } from './components/FutureExplorationView';
import { ScenarioComparisonView } from './components/ScenarioComparisonView';
import { FinalDecisionReportView } from './components/FinalDecisionReportView';
import { InsightsView } from './components/InsightsView';
import { HistoryView } from './components/HistoryView';
import { AuthScreen, ProfileView } from './components/ProfileView';
import { FlutterSourceModal } from './components/FlutterSourceModal';

function inferCategory(text: string): DecisionCategory {
  const lower = text.toLowerCase();
  if (
    lower.includes('university') ||
    lower.includes('degree') ||
    lower.includes('study') ||
    lower.includes('islamabad')
  ) {
    return 'Education';
  }
  if (
    lower.includes('job') ||
    lower.includes('career') ||
    lower.includes('internship') ||
    lower.includes('work')
  ) {
    return 'Career';
  }
  if (
    lower.includes('move') ||
    lower.includes('city') ||
    lower.includes('relocate')
  ) {
    return 'Relocation';
  }
  if (
    lower.includes('money') ||
    lower.includes('invest') ||
    lower.includes('rent')
  ) {
    return 'Finance';
  }
  return 'Personal';
}

export default function App() {
  const [sessions, setSessions] = useState<DecisionSession[]>(INITIAL_SESSIONS);
  const [user, setUser] = useState<UserProfile | null>(SAMPLE_USER);
  const [route, setRoute] = useState<ActiveRoute>({ type: 'tab', tab: 'home' });
  const [isTyping, setIsTyping] = useState(false);
  const [sourceOpen, setSourceOpen] = useState(false);

  const activeTab: MainTab = route.type === 'tab' ? route.tab : 'home';

  const getSession = (id: string) => sessions.find((s) => s.id === id);

  const startNewDecision = (initialPrompt?: string) => {
    const clean = initialPrompt?.trim() ?? '';
    const isIslamabad = clean.toLowerCase().includes('islamabad');
    const id = `dec_${Date.now()}`;
    const title = clean
      ? clean.length > 52
        ? `${clean.slice(0, 52)}...`
        : clean
      : 'New Decision Exploration';

    const newSession: DecisionSession = {
      id,
      title,
      promptSummary:
        clean || 'Exploring alternatives and reaching a clear decision.',
      category: isIslamabad ? 'Education' : 'Personal',
      createdAt: '2026-12-15',
      updatedAt: '2026-12-15',
      updatedLabel: 'Just now',
      status: 'inProgress',
      stage: clean ? 'contextGathering' : 'understanding',
      revisitedCount: 0,
      isSaved: false,
      scenarios: isIslamabad
        ? ISLAMABAD_SCENARIOS
        : buildScenariosForPrompt(title),
      messages: clean
        ? [
            {
              id: `msg_${Date.now()}_1`,
              sender: 'user',
              text: clean,
              timestamp: 'Now',
            },
            {
              id: `msg_${Date.now()}_2`,
              sender: 'parallel',
              text: isIslamabad
                ? "That's a significant decision. Before exploring different possibilities, I want to understand what's motivating this move.\n\nWhat is the biggest reason you're considering Islamabad?"
                : "I'm ready to help you think this through. Before mapping possible futures, what is the biggest driver behind this decision right now?",
              timestamp: 'Now',
              suggestedResponses: isIslamabad
                ? [
                    'Better university opportunities',
                    'Career prospects',
                    'A different environment',
                    'Personal independence',
                    'Something else',
                  ]
                : [
                    'Growth & new opportunities',
                    'Financial security',
                    'Personal independence',
                    'Work-life balance',
                  ],
            },
          ]
        : [
            {
              id: `msg_${Date.now()}_0`,
              sender: 'parallel',
              text: "What decision is on your mind today? Describe what you're weighing—no need to have it all figured out yet.",
              timestamp: 'Now',
              suggestedResponses: [
                "I'm thinking about moving to Islamabad for university, but I'm not sure if it's the right decision.",
                'Should I switch into a new career track this year?',
                'Should I accept a startup internship or focus on research?',
              ],
            },
          ],
    };

    setSessions((prev) => [newSession, ...prev]);
    setRoute({ type: 'chat', sessionId: id });
  };

  const handleSendMessage = (sessionId: string, text: string) => {
    const clean = text.trim();
    if (!clean || isTyping) return;

    setSessions((prev) =>
      prev.map((session) => {
        if (session.id !== sessionId) return session;
        const isFirstUser = !session.messages.some((m) => m.sender === 'user');
        const nextTitle = isFirstUser
          ? clean.length > 52
            ? `${clean.slice(0, 52)}...`
            : clean
          : session.title;
        const nextCategory = isFirstUser
          ? inferCategory(clean)
          : session.category;
        const nextScenarios = isFirstUser
          ? clean.toLowerCase().includes('islamabad')
            ? ISLAMABAD_SCENARIOS
            : buildScenariosForPrompt(clean)
          : session.scenarios;

        return {
          ...session,
          title: nextTitle,
          promptSummary: isFirstUser ? clean : session.promptSummary,
          category: nextCategory,
          scenarios: nextScenarios,
          updatedLabel: 'Just now',
          messages: [
            ...session.messages,
            {
              id: `msg_${Date.now()}_u`,
              sender: 'user',
              text: clean,
              timestamp: 'Now',
            },
          ],
        };
      })
    );

    setIsTyping(true);
    setTimeout(() => {
      setSessions((prev) =>
        prev.map((session) => {
          if (session.id !== sessionId) return session;
          const reply = generateLocalReply(clean, session.stage, session.title);
          const nextReport =
            reply.nextStage === 'finalReport'
              ? session.report ??
                buildReportForSession(session.title, session.scenarios)
              : session.report;
          return {
            ...session,
            stage: reply.nextStage,
            report: nextReport,
            updatedLabel: 'Just now',
            messages: [
              ...session.messages,
              {
                id: `msg_${Date.now()}_p`,
                sender: 'parallel',
                text: reply.response,
                timestamp: 'Now',
                suggestedResponses: reply.suggestedResponses,
              },
            ],
          };
        })
      );
      setIsTyping(false);
    }, 680);
  };

  const openReport = (sessionId: string) => {
    setSessions((prev) =>
      prev.map((s) => {
        if (s.id !== sessionId) return s;
        return {
          ...s,
          stage: 'finalReport',
          report: s.report ?? buildReportForSession(s.title, s.scenarios),
        };
      })
    );
    setRoute({ type: 'report', sessionId });
  };

  const saveDecision = (sessionId: string) => {
    setSessions((prev) =>
      prev.map((s) =>
        s.id === sessionId
          ? {
              ...s,
              isSaved: true,
              status: 'completed',
              stage: 'finalReport',
              updatedLabel: 'Just now',
            }
          : s
      )
    );
  };

  const finishSession = (sessionId: string) => {
    setSessions((prev) =>
      prev.map((s) =>
        s.id === sessionId
          ? {
              ...s,
              status: 'completed',
              stage: 'finalReport',
              updatedLabel: 'Just now',
            }
          : s
      )
    );
    setRoute({ type: 'tab', tab: 'home' });
  };

  const reopenSession = (sessionId: string) => {
    setSessions((prev) =>
      prev.map((s) =>
        s.id === sessionId ? { ...s, revisitedCount: s.revisitedCount + 1 } : s
      )
    );
    setRoute({ type: 'chat', sessionId });
  };

  const deleteSession = (sessionId: string) => {
    setSessions((prev) => prev.filter((s) => s.id !== sessionId));
  };

  const handleAuthSubmit = (email: string, displayName?: string) => {
    const cleanEmail = email.trim();
    const rawName =
      displayName?.trim() ||
      cleanEmail
        .split('@')[0]
        .replace(/[._]/g, ' ')
        .replace(/\b\w/g, (c) => c.toUpperCase());
    const initials = rawName
      .split(' ')
      .filter(Boolean)
      .slice(0, 2)
      .map((w) => w[0].toUpperCase())
      .join('');

    setUser({
      id: `user_${Date.now()}`,
      displayName: rawName || 'Parallel Explorer',
      email: cleanEmail,
      roleLabel: 'Parallel Member',
      avatarInitials: initials || 'PE',
      preferences: {
        decisionReminders: true,
        weeklyReflectionDigest: false,
        scenarioDepthMode: true,
        localHistoryRetention: true,
        analyticsConsent: false,
      },
    });
    setRoute({ type: 'tab', tab: 'profile' });
  };

  const updateUserProfile = (
    displayName: string,
    email: string,
    roleLabel: string
  ) => {
    setUser((prev) => {
      if (!prev) return prev;
      const initials = displayName
        .split(' ')
        .filter(Boolean)
        .slice(0, 2)
        .map((w) => w[0].toUpperCase())
        .join('');
      return {
        ...prev,
        displayName: displayName.trim() || prev.displayName,
        email: email.trim() || prev.email,
        roleLabel: roleLabel.trim() || prev.roleLabel,
        avatarInitials: initials || prev.avatarInitials,
      };
    });
  };

  const updateUserPreferences = (preferences: UserPreferences) => {
    setUser((prev) => (prev ? { ...prev, preferences } : prev));
  };

  const navItems: { id: MainTab; label: string; icon: typeof Home }[] = [
    { id: 'home', label: 'Home', icon: Home },
    { id: 'insights', label: 'Insights', icon: BarChart2 },
    { id: 'history', label: 'History', icon: History },
    { id: 'profile', label: 'Profile', icon: User },
  ];

  const renderMainContent = () => {
    if (route.type === 'chat') {
      const session = getSession(route.sessionId);
      if (session) {
        return (
          <DecisionChatView
            session={session}
            isTyping={isTyping}
            onBack={() => setRoute({ type: 'tab', tab: 'home' })}
            onSendMessage={(text) => handleSendMessage(session.id, text)}
            onOpenFutures={() =>
              setRoute({ type: 'futures', sessionId: session.id })
            }
            onOpenReport={() => openReport(session.id)}
          />
        );
      }
    }

    if (route.type === 'futures') {
      const session = getSession(route.sessionId);
      if (session) {
        return (
          <FutureExplorationView
            session={session}
            onBack={() => setRoute({ type: 'chat', sessionId: session.id })}
            onOpenCompare={() =>
              setRoute({ type: 'compare', sessionId: session.id })
            }
            onOpenReport={() => openReport(session.id)}
          />
        );
      }
    }

    if (route.type === 'compare') {
      const session = getSession(route.sessionId);
      if (session) {
        return (
          <ScenarioComparisonView
            session={session}
            onBack={() => setRoute({ type: 'futures', sessionId: session.id })}
            onOpenReport={() => openReport(session.id)}
          />
        );
      }
    }

    if (route.type === 'report') {
      const session = getSession(route.sessionId);
      if (session) {
        return (
          <FinalDecisionReportView
            session={session}
            onBack={() => setRoute({ type: 'chat', sessionId: session.id })}
            onRevisitScenarios={() =>
              setRoute({ type: 'futures', sessionId: session.id })
            }
            onSaveDecision={() => saveDecision(session.id)}
            onFinishSession={() => finishSession(session.id)}
          />
        );
      }
    }

    if (route.type === 'signin' || route.type === 'signup') {
      return (
        <AuthScreen
          mode={route.type}
          onBack={() => setRoute({ type: 'tab', tab: 'profile' })}
          onSwitchMode={() =>
            setRoute({ type: route.type === 'signin' ? 'signup' : 'signin' })
          }
          onSubmit={handleAuthSubmit}
        />
      );
    }

    switch (activeTab) {
      case 'home':
        return (
          <HomeView
            user={user}
            recentSessions={sessions.slice(0, 2)}
            onStartDecision={startNewDecision}
            onOpenSession={reopenSession}
            onViewAllHistory={() =>
              setRoute({ type: 'tab', tab: 'history' })
            }
            onOpenProfile={() => setRoute({ type: 'tab', tab: 'profile' })}
          />
        );
      case 'insights':
        return (
          <InsightsView
            sessions={sessions}
            onStartDecision={() => startNewDecision()}
          />
        );
      case 'history':
        return (
          <HistoryView
            sessions={sessions}
            onReopen={reopenSession}
            onViewReport={openReport}
            onDelete={deleteSession}
            onStartNew={() => startNewDecision()}
          />
        );
      case 'profile':
        return (
          <ProfileView
            user={user}
            onOpenSignIn={() => setRoute({ type: 'signin' })}
            onOpenSignUp={() => setRoute({ type: 'signup' })}
            onUpdateProfile={updateUserProfile}
            onUpdatePreferences={updateUserPreferences}
            onSignOut={() => setUser(null)}
          />
        );
    }
  };

  return (
    <div className="min-h-dvh bg-[#0B0B14] text-white flex flex-col lg:flex-row">
      {/* Desktop Left Navigation Rail (exact 4 tabs + primary action + Dart files drawer) */}
      <aside className="hidden lg:flex lg:w-64 lg:shrink-0 lg:flex-col lg:justify-between bg-[#131322] border-r border-[#2A2945] p-5 sticky top-0 h-dvh">
        <div className="space-y-7">
          <ParallelLogo />

          <button
            type="button"
            onClick={() => startNewDecision()}
            className="w-full min-h-[46px] px-4 py-2.5 rounded-xl bg-gradient-to-r from-[#9275FF] to-[#6C8CFF] text-sm font-semibold text-white flex items-center justify-center gap-2 shadow-[0_8px_22px_rgba(146,117,255,0.24)] hover:brightness-105 transition-all"
          >
            <GitBranch className="w-4 h-4 shrink-0" />
            <span className="whitespace-nowrap">Make a Decision</span>
          </button>

          <nav className="space-y-1" aria-label="Primary navigation">
            {navItems.map((item) => {
              const Icon = item.icon;
              const isSelected = route.type === 'tab' && activeTab === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => setRoute({ type: 'tab', tab: item.id })}
                  className={`w-full min-h-[44px] px-3.5 py-2.5 rounded-xl text-sm font-medium flex items-center gap-3 transition-colors ${
                    isSelected
                      ? 'bg-[#9275FF]/18 text-[#9275FF]'
                      : 'text-[#A5A3B5] hover:text-white hover:bg-[#1A1930]'
                  }`}
                >
                  <Icon className="w-[18px] h-[18px] shrink-0" />
                  <span>{item.label}</span>
                </button>
              );
            })}
          </nav>
        </div>

        <button
          type="button"
          onClick={() => setSourceOpen(true)}
          className="w-full min-h-[42px] px-3.5 py-2 rounded-xl bg-[#1A1930] border border-[#2A2945] text-xs font-medium text-[#A5A3B5] hover:text-white hover:border-[#9275FF]/45 transition-colors flex items-center gap-2.5"
        >
          <FileCode2 className="w-4 h-4 text-[#9275FF] shrink-0" />
          <span className="truncate">Inspect Flutter / Dart Code</span>
        </button>
      </aside>

      {/* Main Content Area */}
      <main className="flex-1 min-w-0 px-4 sm:px-6 lg:px-10 pt-5 pb-20 lg:pb-6 max-w-5xl w-full mx-auto">
        {renderMainContent()}
      </main>

      {/* Mobile 4-Tab Bottom Navigation Bar (only shown on tab root routes) */}
      {route.type === 'tab' && (
        <nav
          aria-label="Bottom navigation"
          className="lg:hidden fixed bottom-0 left-0 right-0 z-40 h-16 bg-[#131322]/95 backdrop-blur-md border-t border-[#2A2945] grid grid-cols-4 items-center px-2"
        >
          {navItems.map((item) => {
            const Icon = item.icon;
            const isSelected = activeTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => setRoute({ type: 'tab', tab: item.id })}
                className={`min-h-[48px] flex flex-col items-center justify-center gap-1 rounded-xl transition-colors ${
                  isSelected ? 'text-[#9275FF]' : 'text-[#A5A3B5]'
                }`}
              >
                <Icon className="w-5 h-5" />
                <span className="text-[11px] font-medium">{item.label}</span>
              </button>
            );
          })}
        </nav>
      )}

      <FlutterSourceModal
        open={sourceOpen}
        onClose={() => setSourceOpen(false)}
      />
    </div>
  );
}
