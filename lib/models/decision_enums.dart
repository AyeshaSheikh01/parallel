enum DecisionStatus {
  inProgress,
  completed,
}

enum DecisionCategory {
  education,
  career,
  relocation,
  finance,
  relationships,
  personal,
}

extension DecisionCategoryX on DecisionCategory {
  String get label {
    switch (this) {
      case DecisionCategory.education:
        return 'Education';
      case DecisionCategory.career:
        return 'Career';
      case DecisionCategory.relocation:
        return 'Relocation';
      case DecisionCategory.finance:
        return 'Finance';
      case DecisionCategory.relationships:
        return 'Relationships';
      case DecisionCategory.personal:
        return 'Personal';
    }
  }
}

enum ConversationStage {
  understanding,
  contextGathering,
  decisionAnalysis,
  exploringPossibilities,
  comparingFutures,
  finalReport,
}

extension ConversationStageX on ConversationStage {
  int get stepIndex => index;

  String get title {
    switch (this) {
      case ConversationStage.understanding:
        return 'Understanding';
      case ConversationStage.contextGathering:
        return 'Context gathering';
      case ConversationStage.decisionAnalysis:
        return 'Decision analysis';
      case ConversationStage.exploringPossibilities:
        return 'Exploring possibilities';
      case ConversationStage.comparingFutures:
        return 'Comparing futures';
      case ConversationStage.finalReport:
        return 'Final decision report';
    }
  }
}
