import { useState } from 'react';
import { ArrowLeft, ArrowLeftRight, ChevronDown, FileText } from 'lucide-react';
import { DecisionSession } from '../types/parallel';
import { BranchingTreeMap } from './BranchingVisual';

interface FutureExplorationViewProps {
  session: DecisionSession;
  onBack: () => void;
  onOpenCompare: () => void;
  onOpenReport: () => void;
}

export function FutureExplorationView({
  session,
  onBack,
  onOpenCompare,
  onOpenReport,
}: FutureExplorationViewProps) {
  const [expandedId, setExpandedId] = useState<string>(
    session.scenarios[0]?.id ?? ''
  );

  return (
    <div className="space-y-6 pb-8">
      <div className="flex items-center justify-between gap-3">
        <div className="flex items-center gap-3 min-w-0">
          <button
            type="button"
            onClick={onBack}
            aria-label="Back to conversation"
            className="w-11 h-11 rounded-xl bg-[#1A1930] border border-[#2A2945] flex items-center justify-center text-white hover:border-[#9275FF]/50 transition-colors shrink-0"
          >
            <ArrowLeft className="w-4 h-4" />
          </button>
          <div className="min-w-0">
            <h1 className="text-xl font-bold text-white truncate">
              Future Exploration
            </h1>
            <p className="text-xs text-[#A5A3B5] truncate">{session.title}</p>
          </div>
        </div>

        <button
          type="button"
          onClick={onOpenCompare}
          className="min-h-[40px] px-3.5 py-2 rounded-xl bg-[#1A1930] border border-[#2A2945] text-xs font-semibold text-white hover:border-[#9275FF]/50 transition-colors inline-flex items-center gap-1.5 whitespace-nowrap shrink-0"
        >
          <ArrowLeftRight className="w-3.5 h-3.5 text-[#6C8CFF]" />
          <span>Compare</span>
        </button>
      </div>

      <BranchingTreeMap
        scenarios={session.scenarios}
        selectedId={expandedId}
        onSelect={(id) => setExpandedId(id)}
      />

      <div className="space-y-3.5">
        {session.scenarios.map((scenario) => {
          const isOpen = expandedId === scenario.id;
          return (
            <div
              key={scenario.id}
              className={`rounded-2xl bg-[#1A1930] border transition-colors ${
                isOpen ? 'border-[#9275FF]' : 'border-[#2A2945]'
              }`}
            >
              <button
                type="button"
                onClick={() => setExpandedId(isOpen ? '' : scenario.id)}
                className="w-full p-5 text-left flex items-start justify-between gap-4"
              >
                <div className="space-y-1.5 min-w-0">
                  <div className="text-xs text-[#9275FF] font-semibold">
                    {scenario.code}
                  </div>
                  <h2 className="text-base font-semibold text-white">
                    {scenario.title}
                  </h2>
                  <p className="text-xs text-[#A5A3B5]">{scenario.subtitle}</p>
                  <p className="text-sm text-[#A5A3B5] pt-1 leading-relaxed">
                    {scenario.description}
                  </p>
                </div>
                <ChevronDown
                  className={`w-5 h-5 text-[#A5A3B5] shrink-0 transition-transform duration-200 ${
                    isOpen ? 'rotate-180' : ''
                  }`}
                />
              </button>

              {isOpen && (
                <div className="px-5 pb-5 pt-2 border-t border-[#2A2945] space-y-4">
                  <div className="grid grid-cols-1 md:grid-cols-3 gap-4 pt-2">
                    <div className="space-y-2">
                      <h3 className="text-xs font-semibold text-[#4ADE80]">
                        Potential advantages
                      </h3>
                      <ul className="space-y-1.5 text-[13px] text-[#A5A3B5]">
                        {scenario.advantages.map((item) => (
                          <li key={item} className="leading-relaxed">
                            · {item}
                          </li>
                        ))}
                      </ul>
                    </div>

                    <div className="space-y-2">
                      <h3 className="text-xs font-semibold text-[#FBBF24]">
                        Potential disadvantages
                      </h3>
                      <ul className="space-y-1.5 text-[13px] text-[#A5A3B5]">
                        {scenario.disadvantages.map((item) => (
                          <li key={item} className="leading-relaxed">
                            · {item}
                          </li>
                        ))}
                      </ul>
                    </div>

                    <div className="space-y-2">
                      <h3 className="text-xs font-semibold text-[#F87171]">
                        Risks & uncertainties
                      </h3>
                      <ul className="space-y-1.5 text-[13px] text-[#A5A3B5]">
                        {scenario.risks.map((item) => (
                          <li key={item} className="leading-relaxed">
                            · {item}
                          </li>
                        ))}
                      </ul>
                    </div>
                  </div>

                  <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                    <div className="rounded-xl bg-[#131322] border border-[#2A2945] p-3.5">
                      <div className="text-xs font-semibold text-[#6C8CFF] mb-1">
                        Short-term implications
                      </div>
                      <p className="text-[13px] text-white/90 leading-relaxed">
                        {scenario.shortTermImplications}
                      </p>
                    </div>
                    <div className="rounded-xl bg-[#131322] border border-[#2A2945] p-3.5">
                      <div className="text-xs font-semibold text-[#9275FF] mb-1">
                        Long-term possibilities
                      </div>
                      <p className="text-[13px] text-white/90 leading-relaxed">
                        {scenario.longTermPossibilities}
                      </p>
                    </div>
                  </div>
                </div>
              )}
            </div>
          );
        })}
      </div>

      <div className="flex flex-col sm:flex-row gap-3 pt-2">
        <button
          type="button"
          onClick={onOpenCompare}
          className="flex-1 min-h-[48px] px-5 py-3 rounded-xl bg-[#21203B] border border-[#2A2945] text-sm font-semibold text-white hover:border-[#9275FF]/50 transition-colors inline-flex items-center justify-center gap-2"
        >
          <ArrowLeftRight className="w-4 h-4" />
          <span>Compare Paths</span>
        </button>
        <button
          type="button"
          onClick={onOpenReport}
          className="flex-1 min-h-[48px] px-5 py-3 rounded-xl bg-gradient-to-r from-[#9275FF] to-[#6C8CFF] text-sm font-semibold text-white hover:brightness-105 transition-all inline-flex items-center justify-center gap-2"
        >
          <FileText className="w-4 h-4" />
          <span>Open Final Decision Report</span>
        </button>
      </div>
    </div>
  );
}
