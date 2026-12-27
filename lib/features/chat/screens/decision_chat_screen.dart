import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/parallel_logo.dart';
import '../../../data/repositories/decision_repository.dart';
import '../../../models/decision_enums.dart';
import '../../decision/screens/final_decision_report_screen.dart';
import '../../decision/screens/future_exploration_screen.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/stage_progress_bar.dart';
import '../widgets/suggested_response_chips.dart';

class DecisionChatScreen extends StatefulWidget {
  final String sessionId;

  const DecisionChatScreen({
    super.key,
    required this.sessionId,
  });

  @override
  State<DecisionChatScreen> createState() => _DecisionChatScreenState();
}

class _DecisionChatScreenState extends State<DecisionChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  String? _lastFailedUserText;
  String? _lastFailedRequestId;

  Future<void> _sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _isTyping) return;

    final controller = ParallelControllerScope.of(context);
    _inputController.clear();
    setState(() => _isTyping = true);

    await controller.appendUserMessage(
      sessionId: widget.sessionId,
      text: text,
    );
    _scrollToBottom();

    if (controller.isUsingMockBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 780));
    }
    if (!mounted) return;

    final reqId = 'req_${DateTime.now().millisecondsSinceEpoch}';
    try {
      await controller.generateParallelReply(
        sessionId: widget.sessionId,
        lastUserText: text,
        requestId: reqId,
      );
      _lastFailedUserText = null;
      _lastFailedRequestId = null;
    } catch (_) {
      _lastFailedUserText = text;
      _lastFailedRequestId = reqId;
    }

    if (!mounted) return;
    setState(() => _isTyping = false);
    _scrollToBottom();
  }

  Future<void> _retryLastMessage() async {
    final text = _lastFailedUserText;
    if (text == null || _isTyping) return;
    final controller = ParallelControllerScope.of(context);
    setState(() => _isTyping = true);
    try {
      await controller.generateParallelReply(
        sessionId: widget.sessionId,
        lastUserText: text,
        requestId: _lastFailedRequestId,
      );
      _lastFailedUserText = null;
      _lastFailedRequestId = null;
    } catch (_) {
      // controller.errorMessage holds user-friendly error
    }
    if (!mounted) return;
    setState(() => _isTyping = false);
    _scrollToBottom();
  }

  void _openFutureExploration() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FutureExplorationScreen(sessionId: widget.sessionId),
      ),
    );
  }

  void _openFinalReport() {
    final controller = ParallelControllerScope.of(context);
    controller.ensureReportGenerated(widget.sessionId);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FinalDecisionReportScreen(sessionId: widget.sessionId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ParallelControllerScope.of(context);
    final session = controller.getSessionById(widget.sessionId);

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const ParallelWordmark()),
        body: const Center(
          child: Text('Decision session not found.'),
        ),
      );
    }

    final lastMessage =
        session.messages.isNotEmpty ? session.messages.last : null;
    final suggestions =
        lastMessage != null ? lastMessage.suggestedResponses : const <String>[];
    final canOpenFutures =
        session.stage.index >= ConversationStage.decisionAnalysis.index ||
            session.messages.length >= 3;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ParallelWordmark(markSize: 18, fontSize: 14),
            const SizedBox(height: 2),
            Text(
              session.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _openFinalReport,
            icon: const Icon(Icons.summarize_outlined, size: 17),
            label: const Text('Report'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryAccent,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          StageProgressBar(currentStage: session.stage),
          if (canOpenFutures)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.cardBackground.withValues(alpha: 0.75),
                border: const Border(
                  bottom: BorderSide(color: AppColors.borderSubtle),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openFutureExploration,
                      icon: const Icon(Icons.account_tree_outlined, size: 17),
                      label: const Text('Explore Futures'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryText,
                        side: const BorderSide(color: AppColors.borderAccent),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _openFinalReport,
                      icon: const Icon(Icons.task_alt_rounded, size: 17),
                      label: const Text('Final Report'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              itemCount: session.messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isTyping && index == session.messages.length) {
                  return const TypingIndicatorBubble();
                }
                return ChatBubble(message: session.messages[index]);
              },
            ),
          ),
          if (controller.errorMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.danger.withValues(alpha: 0.14),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: AppColors.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      controller.errorMessage!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ),
                  if (_lastFailedUserText != null)
                    TextButton(
                      onPressed: _isTyping ? null : _retryLastMessage,
                      child: const Text('Retry'),
                    )
                  else
                    TextButton(
                      onPressed: controller.clearError,
                      child: const Text('Dismiss'),
                    ),
                ],
              ),
            ),
          if (!_isTyping && suggestions.isNotEmpty)
            SuggestedResponseChips(
              suggestions: suggestions,
              enabled: !_isTyping,
              onSelected: (choice) {
                if (choice == 'Explore parallel futures') {
                  _openFutureExploration();
                } else if (choice == 'Open final decision report' ||
                    choice == 'Generate final decision report') {
                  _openFinalReport();
                } else {
                  _sendMessage(choice);
                }
              },
            ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: AppColors.secondaryBackground,
                border: Border(
                  top: BorderSide(color: AppColors.borderSubtle),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _sendMessage,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.primaryText,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Share your thoughts or constraints...',
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          borderSide:
                              const BorderSide(color: AppColors.borderSubtle),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Material(
                      color: Colors.transparent,
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: _isTyping ? null : AppColors.primaryGradient,
                          color: _isTyping ? AppColors.elevatedSurface : null,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _isTyping
                              ? null
                              : () => _sendMessage(_inputController.text),
                          child: _isTyping
                              ? const Padding(
                                  padding: EdgeInsets.all(13),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primaryAccent,
                                  ),
                                )
                              : const Icon(
                                  Icons.arrow_upward_rounded,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
