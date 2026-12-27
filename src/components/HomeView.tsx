import { ArrowRight, ChevronRight, Compass, GitBranch, MessageSquare } from 'lucide-react';
import { DecisionSession, UserProfile } from '../types/parallel';
import { HeroBranchesVisual } from './BranchingVisual';
import { ParallelLogo } from './ParallelLogo';

interface HomeViewProps {
  user: UserProfile | null;
  recentSessions: DecisionSession[];
  onStartDecision: (initialPrompt?: string) => void;
  onOpenSession: (sessionId: string) => void;
  onViewAllHistory: () => void;
  onOpenProfile: () => void;
}

export function HomeView({
  user,
  recentSessions,
  onStartDecision,
  onOpenSession,
  onViewAllHistory,
  onOpenProfile,
}: HomeViewProps) {
  return (
    <div className="space-y-7 pb-8">
      {/* Header */}
      <div className="flex items-center justify-between gap-4">
        <div className="space-y-1">
          <div className="lg:hidden">
            <ParallelLogo />
          </div>
          <p className="text-sm text-[#A5A3B5]">
            Hey, ready to figure something out?
          </p>
        </div>

        <button
          type="button"
          onClick={onOpenProfile}
          aria-label="Open profile"
          className="w-11 h-11 rounded-full bg-[#1A1930] border border-[#2A2945] flex items-center justify-center text-xs font-bold text-[#9275FF] hover:border-[#9275FF]/50 transition-colors shrink-0"
        >
          {user ? user.avatarInitials : 'G'}
        </button>
      </div>

      {/* Hero + Primary Decision Action */}
      <section className="rounded-2xl bg-[#1A1930] border border-[#9275FF]/25 p-6 sm:p-7 space-y-5 shadow-[0_10px_36px_rgba(146,117,255,0.09)]">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-5 items-center">
          <div className="lg:col-span-6 space-y-3">
            <h1 className="text-3xl sm:text-[34px] font-bold tracking-tight leading-[1.15] text-white text-balance">
              Your future, in parallel.
            </h1>
            <p className="text-[15px] leading-relaxed text-[#A5A3B5] max-w-xl">
              Every decision creates a different possibility. Let&apos;s explore yours.
            </p>
            <div className="pt-2 space-y-2.5">
              <button
                type="button"
                onClick={() => onStartDecision()}
                className="w-full sm:w-auto min-h-[48px] px-6 py-3.5 rounded-xl bg-gradient-to-r from-[#9275FF] to-[#6C8CFF] text-white text-[15px] font-semibold inline-flex items-center justify-center gap-2.5 shadow-[0_8px_24px_rgba(146,117,255,0.28)] hover:brightness-105 active:scale-[0.98] transition-all"
              >
                <GitBranch className="w-4 h-4 shrink-0" />
                <span className="whitespace-nowrap">Let&apos;s Make a Decision</span>
              </button>
              <p className="text-xs text-[#A5A3B5]">
                Tell Parallel what&apos;s on your mind. Explore possibilities and find clarity.
              </p>
            </div>
          </div>

          <div className="lg:col-span-6">
            <HeroBranchesVisual />
          </div>
        </div>
      </section>

      {/* Recent Activity */}
      <section className="space-y-4">
        <div className="flex items-end justify-between gap-4">
          <div>
            <h2 className="text-lg font-semibold text-white">Recent decisions</h2>
            <p className="text-xs text-[#A5A3B5] mt-0.5">
              Pick up where you left off or revisit outcomes
            </p>
          </div>
          {recentSessions.length > 0 && (
            <button
              type="button"
              onClick={onViewAllHistory}
              className="min-h-[40px] px-2.5 text-xs font-semibold text-[#9275FF] hover:text-white inline-flex items-center gap-1 whitespace-nowrap shrink-0 transition-colors"
            >
              <span>View all</span>
              <ArrowRight className="w-3.5 h-3.5" />
            </button>
          )}
        </div>

        {recentSessions.length === 0 ? (
          <div className="rounded-2xl bg-[#1A1930] border border-[#2A2945] px-6 py-10 text-center space-y-3">
            <div className="w-12 h-12 mx-auto rounded-full bg-[#9275FF]/15 border border-[#9275FF]/30 flex items-center justify-center">
              <Compass className="w-5 h-5 text-[#9275FF]" />
            </div>
            <h3 className="text-base font-semibold text-white">
              No decisions explored yet
            </h3>
            <p className="text-sm text-[#A5A3B5] max-w-md mx-auto">
              Start your first structured conversation to map alternative futures and compare paths.
            </p>
            <button
              type="button"
              onClick={() => onStartDecision()}
              className="min-h-[44px] px-5 py-2.5 rounded-xl bg-[#21203B] border border-[#2A2945] text-sm font-semibold text-white hover:border-[#9275FF]/50 transition-colors"
            >
              Explore your first decision
            </button>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-3.5">
            {recentSessions.map((session) => {
              const isCompleted = session.status === 'completed';
              return (
                <button
                  key={session.id}
                  type="button"
                  onClick={() => onOpenSession(session.id)}
                  className="text-left rounded-2xl bg-[#1A1930] border border-[#2A2945] p-4 hover:border-[#9275FF]/45 transition-colors flex flex-col justify-between gap-4 min-h-[116px]"
                >
                  <div className="flex items-start justify-between gap-3">
                    <div className="w-10 h-10 rounded-xl bg-[#131322] border border-[#2A2945] flex items-center justify-center shrink-0">
                      {isCompleted ? (
                        <GitBranch className="w-4 h-4 text-[#9275FF]" />
                      ) : (
                        <MessageSquare className="w-4 h-4 text-[#6C8CFF]" />
                      )}
                    </div>
                    <span
                      className={`text-xs font-semibold ${
                        isCompleted ? 'text-[#4ADE80]' : 'text-[#6C8CFF]'
                      }`}
                    >
                      {isCompleted ? 'Completed' : 'In Progress'}
                    </span>
                  </div>

                  <div>
                    <h3 className="text-[15px] font-semibold text-white line-clamp-1">
                      {session.title}
                    </h3>
                    <div className="mt-1.5 flex items-center justify-between gap-2 text-xs text-[#A5A3B5]">
                      <span className="truncate tabular-nums">
                        {session.category} · {session.scenarios.length} paths · {session.updatedLabel}
                      </span>
                      <ChevronRight className="w-4 h-4 text-[#6E6C80] shrink-0" />
                    </div>
                  </div>
                </button>
              );
            })}
          </div>
        )}
      </section>
    </div>
  );
}
