import 'package:flutter/foundation.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/user_storage.dart';

/// One follow-up card linked to a goal, paired with its link metadata.
class GoalFollowUpEntry {
  const GoalFollowUpEntry({required this.link, required this.card});

  final GoalCardLink link;
  final CardData card;
}

/// ViewModel for [GoalDetailPage]: loads the goal and its linked workspace
/// cards, prunes links to cards that were deleted elsewhere, and handles
/// status changes / deletion.
class GoalDetailViewModel extends ChangeNotifier {
  GoalDetailViewModel({
    required this.goalId,
    TodoRepository? repository,
  }) : _repo = repository ?? TodoRepository.instance;

  final int goalId;
  final TodoRepository _repo;

  TodoGoal? _goal;
  List<GoalFollowUpEntry> _entries = const <GoalFollowUpEntry>[];
  bool _loading = true;
  bool _disposed = false;
  String? _error;

  TodoGoal? get goal => _goal;
  List<GoalFollowUpEntry> get entries => _entries;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _notify();
    try {
      final goal = await _repo.getGoal(goalId);
      if (goal == null) {
        _goal = null;
        _entries = const <GoalFollowUpEntry>[];
        _error = null;
        return;
      }
      final links = await _repo.listGoalCards(goalId);
      final userId = await UserStorage.getUserId();
      final entries = <GoalFollowUpEntry>[];
      final stale = <String>[];
      if (links.isNotEmpty) {
        final fs = FileSystemService.instance;
        for (final link in links) {
          if (userId == null || userId.isEmpty) break;
          final card = await fs.readCardFile(userId, link.cardId);
          if (card == null || card.deleted == true) {
            stale.add(link.cardId);
            continue;
          }
          entries.add(GoalFollowUpEntry(link: link, card: card));
        }
      }
      for (final cardId in stale) {
        await _repo.unlinkGoalCard(goalId, cardId);
      }
      entries.sort((a, b) => b.link.createdAt.compareTo(a.link.createdAt));
      _goal = goal;
      _entries = entries;
      _error = null;
    } catch (e) {
      _error = '$e';
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<void> setStatus(TodoGoalStatus status) async {
    await _repo.setGoalStatus(goalId, status);
    await load();
  }

  /// Saves user-set progress (0-100) or clears it back to elapsed-time mode.
  Future<void> setManualProgress(int? percent) async {
    final current = _goal;
    if (current == null) return;
    final updated = percent == null
        ? current.copyWith(clearManualProgress: true)
        : current.copyWith(manualProgress: percent.clamp(0, 100));
    await _repo.updateGoal(updated);
    await load();
  }

  /// Replaces the goal's milestone list.
  Future<void> saveMilestones(List<GoalMilestone> milestones) async {
    final current = _goal;
    if (current == null) return;
    await _repo.updateGoal(current.copyWith(milestones: milestones));
    await load();
  }

  Future<void> deleteFollowUp(String cardId) async {
    await ColorRouter().deleteCard(cardId);
    await _repo.unlinkGoalCard(goalId, cardId);
    await load();
  }

  /// Deletes the goal, its links and the linked workspace cards.
  Future<bool> deleteGoal() async {
    final cardIds = await _repo.deleteGoal(goalId);
    final router = ColorRouter();
    for (final cardId in cardIds) {
      await router.deleteCard(cardId);
    }
    _goal = null;
    _entries = const <GoalFollowUpEntry>[];
    _notify();
    return true;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
