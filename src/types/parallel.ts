export type DecisionStatus = 'inProgress' | 'completed';

export type DecisionCategory =
  | 'Education'
  | 'Career'
  | 'Relocation'
  | 'Finance'
  | 'Relationships'
  | 'Personal';

export type ConversationStage =
  | 'understanding'
  | 'contextGathering'
  | 'decisionAnalysis'
  | 'exploringPossibilities'
  | 'comparingFutures'
  | 'finalReport';

export interface ChatMessage {
  id: string;
  sender: 'user' | 'parallel';
  text: string;
  timestamp: string;
  suggestedResponses?: string[];
}

export interface ScenarioPath {
  id: string;
  code: string;
  title: string;
  subtitle: string;
  description: string;
  advantages: string[];
  disadvantages: string[];
  risks: string[];
  shortTermImplications: string;
  longTermPossibilities: string;
  financialConsiderations: string;
  careerImplications: string;
  personalConsiderations: string;
  branchNodes: string[];
}

export interface DecisionReport {
  decisionSummary: string;
  optionsExplored: string[];
  comparisonSummary: string;
  bestFitPathTitle: string;
  bestFitRationale: string;
  keyRisks: string[];
  nextSteps: string[];
}

export interface DecisionSession {
  id: string;
  title: string;
  promptSummary: string;
  category: DecisionCategory;
  createdAt: string;
  updatedAt: string;
  updatedLabel: string;
  status: DecisionStatus;
  stage: ConversationStage;
  messages: ChatMessage[];
  scenarios: ScenarioPath[];
  report?: DecisionReport;
  revisitedCount: number;
  isSaved: boolean;
}

export interface UserPreferences {
  decisionReminders: boolean;
  weeklyReflectionDigest: boolean;
  scenarioDepthMode: boolean;
  localHistoryRetention: boolean;
  analyticsConsent: boolean;
}

export interface UserProfile {
  id: string;
  displayName: string;
  email: string;
  roleLabel: string;
  avatarInitials: string;
  preferences: UserPreferences;
}

export type MainTab = 'home' | 'insights' | 'history' | 'profile';

export type ActiveRoute =
  | { type: 'tab'; tab: MainTab }
  | { type: 'chat'; sessionId: string }
  | { type: 'futures'; sessionId: string }
  | { type: 'compare'; sessionId: string }
  | { type: 'report'; sessionId: string }
  | { type: 'signin' }
  | { type: 'signup' };
