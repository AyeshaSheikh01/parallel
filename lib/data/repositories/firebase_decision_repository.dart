import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/chat_message.dart';
import '../../models/decision_enums.dart';
import '../../models/decision_session.dart';
import '../../models/scenario_path.dart';
import 'decision_repository.dart';

class BackendException implements Exception {
  final String message;
  final String? code;
  const BackendException(this.message, {this.code});

  @override
  String toString() => message;
}

class OrchestratorTurnResult {
  final String decisionId;
  final String title;
  final DecisionCategory category;
  final DecisionStatus status;
  final ConversationStage stage;
  final String assistantMessage;
  final List<String> suggestedResponses;
  final List<String> clarificationQuestions;
  final String? currentVerdict;
  final String? reportId;
  final int? reportVersion;
  final List<ScenarioPath> scenarios;
  final DecisionReport? report;
  final List<String> agentsExecuted;
  final bool idempotentReplay;

  const OrchestratorTurnResult({
    required this.decisionId,
    required this.title,
    required this.category,
    required this.status,
    required this.stage,
    required this.assistantMessage,
    required this.suggestedResponses,
    this.clarificationQuestions = const [],
    this.currentVerdict,
    this.reportId,
    this.reportVersion,
    required this.scenarios,
    this.report,
    this.agentsExecuted = const [],
    this.idempotentReplay = false,
  });
}

class FirebaseDecisionRepository implements DecisionRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  FirebaseDecisionRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    String region = 'us-central1',
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ?? FirebaseFunctions.instanceFor(region: region);

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw const BackendException(
        'Please sign in to analyze and save decisions.',
        code: 'unauthenticated',
      );
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _decisionsCol(String uid) {
    return _firestore.collection('users').doc(uid).collection('decisions');
  }

  @override
  Future<List<DecisionSession>> fetchSessions() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      return const [];
    }

    try {
      final snapshot = await _decisionsCol(uid)
          .orderBy('updated_at', descending: true)
          .get();

      final docs = snapshot.docs;
      final sessions = <DecisionSession>[];
      const batchSize = 5;
      for (var i = 0; i < docs.length; i += batchSize) {
        final end = (i + batchSize < docs.length) ? i + batchSize : docs.length;
        final chunk = docs.sublist(i, end);
        final batchSessions = await Future.wait(
          chunk.map((doc) async {
            final messagesSnap = await doc.reference
                .collection('messages')
                .orderBy('created_at_ms')
                .get();
            final messages = messagesSnap.docs.map(_mapMessage).toList();
            return mapDecisionDoc(doc.id, doc.data(), messages);
          }),
        );
        sessions.addAll(batchSessions);
      }
      return sessions;
    } on FirebaseException catch (e) {
      throw BackendException(
        e.message ?? 'Unable to load your decision history right now.',
        code: e.code,
      );
    }
  }

  @override
  Future<DecisionSession> saveSession(DecisionSession session) async {
    final uid = _requireUid();

    try {
      await _decisionsCol(uid).doc(session.id).set(
        {
          'title': session.title,
          'prompt_summary': session.promptSummary,
          'decision_category': session.category.name,
          'status': session.status.name,
          'stage': session.stage.name,
          'revisited_count': session.revisitedCount,
          'is_saved': session.isSaved,
          'updated_at': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      return session;
    } on FirebaseException catch (e) {
      throw BackendException(
        e.message ?? 'Unable to update decision metadata.',
        code: e.code,
      );
    }
  }

  @override
  Future<void> deleteSession(String id) async {
    _requireUid();
    try {
      final callable = _functions.httpsCallable(
        'delete_decision',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 60)),
      );
      await callable.call<Map<String, dynamic>>({'decision_id': id});
    } on FirebaseFunctionsException catch (e) {
      throw BackendException(
        e.message ?? 'Unable to delete decision session.',
        code: e.code,
      );
    } catch (e) {
      throw BackendException(
        'Unexpected error while deleting decision session: $e',
      );
    }
  }

  Future<OrchestratorTurnResult> startDecision({
    required String decisionId,
    required String decisionText,
    required String requestId,
    bool deepMode = true,
  }) async {
    _requireUid();
    return _callOrchestrator(
      functionName: 'start_decision',
      payload: {
        'decision_id': decisionId,
        'decision_text': decisionText,
        'request_id': requestId,
        'deep_mode': deepMode,
      },
    );
  }

  Future<OrchestratorTurnResult> submitFollowup({
    required String decisionId,
    required String messageText,
    required String requestId,
    bool deepMode = true,
  }) async {
    _requireUid();
    return _callOrchestrator(
      functionName: 'submit_followup',
      payload: {
        'decision_id': decisionId,
        'message_text': messageText,
        'request_id': requestId,
        'deep_mode': deepMode,
      },
    );
  }

  Future<OrchestratorTurnResult> generateFinalReport({
    required String decisionId,
    required String requestId,
  }) async {
    _requireUid();
    return _callOrchestrator(
      functionName: 'generate_final_report',
      payload: {
        'decision_id': decisionId,
        'request_id': requestId,
      },
    );
  }

  Future<OrchestratorTurnResult> _callOrchestrator({
    required String functionName,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final callable = _functions.httpsCallable(
        functionName,
        options: HttpsCallableOptions(timeout: const Duration(seconds: 110)),
      );
      final response = await callable.call<Map<String, dynamic>>(payload);
      final data = Map<String, dynamic>.from(response.data);
      return mapOrchestratorResponse(data);
    } on FirebaseFunctionsException catch (e) {
      throw BackendException(
        e.message ?? 'Unable to reach Parallel AI service.',
        code: e.code,
      );
    } catch (e) {
      throw BackendException(
        'Unexpected connection error while contacting Parallel AI: $e',
      );
    }
  }

  static OrchestratorTurnResult mapOrchestratorResponse(
    Map<String, dynamic> data,
  ) {
    final scenariosRaw = (data['scenarios'] as List<dynamic>?) ?? const [];
    final scenarios = scenariosRaw
        .whereType<Map>()
        .map((m) => _mapScenario(Map<String, dynamic>.from(m)))
        .toList();

    final reportRaw = data['report'];
    final report = reportRaw is Map
        ? mapReport(Map<String, dynamic>.from(reportRaw))
        : null;

    return OrchestratorTurnResult(
      decisionId: data['decision_id'] as String? ?? '',
      title: data['title'] as String? ?? 'Decision Exploration',
      category: _parseCategory(data['decision_category'] as String?),
      status: _parseStatus(data['status'] as String?),
      stage: _parseStage(data['stage'] as String?),
      assistantMessage: data['assistant_message'] as String? ?? '',
      suggestedResponses: _stringList(data['suggested_responses']),
      clarificationQuestions: _stringList(data['clarification_questions']),
      currentVerdict: data['current_verdict'] as String?,
      reportId: data['report_id'] as String?,
      reportVersion: (data['report_version'] as num?)?.toInt(),
      scenarios: scenarios,
      report: report,
      agentsExecuted: _stringList(data['agents_executed']),
      idempotentReplay: data['idempotent_replay'] as bool? ?? false,
    );
  }

  static DecisionSession mapDecisionDoc(
    String id,
    Map<String, dynamic> data,
    List<ChatMessage> messages,
  ) {
    final scenariosRaw = (data['scenarios'] as List<dynamic>?) ?? const [];
    final scenarios = scenariosRaw
        .whereType<Map>()
        .map((m) => _mapScenario(Map<String, dynamic>.from(m)))
        .toList();

    final reportRaw = data['latest_report'];
    final report = reportRaw is Map
        ? mapReport(Map<String, dynamic>.from(reportRaw))
        : null;

    final updatedAt = parseTimestamp(data['updated_at']);
    final createdAt = data['created_at'] != null
        ? parseTimestamp(data['created_at'], fallback: updatedAt)
        : updatedAt;

    return DecisionSession(
      id: id,
      title: data['title'] as String? ?? 'Decision Exploration',
      promptSummary: data['prompt_summary'] as String? ??
          data['original_input'] as String? ??
          '',
      category: _parseCategory(data['decision_category'] as String?),
      createdAt: createdAt,
      updatedAt: updatedAt,
      status: _parseStatus(data['status'] as String?),
      stage: _parseStage(data['stage'] as String?),
      messages: messages,
      scenarios: scenarios,
      report: report,
      revisitedCount: (data['revisited_count'] as num?)?.toInt() ?? 0,
      isSaved: data['is_saved'] as bool? ?? false,
    );
  }

  static ChatMessage _mapMessage(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final senderStr = data['sender'] as String? ?? 'parallel';
    final timestamp = data['created_at_ms'] != null
        ? parseTimestamp(data['created_at_ms'])
        : parseTimestamp(data['created_at']);

    return ChatMessage(
      id: doc.id,
      sender: senderStr == 'user' ? MessageSender.user : MessageSender.parallel,
      text: data['text'] as String? ?? '',
      timestamp: timestamp,
      suggestedResponses: _stringList(data['suggested_responses']),
    );
  }

  static ScenarioPath _mapScenario(Map<String, dynamic> map) {
    return ScenarioPath(
      id: map['id'] as String? ?? 'path',
      code: map['code'] as String? ?? 'Path',
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      description: map['description'] as String? ?? '',
      advantages: _stringList(map['advantages']),
      disadvantages: _stringList(map['disadvantages']),
      risks: _stringList(map['risks']),
      shortTermImplications: map['short_term_implications'] as String? ?? '',
      longTermPossibilities: map['long_term_possibilities'] as String? ?? '',
      financialConsiderations:
          map['financial_considerations'] as String? ?? '',
      careerImplications: map['career_implications'] as String? ?? '',
      personalConsiderations: map['personal_considerations'] as String? ?? '',
      branchNodes: _stringList(map['branch_nodes']),
    );
  }

  static DecisionReport mapReport(Map<String, dynamic> map) {
    return DecisionReport(
      decisionSummary: map['decision_summary'] as String? ?? '',
      optionsExplored: _stringList(map['options_explored']),
      comparisonSummary: map['comparison_summary'] as String? ?? '',
      bestFitPathTitle: map['best_fit_path_title'] as String? ?? '',
      bestFitRationale: map['best_fit_rationale'] as String? ?? '',
      keyRisks: _stringList(map['key_risks']),
      nextSteps: _stringList(map['next_steps']),
      verdict: map['verdict'] as String? ?? '',
      confidenceLevel: map['confidence_level'] as String? ?? '',
      remainingUncertainties: _stringList(map['remaining_uncertainties']),
    );
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value.map((e) => e.toString()).toList();
  }

  static DateTime parseTimestamp(dynamic value, {DateTime? fallback}) {
    if (value is Timestamp) return value.toDate();
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true)
          .toLocal();
    }
    if (value is String) {
      return DateTime.tryParse(value) ??
          fallback ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    }
    return fallback ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }

  static DecisionCategory _parseCategory(String? value) {
    for (final cat in DecisionCategory.values) {
      if (cat.name.toLowerCase() == (value ?? '').toLowerCase()) {
        return cat;
      }
    }
    return DecisionCategory.personal;
  }

  static DecisionStatus _parseStatus(String? value) {
    return value == DecisionStatus.completed.name
        ? DecisionStatus.completed
        : DecisionStatus.inProgress;
  }

  static ConversationStage _parseStage(String? value) {
    for (final st in ConversationStage.values) {
      if (st.name == value) return st;
    }
    return ConversationStage.understanding;
  }
}
