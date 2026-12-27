import { ScenarioPath } from '../types/parallel';

export function HeroBranchesVisual() {
  return (
    <div className="relative w-full h-32 rounded-xl overflow-hidden bg-[#0B0B14]/60 border border-[#2A2945]/70">
      <svg
        viewBox="0 0 420 128"
        className="w-full h-full"
        preserveAspectRatio="none"
        aria-hidden="true"
      >
        <defs>
          <radialGradient id="heroHalo" cx="62%" cy="50%" r="55%">
            <stop offset="0%" stopColor="#9275FF" stopOpacity="0.22" />
            <stop offset="55%" stopColor="#6C8CFF" stopOpacity="0.06" />
            <stop offset="100%" stopColor="#0B0B14" stopOpacity="0" />
          </radialGradient>
        </defs>
        <rect width="420" height="128" fill="url(#heroHalo)" />
        <line x1="0" y1="32" x2="420" y2="32" stroke="#2A2945" strokeOpacity="0.45" strokeWidth="1" />
        <line x1="0" y1="64" x2="420" y2="64" stroke="#2A2945" strokeOpacity="0.45" strokeWidth="1" />
        <line x1="0" y1="96" x2="420" y2="96" stroke="#2A2945" strokeOpacity="0.45" strokeWidth="1" />

        {/* Glow strokes */}
        <path
          d="M 36 68 C 150 68, 220 28, 378 28"
          fill="none"
          stroke="#9275FF"
          strokeOpacity="0.22"
          strokeWidth="8"
          strokeLinecap="round"
        />
        <path
          d="M 36 68 C 150 68, 220 66, 386 66"
          fill="none"
          stroke="#6C8CFF"
          strokeOpacity="0.18"
          strokeWidth="7"
          strokeLinecap="round"
        />
        <path
          d="M 36 68 C 150 68, 220 102, 370 102"
          fill="none"
          stroke="#9C8CFF"
          strokeOpacity="0.15"
          strokeWidth="6"
          strokeLinecap="round"
        />

        {/* Crisp timeline curves */}
        <path
          d="M 36 68 C 150 68, 220 28, 378 28"
          fill="none"
          stroke="#9275FF"
          strokeWidth="2.6"
          strokeLinecap="round"
        />
        <path
          d="M 36 68 C 150 68, 220 66, 386 66"
          fill="none"
          stroke="#6C8CFF"
          strokeWidth="2.2"
          strokeLinecap="round"
        />
        <path
          d="M 36 68 C 150 68, 220 102, 370 102"
          fill="none"
          stroke="#9C8CFF"
          strokeOpacity="0.78"
          strokeWidth="1.9"
          strokeLinecap="round"
        />

        {/* Origin & terminal nodes */}
        <circle cx="36" cy="68" r="8" fill="#9275FF" fillOpacity="0.28" />
        <circle cx="36" cy="68" r="4.5" fill="#FFFFFF" />

        <circle cx="378" cy="28" r="5.5" fill="#9275FF" />
        <circle cx="378" cy="28" r="2.4" fill="#FFFFFF" />

        <circle cx="386" cy="66" r="5.5" fill="#6C8CFF" />
        <circle cx="386" cy="66" r="2.4" fill="#FFFFFF" />

        <circle cx="370" cy="102" r="5" fill="#9C8CFF" />
        <circle cx="370" cy="102" r="2.2" fill="#FFFFFF" />
      </svg>
    </div>
  );
}

interface BranchingTreeMapProps {
  scenarios: ScenarioPath[];
  selectedId: string;
  onSelect: (id: string) => void;
}

export function BranchingTreeMap({
  scenarios,
  selectedId,
  onSelect,
}: BranchingTreeMapProps) {
  const count = Math.max(1, scenarios.length);

  return (
    <div className="rounded-2xl bg-[#131322] border border-[#2A2945] p-4 sm:p-5">
      <div className="flex items-center justify-between mb-3">
        <span className="text-sm font-semibold text-white">
          Branching Possibility Map
        </span>
        <span className="text-xs text-[#A5A3B5] tabular-nums">
          {scenarios.length} paths
        </span>
      </div>

      <div className="w-full h-40">
        <svg viewBox="0 0 560 150" className="w-full h-full" aria-label="Branching decision tree">
          <circle cx="26" cy="75" r="11" fill="#9275FF" fillOpacity="0.18" />
          <circle cx="26" cy="75" r="5" fill="#FFFFFF" />

          {scenarios.map((scenario, idx) => {
            const ratio = count === 1 ? 0.5 : idx / (count - 1);
            const targetY = 24 + ratio * 102;
            const isSelected = scenario.id === selectedId;
            const strokeColor = isSelected
              ? '#9275FF'
              : idx % 2 === 0
              ? '#6C8CFF'
              : '#8E8AA8';

            return (
              <g
                key={scenario.id}
                onClick={() => onSelect(scenario.id)}
                className="cursor-pointer"
              >
                <path
                  d={`M 26 75 C 220 75, 250 ${targetY}, 526 ${targetY}`}
                  fill="none"
                  stroke={strokeColor}
                  strokeOpacity={isSelected ? 1 : 0.48}
                  strokeWidth={isSelected ? 2.8 : 1.8}
                  strokeLinecap="round"
                />
                <circle
                  cx="305"
                  cy={targetY}
                  r="3.5"
                  fill={strokeColor}
                  fillOpacity={isSelected ? 0.95 : 0.6}
                />
                <circle
                  cx="526"
                  cy={targetY}
                  r={isSelected ? 7.5 : 5.5}
                  fill={strokeColor}
                />
                {isSelected && (
                  <circle cx="526" cy={targetY} r="3" fill="#FFFFFF" />
                )}
              </g>
            );
          })}
        </svg>
      </div>

      <div className="flex flex-wrap gap-2 mt-3">
        {scenarios.map((scenario) => {
          const isSelected = scenario.id === selectedId;
          return (
            <button
              key={scenario.id}
              type="button"
              onClick={() => onSelect(scenario.id)}
              className={`min-h-[40px] px-3.5 py-2 rounded-xl text-xs font-medium transition-colors whitespace-nowrap shrink-0 border ${
                isSelected
                  ? 'bg-[#9275FF]/20 border-[#9275FF] text-white'
                  : 'bg-[#1A1930] border-[#2A2945] text-[#A5A3B5] hover:text-white hover:border-[#9275FF]/40'
              }`}
            >
              {scenario.code}: {scenario.title}
            </button>
          );
        })}
      </div>

      <p className="mt-3 text-[11.5px] text-[#6E6C80]">
        Hypothetical scenarios illustrate possible trade-offs, not guaranteed predictions.
      </p>
    </div>
  );
}
