import { useState } from 'react';
import { ArrowLeft, CheckCircle2 } from 'lucide-react';
import { DecisionSession } from '../types/parallel';

interface ScenarioComparisonViewProps {
  session: DecisionSession;
  onBack: () => void;
  onOpenReport: () => void;
}

const DIMENSIONS = ['Overview', 'Financial', 'Career', 'Personal', 'Risks'] as const;
type Dimension = (typeof DIMENSIONS)[number];

export function ScenarioComparisonView({
  session,
  onBack,
  onOpenReport,
}: ScenarioComparisonViewProps) {
  const [dimension, setDimension] = useState<Dimension>('Overview');

  return (
    <div className="space-y-6 pb-8">
      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={onBack}
          aria-label="Back"
          className="w-11 h-11 rounded-xl bg-[#1A1930] border border-[#2A2945] flex items-center justify-center text-white hover:border-[#9275FF]/50 transition-colors shrink-0"
        >
          <ArrowLeft className="w-4 h-4" />
        </button>
        <div className="min-w-0">
          <h1 className="text-xl font-bold text-white">Compare Futures</h1>
          <p className="text-xs text-[#A5A3B5] truncate">{session.title}</p>
        </div>
      </div>

      {/* Dimension Selector */}
      <div className="flex items-center gap-1.5 overflow-x-auto pb-1">
        {DIMENSIONS.map((item) => {
          const active = dimension === item;
          return (
            <button
              key={item}
              type="button"
              onClick={() => setDimension(item)}
              className={`min-h-[40px] px-4 py-2 rounded-xl text-xs font-semibold transition-colors whitespace-nowrap shrink-0 border ${
                active
                  ? 'bg-[#9275FF] border-[#9275FF] text-white'
                  : 'bg-[#1A1930] border-[#2A2945] text-[#A5A3B5] hover:text-white'
              }`}
            >
              {item}
            </button>
          );
        })}
      </div>

      <p className="text-xs text-[#A5A3B5]">
        Qualitative comparison across key life dimensions—no arbitrary scores or probabilities.
      </p>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        {session.scenarios.map((scenario) => (
          <article
            key={scenario.id}
            className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-4"
          >
            <div>
              <div className="text-xs font-semibold text-[#9275FF]">
                {scenario.code}
              </div>
              <h2 className="text-base font-semibold text-white mt-0.5">
                {scenario.title}
              </h2>
            </div>

            {dimension === 'Overview' && (
              <div className="space-y-3">
                <div className="rounded-xl bg-[#131322] border border-[#2A2945] p-3.5">
                  <div className="text-xs font-semibold text-[#4ADE80] mb-1">
                    Benefits
                  </div>
                  <p className="text-[13px] text-white/90 leading-relaxed">
                    {scenario.advantages.join(' · ')}
                  </p>
                </div>
                <div className="rounded-xl bg-[#131322] border border-[#2A2945] p-3.5">
                  <div className="text-xs font-semibold text-[#FBBF24] mb-1">
                    Drawbacks
                  </div>
                  <p className="text-[13px] text-white/90 leading-relaxed">
                    {scenario.disadvantages.join(' · ')}
                  </p>
                </div>
              </div>
            )}

            {dimension === 'Financial' && (
              <div className="rounded-xl bg-[#131322] border border-[#2A2945] p-3.5">
                <div className="text-xs font-semibold text-[#6C8CFF] mb-1">
                  Financial considerations
                </div>
                <p className="text-[13px] text-white/90 leading-relaxed">
                  {scenario.financialConsiderations}
                </p>
              </div>
            )}

            {dimension === 'Career' && (
              <div className="rounded-xl bg-[#131322] border border-[#2A2945] p-3.5">
                <div className="text-xs font-semibold text-[#9275FF] mb-1">
                  Career implications
                </div>
                <p className="text-[13px] text-white/90 leading-relaxed">
                  {scenario.careerImplications}
                </p>
              </div>
            )}

            {dimension === 'Personal' && (
              <div className="rounded-xl bg-[#131322] border border-[#2A2945] p-3.5">
                <div className="text-xs font-semibold text-[#6C8CFF] mb-1">
                  Personal considerations
                </div>
                <p className="text-[13px] text-white/90 leading-relaxed">
                  {scenario.personalConsiderations}
                </p>
              </div>
            )}

            {dimension === 'Risks' && (
              <div className="rounded-xl bg-[#131322] border border-[#2A2945] p-3.5">
                <div className="text-xs font-semibold text-[#F87171] mb-1">
                  Risks & uncertainties
                </div>
                <p className="text-[13px] text-white/90 leading-relaxed">
                  {scenario.risks.join(' · ')}
                </p>
              </div>
            )}
          </article>
        ))}
      </div>

      <button
        type="button"
        onClick={onOpenReport}
        className="w-full min-h-[48px] px-5 py-3 rounded-xl bg-gradient-to-r from-[#9275FF] to-[#6C8CFF] text-sm font-semibold text-white hover:brightness-105 transition-all inline-flex items-center justify-center gap-2"
      >
        <CheckCircle2 className="w-4 h-4" />
        <span>View Final Decision Report</span>
      </button>
    </div>
  );
}
