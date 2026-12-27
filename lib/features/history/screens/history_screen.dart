import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/loading_state_view.dart';
import '../../../core/widgets/parallel_card.dart';
import '../../../core/widgets/parallel_text_field.dart';
import '../../../data/repositories/decision_repository.dart';
import '../../../models/decision_enums.dart';
import '../../../models/decision_session.dart';
import '../../chat/screens/decision_chat_screen.dart';
import '../../decision/screens/final_decision_report_screen.dart';

enum _HistorySort {
  newest,
  oldest,
  mostScenarios,
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  DecisionCategory? _selectedCategory;
  _HistorySort _sortBy = _HistorySort.newest;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DecisionSession session,
  ) async {
    final controller = ParallelControllerScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
        title: const Text('Delete decision session?'),
        content: Text(
          'Remove "${session.title}" and its explored scenarios from your local history?',
          style: const TextStyle(color: AppColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await controller.deleteDecision(session.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Decision removed from history.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ParallelControllerScope.of(context);

    final filtered = controller.sessions.where((session) {
      final matchesQuery = _query.isEmpty ||
          session.title.toLowerCase().contains(_query.toLowerCase()) ||
          session.category.label.toLowerCase().contains(_query.toLowerCase());
      final matchesCategory =
          _selectedCategory == null || session.category == _selectedCategory;
      return matchesQuery && matchesCategory;
    }).toList();

    filtered.sort((a, b) {
      switch (_sortBy) {
        case _HistorySort.newest:
          return b.updatedAt.compareTo(a.updatedAt);
        case _HistorySort.oldest:
          return a.updatedAt.compareTo(b.updatedAt);
        case _HistorySort.mostScenarios:
          return b.scenariosCount.compareTo(a.scenariosCount);
      }
    });

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primaryAccent,
        backgroundColor: AppColors.cardBackground,
        onRefresh: controller.refreshSessions,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'History',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      PopupMenuButton<_HistorySort>(
                        initialValue: _sortBy,
                        color: AppColors.elevatedSurface,
                        onSelected: (value) => setState(() => _sortBy = value),
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: _HistorySort.newest,
                            child: Text('Newest first'),
                          ),
                          PopupMenuItem(
                            value: _HistorySort.oldest,
                            child: Text('Oldest first'),
                          ),
                          PopupMenuItem(
                            value: _HistorySort.mostScenarios,
                            child: Text('Most scenarios'),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.sort_rounded,
                                size: 17,
                                color: AppColors.secondaryText,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _sortBy == _HistorySort.newest
                                    ? 'Newest'
                                    : _sortBy == _HistorySort.oldest
                                        ? 'Oldest'
                                        : 'Scenarios',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  ParallelTextField(
                    controller: _searchController,
                    hintText: 'Search decisions or categories...',
                    prefixIcon: Icons.search_rounded,
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: 12),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChipItem(
                          label: 'All',
                          selected: _selectedCategory == null,
                          onTap: () => setState(() => _selectedCategory = null),
                        ),
                        ...DecisionCategory.values.map(
                          (cat) => _FilterChipItem(
                            label: cat.label,
                            selected: _selectedCategory == cat,
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (controller.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: LoadingStateView(
                        message: 'Refreshing your decision timeline...',
                      ),
                    )
                  else if (filtered.isEmpty)
                    EmptyStateView(
                      icon: Icons.history_toggle_off_rounded,
                      title: _query.isNotEmpty || _selectedCategory != null
                          ? 'No matching decisions'
                          : 'No saved decisions yet',
                      description: _query.isNotEmpty || _selectedCategory != null
                          ? 'Try clearing your search or category filter.'
                          : 'Start a new decision exploration from Home to build your personal history.',
                      actionLabel: _query.isNotEmpty || _selectedCategory != null
                          ? 'Clear filters'
                          : 'Start a decision',
                      onAction: () {
                        if (_query.isNotEmpty || _selectedCategory != null) {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _selectedCategory = null;
                          });
                        } else {
                          final session = controller.createNewSession();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  DecisionChatScreen(sessionId: session.id),
                            ),
                          );
                        }
                      },
                    )
                  else
                    Column(
                      children: filtered.map((session) {
                        final isCompleted =
                            session.status == DecisionStatus.completed;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ParallelCard(
                            onTap: () {
                              controller.incrementRevisited(session.id);
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => DecisionChatScreen(
                                    sessionId: session.id,
                                  ),
                                ),
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        session.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 20,
                                        color: AppColors.mutedText,
                                      ),
                                      tooltip: 'Delete decision',
                                      onPressed: () =>
                                          _confirmDelete(context, session),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${session.category.label} · ${DateFormatter.formatShort(session.updatedAt)} · ${session.scenariosCount} scenarios',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Text(
                                      isCompleted ? 'Completed' : 'In Progress',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: isCompleted
                                            ? AppColors.success
                                            : AppColors.secondaryAccent,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (isCompleted)
                                      TextButton(
                                        onPressed: () {
                                          controller
                                              .incrementRevisited(session.id);
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  FinalDecisionReportScreen(
                                                sessionId: session.id,
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text('View report'),
                                      ),
                                    TextButton(
                                      onPressed: () {
                                        controller
                                            .incrementRevisited(session.id);
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => DecisionChatScreen(
                                              sessionId: session.id,
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text('Reopen'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppColors.primaryAccent,
        backgroundColor: AppColors.cardBackground,
        side: BorderSide(
          color: selected ? AppColors.primaryAccent : AppColors.borderSubtle,
        ),
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: selected ? Colors.white : AppColors.secondaryText,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
