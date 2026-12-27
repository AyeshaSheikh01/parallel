import { ArrowLeft, Bookmark, BookmarkCheck, Check, CheckCheck } from 'lucide-react';
import { buildReportForSession } from '../data/mockData';
import { DecisionSession } from '../types/parallel';

interface FinalDecisionReportViewProps {
  session: DecisionSession;
  onBack: () => void;
  onRevisitScenarios: () => void;
  onSaveDecision: () => void;
  onFinishSession: () => void;
}

export function FinalDecisionReportView({
  session,
  onBack,
  onRevisitScenarios,
  onSaveDecision,
  onFinishSession,
}: FinalDecisionReportViewProps) {
  const report =
    session.report ?? buildReportForSession(session.title, session.scenarios);

  return (
    <div className="space-y-5 pb-10">
      <div className="flex items-center justify-between gap-3">
        <div className="flex items-center gap-3 min-w-0">
          <button
            type="button"
            onClick={onBack}
            aria-label="Back"
            className="w-11 h-11 rounded-xl bg-[#1A1930] border border-[#2A2945] flex items-center justify-center text-white hover:border-[#9275FF]/50 transition-colors shrink-0"
          >
            <ArrowLeft className="w-4 h-4" />
          </button>
          <h1 className="text-xl font-bold text-white truncate">
            Decision Report
          </h1>
        </div>

        <button
          type="button"
          onClick={onRevisitScenarios}
          className="min-h-[40px] px-3.5 py-2 rounded-xl bg-[#1A1930] border border-[#2A2945] text-xs font-semibold text-[#9275FF] hover:text-white transition-colors whitespace-nowrap shrink-0"
        >
          Revisit Scenarios
        </button>
      </div>

      {/* Completion Banner */}
      <div className="rounded-2xl bg-[#1A1930] border border-[#9275FF]/35 p-5 flex items-start gap-4">
        <div className="w-10 h-10 rounded-full bg-[#4ADE80]/15 border border-[#4ADE80]/40 flex items-center justify-center shrink-0">
          <Check className="w-5 h-5 text-[#4ADE80]" />
        </div>
        <div>
          <h2 className="text-base font-semibold text-white">
            Your possibilities have been explored. Your decision report is ready.
          </h2>
          <p className="text-xs text-[#A5A3B5] mt-1">{session.title}</p>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-2">
          <h3 className="text-sm font-semibold text-white">Decision summary</h3>
          <p className="text-sm text-[#A5A3B5] leading-relaxed">
            {report.decisionSummary}
          </p>
        </section>

        <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-2">
          <h3 className="text-sm font-semibold text-white">
            Comparison & trade-offs
          </h3>
          <p className="text-sm text-[#A5A3B5] leading-relaxed">
            {report.comparisonSummary}
          </p>
        </section>
      </div>

      <section className="rounded-2xl bg-[#1A1930] border border-[#9275FF]/40 p-5 space-y-2">
        <div className="text-xs font-semibold text-[#9275FF]">Best-fit option</div>
        <h3 className="text-base font-semibold text-white">
          {report.bestFitPathTitle}
        </h3>
        <p className="text-sm text-[#A5A3B5] leading-relaxed">
          {report.bestFitRationale}
        </p>
      </section>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-2.5">
          <h3 className="text-sm font-semibold text-white">Options explored</h3>
          <ul className="space-y-2 text-[13.5px] text-[#A5A3B5]">
            {report.optionsExplored.map((item) => (
              <li key={item} className="leading-relaxed">
                · {item}
              </li>
            ))}
          </ul>
        </section>

        <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-2.5">
          <h3 className="text-sm font-semibold text-[#FBBF24]">
            Risks & uncertainties
          </h3>
          <ul className="space-y-2 text-[13.5px] text-[#A5A3B5]">
            {report.keyRisks.map((item) => (
              <li key={item} className="leading-relaxed">
                · {item}
              </li>
            ))}
          </ul>
        </section>

        <section className="rounded-2xl bg-[#1A1930] border border-[#2A2945] p-5 space-y-2.5">
          <h3 className="text-sm font-semibold text-[#4ADE80]">Next steps</h3>
          <ul className="space-y-2 text-[13.5px] text-[#A5A3B5]">
            {report.nextSteps.map((item) => (
              <li key={item} className="leading-relaxed">
                · {item}
              </li>
            ))}
          </ul>
        </section>
      </div>

      <div className="flex flex-col sm:flex-row gap-3 pt-2">
        <button
          type="button"
          onClick={onSaveDecision}
          className="flex-1 min-h-[48px] px-5 py-3 rounded-xl bg-[#21203B] border border-[#2A2945] text-sm font-semibold text-white hover:border-[#9275FF]/50 transition-colors inline-flex items-center justify-center gap-2"
        >
          {session.isSaved ? (
            <BookmarkCheck className="w-4 h-4 text-[#4ADE80]" />
          ) : (
            <Bookmark className="w-4 h-4 text-[#9275FF]" />
          )}
          <span>{session.isSaved ? 'Saved to History' : 'Save Decision'}</span>
        </button>

        <button
          type="button"
          onClick={onFinishSession}
          className="flex-1 min-h-[48px] px-5 py-3 rounded-xl bg-gradient-to-r from-[#9275FF] to-[#6C8CFF] text-sm font-semibold text-white hover:brightness-105 transition-all inline-flex items-center justify-center gap-2"
        >
          <CheckCheck className="w-4 h-4" />
          <span>Finish Session</span>
        </button>
      </div>
    </div>
  );
}
