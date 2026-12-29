import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/chat_message.dart';
import '../../models/decision_enums.dart';
import '../../models/decision_session.dart';
import '../../models/user_profile.dart';
import '../mock_data/mock_chat_flows.dart';
import '../mock_data/mock_decisions.dart';
import '../services/firebase_auth_service.dart';
import 'firebase_decision_repository.dart';

abstract class DecisionRepository {
  Future<List<DecisionSession>> fetchSessions();
  Future<DecisionSession> saveSession(DecisionSession session);
  Future<void> deleteSession(String id);
}

class LocalMockDecisionRepository implements DecisionRepository {
  final List<DecisionSession> _store = MockDecisions.initialSessions();

  @override
  Future<List<DecisionSession>> fetchSessions() async {
    return List.unmodifiable(_store);
  }

  @override
  Future<DecisionSession> saveSession(DecisionSession session) async {
    final index = _store.indexWhere((item) => item.id == session.id);
    if (index >= 0) {
      _store[index] = session;
    } else {
      _store.insert(0, session);
    }
    return session;
  }

  @override
  Future<void> deleteSession(String id) async {
    _store.removeWhere((item) => item.id == id);
  }
}

class ParallelAppController extends ChangeNotifier {
  final DecisionRepository _repository;
  final FirebaseAuthService? _authService;
  StreamSubscription<User?>? _authSub;

  ParallelAppController({
    DecisionRepository? repository,
    FirebaseAuthService? authService,
    bool? useMockDefaults,
  })  : _repository = repository ?? FirebaseDecisionRepository(),
        _authService = (repository is LocalMockDecisionRepository)
            ? null
            : (authService ?? FirebaseAuthService()) {
    final mockMode = useMockDefaults ?? (_repository is LocalMockDecisionRepository);
    if (mockMode) {
      _sessions = MockDecisions.initialSessions();
      _currentUser = MockDecisions.sampleUser;
    } else {
      _sessions = [];
      _currentUser = null;
      _initFirebaseAuthListener();
    }
  }

  int _currentTabIndex = 0;
  List<DecisionSession> _sessions = [];
  UserProfile? _currentUser;
  bool _isLoading = false;
  bool _showEmptyInsightsDemo = false;
  String? _errorMessage;
  int _authEpoch = 0;
  final Set<String> _syncedSessionIds = <String>{};
  final Set<String> _inFlightSessionRequests = <String>{};

  int get currentTabIndex => _currentTabIndex;
  List<DecisionSession> get sessions => List.unmodifiable(_sessions);
  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get showEmptyInsightsDemo => _showEmptyInsightsDemo;
  String? get errorMessage => _errorMessage;
  bool get isUsingMockBackend => _repository is LocalMockDecisionRepository;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void _initFirebaseAuthListener() {
    final auth = _authService;
    if (auth == null) return;
    _authSub = auth.authStateChanges().listen((user) async {
      if (user == null) {
        _authEpoch++;
        _currentUser = null;
        _sessions = [];
        _syncedSessionIds.clear();
        _inFlightSessionRequests.clear();
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
        return;
      }
      await _hydrateAuthenticatedUser();
    });
  }

  Future<void> _hydrateAuthenticatedUser() async {
    final auth = _authService;
    if (auth == null) return;
    final epoch = ++_authEpoch;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final profile = await auth.loadCurrentUserProfile();
      final fetched = await _repository.fetchSessions();
      if (epoch != _authEpoch) return;
      _currentUser = profile;
      _sessions = fetched;
      _syncedSessionIds
        ..clear()
        ..addAll(fetched.map((s) => s.id));
    } catch (e) {
      if (epoch != _authEpoch) return;
      _errorMessage = e.toString();
    } finally {
      if (epoch == _authEpoch) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  List<DecisionSession> get recentSessions {
    final sorted = List<DecisionSession>.from(_sessions)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sorted.take(2).toList();
  }

  int get totalDecisions => _sessions.length;
  int get totalScenariosGenerated =>
      _sessions.fold<int>(0, (sum, s) => sum + s.scenarios.length);
  int get completedDecisionsCount =>
      _sessions.where((s) => s.status == DecisionStatus.completed).length;
  int get revisitedDecisionsCount =>
      _sessions.where((s) => s.revisitedCount > 0).length;

  Map<DecisionCategory, int> get categoryBreakdown {
    final map = <DecisionCategory, int>{};
    for (final session in _sessions) {
      map[session.category] = (map[session.category] ?? 0) + 1;
    }
    return map;
  }

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void toggleInsightsEmptyDemo() {
    _showEmptyInsightsDemo = !_showEmptyInsightsDemo;
    notifyListeners();
  }

  DecisionSession? getSessionById(String id) {
    for (final session in _sessions) {
      if (session.id == id) return session;
    }
    return null;
  }

  DecisionSession createNewSession({String? initialPrompt}) {
    final now = DateTime.now();
    final trimmed = initialPrompt?.trim() ?? '';
    final isIslamabad = trimmed.toLowerCase().contains('islamabad');
    final title = trimmed.isNotEmpty
        ? (trimmed.length > 52 ? '${trimmed.substring(0, 52)}...' : trimmed)
        : 'New Decision Exploration';

    final List<ChatMessage> initialMessages = trimmed.isNotEmpty
        ? [
            ChatMessage(
              id: 'msg_${now.millisecondsSinceEpoch}_1',
              sender: MessageSender.user,
              text: trimmed,
              timestamp: now,
            ),
            if (isUsingMockBackend)
              ChatMessage(
                id: 'msg_${now.millisecondsSinceEpoch}_2',
                sender: MessageSender.parallel,
                text: isIslamabad
                    ? "That's a significant decision. Before exploring different possibilities, I want to understand what's motivating this move.\n\nWhat is the biggest reason you're considering Islamabad?"
                    : "I'm ready to help you think this through. Before mapping possible futures, what is the biggest driver behind this decision right now?",
                timestamp: now,
                suggestedResponses: isIslamabad
                    ? const [
                        'Better university opportunities',
                        'Career prospects',
                        'A different environment',
                        'Personal independence',
                        'Something else',
                      ]
                    : const [
                        'Growth & new opportunities',
                        'Financial security',
                        'Personal independence',
                        'Work-life balance',
                      ],
              ),
          ]
        : [
            ChatMessage(
              id: 'msg_${now.millisecondsSinceEpoch}_0',
              sender: MessageSender.parallel,
              text:
                  "What decision is on your mind today? Describe what you're weighing—no need to have it all figured out yet.",
              timestamp: now,
              suggestedResponses: const [
                "I'm thinking about moving to Islamabad for university, but I'm not sure if it's the right decision.",
                'Should I switch into a new career track this year?',
                'Should I accept a startup internship or focus on research?',
              ],
            ),
          ];

    final session = DecisionSession(
      id: 'dec_${now.millisecondsSinceEpoch}',
      title: title,
      promptSummary: trimmed.isNotEmpty
          ? trimmed
          : 'Exploring alternatives and reaching a clear decision.',
      category: isIslamabad
          ? DecisionCategory.education
          : DecisionCategory.personal,
      createdAt: now,
      updatedAt: now,
      status: DecisionStatus.inProgress,
      stage: trimmed.isNotEmpty
          ? ConversationStage.contextGathering
          : ConversationStage.understanding,
      messages: initialMessages,
      scenarios: isUsingMockBackend
          ? (isIslamabad
              ? MockDecisions.islamabadScenarios
              : MockChatFlows.buildScenariosForPrompt(title))
          : const [],
    );

    _sessions = [session, ..._sessions];
    _errorMessage = null;
    if (isUsingMockBackend) {
      _repository.saveSession(session);
    }
    notifyListeners();
    return session;
  }

  Future<void> appendUserMessage({
    required String sessionId,
    required String text,
  }) async {
    final session = getSessionById(sessionId);
    if (session == null || text.trim().isEmpty) return;

    final now = DateTime.now();
    final isFirstUserMessage =
        session.messages.where((m) => m.sender == MessageSender.user).isEmpty;
    final cleanText = text.trim();

    final updatedTitle = isFirstUserMessage
        ? (cleanText.length > 52
            ? '${cleanText.substring(0, 52)}...'
            : cleanText)
        : session.title;

    final updatedCategory = isFirstUserMessage
        ? _inferCategory(cleanText)
        : session.category;

    final updatedScenarios = (isFirstUserMessage && isUsingMockBackend)
        ? (cleanText.toLowerCase().contains('islamabad')
            ? MockDecisions.islamabadScenarios
            : MockChatFlows.buildScenariosForPrompt(cleanText))
        : session.scenarios;

    final userMsg = ChatMessage(
      id: 'msg_${now.millisecondsSinceEpoch}_u',
      sender: MessageSender.user,
      text: cleanText,
      timestamp: now,
    );

    final intermediate = session.copyWith(
      title: updatedTitle,
      promptSummary: isFirstUserMessage ? cleanText : session.promptSummary,
      category: updatedCategory,
      scenarios: updatedScenarios,
      updatedAt: now,
      messages: [...session.messages, userMsg],
    );
    _errorMessage = null;
    _replaceSession(intermediate, persist: isUsingMockBackend);
  }

  Future<void> generateParallelReply({
    required String sessionId,
    required String lastUserText,
    String? requestId,
  }) async {
    final session = getSessionById(sessionId);
    if (session == null) return;

    final repo = _repository;
    if (repo is! FirebaseDecisionRepository) {
      final step = MockChatFlows.generateReply(
        userInput: lastUserText,
        currentStage: session.stage,
        decisionTitle: session.title,
      );

      final reply = ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}_p',
        sender: MessageSender.parallel,
        text: step.response,
        timestamp: DateTime.now(),
        suggestedResponses: step.suggestedResponses,
      );

      final report = step.nextStage == ConversationStage.finalReport
          ? (session.report ??
              MockChatFlows.buildReportForSession(
                title: session.title,
                scenarios: session.scenarios,
              ))
          : session.report;

      final updated = session.copyWith(
        stage: step.nextStage,
        updatedAt: DateTime.now(),
        messages: [...session.messages, reply],
        report: report,
      );
      _replaceSession(updated);
      return;
    }

    if (_inFlightSessionRequests.contains(sessionId)) {
      return;
    }

    _errorMessage = null;
    final epoch = _authEpoch;
    final reqId = requestId ?? 'req_${DateTime.now().millisecondsSinceEpoch}';
    final deepMode = _currentUser?.preferences.scenarioDepthMode ?? true;
    final isInitialRemoteTurn = !_syncedSessionIds.contains(sessionId);
    _inFlightSessionRequests.add(sessionId);

    try {
      final result = isInitialRemoteTurn
          ? await repo.startDecision(
              decisionId: sessionId,
              decisionText: lastUserText,
              requestId: reqId,
              deepMode: deepMode,
            )
          : await repo.submitFollowup(
              decisionId: sessionId,
              messageText: lastUserText,
              requestId: reqId,
              deepMode: deepMode,
            );

      if (epoch != _authEpoch) return;
      _syncedSessionIds.add(sessionId);
      final reply = ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}_p',
        sender: MessageSender.parallel,
        text: result.assistantMessage,
        timestamp: DateTime.now(),
        suggestedResponses: result.suggestedResponses,
      );

      final latest = getSessionById(sessionId) ?? session;
      final updated = latest.copyWith(
        title: result.title.isNotEmpty ? result.title : latest.title,
        category: result.category,
        status: result.status,
        stage: result.stage,
        scenarios:
            result.scenarios.isNotEmpty ? result.scenarios : latest.scenarios,
        report: result.report ?? latest.report,
        updatedAt: DateTime.now(),
        messages: [...latest.messages, reply],
      );
      _replaceSession(updated, persist: false);
    } catch (e) {
      if (epoch != _authEpoch) return;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _inFlightSessionRequests.remove(sessionId);
    }
  }

  Future<void> ensureReportGenerated(String sessionId) async {
    final session = getSessionById(sessionId);
    if (session == null) return;

    final repo = _repository;
    if (repo is! FirebaseDecisionRepository) {
      final report = session.report ??
          MockChatFlows.buildReportForSession(
            title: session.title,
            scenarios: session.scenarios,
          );
      _replaceSession(
        session.copyWith(
          stage: ConversationStage.finalReport,
          report: report,
          updatedAt: DateTime.now(),
        ),
      );
      return;
    }

    if (session.stage == ConversationStage.finalReport &&
        session.report != null) {
      return;
    }

    if (!_syncedSessionIds.contains(sessionId)) {
      _errorMessage = 'Share your decision in chat first to generate a report.';
      notifyListeners();
      return;
    }

    final epoch = _authEpoch;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await repo.generateFinalReport(
        decisionId: sessionId,
        requestId: 'final_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (epoch != _authEpoch) return;
      final latest = getSessionById(sessionId) ?? session;
      final reply = ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}_p',
        sender: MessageSender.parallel,
        text: result.assistantMessage,
        timestamp: DateTime.now(),
        suggestedResponses: result.suggestedResponses,
      );
      final updated = latest.copyWith(
        status: result.status,
        stage: result.stage,
        scenarios:
            result.scenarios.isNotEmpty ? result.scenarios : latest.scenarios,
        report: result.report ?? latest.report,
        updatedAt: DateTime.now(),
        messages: [...latest.messages, reply],
      );
      _replaceSession(updated, persist: false);
    } catch (e) {
      if (epoch != _authEpoch) return;
      _errorMessage = e.toString();
    } finally {
      if (epoch == _authEpoch) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void markSessionSaved(String sessionId) {
    final session = getSessionById(sessionId);
    if (session == null) return;
    _replaceSession(
      session.copyWith(
        isSaved: true,
        status: DecisionStatus.completed,
        stage: ConversationStage.finalReport,
        updatedAt: DateTime.now(),
      ),
      persist: isUsingMockBackend || _syncedSessionIds.contains(sessionId),
    );
  }

  void markSessionCompleted(String sessionId) {
    final session = getSessionById(sessionId);
    if (session == null) return;
    _replaceSession(
      session.copyWith(
        status: DecisionStatus.completed,
        stage: ConversationStage.finalReport,
        updatedAt: DateTime.now(),
      ),
      persist: isUsingMockBackend || _syncedSessionIds.contains(sessionId),
    );
  }

  void incrementRevisited(String sessionId) {
    final session = getSessionById(sessionId);
    if (session == null) return;
    _replaceSession(
      session.copyWith(
        revisitedCount: session.revisitedCount + 1,
      ),
      persist: isUsingMockBackend || _syncedSessionIds.contains(sessionId),
    );
  }

  Future<void> deleteDecision(String sessionId) async {
    final previous = _sessions;
    final wasSynced = _syncedSessionIds.contains(sessionId);
    _sessions = _sessions.where((s) => s.id != sessionId).toList();
    _syncedSessionIds.remove(sessionId);
    _errorMessage = null;
    notifyListeners();
    if (_repository is LocalMockDecisionRepository ||
        (_authService?.currentFirebaseUser != null && wasSynced)) {
      try {
        await _repository.deleteSession(sessionId);
      } catch (e) {
        _sessions = previous;
        if (wasSynced) _syncedSessionIds.add(sessionId);
        _errorMessage = e.toString();
        notifyListeners();
        rethrow;
      }
    }
  }

  Future<void> refreshSessions() async {
    final epoch = _authEpoch;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (isUsingMockBackend) {
        await Future<void>.delayed(const Duration(milliseconds: 550));
      }
      final fetched = await _repository.fetchSessions();
      if (epoch != _authEpoch) return;
      _sessions = fetched;
      _syncedSessionIds
        ..clear()
        ..addAll(fetched.map((s) => s.id));
    } catch (e) {
      if (epoch != _authEpoch) return;
      _errorMessage = e.toString();
    } finally {
      if (epoch == _authEpoch) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _authService;
    if (auth == null) {
      signInMock(email: email);
      return;
    }
    _errorMessage = null;
    _currentUser = await auth.signIn(email: email, password: password);
    await refreshSessions();
  }

  Future<void> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final auth = _authService;
    if (auth == null) {
      signInMock(email: email, displayName: displayName);
      return;
    }
    _errorMessage = null;
    _currentUser = await auth.signUp(
      displayName: displayName,
      email: email,
      password: password,
    );
    await refreshSessions();
  }

  void signInMock({
    required String email,
    String? displayName,
  }) {
    final cleanEmail =
        email.trim().isEmpty ? 'alex.morgan@parallel.local' : email.trim();
    final derivedName = displayName?.trim().isNotEmpty == true
        ? displayName!.trim()
        : cleanEmail.split('@').first.replaceAll('.', ' ');
    final formattedName = derivedName
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
    final initials = formattedName
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    _currentUser = UserProfile(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      displayName: formattedName.isEmpty ? 'Parallel Explorer' : formattedName,
      email: cleanEmail,
      roleLabel: 'Parallel Member',
      avatarInitials: initials.isEmpty ? 'PE' : initials,
    );
    notifyListeners();
  }

  Future<void> updateProfile({
    required String displayName,
    required String email,
    required String roleLabel,
  }) async {
    final user = _currentUser;
    if (user == null) return;
    final previous = user;
    final initials = displayName
        .trim()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    final updated = user.copyWith(
      displayName: displayName.trim(),
      email: email.trim(),
      roleLabel: roleLabel.trim(),
      avatarInitials: initials.isEmpty ? user.avatarInitials : initials,
    );
    _errorMessage = null;
    _currentUser = updated;
    notifyListeners();
    try {
      await _authService?.updateUserProfile(updated);
    } catch (e) {
      _currentUser = previous;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updatePreferences(UserPreferences preferences) async {
    final user = _currentUser;
    if (user == null) return;
    final previous = user;
    _errorMessage = null;
    _currentUser = user.copyWith(preferences: preferences);
    notifyListeners();
    try {
      await _authService?.updatePreferences(preferences);
    } catch (e) {
      _currentUser = previous;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> signOut() async {
    _authEpoch++;
    await _authService?.signOut();
    _currentUser = null;
    _inFlightSessionRequests.clear();
    _isLoading = false;
    if (!isUsingMockBackend) {
      _sessions = [];
      _syncedSessionIds.clear();
    }
    notifyListeners();
  }

  void _replaceSession(DecisionSession updated, {bool persist = true}) {
    final previous = getSessionById(updated.id);
    _sessions = _sessions
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
    notifyListeners();
    if (persist) {
      unawaited(_persistSessionUpdate(updated, previous));
    }
  }

  Future<void> _persistSessionUpdate(
    DecisionSession updated,
    DecisionSession? previous,
  ) async {
    final epoch = _authEpoch;
    try {
      await _repository.saveSession(updated);
    } catch (e) {
      if (epoch != _authEpoch) return;
      if (previous != null) {
        _sessions = _sessions
            .map((item) => item.id == updated.id ? previous : item)
            .toList();
      }
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  DecisionCategory _inferCategory(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('university') ||
        lower.contains('degree') ||
        lower.contains('study') ||
        lower.contains('islamabad')) {
      return DecisionCategory.education;
    }
    if (lower.contains('job') ||
        lower.contains('career') ||
        lower.contains('internship') ||
        lower.contains('work')) {
      return DecisionCategory.career;
    }
    if (lower.contains('move') ||
        lower.contains('city') ||
        lower.contains('relocate')) {
      return DecisionCategory.relocation;
    }
    if (lower.contains('money') ||
        lower.contains('invest') ||
        lower.contains('rent')) {
      return DecisionCategory.finance;
    }
    return DecisionCategory.personal;
  }
}

class ParallelControllerScope extends InheritedNotifier<ParallelAppController> {
  const ParallelControllerScope({
    super.key,
    required ParallelAppController controller,
    required super.child,
  }) : super(notifier: controller);

  static ParallelAppController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<ParallelControllerScope>();
    assert(scope != null, 'ParallelControllerScope not found in widget tree.');
    return scope!.notifier!;
  }
}
