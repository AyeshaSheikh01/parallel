import {
  ConversationStage,
  DecisionCategory,
  DecisionReport,
  DecisionSession,
  ScenarioPath,
  UserProfile,
} from '../types/parallel';

export const CONVERSATION_STAGES: {
  id: ConversationStage;
  label: string;
}[] = [
  { id: 'understanding', label: 'Understanding' },
  { id: 'contextGathering', label: 'Context gathering' },
  { id: 'decisionAnalysis', label: 'Decision analysis' },
  { id: 'exploringPossibilities', label: 'Exploring possibilities' },
  { id: 'comparingFutures', label: 'Comparing futures' },
  { id: 'finalReport', label: 'Final decision report' },
];

export const SAMPLE_USER: UserProfile = {
  id: 'user_ayesha_01',
  displayName: 'Ayesha Tariq',
  email: 'ayesha.tariq@parallel.local',
  roleLabel: 'Computer Science Senior',
  avatarInitials: 'AT',
  preferences: {
    decisionReminders: true,
    weeklyReflectionDigest: false,
    scenarioDepthMode: true,
    localHistoryRetention: true,
    analyticsConsent: false,
  },
};

export const ISLAMABAD_SCENARIOS: ScenarioPath[] = [
  {
    id: 'path_isb_move',
    code: 'Path A',
    title: 'Move to Islamabad',
    subtitle: 'Relocate for the full university experience',
    description:
      'Commit to relocating to Islamabad for your degree, embracing a new academic ecosystem and independent day-to-day living.',
    advantages: [
      'New environment with focused university campuses',
      'Potentially better networking opportunities with peers and faculty',
      'Greater personal independence and self-reliance',
    ],
    disadvantages: [
      'Additional living, housing, and travel expenses',
      'Distance from family and established local support',
      'Adjustment period during your first semester',
    ],
    risks: [
      'Monthly living expenses may exceed initial estimates',
      'Early homesickness could affect initial academic focus',
    ],
    shortTermImplications:
      'First 3–6 months require budgeting, hostel or flat setup, and building a new everyday routine.',
    longTermPossibilities:
      'Broader national network, stronger adaptability, and closer proximity to Islamabad tech and policy hubs.',
    financialConsiderations:
      'Higher monthly outlay for accommodation, utilities, and periodic travel home.',
    careerImplications:
      'Access to campus career fairs, research groups, and Islamabad-based internships.',
    personalConsiderations:
      'Significant boost in autonomy alongside fewer spontaneous family moments.',
    branchNodes: [
      'Arrange housing & budget',
      'Join campus & tech circles',
      'Graduate with broad network',
    ],
  },
  {
    id: 'path_isb_stay',
    code: 'Path B',
    title: 'Stay in current city',
    subtitle: 'Build momentum within familiar surroundings',
    description:
      'Enroll locally and channel saved relocation expenses into skill-building, certifications, or side projects.',
    advantages: [
      'Familiar surroundings with zero relocation friction',
      'Significantly lower relocation and living costs',
      'Immediate access to your existing support system',
    ],
    disadvantages: [
      'Different campus culture and potentially narrower local network',
      'Fewer daily pressures that force rapid independence',
      'May wonder what relocating could have unlocked',
    ],
    risks: [
      'Comfort zone could slow down personal growth if not intentional',
      'Niche specializations may require proactive remote networking',
    ],
    shortTermImplications:
      'Smooth academic transition with immediate financial stability and family proximity.',
    longTermPossibilities:
      'Debt-light graduation with savings available for postgraduate study or future relocation.',
    financialConsiderations:
      'Minimal housing overhead; tuition remains the primary recurring cost.',
    careerImplications:
      'Relies more on proactive internships, remote work, and regional industry connections.',
    personalConsiderations:
      'Strong emotional continuity and family support during demanding exam seasons.',
    branchNodes: [
      'Enroll at local university',
      'Reinvest saved living costs',
      'Target regional or remote roles',
    ],
  },
  {
    id: 'path_isb_middle',
    code: 'Path C',
    title: 'Explore a middle option',
    subtitle: 'Stage the decision with lower upfront commitment',
    description:
      'Consider transferring later, or test Islamabad through a summer internship, exchange semester, or short visit first.',
    advantages: [
      'Preserves optionality to transfer after gathering real data',
      'Lets you explore internships or exchange opportunities in Islamabad',
      'Evaluates the decision after verifying living costs firsthand',
    ],
    disadvantages: [
      'Credit transfer policies can be strict or delay graduation',
      'Requires active planning so deferral does not stall momentum',
    ],
    risks: [
      'Transfer seats are competitive and not guaranteed',
      'Splitting focus between two cities may dilute campus involvement',
    ],
    shortTermImplications:
      'Spend 1–2 semesters clarifying academic fit and visiting Islamabad campuses firsthand.',
    longTermPossibilities:
      'Either a confident, well-researched transfer or deeper commitment where you are.',
    financialConsiderations:
      'Defers relocation expenses until scholarships or part-time income are verified.',
    careerImplications:
      'Summer programs in Islamabad still open doors without locking in a four-year move.',
    personalConsiderations:
      'Reduces regret by turning an all-or-nothing choice into an informed experiment.',
    branchNodes: [
      'Check transfer & aid rules',
      'Complete short Islamabad stint',
      'Commit with firsthand clarity',
    ],
  },
];

export const ISLAMABAD_REPORT: DecisionReport = {
  decisionSummary:
    'Deciding whether to relocate to Islamabad for university or build your degree path from your current city.',
  optionsExplored: [
    'Path A — Move to Islamabad for full immersion, campus networking, and personal independence.',
    'Path B — Stay in your current city to preserve financial stability and family support.',
    'Path C — Explore a staged middle path via summer stints, visiting semesters, or conditional transfer.',
  ],
  comparisonSummary:
    'Moving to Islamabad trades higher monthly expenses and initial adjustment for independence and fresh academic circles. Staying locally protects your budget and support system, while a staged approach lowers upfront risk at the cost of extra coordination.',
  bestFitPathTitle: 'Path A — Move to Islamabad (with a 6-month budget check)',
  bestFitRationale:
    'Based on your priority toward university opportunities and personal independence, relocating aligns most closely with what you want out of your degree—provided monthly housing costs are verified with a clear six-month buffer.',
  keyRisks: [
    'Underestimating living, transport, and setup expenses during semester one.',
    'Assuming networking happens automatically without intentional club or lab participation.',
    'Overlooking scholarship renewal criteria tied to first-year GPA.',
  ],
  nextSteps: [
    'Build a realistic 12-month Islamabad living budget including emergency reserves.',
    'Speak with two current students in your target department about workload and housing.',
    'Confirm credit transfer or deferral deadlines before paying any non-refundable deposit.',
  ],
};

export const INITIAL_SESSIONS: DecisionSession[] = [
  {
    id: 'dec_islamabad',
    title: 'Should I move to Islamabad for university?',
    promptSummary:
      'Weighing relocation costs, independence, and university networking opportunities against staying home.',
    category: 'Education',
    createdAt: '2026-12-13',
    updatedAt: '2026-12-15',
    updatedLabel: '3h ago',
    status: 'completed',
    stage: 'finalReport',
    revisitedCount: 2,
    isSaved: true,
    messages: [
      {
        id: 'm1',
        sender: 'user',
        text: "I'm thinking about moving to Islamabad for university, but I'm not sure if it's the right decision.",
        timestamp: '10:12 AM',
      },
      {
        id: 'm2',
        sender: 'parallel',
        text: "That's a significant decision. Before exploring different possibilities, I want to understand what's motivating this move.\n\nWhat is the biggest reason you're considering Islamabad?",
        timestamp: '10:12 AM',
        suggestedResponses: [
          'Better university opportunities',
          'Career prospects',
          'A different environment',
          'Personal independence',
          'Something else',
        ],
      },
      {
        id: 'm3',
        sender: 'user',
        text: 'Better university opportunities and personal independence.',
        timestamp: '10:14 AM',
      },
      {
        id: 'm4',
        sender: 'parallel',
        text: 'That clarifies your priorities. Alongside growth and independence, what practical constraint matters most right now—finances, family expectations, or adapting to a new city?',
        timestamp: '10:14 AM',
      },
      {
        id: 'm5',
        sender: 'user',
        text: 'Mostly living expenses and being away from family support.',
        timestamp: '10:16 AM',
      },
      {
        id: 'm6',
        sender: 'parallel',
        text: 'I have mapped three realistic paths—relocating full-time, staying locally, or taking a staged middle route—so you can compare trade-offs side by side.',
        timestamp: '10:16 AM',
      },
    ],
    scenarios: ISLAMABAD_SCENARIOS,
    report: ISLAMABAD_REPORT,
  },
  {
    id: 'dec_career_pivot',
    title: 'Should I change my career path?',
    promptSummary:
      'Evaluating a shift from generalist software support into product design over the next year.',
    category: 'Career',
    createdAt: '2026-12-09',
    updatedAt: '2026-12-11',
    updatedLabel: '4d ago',
    status: 'inProgress',
    stage: 'exploringPossibilities',
    revisitedCount: 1,
    isSaved: false,
    messages: [
      {
        id: 'c1',
        sender: 'user',
        text: 'I enjoy solving user problems more than maintaining legacy tickets. Should I switch to product design?',
        timestamp: '2:20 PM',
      },
      {
        id: 'c2',
        sender: 'parallel',
        text: 'Shifting direction works best when you test the waters before burning bridges. Would you be able to shadow a design team or build two case studies alongside your current role?',
        timestamp: '2:20 PM',
        suggestedResponses: [
          'Build portfolio part-time',
          'Apply to junior roles directly',
          'Take a structured design cohort',
        ],
      },
    ],
    scenarios: [
      {
        id: 'path_career_a',
        code: 'Path A',
        title: 'Transition gradually via internal projects',
        subtitle: 'Keep current income while building proof of work',
        description:
          'Partner with product managers on UI critiques and ship two real case studies before switching roles.',
        advantages: [
          'Zero sudden income gap',
          'Real production artifacts rather than fictional exercises',
        ],
        disadvantages: ['Slower timeline requiring evening or weekend focus'],
        risks: ['Burnout if current workload leaves little creative energy'],
        shortTermImplications:
          '3–6 months of structured skill building and portfolio curation.',
        longTermPossibilities:
          'Smooth pivot into product design with domain credibility.',
        financialConsiderations: 'Full salary preserved during transition.',
        careerImplications:
          'Positions you as a hybrid builder who understands technical constraints.',
        personalConsiderations: 'Requires disciplined weekly boundaries.',
        branchNodes: [
          'Shadow product squad',
          'Ship 2 real case studies',
          'Apply internally or externally',
        ],
      },
      {
        id: 'path_career_b',
        code: 'Path B',
        title: 'Full-time pivot & studio immersion',
        subtitle: 'Accelerate learning through dedicated focus',
        description:
          'Step away from current work for 4–6 months to focus exclusively on design fundamentals and portfolio.',
        advantages: ['Fastest skill compression and dedicated mentorship'],
        disadvantages: ['Immediate pause in monthly earnings'],
        risks: ['Junior hiring cycles can take longer than expected'],
        shortTermImplications:
          'Intensive daily design practice funded by personal savings.',
        longTermPossibilities:
          'Earlier entry into design-focused teams if hiring market cooperates.',
        financialConsiderations:
          'Requires 6–9 months of living runway plus program tuition.',
        careerImplications:
          'Clear commitment signal to recruiters, balanced by employment gap.',
        personalConsiderations:
          'High focus with lower day-to-day context switching.',
        branchNodes: [
          'Secure 9-month buffer',
          'Complete studio sprint',
          'Target product design roles',
        ],
      },
    ],
  },
  {
    id: 'dec_internship',
    title: 'Should I pursue an internship?',
    promptSummary:
      'Choosing between a paid summer startup internship and staying free for thesis preparation.',
    category: 'Career',
    createdAt: '2026-12-03',
    updatedAt: '2026-12-06',
    updatedLabel: '9d ago',
    status: 'completed',
    stage: 'finalReport',
    revisitedCount: 1,
    isSaved: true,
    messages: [
      {
        id: 'i1',
        sender: 'user',
        text: 'I received an offer for a 10-week product engineering internship, but my final-year thesis starts soon.',
        timestamp: '4:05 PM',
      },
      {
        id: 'i2',
        sender: 'parallel',
        text: 'Both options shape your post-graduation story. Let us compare industry momentum against academic depth.',
        timestamp: '4:05 PM',
      },
    ],
    scenarios: [
      {
        id: 'path_intern_a',
        code: 'Path A',
        title: 'Accept the 10-week internship',
        subtitle: 'Prioritize real-world shipping experience',
        description:
          'Join the startup for summer and scope a realistic thesis topic before fall begins.',
        advantages: [
          'Stronger resume signal and return-offer potential',
          'Practical mentorship and team velocity',
        ],
        disadvantages: ['Less unscheduled summer time for deep reading'],
        risks: ['Starting fall semester without a clear thesis proposal'],
        shortTermImplications:
          'Busy summer balanced by immediate professional feedback.',
        longTermPossibilities:
          'Smoother transition into full-time engineering roles.',
        financialConsiderations: 'Paid stipend boosts pre-graduation savings.',
        careerImplications: 'Direct industry reference and shipped work.',
        personalConsiderations: 'Requires light weekend prep for fall.',
        branchNodes: [
          'Confirm 10-week end date',
          'Outline thesis topic early',
          'Graduate with experience',
        ],
      },
      {
        id: 'path_intern_b',
        code: 'Path B',
        title: 'Focus on research & thesis prep',
        subtitle: 'Optimize for academic depth or grad school',
        description:
          'Dedicate summer to literature review, prototyping, and co-authoring with your advisor.',
        advantages: ['Deep technical focus and potential publication'],
        disadvantages: ['One fewer industry internship on your CV'],
        risks: ['Isolation if campus labs are quiet over summer'],
        shortTermImplications:
          'Flexible schedule with full control over daily research.',
        longTermPossibilities:
          'Stronger graduate school or R&D lab applications.',
        financialConsiderations:
          'Foregoes summer internship stipend unless lab-funded.',
        careerImplications: 'Favors research-heavy paths over general tech.',
        personalConsiderations: 'Lower daily schedule pressure.',
        branchNodes: [
          'Lock advisor milestones',
          'Draft research prototype',
          'Submit strong thesis early',
        ],
      },
    ],
    report: {
      decisionSummary:
        'Deciding between a 10-week startup internship and dedicating the summer exclusively to thesis preparation.',
      optionsExplored: [
        'Path A — Accept the 10-week internship and scope the thesis lightly on weekends.',
        'Path B — Decline the internship to pursue deeper research and academic output.',
      ],
      comparisonSummary:
        'The internship delivers immediate workplace proof and income, whereas research focus strengthens academic credentials.',
      bestFitPathTitle: 'Path A — Accept the 10-week internship',
      bestFitRationale:
        'Because the internship has a clear 10-week boundary before fall classes resume, you gain practical experience while keeping time in September to execute your thesis.',
      keyRisks: [
        'Scope creep extending internship hours into fall semester.',
        'Waiting until September to choose a thesis advisor.',
      ],
      nextSteps: [
        'Confirm exact internship end date in writing.',
        'Agree on a lightweight summer reading list with your thesis advisor.',
      ],
    },
  },
];

export function generateLocalReply(
  userInput: string,
  currentStage: ConversationStage,
  decisionTitle: string
): {
  nextStage: ConversationStage;
  response: string;
  suggestedResponses: string[];
} {
  const lower = userInput.toLowerCase();
  const isIslamabad =
    lower.includes('islamabad') ||
    decisionTitle.toLowerCase().includes('islamabad');

  switch (currentStage) {
    case 'understanding':
      if (isIslamabad) {
        return {
          nextStage: 'contextGathering',
          response:
            "That's a significant decision. Before exploring different possibilities, I want to understand what's motivating this move.\n\nWhat is the biggest reason you're considering Islamabad?",
          suggestedResponses: [
            'Better university opportunities',
            'Career prospects',
            'A different environment',
            'Personal independence',
            'Something else',
          ],
        };
      }
      return {
        nextStage: 'contextGathering',
        response:
          'Thank you for sharing that. To map realistic futures rather than generic advice, let us ground this in what matters most to you.\n\nWhat outcome would make you feel proud of this choice a year from now?',
        suggestedResponses: [
          'Faster career growth',
          'Financial stability',
          'Personal independence',
          'Less stress & balance',
          'Keeping options open',
        ],
      };

    case 'contextGathering':
      return {
        nextStage: 'decisionAnalysis',
        response:
          'Got it—that priority gives clear direction. Now let us look at your real-world constraints.\n\nWhat feels like the biggest limitation or concern holding you back right now?',
        suggestedResponses: [
          'Financial cost & budget',
          'Family or support proximity',
          'Time & timeline pressure',
          'Uncertainty about the outcome',
        ],
      };

    case 'decisionAnalysis':
      return {
        nextStage: 'exploringPossibilities',
        response:
          'I have enough context to separate the signal from the noise. Instead of forcing a binary yes-or-no, I have structured three distinct paths—including a balanced middle option.\n\nWould you like to examine these parallel futures or share one more constraint first?',
        suggestedResponses: [
          'Explore parallel futures',
          'Add one more constraint',
          'Compare the main trade-offs',
        ],
      };

    case 'exploringPossibilities':
      return {
        nextStage: 'comparingFutures',
        response:
          'Each path carries distinct short-term friction and long-term upside. You can open Future Exploration anytime to inspect the branching tree, or move straight to comparing trade-offs.',
        suggestedResponses: [
          'Compare futures side by side',
          'Generate final decision report',
        ],
      };

    case 'comparingFutures':
      return {
        nextStage: 'finalReport',
        response:
          'Your priorities and constraints point to clear trade-offs across all paths. Ready whenever you are to review your structured Final Decision Report.',
        suggestedResponses: ['Open final decision report'],
      };

    case 'finalReport':
      return {
        nextStage: 'finalReport',
        response:
          'Your session has reached a clear synthesis. Open the Final Decision Report to save your decision, review next steps, or revisit any scenario.',
        suggestedResponses: ['Open final decision report'],
      };
  }
}

export function buildScenariosForPrompt(topic: string): ScenarioPath[] {
  const clean = topic.trim() || 'this decision';
  return [
    {
      id: 'path_custom_a',
      code: 'Path A',
      title: 'Commit to the bold move',
      subtitle: `Pursue "${clean}" wholeheartedly`,
      description:
        'Take the primary leap forward, accepting short-term adjustment in exchange for higher upside and new momentum.',
      advantages: [
        'Breaks inertia and unlocks new environments',
        'Strong alignment with long-term ambition',
        'Builds confidence through decisive action',
      ],
      disadvantages: [
        'Higher upfront transition effort and uncertainty',
        'Requires restructuring parts of your current routine',
      ],
      risks: [
        'Early adaptation friction if support systems are thin',
        'Resource strain if unexpected costs appear',
      ],
      shortTermImplications:
        'Immediate focus on logistics, setting milestones, and navigating an unfamiliar first 90 days.',
      longTermPossibilities:
        'Compounding growth, broader connections, and zero regret about not trying.',
      financialConsiderations:
        'Requires dedicated transition buffer for the first 3–6 months.',
      careerImplications:
        'Signals initiative and opens doors outside your current baseline.',
      personalConsiderations:
        'Stretches comfort zones and accelerates self-trust.',
      branchNodes: [
        'Lock key logistics',
        'Navigate 90-day transition',
        'Build new baseline momentum',
      ],
    },
    {
      id: 'path_custom_b',
      code: 'Path B',
      title: 'Protect your current base',
      subtitle: 'Stay steady and optimize where you are',
      description:
        'Preserve your current stability, keeping financial and personal commitments predictable while strengthening your foundation.',
      advantages: [
        'Predictable costs and low transition stress',
        'Preserves close relationships and existing routines',
        'Frees mental energy for steady execution',
      ],
      disadvantages: [
        'Slower change of scenery or network expansion',
        'Risk of lingering "what if" curiosity',
      ],
      risks: ['Stagnation if current environment lacks fresh challenges'],
      shortTermImplications:
        'Minimal disruption; immediate focus stays on execution and saving resources.',
      longTermPossibilities:
        'Stronger reserves and readiness when an even better opportunity arrives.',
      financialConsiderations:
        'Preserves savings and avoids transition overhead.',
      careerImplications: 'Steady progression within familiar expectations.',
      personalConsiderations: 'High day-to-day predictability and calm.',
      branchNodes: [
        'Refine current routine',
        'Reinvest saved resources',
        'Reassess in 6 months',
      ],
    },
    {
      id: 'path_custom_c',
      code: 'Path C',
      title: 'Run a low-risk experiment',
      subtitle: 'Test a reversible middle option first',
      description:
        'Design a 4–8 week trial, part-time commitment, or conditional milestone before making an irreversible call.',
      advantages: [
        'Converts guesswork into firsthand evidence',
        'Keeps both primary options open longer',
        'Dramatically lowers downside exposure',
      ],
      disadvantages: [
        'Requires extra coordination and clear decision deadlines',
        'Partial commitment may feel less decisive short term',
      ],
      risks: ['Indecision if you never set a firm evaluation date'],
      shortTermImplications:
        'Execute a time-boxed test with clear criteria for moving forward or stepping back.',
      longTermPossibilities:
        'An evidence-backed final choice with far lower anxiety.',
      financialConsiderations:
        'Caps financial exposure to a small, defined trial budget.',
      careerImplications:
        'Demonstrates thoughtful judgment while expanding real options.',
      personalConsiderations:
        'Reduces overwhelm by breaking one big choice into testable steps.',
      branchNodes: [
        'Define 6-week experiment',
        'Evaluate real feedback',
        'Commit to best-fit path',
      ],
    },
  ];
}

export function buildReportForSession(
  title: string,
  scenarios: ScenarioPath[]
): DecisionReport {
  const first = scenarios[0];
  return {
    decisionSummary: `Structured exploration of "${title}", balancing growth priorities, practical constraints, and reversible next steps.`,
    optionsExplored: scenarios.map((s) => `${s.code} — ${s.title}: ${s.subtitle}`),
    comparisonSummary:
      'Committing boldly maximizes momentum and new environments at higher upfront effort; staying steady safeguards current stability; testing a middle option trades speed for evidence.',
    bestFitPathTitle: first
      ? `${first.code} — ${first.title}`
      : 'Path C — Run a low-risk experiment',
    bestFitRationale:
      'Aligned with the priorities and constraints surfaced during your conversation, moving forward intentionally—paired with clear guardrails—offers the clearest route to long-term clarity.',
    keyRisks: [
      'Underestimating transition time or hidden recurring costs.',
      'Making a final call before verifying key assumptions with people already on that path.',
    ],
    nextSteps: [
      'List the top two assumptions that must hold true over the next 90 days.',
      'Talk to someone who recently navigated a similar choice for grounded perspective.',
      'Set a calendar checkpoint to review your decision after completing step one.',
    ],
  };
}
