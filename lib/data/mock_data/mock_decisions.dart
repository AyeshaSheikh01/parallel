import '../../models/chat_message.dart';
import '../../models/decision_enums.dart';
import '../../models/decision_session.dart';
import '../../models/scenario_path.dart';
import '../../models/user_profile.dart';

class MockDecisions {
  MockDecisions._();

  static const UserProfile sampleUser = UserProfile(
    id: 'user_ayesha_01',
    displayName: 'Ayesha Tariq',
    email: 'ayesha.tariq@parallel.local',
    roleLabel: 'Computer Science Senior',
    avatarInitials: 'AT',
  );

  static final List<ScenarioPath> islamabadScenarios = [
    const ScenarioPath(
      id: 'path_isb_move',
      code: 'Path A',
      title: 'Move to Islamabad',
      subtitle: 'Relocate for the full university experience',
      description:
          'Commit to relocating to Islamabad for your degree, embracing a new academic ecosystem and independent day-to-day living.',
      advantages: [
        'New environment with focused university campuses',
        'Potentially stronger peer and faculty networking opportunities',
        'Greater personal independence and self-reliance',
      ],
      disadvantages: [
        'Additional housing, travel, and living expenses',
        'Distance from family and established local support',
        'Adjustment period during your first semester',
      ],
      risks: [
        'Living costs may increase faster than initial estimates',
        'Homesickness or isolation could affect early academic focus',
      ],
      shortTermImplications:
          'First 3–6 months require budgeting, hostel or flat setup, and building an everyday routine from scratch.',
      longTermPossibilities:
          'Broader national network, stronger adaptability, and closer proximity to Islamabad tech and policy hubs.',
      financialConsiderations:
          'Higher monthly outlay for accommodation, utilities, and periodic travel home.',
      careerImplications:
          'Access to campus career fairs, research groups, and Islamabad-based internships.',
      personalConsiderations:
          'Significant boost in autonomy alongside fewer spontaneous family moments.',
      branchNodes: [
        'Accept admission & arrange housing',
        'Build campus & industry circle',
        'Graduate with independent network',
      ],
    ),
    const ScenarioPath(
      id: 'path_isb_stay',
      code: 'Path B',
      title: 'Stay in current city',
      subtitle: 'Build momentum within familiar surroundings',
      description:
          'Enroll locally and channel saved relocation expenses into skill-building, certifications, or side projects.',
      advantages: [
        'Familiar surroundings with zero relocation friction',
        'Significantly lower living and accommodation costs',
        'Immediate access to your existing support system',
      ],
      disadvantages: [
        'Different campus culture and potentially narrower local network',
        'Fewer daily pressures that force rapid independence',
        'May wonder what relocating could have unlocked',
      ],
      risks: [
        'Comfort zone could slow down personal growth if not intentional',
        'Specific niche specializations may require remote networking',
      ],
      shortTermImplications:
          'Smooth academic transition with immediate financial stability and family proximity.',
      longTermPossibilities:
          'Debt-light graduation with savings available for postgraduate study or future relocation.',
      financialConsiderations:
          'Minimal housing overhead; tuition remains the primary recurring cost.',
      careerImplications:
          'Relies more on proactive internships, remote work, and local industry connections.',
      personalConsiderations:
          'Strong emotional continuity and family support during demanding exam seasons.',
      branchNodes: [
        'Enroll at local university',
        'Reinvest saved living costs',
        'Target remote or regional roles',
      ],
    ),
    const ScenarioPath(
      id: 'path_isb_middle',
      code: 'Path C',
      title: 'Explore a middle option',
      subtitle: 'Stage the decision with lower upfront commitment',
      description:
          'Start locally or defer briefly while testing Islamabad through a summer internship, exchange semester, or credit transfer.',
      advantages: [
        'Preserves optionality to transfer after year one',
        'Lets you test life in Islamabad via internships or short programs',
        'Creates breathing room to gather concrete cost and campus data',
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
          'Defers relocation expenses until you have verified scholarships or part-time income.',
      careerImplications:
          'Summer programs in Islamabad still open doors without locking in a four-year move.',
      personalConsiderations:
          'Reduces regret by turning an all-or-nothing choice into an informed experiment.',
      branchNodes: [
        'Gather transfer & scholarship facts',
        'Complete short Islamabad stint',
        'Commit with firsthand clarity',
      ],
    ),
  ];

  static final DecisionReport islamabadReport = const DecisionReport(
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
        'Based on your priority toward career prospects and personal independence, relocating aligns most closely with what you want out of university—provided monthly housing costs are verified with a clear six-month buffer.',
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
  );

  static List<DecisionSession> initialSessions() {
    final now = DateTime.now();
    return [
      DecisionSession(
        id: 'dec_islamabad',
        title: 'Should I move to Islamabad for university?',
        promptSummary:
            'Weighing relocation costs, independence, and university networking opportunities against staying home.',
        category: DecisionCategory.education,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 3)),
        status: DecisionStatus.completed,
        stage: ConversationStage.finalReport,
        revisitedCount: 2,
        isSaved: true,
        messages: [
          ChatMessage(
            id: 'm1',
            sender: MessageSender.user,
            text:
                "I'm thinking about moving to Islamabad for university, but I'm not sure if it's the right decision.",
            timestamp: now.subtract(const Duration(days: 2, hours: 2)),
          ),
          ChatMessage(
            id: 'm2',
            sender: MessageSender.parallel,
            text:
                "That's a significant decision. Before exploring different possibilities, I want to understand what's motivating this move.\n\nWhat is the biggest reason you're considering Islamabad?",
            timestamp: now.subtract(const Duration(days: 2, hours: 2)),
            suggestedResponses: const [
              'Better university opportunities',
              'Career prospects',
              'A different environment',
              'Personal independence',
              'Something else',
            ],
          ),
          ChatMessage(
            id: 'm3',
            sender: MessageSender.user,
            text: 'Better university opportunities and personal independence.',
            timestamp: now.subtract(const Duration(days: 2, hours: 1)),
          ),
          ChatMessage(
            id: 'm4',
            sender: MessageSender.parallel,
            text:
                'That clarifies your priorities. Alongside growth and independence, what practical constraint matters most right now—finances, family expectations, or adapting to a new city?',
            timestamp: now.subtract(const Duration(days: 2, hours: 1)),
          ),
          ChatMessage(
            id: 'm5',
            sender: MessageSender.user,
            text: 'Mostly living expenses and being away from family support.',
            timestamp: now.subtract(const Duration(days: 2)),
          ),
          ChatMessage(
            id: 'm6',
            sender: MessageSender.parallel,
            text:
                'I have mapped three realistic paths—relocating full-time, staying locally, or taking a staged middle route—so you can compare trade-offs side by side.',
            timestamp: now.subtract(const Duration(days: 2)),
          ),
        ],
        scenarios: islamabadScenarios,
        report: islamabadReport,
      ),
      DecisionSession(
        id: 'dec_career_pivot',
        title: 'Should I change my career path?',
        promptSummary:
            'Evaluating a shift from generalist software support into product design over the next year.',
        category: DecisionCategory.career,
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(days: 4)),
        status: DecisionStatus.inProgress,
        stage: ConversationStage.exploringPossibilities,
        revisitedCount: 1,
        messages: [
          ChatMessage(
            id: 'c1',
            sender: MessageSender.user,
            text:
                'I enjoy solving user problems more than maintaining legacy tickets. Should I switch to product design?',
            timestamp: now.subtract(const Duration(days: 6)),
          ),
          ChatMessage(
            id: 'c2',
            sender: MessageSender.parallel,
            text:
                'Shifting direction works best when you test the waters before burning bridges. Would you be able to shadow a design team or build two case studies alongside your current role?',
            timestamp: now.subtract(const Duration(days: 6)),
            suggestedResponses: const [
              'Build portfolio part-time',
              'Apply to junior roles directly',
              'Take a structured design cohort',
            ],
          ),
        ],
        scenarios: const [
          ScenarioPath(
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
            disadvantages: [
              'Slower timeline requiring evening or weekend focus',
            ],
            risks: [
              'Burnout if current workload leaves little creative energy',
            ],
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
          ),
          ScenarioPath(
            id: 'path_career_b',
            code: 'Path B',
            title: 'Full-time pivot & bootcamp',
            subtitle: 'Accelerate learning through dedicated immersion',
            description:
                'Step away from current work for 4–6 months to focus exclusively on design fundamentals and portfolio.',
            advantages: [
              'Fastest skill compression and dedicated mentorship',
            ],
            disadvantages: [
              'Immediate pause in monthly earnings',
            ],
            risks: [
              'Junior hiring cycles can take longer than expected',
            ],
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
              'Secure 9-month savings buffer',
              'Complete intensive studio work',
              'Target product design roles',
            ],
          ),
        ],
      ),
      DecisionSession(
        id: 'dec_internship',
        title: 'Should I pursue an internship?',
        promptSummary:
            'Choosing between a paid summer startup internship and staying free for thesis preparation.',
        category: DecisionCategory.career,
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now.subtract(const Duration(days: 9)),
        status: DecisionStatus.completed,
        stage: ConversationStage.finalReport,
        revisitedCount: 1,
        isSaved: true,
        messages: [
          ChatMessage(
            id: 'i1',
            sender: MessageSender.user,
            text:
                'I received an offer for a 10-week product engineering internship, but my final-year thesis starts soon.',
            timestamp: now.subtract(const Duration(days: 12)),
          ),
          ChatMessage(
            id: 'i2',
            sender: MessageSender.parallel,
            text:
                'Both options shape your post-graduation story. Let us compare industry momentum against academic depth.',
            timestamp: now.subtract(const Duration(days: 12)),
          ),
        ],
        scenarios: const [
          ScenarioPath(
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
            disadvantages: [
              'Less unscheduled summer time for deep reading',
            ],
            risks: [
              'Starting fall semester without a clear thesis proposal',
            ],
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
          ),
          ScenarioPath(
            id: 'path_intern_b',
            code: 'Path B',
            title: 'Focus on research & thesis prep',
            subtitle: 'Optimize for academic depth or grad school',
            description:
                'Dedicate summer to literature review, prototyping, and co-authoring with your advisor.',
            advantages: [
              'Deep technical focus and potential publication',
            ],
            disadvantages: [
              'One fewer industry internship on your CV',
            ],
            risks: [
              'Isolation if campus labs are quiet over summer',
            ],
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
          ),
        ],
        report: const DecisionReport(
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
        ),
      ),
    ];
  }
}
