import 'package:image_picker/image_picker.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/direct_record_service.dart';

/// Saves goal progress updates as regular workspace cards linked to the goal.
///
/// Follow-up cards reuse the normal card storage (assets, rich content,
/// backup) but skip AI organization and are hidden from the timeline by the
/// goal-card link table.
class GoalFollowUpService {
  GoalFollowUpService._();

  static final GoalFollowUpService instance = GoalFollowUpService._();

  Future<String> saveFollowUp({
    required int goalId,
    required String markdown,
    String? richJson,
    List<XFile> images = const [],
    Map<String, String> imageOriginalFilenames = const {},
    List<XFile> videos = const [],
    Map<String, String> videoOriginalFilenames = const {},
  }) async {
    final cardId = await DirectRecordService.instance.saveRawCard(
      message: markdown,
      images: images,
      imageOriginalFilenames: imageOriginalFilenames,
      videos: videos,
      videoOriginalFilenames: videoOriginalFilenames,
      richContent: richJson,
      organizeWithAi: false,
    );
    await TodoRepository.instance.linkGoalCard(goalId, cardId);
    return cardId;
  }
}
