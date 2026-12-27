import 'chat_message.dart';
import 'decision_enums.dart';
import 'scenario_path.dart';

class DecisionSession {
  final String id;
  final String title;
  final String promptSummary;
  final DecisionCategory category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DecisionStatus status;
  final ConversationStage stage;
  final List<ChatMessage> messages;
  final List<ScenarioPath> scenarios;
  final DecisionReport? report;
  final int revisitedCount;
  final bool isSaved;

  const DecisionSession({
    required this.id,
    required this.title,
    required this.promptSummary,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    required this.stage,
    required this.messages,
    required this.scenarios,
    this.report,
    this.revisitedCount = 0,
    this.isSaved = false,
  });

  int get scenariosCount => scenarios.length;

  DecisionSession copyWith({
    String? id,
    String? title,
    String? promptSummary,
    DecisionCategory? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    DecisionStatus? status,
    ConversationStage? stage,
    List<ChatMessage>? messages,
    List<ScenarioPath>? scenarios,
    DecisionReport? report,
    int? revisitedCount,
    bool? isSaved,
  }) {
    return DecisionSession(
      id: id ?? this.id,
      title: title ?? this.title,
      promptSummary: promptSummary ?? this.promptSummary,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      stage: stage ?? this.stage,
      messages: messages ?? this.messages,
      scenarios: scenarios ?? this.scenarios,
      report: report ?? this.report,
      revisitedCount: revisitedCount ?? this.revisitedCount,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
