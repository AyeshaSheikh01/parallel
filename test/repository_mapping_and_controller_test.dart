import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallel/data/repositories/decision_repository.dart';
import 'package:parallel/data/repositories/firebase_decision_repository.dart';
import 'package:parallel/models/decision_enums.dart';
import 'package:parallel/models/decision_session.dart';

class _FailingSaveRepository implements DecisionRepository {
  bool shouldFailSave = false;
  bool shouldFailDelete = false;
  int saveCalls = 0;

  @override
  Future<void> deleteSession(String id) async {
    if (shouldFailDelete) {
      throw const BackendException('Delete failed on backend.');
    }
  }

  @override
  Future<List<DecisionSession>> fetchSessions() async => const [];

  @override
  Future<DecisionSession> saveSession(DecisionSession session) async {
    saveCalls++;
    if (shouldFailSave) {
      throw const BackendException('Permission denied.');
    }
    return session;
  }
}

void main() {
  group('FirebaseDecisionRepository mapping', () {
    test('mapReport preserves verdict, confidence_level, and uncertainties', () {
      final report = FirebaseDecisionRepository.mapReport({
        'decision_summary': 'Relocate to Islamabad for CS.',
        'options_explored': ['Path A', 'Path B'],
        'comparison_summary': 'Path A offers stronger networking.',
        'best_fit_path_title': 'Path A',
        'best_fit_rationale': 'Fits growth goals.',
        'key_risks': ['Higher rent'],
        'next_steps': ['Confirm budget'],
        'verdict': 'Favourable with conditions',
        'confidence_level': 'Moderate',
        'remaining_uncertainties': ['Exact hostel rent', 'Scholarship decision'],
      });

      expect(report.verdict, 'Favourable with conditions');
      expect(report.confidenceLevel, 'Moderate');
      expect(report.remainingUncertainties, [
        'Exact hostel rent',
        'Scholarship decision',
      ]);
    });

    test('mapOrchestratorResponse preserves all backend DTO metadata', () {
      final dto = FirebaseDecisionRepository.mapOrchestratorResponse({
        'decision_id': 'dec_42',
        'title': 'Move for university',
        'decision_category': 'education',
        'status': 'inProgress',
        'stage': 'contextGathering',
        'assistant_message': 'Tell me more about budget.',
        'suggested_responses': ['Family covers it'],
        'clarification_questions': ['What is your monthly budget?'],
        'current_verdict': 'Insufficient information',
        'report_id': 'report_v1',
        'report_version': 1,
        'scenarios': const [],
        'agents_executed': ['understanding_agent'],
        'idempotent_replay': true,
      });

      expect(dto.decisionId, 'dec_42');
      expect(dto.category, DecisionCategory.education);
      expect(dto.stage, ConversationStage.contextGathering);
      expect(dto.clarificationQuestions, ['What is your monthly budget?']);
      expect(dto.currentVerdict, 'Insufficient information');
      expect(dto.reportId, 'report_v1');
      expect(dto.reportVersion, 1);
      expect(dto.agentsExecuted, ['understanding_agent']);
      expect(dto.idempotentReplay, isTrue);
    });

    test('parseTimestamp handles Timestamp, epoch ms, ISO 8601, and fallback', () {
      final ts = Timestamp.fromMillisecondsSinceEpoch(1700000000000);
      expect(
        FirebaseDecisionRepository.parseTimestamp(ts).millisecondsSinceEpoch,
        1700000000000,
      );
      expect(
        FirebaseDecisionRepository.parseTimestamp(1700000000000)
            .millisecondsSinceEpoch,
        1700000000000,
      );
      expect(
        FirebaseDecisionRepository.parseTimestamp('2025-01-15T10:30:00Z')
            .toUtc(),
        DateTime.utc(2025, 1, 15, 10, 30),
      );
      final fallback = DateTime.utc(2024, 6, 1);
      expect(
        FirebaseDecisionRepository.parseTimestamp(null, fallback: fallback),
        fallback,
      );
      expect(
        FirebaseDecisionRepository.parseTimestamp('not-a-date',
            fallback: fallback),
        fallback,
      );
    });

    test('mapDecisionDoc handles missing optional fields safely', () {
      final session = FirebaseDecisionRepository.mapDecisionDoc(
        'dec_sparse',
        {
          'original_input': 'Should I change jobs?',
          'updated_at': '2025-03-01T12:00:00Z',
        },
        const [],
      );

      expect(session.id, 'dec_sparse');
      expect(session.promptSummary, 'Should I change jobs?');
      expect(session.category, DecisionCategory.personal);
      expect(session.status, DecisionStatus.inProgress);
      expect(session.stage, ConversationStage.understanding);
      expect(session.createdAt.toUtc(), DateTime.utc(2025, 3, 1, 12));
      expect(session.updatedAt.toUtc(), DateTime.utc(2025, 3, 1, 12));
      expect(session.report, isNull);
    });
  });

  group('ParallelAppController persistence rollback', () {
    test('markSessionSaved rolls back and surfaces error on saveSession failure',
        () async {
      final repo = _FailingSaveRepository();
      final controller = ParallelAppController(
        repository: repo,
        useMockDefaults: true,
      );
      addTearDown(controller.dispose);

      final session = controller.createNewSession(initialPrompt: 'Test choice');
      // Wait for initial save from createNewSession to settle.
      await Future<void>.delayed(Duration.zero);

      repo.shouldFailSave = true;
      controller.markSessionSaved(session.id);
      await Future<void>.delayed(Duration.zero);

      final after = controller.getSessionById(session.id)!;
      expect(after.isSaved, isFalse);
      expect(controller.errorMessage, contains('Permission denied.'));
    });
  });
}
