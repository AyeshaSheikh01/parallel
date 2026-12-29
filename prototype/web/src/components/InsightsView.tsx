import { useState } from 'react';
import { BarChart3 } from 'lucide-react';
import { DecisionCategory, DecisionSession } from '../types/parallel';

interface InsightsViewProps {
  sessions: DecisionSession[];
  onStartDecision: () => void;
}

const WEEKLY_DATA = [
  { label: 'W1', count: 1 },
  { label: 'W2', count: 2 },
  { label: 'W3', count: 1 },
  { label: 'W4', count: 3 },
  { label: 'W5', count: 2 },
  { label: 'Now', count: 4 },
];

export function InsightsView({ sessions, onStartDecision }: InsightsViewProps) {
  const [previewEmpty, setPreviewEmpty] = useState(false);

  const isEmpty = previewEmpty || sessions.length === 0;
  const totalDecisions = sessions.length;
  const totalScenarios = sessions.reduce((sum, s) => sum + s.scenarios.length, 0);
  const completedCount = sessions.filter((s) => s.status === 'completed').length;
  const revisitedCount = sessions.filter((s) => s.revisitedCount > 0).length;

  const categoryMap = new Map<DecisionCategory, number>();
  for (const s of sessions) {
    categoryMap.set(s.category, (categoryMap.get(s.category) ?? 0) + 1);
  }
  const categories = Array.from(categoryMap.entries()).sort((a, b) => b[1] - a[1]);

  return (
    <div className="space-y-6 pb-8">
      <div className="flex items-start justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white">Insights</h1>
          <p className="text-xs text-[#A5A3B5] mt-1">
            Sample decision intelligence preview
          </p>
        </div>
        <button
          type="button"
          onClick={() => setPreviewEmpty((v) => !v)}
          className="min-h-[40px] px-3 py-1.5 rounded-xl bg-[#1A1930] border border-[#2A2945] text-xs font-medium text-[#9275FF] hover:text-white transition-colors whitespace-nowrap shrink-0"
        >
          {previewEmpty ? 'Show sample data' : 'Preview empty state'}
        </button>
      </div>

      {isEmpty ? (
        <div className="rounded-2xl bg-[#1A1930] border border-[#2A2945] px-6 py-12 text-center space-y-3">
          <div className="w-14 h-14 mx-auto rounded-full bg-[#9275FF]/15 border border-[#9275FF]/30 flex items-center justify-center">
            <BarChart3 className="w-6 h-6 text-[#9275FF]" />
          </div>
          <h2 className="text-base font-semibold text-white">
            Your decision insights will appear here
          </h2>
          <p className="text-sm text-[#A5A3B5] max-w-md mx-auto">
            Explore your first decision and compare alternative paths to unlock category patterns and activity trends.
          </p>
          <button
            type="button"
            onClick={onStartDecision}
            className="min-h-[44px] px-5 py-2.5 rounded-xl bg-[#21203B] border border-[#2A2945] text-sm font-semibold text-white hover:border-[#9275FF]/50 transition-colors"
          >
            Let&apos;s Make a Decision
          </button>
        </div>
      ) : (
        <>
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-3.5">
            <div className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-4 flex flex-col justify-between min-h-[100px]">
              <span className="text-xs text-[#A5A3B5]">Decisions explored</span>
              <span className="text-3xl font-bold text-[#9275FF] tabular-nums">
                {totalDecisions}
              </span>
            </div>
            <div className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-4 flex flex-col justify-between min-h-[100px]">
              <span className="text-xs text-[#A5A3B5]">Scenarios generated</span>
              <span className="text-3xl font-bold text-[#6C8CFF] tabular-nums">
                {totalScenarios}
              </span>
            </div>
            <div className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-4 flex flex-col justify-between min-h-[100px]">
              <span className="text-xs text-[#A5A3B5]">Completed decisions</span>
              <span className="text-3xl font-bold text-[#4ADE80] tabular-nums">
                {completedCount}
              </span>
            </div>
            <div className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-4 flex flex-col justify-between min-h-[100px]">
              <span className="text-xs text-[#A5A3B5]">Decisions revisited</span>
              <span className="text-3xl font-bold text-[#FBBF24] tabular-nums">
                {revisitedCount}
              </span>
            </div>
          </div>

          <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
            {/* Activity over time */}
            <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-4">
              <div>
                <h2 className="text-base font-semibold text-white">
                  Decision activity over time
                </h2>
                <p className="text-xs text-[#A5A3B5]">
                  Sample 6-week reflection cadence
                </p>
              </div>

              <div className="h-36 w-full">
                <svg viewBox="0 0 400 120" className="w-full h-full">
                  <defs>
                    <linearGradient id="areaGrad" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="0%" stopColor="#9275FF" stopOpacity="0.3" />
                      <stop offset="100%" stopColor="#9275FF" stopOpacity="0" />
                    </linearGradient>
                  </defs>
                  <line x1="0" y1="20" x2="400" y2="20" stroke="#2A2945" strokeOpacity="0.45" />
                  <line x1="0" y1="60" x2="400" y2="60" stroke="#2A2945" strokeOpacity="0.45" />
                  <line x1="0" y1="100" x2="400" y2="100" stroke="#2A2945" strokeOpacity="0.45" />

                  <path
                    d="M 16 88 C 52 88, 52 62, 90 62 C 128 62, 128 88, 166 88 C 204 88, 204 38, 242 38 C 280 38, 280 62, 318 62 C 352 62, 352 22, 384 22 L 384 115 L 16 115 Z"
                    fill="url(#areaGrad)"
                  />
                  <path
                    d="M 16 88 C 52 88, 52 62, 90 62 C 128 62, 128 88, 166 88 C 204 88, 204 38, 242 38 C 280 38, 280 62, 318 62 C 352 62, 352 22, 384 22"
                    fill="none"
                    stroke="#9275FF"
                    strokeWidth="2.6"
                    strokeLinecap="round"
                  />
                  {[
                    [16, 88],
                    [90, 62],
                    [166, 88],
                    [242, 38],
                    [318, 62],
                    [384, 22],
                  ].map(([cx, cy], idx) => (
                    <g key={idx}>
                      <circle cx={cx} cy={cy} r="4.5" fill="#9275FF" />
                      <circle cx={cx} cy={cy} r="2" fill="#FFFFFF" />
                    </g>
                  ))}
                </svg>
              </div>

              <div className="flex items-center justify-between text-[11px] text-[#6E6C80] px-1">
                {WEEKLY_DATA.map((d) => (
                  <span key={d.label}>{d.label}</span>
                ))}
              </div>
            </section>

            {/* Category distribution */}
            <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-4">
              <div>
                <h2 className="text-base font-semibold text-white">
                  Most explored categories
                </h2>
                <p className="text-xs text-[#A5A3B5]">
                  Based on your current sessions
                </p>
              </div>

              <div className="space-y-3.5">
                {categories.map(([cat, count]) => {
                  const pct = Math.round((count / totalDecisions) * 100);
                  return (
                    <div key={cat} className="space-y-1.5">
                      <div className="flex items-center justify-between text-xs">
                        <span className="font-medium text-white">{cat}</span>
                        <span className="text-[#A5A3B5] tabular-nums">{count}</span>
                      </div>
                      <div className="h-2 rounded-full bg-[#131322] overflow-hidden">
                        <div
                          className="h-full rounded-full bg-gradient-to-r from-[#9275FF] to-[#6C8CFF]"
                          style={{ width: `${pct}%` }}
                        />
                      </div>
                    </div>
                  );
                })}
              </div>
            </section>
          </div>

          {/* Decision Patterns */}
          <section className="rounded-2xl bg-[#1A1930] border border-[#9275FF]/35 p-5 space-y-3.5">
            <div className="flex items-center justify-between gap-2">
              <h2 className="text-base font-semibold text-white">
                Your Decision Patterns
              </h2>
              <span className="text-xs font-semibold text-[#9275FF]">
                Sample preview
              </span>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
              <div className="rounded-xl bg-[#131322] border border-[#2A2945] p-4 space-y-1">
                <h3 className="text-sm font-semibold text-white">
                  Long-term autonomy over short-term comfort
                </h3>
                <p className="text-xs text-[#A5A3B5] leading-relaxed">
                  Sample sessions frequently weigh independent growth against immediate familiarity.
                </p>
              </div>
              <div className="rounded-xl bg-[#131322] border border-[#2A2945] p-4 space-y-1">
                <h3 className="text-sm font-semibold text-white">
                  Preference for reversible experiments
                </h3>
                <p className="text-xs text-[#A5A3B5] leading-relaxed">
                  Staged middle options help reduce anxiety before making multi-year commitments.
                </p>
              </div>
            </div>
          </section>
        </>
      )}
    </div>
  );
}
