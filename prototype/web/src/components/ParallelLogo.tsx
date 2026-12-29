interface ParallelLogoProps {
  size?: number;
  showWordmark?: boolean;
}

export function ParallelLogo({
  size = 26,
  showWordmark = true,
}: ParallelLogoProps) {
  return (
    <div className="inline-flex items-center gap-2.5 shrink-0">
      <svg
        width={size}
        height={size}
        viewBox="0 0 32 32"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
        aria-hidden="true"
      >
        <defs>
          <linearGradient id="parallelMarkGrad" x1="6" y1="27" x2="24" y2="5" gradientUnits="userSpaceOnUse">
            <stop stopColor="#9275FF" />
            <stop offset="1" stopColor="#6C8CFF" />
          </linearGradient>
        </defs>
        <path
          d="M9 27C9 16 9 12 9 5.5"
          stroke="url(#parallelMarkGrad)"
          strokeWidth="3"
          strokeLinecap="round"
        />
        <path
          d="M9 20C18 18.5 23 14 23 5.5"
          stroke="#6C8CFF"
          strokeOpacity="0.82"
          strokeWidth="2.4"
          strokeLinecap="round"
        />
        <circle cx="9" cy="5.5" r="2.3" fill="#FFFFFF" />
        <circle cx="23" cy="5.5" r="2.1" fill="#6C8CFF" />
        <circle cx="9" cy="27" r="2.1" fill="#9275FF" />
      </svg>
      {showWordmark && (
        <span className="text-[19px] font-bold tracking-tight text-white whitespace-nowrap">
          Parallel
        </span>
      )}
    </div>
  );
}
