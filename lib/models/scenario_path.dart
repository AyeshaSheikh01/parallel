class ScenarioPath {
  final String id;
  final String code;
  final String title;
  final String subtitle;
  final String description;
  final List<String> advantages;
  final List<String> disadvantages;
  final List<String> risks;
  final String shortTermImplications;
  final String longTermPossibilities;
  final String financialConsiderations;
  final String careerImplications;
  final String personalConsiderations;
  final List<String> branchNodes;

  const ScenarioPath({
    required this.id,
    required this.code,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.advantages,
    required this.disadvantages,
    required this.risks,
    required this.shortTermImplications,
    required this.longTermPossibilities,
    required this.financialConsiderations,
    required this.careerImplications,
    required this.personalConsiderations,
    required this.branchNodes,
  });
}

class DecisionReport {
  final String decisionSummary;
  final List<String> optionsExplored;
  final String comparisonSummary;
  final String bestFitPathTitle;
  final String bestFitRationale;
  final List<String> keyRisks;
  final List<String> nextSteps;
  final String verdict;
  final String confidenceLevel;
  final List<String> remainingUncertainties;

  const DecisionReport({
    required this.decisionSummary,
    required this.optionsExplored,
    required this.comparisonSummary,
    required this.bestFitPathTitle,
    required this.bestFitRationale,
    required this.keyRisks,
    required this.nextSteps,
    this.verdict = '',
    this.confidenceLevel = '',
    this.remainingUncertainties = const [],
  });
}
