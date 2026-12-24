// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get chatThinkingMessage => 'Đang suy nghĩ…';

  @override
  String get preparingSelectedPhotos => 'Đang chuẩn bị ảnh…';

  @override
  String get selectedPhotosPreparationFailed =>
      'Không thể chuẩn bị một số ảnh. Hãy thử lại hoặc xóa các ảnh được đánh dấu.';

  @override
  String get timesLabel => 'Số lần';

  @override
  String modelSetAsDefault(Object modelId) {
    return 'Đặt $modelId làm mô hình mặc định';
  }

  @override
  String get retry => 'Thử lại';

  @override
  String get unknownModel => 'Mô hình không xác định';

  @override
  String get notSet => 'Chưa đặt';

  @override
  String get confirmClear => 'Xác nhận xóa';

  @override
  String get confirmClearTokenMessage =>
      'Xóa người dùng hiện tại? Bạn sẽ cần nhập lại ID người dùng.';

  @override
  String get cancel => 'Hủy';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get tokenCleared => 'Đã xóa người dùng';

  @override
  String clearTokenFailed(Object error) {
    return 'Không thể xóa người dùng: $error';
  }

  @override
  String get selectDateRangeOptional => 'Chọn khoảng ngày (tùy chọn):';

  @override
  String get startDate => 'Ngày bắt đầu';

  @override
  String get endDate => 'Ngày kết thúc';

  @override
  String get select => 'Chọn';

  @override
  String get processLimitOptional => 'Giới hạn xử lý (tùy chọn)';

  @override
  String get leaveEmptyForAll => 'Để trống để xử lý tất cả';

  @override
  String get startProcessing => 'Bắt đầu xử lý';

  @override
  String get userIdNotFound => 'Không tìm thấy ID người dùng';

  @override
  String createTaskFailed(Object error) {
    return 'Không thể tạo tác vụ: $error';
  }

  @override
  String get reprocessCards => 'Xử lý lại thẻ';

  @override
  String get reprocessCardsTaskCreated =>
      'Yêu cầu xử lý lại đã được đưa vào hàng đợi Super Agent';

  @override
  String get reprocessCardsDownstreamMode => 'Phạm vi';

  @override
  String get reprocessCardsCardOnly => 'Chỉ thẻ';

  @override
  String get reprocessCardsCardOnlyDesc =>
      'Yêu cầu Super Agent xem xét và tạo lại các thẻ dòng thời gian đã chọn.';

  @override
  String get reprocessCardsRerunDownstream =>
      'Thẻ và các bước theo dõi liên quan';

  @override
  String get reprocessCardsRerunDownstreamDesc =>
      'Yêu cầu Super Agent cũng xem xét các cập nhật PKM và insight liên quan khi cần.';

  @override
  String get reanalyzeMediaAssets => 'Đọc lại tệp đính kèm phương tiện';

  @override
  String get reanalyzeMediaAssetsDesc =>
      'Yêu cầu Super Agent kiểm tra lại phương tiện đính kèm khi tạo lại thẻ.';

  @override
  String get regenerateComments => 'Tạo lại bình luận';

  @override
  String get regenerateCommentsTaskCreated =>
      'Tác vụ tạo lại bình luận đã được tạo, đang chạy nền';

  @override
  String get rebuildSearchIndex => 'Xây dựng lại chỉ mục tìm kiếm';

  @override
  String get rebuildSearchIndexSuccess =>
      'Đã xây dựng lại chỉ mục tìm kiếm thành công';

  @override
  String get rebuildSearchIndexFailed =>
      'Không thể xây dựng lại chỉ mục tìm kiếm';

  @override
  String get clearData => 'Xóa dữ liệu';

  @override
  String get confirmClearDataMessage => 'Xóa dữ liệu?';

  @override
  String get confirmClearDataDeletesWorkspaceMessage =>
      'Tất cả dữ liệu workspace cục bộ của người dùng hiện tại sẽ bị xóa, bao gồm thẻ, phương tiện, tệp kiến thức, insight, bộ nhớ, lịch sử trò chuyện và trạng thái hệ thống.\n\nHành động này không thể hoàn tác!';

  @override
  String get clearFailedAgentContexts => 'Xóa ngữ cảnh hội thoại lỗi';

  @override
  String get confirmClearFailedAgentContextsMessage =>
      'Xóa ngữ cảnh hội thoại đã lưu cho agent Insight và Schedule? Hữu ích sau khi đổi mô hình khi tin nhắn agent trước đó không còn tương thích. Sự kiện, thẻ, kiến thức, bộ nhớ và cài đặt mô hình sẽ không bị xóa.';

  @override
  String failedAgentContextsCleared(Object count) {
    return 'Đã xóa $count ngữ cảnh hội thoại đã lưu';
  }

  @override
  String clearFailedAgentContextsFailed(Object error) {
    return 'Không thể xóa ngữ cảnh hội thoại: $error';
  }

  @override
  String get cloneToTestUser => 'Sao chép sang người dùng thử nghiệm';

  @override
  String get confirmCloneToTestUserMessage =>
      'Sao chép workspace hiện tại sang người dùng thử nghiệm cục bộ mới và chuyển sang đó. Trạng thái runtime của agent không được sao chép. Dữ liệu người dùng hiện tại sẽ không bị thay đổi.';

  @override
  String get testUserIdLabel => 'ID người dùng thử nghiệm';

  @override
  String get testUserIdHelper => 'Dùng chữ cái, số, gạch ngang hoặc gạch dưới.';

  @override
  String get testUserIdInvalid =>
      'Chỉ dùng chữ cái, số, gạch ngang hoặc gạch dưới.';

  @override
  String get overwriteExistingTestUser =>
      'Thay thế người dùng thử nghiệm hiện có cùng ID';

  @override
  String testUserCloneSuccess(Object userId) {
    return 'Đã chuyển sang người dùng thử nghiệm $userId';
  }

  @override
  String testUserCloneFailed(Object error) {
    return 'Không thể sao chép người dùng thử nghiệm: $error';
  }

  @override
  String get dataClearedSuccess => 'Đã xóa dữ liệu thành công';

  @override
  String clearDataFailed(Object error) {
    return 'Không thể xóa dữ liệu: $error';
  }

  @override
  String get personalCenter => 'Trung tâm cá nhân';

  @override
  String get personalSignature => 'Chữ ký cá nhân';

  @override
  String get personalSignaturePlaceholder => 'Chạm để thêm chữ ký cá nhân';

  @override
  String get personalSignatureHint => 'Viết một câu ngắn giới thiệu về bạn';

  @override
  String get viewLogs => 'Xem nhật ký';

  @override
  String get systemAuthorization => 'Ủy quyền hệ thống';

  @override
  String get aiCharacterConfig => 'Cấu hình nhân vật AI';

  @override
  String get modelConfig => 'Cấu hình mô hình';

  @override
  String get agentConfig => 'Cấu hình agent';

  @override
  String get experimentalLab => 'Phòng thí nghiệm';

  @override
  String get experimentalLabDescription =>
      'Tính năng thử nghiệm có thể thay đổi hoặc di chuyển sau này.';

  @override
  String get modelUsageStats => 'Thống kê sử dụng mô hình';

  @override
  String get asyncTaskList => 'Danh sách tác vụ bất đồng bộ';

  @override
  String get clearLocalToken => 'Xóa người dùng';

  @override
  String get insightCardTemplates => 'Mẫu thẻ insight';

  @override
  String get timelineCardTemplates => 'Mẫu thẻ dòng thời gian';

  @override
  String get logViewer => 'Trình xem nhật ký';

  @override
  String get autoRefresh => 'Tự động làm mới';

  @override
  String get lineCount => 'Số dòng: ';

  @override
  String get all => 'Tất cả';

  @override
  String get schedule => 'Lịch trình';

  @override
  String get appLockConfig => 'Cấu hình khóa ứng dụng';

  @override
  String loadStatsFailed(Object error) {
    return 'Không thể tải thống kê: $error';
  }

  @override
  String get overview => 'Tổng quan';

  @override
  String get daily => 'Hàng ngày';

  @override
  String get modelStatsByAgent => 'Theo agent';

  @override
  String get detail => 'Chi tiết';

  @override
  String get date => 'Ngày';

  @override
  String get agent => 'Agent';

  @override
  String get noData => 'Không có dữ liệu';

  @override
  String get totalCalls => 'Tổng số lần gọi';

  @override
  String get calls => 'Cuộc gọi';

  @override
  String callsCount(Object count) {
    return '$count cuộc gọi';
  }

  @override
  String get selectDateRange => 'Chọn khoảng ngày';

  @override
  String get totalTokens => 'Tổng token';

  @override
  String get cacheRate => 'Tỷ lệ cache';

  @override
  String get promptTokens => 'Token prompt';

  @override
  String get completionTokens => 'Token hoàn thành';

  @override
  String get cachedTokens => 'Token đã cache';

  @override
  String get thoughtTokens => 'Token suy nghĩ';

  @override
  String get prompt => 'Prompt';

  @override
  String get completion => 'Hoàn thành';

  @override
  String get cached => 'Đã cache';

  @override
  String get thought => 'Suy nghĩ';

  @override
  String get model => 'Mô hình';

  @override
  String get scene => 'Cảnh';

  @override
  String get sceneId => 'ID cảnh';

  @override
  String get tokenUsage => 'Sử dụng token';

  @override
  String get handler => 'Trình xử lý';

  @override
  String get modelBreakdown => 'Phân tích theo mô hình';

  @override
  String get callDetails => 'Chi tiết cuộc gọi';

  @override
  String recordDetailsTitle(Object scene) {
    return 'Chi tiết bản ghi: $scene';
  }

  @override
  String saveLlmConfigFailed(Object error) {
    return 'Không thể lưu cấu hình LLM: $error';
  }

  @override
  String get webHtmlPreviewUnavailable =>
      'Xem trước HTML không khả dụng trên web. Vui lòng xem trên thiết bị di động.';

  @override
  String saveUserInfoFailed(Object error) {
    return 'Không thể lưu thông tin người dùng: $error';
  }

  @override
  String get totalEstimatedCost => 'Tổng chi phí ước tính';

  @override
  String get close => 'Đóng';

  @override
  String get totalTokenConsumption => 'Tổng tiêu thụ token';

  @override
  String get dataLoadFailedRetry =>
      'Tải dữ liệu thất bại, vui lòng thử lại sau.';

  @override
  String get timelineLoadFailedRetry =>
      'Tải dòng thời gian thất bại, vui lòng thử lại sau.';

  @override
  String get newPerspective => 'Góc nhìn mới';

  @override
  String get startPoint => 'Bắt đầu';

  @override
  String get endPoint => 'Kết thúc';

  @override
  String get originalInput => 'Đầu vào gốc';

  @override
  String get referenceContent => 'Nội dung tham chiếu';

  @override
  String referenceWithTitle(Object title) {
    return 'Tham chiếu: $title';
  }

  @override
  String get actionCenterTitle => 'Hành động đang chờ';

  @override
  String get noPendingActions => 'Không có hành động đang chờ';

  @override
  String get clarificationNeeded => 'C.O.L.O.R. muốn xác nhận';

  @override
  String get clarificationTextHint => 'Nhập câu trả lời ngắn';

  @override
  String get clarificationTextRequired => 'Hãy thêm câu trả lời ngắn trước';

  @override
  String get clarificationAnswered => 'Đã trả lời';

  @override
  String clarificationAnswerPrefix(Object answer) {
    return 'Trả lời: $answer';
  }

  @override
  String get answerSaved => 'Đã lưu câu trả lời';

  @override
  String get clarificationOtherAnswer => 'Nhập thủ công';

  @override
  String get clarificationNotSure => 'Không chắc / không muốn nói';

  @override
  String get yes => 'Có';

  @override
  String get no => 'Không';

  @override
  String get footprintMap => 'Bản đồ dấu chân';

  @override
  String get waypointPlaces => 'Địa điểm dừng chân';

  @override
  String get unknownPlace => 'Địa điểm không xác định';

  @override
  String get selectFromAlbum => 'Chọn từ album';

  @override
  String get tellAiWhatHappened => 'Kể cho AI biết chuyện gì đã xảy ra...';

  @override
  String recordingWithDuration(Object duration) {
    return 'Đang ghi: $duration';
  }

  @override
  String get playing => 'Đang phát...';

  @override
  String get sendLabel => 'Gửi';

  @override
  String attachedImagesMessage(Object count) {
    return 'Đã gửi $count ảnh';
  }

  @override
  String get noTaskData => 'Không có dữ liệu tác vụ';

  @override
  String createdAtDate(Object date) {
    return 'Tạo: $date';
  }

  @override
  String updatedAtDate(Object date) {
    return 'Cập nhật: $date';
  }

  @override
  String durationLabel(Object duration) {
    return 'Thời lượng: $duration';
  }

  @override
  String retryCount(Object count) {
    return 'Thử lại: $count';
  }

  @override
  String get loadDetailFailedRetry =>
      'Tải chi tiết thất bại, vui lòng thử lại sau.';

  @override
  String get loadFailed => 'Tải thất bại';

  @override
  String loadHistoryFailed(Object error) {
    return 'Không thể tải lịch sử: $error';
  }

  @override
  String get reload => 'Tải lại';

  @override
  String get aiInsightDetail => 'Chi tiết insight';

  @override
  String relatedRecordsCount(Object count) {
    return 'Bản ghi liên quan ($count)';
  }

  @override
  String get noRelatedRecords => 'Không có bản ghi liên quan';

  @override
  String get useFingerprintToUnlock => 'Dùng vân tay để mở khóa';

  @override
  String get locked => 'Đã khóa';

  @override
  String get wrongPassword => 'Mật khẩu sai';

  @override
  String get enterPassword => 'Nhập mật khẩu';

  @override
  String get colorLocked => 'C.O.L.O.R. đã khóa';

  @override
  String get calendarShortSun => 'CN';

  @override
  String get calendarShortMon => 'T2';

  @override
  String get calendarShortTue => 'T3';

  @override
  String get calendarShortWed => 'T4';

  @override
  String get calendarShortThu => 'T5';

  @override
  String get calendarShortFri => 'T6';

  @override
  String get calendarShortSat => 'T7';

  @override
  String noRecordsOnDate(Object date) {
    return 'Không có bản ghi vào $date';
  }

  @override
  String get footprintPath => 'Lộ trình dấu chân';

  @override
  String get lifeCompositionTable => 'Thành phần cuộc sống';

  @override
  String get emotionReframe => 'Tái khung cảm xúc';

  @override
  String get chronicleOfThings => 'Biên niên sự kiện';

  @override
  String get goalProgress => 'Tiến độ mục tiêu';

  @override
  String get trendChart => 'Biểu đồ xu hướng';

  @override
  String get comparisonChart => 'Biểu đồ so sánh';

  @override
  String get todayTimeFlow => 'Dòng thời gian hôm nay';

  @override
  String get aiInputHint => 'Dù là ký ức hay hiện tại, tôi luôn ở đây...';

  @override
  String get refreshSuperAgentStateTooltip => 'Xóa ngữ cảnh C.O.L.O.R. Agent';

  @override
  String get refreshSuperAgentStateTitle =>
      'Xóa ngữ cảnh lịch sử C.O.L.O.R. Agent?';

  @override
  String get refreshSuperAgentStateMessage =>
      'Lịch sử trò chuyện hiển thị sẽ giữ nguyên, nhưng ngữ cảnh runtime lịch sử của C.O.L.O.R. Agent sẽ bị xóa và các phản hồi sau sẽ bắt đầu từ ngữ cảnh mới. Bộ nhớ lâu dài, tệp cơ sở kiến thức, thẻ và dữ liệu đã lưu khác không bị ảnh hưởng. Dùng khi C.O.L.O.R. Agent hoạt động bất thường. Tiếp tục?';

  @override
  String get refreshSuperAgentStateActiveRunMessage =>
      'Đợi tin nhắn C.O.L.O.R. Agent hiện tại hoàn tất trước khi xóa ngữ cảnh.';

  @override
  String get refreshSuperAgentStateSuccess =>
      'Đã xóa ngữ cảnh C.O.L.O.R. Agent';

  @override
  String refreshSuperAgentStateFailed(Object error) {
    return 'Không thể xóa ngữ cảnh C.O.L.O.R. Agent: $error';
  }

  @override
  String get nothingHere => 'Chưa có gì ở đây';

  @override
  String get nothingHereHint => 'Nhấn nút bên dưới để tạo thẻ đầu tiên';

  @override
  String get activityDetail => 'Chi tiết hoạt động';

  @override
  String get noAgentActivityYet => 'Chưa có hoạt động agent';

  @override
  String get processingEllipsis => 'Đang xử lý...';

  @override
  String get agentBackgroundTitle => 'C.O.L.O.R. Agent';

  @override
  String get agentBackgroundPausedTitle => 'C.O.L.O.R. Agent đã tạm dừng';

  @override
  String get agentBackgroundNeedsAttentionTitle => 'C.O.L.O.R. Agent cần chú ý';

  @override
  String get agentBackgroundStageIdle => 'Nhàn rỗi';

  @override
  String get agentBackgroundStageProcessing => 'Đang xử lý';

  @override
  String get agentBackgroundStageQueued => 'Đang chờ';

  @override
  String get agentBackgroundStageRetrying => 'Đang chờ thử lại';

  @override
  String get agentBackgroundStagePaused => 'Đã tạm dừng';

  @override
  String get agentBackgroundStageCompleted => 'Hoàn tất';

  @override
  String get agentBackgroundStageNeedsAttention => 'Cần chú ý';

  @override
  String get agentBackgroundStageAnalyzingMedia => 'Đang phân tích phương tiện';

  @override
  String get agentBackgroundStageGeneratingCard => 'Đang tạo thẻ';

  @override
  String get agentBackgroundStageUpdatingKnowledge => 'Đang cập nhật kiến thức';

  @override
  String get agentBackgroundStagePreparingComment => 'Đang chuẩn bị bình luận';

  @override
  String get agentBackgroundStageRoutingFollowUps => 'Đang định tuyến theo dõi';

  @override
  String agentBackgroundTaskSummary(
      Object running, Object pending, Object retrying) {
    return 'Đang chạy $running, Chờ $pending, Thử lại $retrying';
  }

  @override
  String agentBackgroundTaskDetail(Object count) {
    return 'Đang xử lý $count tác vụ trong hàng đợi.';
  }

  @override
  String get agentBackgroundNoTasks => 'Không có tác vụ nền.';

  @override
  String get agentBackgroundStarting => 'Đang bắt đầu xử lý.';

  @override
  String get agentBackgroundCompletedDetail => 'Tất cả tác vụ nền đã hoàn tất.';

  @override
  String get agentBackgroundFailedDetail => 'Xử lý dừng do lỗi.';

  @override
  String get agentBackgroundPausedDetail =>
      'Xử lý đã tạm dừng và sẽ tiếp tục sau.';

  @override
  String get agentBackgroundQueuedDetail => 'Đang chờ bước xử lý tiếp theo.';

  @override
  String get agentBackgroundRetryingDetail =>
      'Bước hiện tại sẽ tự động thử lại.';

  @override
  String get agentBackgroundAnalyzeMediaDetail =>
      'Đang đọc tệp đính kèm và ngữ cảnh cục bộ.';

  @override
  String get agentBackgroundGeneratingCardDetail =>
      'Đang biến bản ghi thành thẻ dòng thời gian.';

  @override
  String get agentBackgroundUpdatingKnowledgeDetail =>
      'Đang cập nhật kiến thức và bộ nhớ cục bộ.';

  @override
  String get agentBackgroundPreparingCommentDetail =>
      'Đang chuẩn bị phản hồi trợ lý.';

  @override
  String get agentBackgroundRoutingFollowUpsDetail =>
      'Đang kiểm tra hành động theo dõi cho thẻ này.';

  @override
  String agentBackgroundPausedStatus(Object summary) {
    return 'Tạm dừng - $summary';
  }

  @override
  String agentBackgroundNeedsAttentionStatus(Object summary) {
    return 'Cần chú ý - $summary';
  }

  @override
  String get settings => 'Cài đặt';

  @override
  String get languageSettings => 'Ngôn ngữ';

  @override
  String get languageSettingsDesc => 'Thay đổi ngôn ngữ hiển thị ứng dụng';

  @override
  String get noPendingActionsToast => 'Không có hành động đang chờ';

  @override
  String get knowledgeNewDiscovery => 'Phát hiện kiến thức mới';

  @override
  String discoveredNewInsightsCount(Object count) {
    return 'Đã phát hiện $count insight mới';
  }

  @override
  String updatedExistingInsightsCount(Object count) {
    return 'Đã cập nhật $count insight hiện có';
  }

  @override
  String get sectionNewInsights => 'Insight mới';

  @override
  String get sectionUpdatedInsights => 'Insight đã cập nhật';

  @override
  String get unnamedInsight => 'Insight chưa đặt tên';

  @override
  String get copiedToClipboard => 'Đã sao chép vào clipboard';

  @override
  String get copy => 'Sao chép';

  @override
  String get selectedLocation => 'Vị trí đã chọn';

  @override
  String get confirmLocationName => 'Xác nhận tên vị trí';

  @override
  String get confirmLocationNameHint =>
      'Bạn có thể chỉnh tên (tọa độ giữ nguyên)';

  @override
  String get nameLabel => 'Tên';

  @override
  String get inputPlaceNameHint => 'Nhập tên địa điểm...';

  @override
  String currentCoordinates(Object lat, Object lng) {
    return 'Tọa độ: $lat, $lng';
  }

  @override
  String get confirmLocation => 'Xác nhận vị trí';

  @override
  String get welcomeToColor => 'Chào mừng đến C.O.L.O.R.';

  @override
  String get createUserIdToStart => 'Tạo hồ sơ của bạn';

  @override
  String get userIdLabel => 'Tên / Biệt danh của bạn';

  @override
  String get userIdHint => 'Nhập tên hoặc biệt danh';

  @override
  String get pleaseEnterUserId => 'Vui lòng nhập tên';

  @override
  String get userIdMaxLength => 'Tên không được vượt quá 50 ký tự';

  @override
  String get startUsing => 'Tiếp tục';

  @override
  String get userIdTip => 'Sẽ được dùng để cá nhân hóa trải nghiệm của bạn.';

  @override
  String get setupModelConfigTitle => 'Thiết lập mô hình AI';

  @override
  String get setupModelConfigSubtitle =>
      'C.O.L.O.R. cần mô hình AI tiên tiến để sắp xếp bản ghi, phân tích ảnh và tạo insight. Chọn một phương thức kết nối.';

  @override
  String get setupModelConfigComplete => 'Hoàn tất & Bắt đầu';

  @override
  String get aiService => 'Dịch vụ mô hình C.O.L.O.R.';

  @override
  String get aiModelHubTitle => 'Mô hình AI và dịch vụ';

  @override
  String get aiModelHubSubtitle =>
      'Chọn dịch vụ chính thức của C.O.L.O.R. hoặc mang nhà cung cấp của bạn. Định tuyến mô hình nâng cao vẫn khả dụng khi cần.';

  @override
  String get aiSetupCurrentStatusTitle => 'Thiết lập hiện tại';

  @override
  String get aiSetupStatusNotConfiguredTitle => 'Dịch vụ AI chưa được cấu hình';

  @override
  String get aiSetupStatusNotConfiguredDescription =>
      'Chọn một phương thức kết nối để bật tổ chức AI cho bản ghi, phương tiện và insight.';

  @override
  String get aiSetupStatusColorTitle =>
      'Đang dùng dịch vụ chính thức C.O.L.O.R.';

  @override
  String get aiSetupStatusColorDescription =>
      'C.O.L.O.R. sẽ dùng kết nối chính thức và thông tin API Key do tài khoản C.O.L.O.R. quản lý.';

  @override
  String get aiSetupStatusCustomTitle =>
      'Đang dùng cài đặt nhà cung cấp tùy chỉnh';

  @override
  String get aiSetupStatusCustomDescription =>
      'C.O.L.O.R. sẽ dùng thông tin nhà cung cấp và lựa chọn vai trò mô hình đã cấu hình.';

  @override
  String get aiSetupChooseConnectionTitle => 'Chọn phương thức kết nối';

  @override
  String get aiSetupChooseConnectionDescription =>
      'Bắt đầu với đường dẫn phù hợp cách bạn muốn C.O.L.O.R. truy cập mô hình AI.';

  @override
  String get aiSetupOfficialRouteDescription =>
      'Đăng nhập C.O.L.O.R. để sử dụng dịch vụ AI chính thức.';

  @override
  String get aiSetupCustomRouteDescription =>
      'Thêm nhà cung cấp và API Key của bạn.';

  @override
  String get aiSetupCustomPageTitle => 'Dịch vụ AI tùy chỉnh';

  @override
  String get aiSetupCustomPageSubtitle =>
      'Cấu hình thông tin nhà cung cấp trước, sau đó chọn mô hình C.O.L.O.R. nên dùng.';

  @override
  String get aiSetupProviderCredentialsTitle => 'Nhà cung cấp và API Key';

  @override
  String get aiSetupProviderCredentialsDescription =>
      'Thêm hoặc chỉnh OpenAI, Anthropic, DeepSeek, Gemini, OpenRouter, Ollama hoặc nhà cung cấp tương thích khác.';

  @override
  String get modelRolesTitle => 'Chọn mô hình chính';

  @override
  String get modelRolesDescription =>
      'Super Agent dùng một mô hình cho đầu vào văn bản và hình ảnh. Ghi đè agent nâng cao vẫn khả dụng bên dưới.';

  @override
  String get textModelRoleTitle => 'Mô hình chính';

  @override
  String get textModelRoleDescription =>
      'Super Agent dùng cho văn bản, hình ảnh, thẻ, kiến thức, insight, trò chuyện, bình luận và bộ nhớ.';

  @override
  String get modelConnectionsTitle => 'Nhà cung cấp mô hình và API Key';

  @override
  String get modelConnectionsDescription =>
      'Kết nối dịch vụ chính thức C.O.L.O.R. hoặc thêm thông tin nhà cung cấp của bạn.';

  @override
  String get relatedAiCapabilitiesTitle => 'Khả năng nâng cao và liên quan';

  @override
  String get relatedAiCapabilitiesDescription =>
      'Tinh chỉnh phân công agent, nhà cung cấp vị trí và hành vi chuyển giọng nói thành văn bản.';

  @override
  String get aiSetupServiceCapabilitiesTitle => 'Khả năng dịch vụ';

  @override
  String get aiSetupServiceCapabilitiesDescription =>
      'Chọn nhà cung cấp C.O.L.O.R. dùng cho khả năng AI liền kề như giọng nói và mã hóa ngược địa lý.';

  @override
  String get aiSetupAdvancedCustomizationTitle => 'Định tuyến mô hình nâng cao';

  @override
  String get aiSetupAdvancedCustomizationDescription =>
      'Dành cho người dùng nâng cao muốn từng agent dùng nhà cung cấp hoặc cấu hình mô hình khác nhau.';

  @override
  String get locationProviderSettings => 'Nhà cung cấp vị trí';

  @override
  String get speechProviderSettings => 'Chuyển giọng nói thành văn bản';

  @override
  String get advancedAgentModelAssignments => 'Phân công mô hình agent';

  @override
  String get openAdvancedAgentModelAssignments => 'Ghi đè từng agent';

  @override
  String get noConfiguredModelOptions =>
      'Thêm nhà cung cấp hoặc API Key trước khi chọn vai trò mô hình.';

  @override
  String get modelSlotUpdated => 'Đã cập nhật vai trò mô hình';

  @override
  String get aiServiceColorRouteTitle => 'Kết nối qua C.O.L.O.R.';

  @override
  String get aiServiceLongDescription =>
      'C.O.L.O.R. dùng hệ thống đa agent để sắp xếp bản ghi cuộc sống, ghi chú kiến thức và ngữ cảnh xã hội, khám phá insight sâu hơn và cung cấp đồng hành AI với bộ nhớ lâu dài. Dữ liệu được lưu dạng Markdown văn bản thuần, bảo toàn tự do và khả năng di chuyển dữ liệu.';

  @override
  String get aiServiceCustomApiRouteTitle => 'Tôi có API Key';

  @override
  String get aiServiceCustomModelDescription =>
      'Chọn mục này trước nếu bạn đã có API Key từ OpenAI, Anthropic, DeepSeek, Gemini hoặc nhà cung cấp khác.';

  @override
  String get enableAiService => 'Kết nối với C.O.L.O.R.';

  @override
  String get aiServiceReadyToast => 'Tổ chức AI đã bật';

  @override
  String get aiServiceSettingsDescription =>
      'Nếu bạn chưa có API Key, dùng tài khoản C.O.L.O.R. để kết nối dịch vụ mô hình phổ biến.';

  @override
  String get advancedModelConfiguration => 'Cấu hình API Key';

  @override
  String get skipForNow => 'Bỏ qua tạm thời';

  @override
  String get clearAuth => 'Xóa ủy quyền';

  @override
  String get authorizing => 'Đang ủy quyền...';

  @override
  String authFailed(Object error) {
    return 'Ủy quyền thất bại: $error';
  }

  @override
  String get authorized => 'Đã ủy quyền';

  @override
  String authorizedAs(Object email) {
    return 'Đã ủy quyền dưới tên $email';
  }

  @override
  String get authorizedSuccessfully => 'Ủy quyền thành công';

  @override
  String get reAuthorize => 'Ủy quyền lại';

  @override
  String get authorizeWithOpenAi => 'Ủy quyền với OpenAI';

  @override
  String get authorizeWithGoogle => 'Ủy quyền với Google';

  @override
  String get config => 'Cấu hình';

  @override
  String get calendar => 'Lịch';

  @override
  String get reminders => 'Nhắc nhở';

  @override
  String get writeToSystemFailed => 'Không thể ghi vào hệ thống';

  @override
  String permissionRequired(Object name) {
    return 'Cần quyền $name';
  }

  @override
  String permissionRationale(Object name) {
    return 'Vui lòng cho phép ứng dụng truy cập $name trong Cài đặt để chúng tôi có thể tạo cho bạn.';
  }

  @override
  String get goToSettings => 'Đi tới Cài đặt';

  @override
  String get unknownAction => 'Hành động không xác định';

  @override
  String get discoveredCalendarEvent => 'Sự kiện lịch đang chờ xác nhận';

  @override
  String get discoveredReminder => 'Nhắc nhở đang chờ xác nhận';

  @override
  String get addToCalendar => 'Thêm vào lịch';

  @override
  String get addToReminders => 'Thêm vào nhắc nhở';

  @override
  String get systemActionPendingExplanation =>
      'Chưa thêm. Nhấn bên dưới để yêu cầu quyền và thêm vào thiết bị.';

  @override
  String addedToSuccess(Object target) {
    return 'Đã thêm thành công vào $target';
  }

  @override
  String get ignore => 'Bỏ qua';

  @override
  String get confirmDelete => 'Xác nhận xóa';

  @override
  String get confirmDeleteSessionMessage =>
      'Xóa cuộc trò chuyện này? Không thể hoàn tác.';

  @override
  String get delete => 'Xóa';

  @override
  String get deleteSuccess => 'Đã xóa thành công';

  @override
  String deleteFailed(Object error) {
    return 'Xóa thất bại: $error';
  }

  @override
  String daysAgo(Object count) {
    return '$count ngày trước';
  }

  @override
  String get chatHistory => 'Lịch sử trò chuyện';

  @override
  String get enterFullScreenTooltip => 'Vào toàn màn hình';

  @override
  String get exitFullScreenTooltip => 'Thoát toàn màn hình';

  @override
  String get noConversations => 'Không có cuộc trò chuyện';

  @override
  String loadSessionListFailed(Object error) {
    return 'Không thể tải danh sách phiên: $error';
  }

  @override
  String yesterdayAt(Object time) {
    return 'Hôm qua $time';
  }

  @override
  String get newChat => 'Trò chuyện mới';

  @override
  String messageCount(Object count) {
    return '$count tin nhắn';
  }

  @override
  String get organize => 'Sắp xếp';

  @override
  String get pkmCategoryProject => 'Dự án';

  @override
  String get pkmCategoryProjectSubtitle => 'Ngắn hạn · Mục tiêu · Hạn chót';

  @override
  String get pkmCategoryArea => 'Lĩnh vực';

  @override
  String get pkmCategoryAreaSubtitle => 'Dài hạn · Trách nhiệm · Tiêu chuẩn';

  @override
  String get pkmCategoryResource => 'Tài nguyên';

  @override
  String get pkmCategoryResourceSubtitle => 'Sở thích · Cảm hứng · Dự trữ';

  @override
  String get pkmCategoryArchive => 'Lưu trữ';

  @override
  String get pkmCategoryArchiveSubtitle => 'Hoàn tất · Ngủ · Tham khảo';

  @override
  String get recentChanges => 'Thay đổi gần đây';

  @override
  String get noRecentChangesInThreeDays => 'Không có thay đổi trong 3 ngày qua';

  @override
  String get unpinned => 'Đã bỏ ghim';

  @override
  String get pinnedStyle => 'Đã ghim phong cách';

  @override
  String operationFailed(Object error) {
    return 'Thao tác thất bại: $error';
  }

  @override
  String get refreshingInsightData =>
      'Đang làm mới dữ liệu insight, có thể mất một lúc...';

  @override
  String refreshFailed(Object error) {
    return 'Làm mới thất bại: $error';
  }

  @override
  String get sortUpdated => 'Đã cập nhật thứ tự sắp xếp';

  @override
  String sortSaveFailed(Object error) {
    return 'Không thể lưu thứ tự sắp xếp: $error';
  }

  @override
  String get insightCardDeleted => 'Đã xóa thẻ insight';

  @override
  String deleteFailedShort(Object error) {
    return 'Xóa thất bại: $error';
  }

  @override
  String get knowledgeInsight => 'Insight kiến thức';

  @override
  String get completeSort => 'Hoàn tất sắp xếp';

  @override
  String get noKnowledgeInsight => 'Không có insight kiến thức';

  @override
  String insightProcessingBacklogMessage(Object count) {
    return '$count tác vụ nền vẫn đang xử lý.';
  }

  @override
  String get insightUnavailableMessage =>
      'Insight này vẫn đang được tạo hoặc đã được cập nhật. Làm mới insight và thử lại sau.';

  @override
  String get artifactOpen => 'Mở';

  @override
  String get updating => 'Đang cập nhật...';

  @override
  String get update => 'Cập nhật';

  @override
  String get enabled => 'Đã bật';

  @override
  String get disabled => 'Đã tắt';

  @override
  String appLockCooldown(Object seconds) {
    return 'Quá nhiều lần thử. Thử lại sau $seconds giây';
  }

  @override
  String get appLockOn => 'Đã bật khóa ứng dụng';

  @override
  String get appLockOff => 'Đã tắt khóa ứng dụng';

  @override
  String get enableAppLockFirst => 'Vui lòng bật khóa ứng dụng trước';

  @override
  String get enterFourDigitPassword => 'Nhập mật khẩu 4 chữ số';

  @override
  String get passwordSetAndLockOn => 'Đã đặt mật khẩu và bật khóa ứng dụng';

  @override
  String get appLockSettings => 'Cài đặt khóa ứng dụng';

  @override
  String get enableAppLock => 'Bật khóa ứng dụng';

  @override
  String get enableAppLockSubtitle => 'Yêu cầu mật khẩu khi mở ứng dụng';

  @override
  String get enableBiometrics => 'Bật sinh trắc học';

  @override
  String get biometricsSubtitle => 'Dùng Face ID hoặc Touch ID để mở khóa';

  @override
  String get changePassword => 'Đổi mật khẩu';

  @override
  String get setFourDigitPassword => 'Đặt mật khẩu 4 chữ số';

  @override
  String get reenterPasswordToConfirm => 'Nhập lại mật khẩu để xác nhận';

  @override
  String get passwordMismatch => 'Mật khẩu không khớp. Vui lòng thử lại.';

  @override
  String confirmDeleteCharacter(Object name) {
    return 'Xóa nhân vật \"$name\"? Không thể hoàn tác.';
  }

  @override
  String get configureAiCharacter => 'Cấu hình nhân vật AI';

  @override
  String get addCharacter => 'Thêm nhân vật';

  @override
  String get addCharacterSubtitle =>
      'Chọn nhân vật AI tham gia đội insight của bạn. Họ sẽ phân tích dữ liệu cuộc sống từ nhiều góc độ.';

  @override
  String get noCharacters => 'Không có nhân vật';

  @override
  String loadCharacterFailed(Object error) {
    return 'Không thể tải nhân vật: $error';
  }

  @override
  String get noTags => 'Không có thẻ';

  @override
  String get createSuccess => 'Tạo thành công';

  @override
  String get updateSuccess => 'Cập nhật thành công';

  @override
  String saveFailed(Object error) {
    return 'Lưu thất bại: $error';
  }

  @override
  String get newCharacter => 'Nhân vật mới';

  @override
  String get editCharacter => 'Chỉnh sửa nhân vật';

  @override
  String get save => 'Lưu';

  @override
  String get characterName => 'Tên nhân vật';

  @override
  String get characterNameHint => 'Đặt tên cho nhân vật';

  @override
  String get pleaseEnterCharacterName => 'Vui lòng nhập tên nhân vật';

  @override
  String get tagsLabel => 'Thẻ';

  @override
  String get tagsHint =>
      'vd. trí tuệ, nhận thức, vĩ mô\nPhân tách nhiều thẻ bằng dấu phẩy';

  @override
  String get characterPersonaLabel => 'Nhân cách nhân vật';

  @override
  String get characterPersonaHint =>
      'Bao gồm nhân cách, hướng dẫn phong cách, hội thoại mẫu, bộ lọc kiến thức, v.v.\nDùng ## cho tiêu đề mục.';

  @override
  String get pleaseEnterCharacterPersona => 'Vui lòng nhập nhân cách nhân vật';

  @override
  String permissionRequestError(Object error) {
    return 'Lỗi yêu cầu quyền: $error';
  }

  @override
  String get permissionRequiredTitle => 'Cần quyền';

  @override
  String get permissionPermanentlyDeniedMessage =>
      'Bạn đã từ chối vĩnh viễn quyền này hoặc hệ thống yêu cầu. Vui lòng bật trong cài đặt hệ thống.';

  @override
  String get getting => 'Đang lấy...';

  @override
  String get unauthorized => 'Chưa ủy quyền';

  @override
  String get authorizedGoToSettings =>
      'Đã ủy quyền. Vào cài đặt hệ thống để thay đổi.';

  @override
  String get location => 'Vị trí';

  @override
  String get locationPermissionReason =>
      'Để ghi lại địa điểm và tính năng liên quan vị trí';

  @override
  String get photos => 'Ảnh';

  @override
  String get photosPermissionReason => 'Để chọn ảnh, lưu ảnh đã tạo, v.v.';

  @override
  String get camera => 'Camera';

  @override
  String get cameraPermissionReason => 'Để chụp ảnh và quay video';

  @override
  String get microphone => 'Micro';

  @override
  String get microphonePermissionReason =>
      'Để nhận dạng giọng nói, ghi âm, v.v.';

  @override
  String get calendarPermissionReason =>
      'Để ghi lịch trình và đọc sự kiện lịch';

  @override
  String get remindersPermissionReason => 'Để ghi và đọc nhắc nhở';

  @override
  String get fitnessAndMotion => 'Sức khỏe & vận động';

  @override
  String get fitnessPermissionReason => 'Để ghi dữ liệu sức khỏe và vận động';

  @override
  String get notification => 'Thông báo';

  @override
  String get notificationPermissionReason =>
      'Để gửi lịch trình và nhắc nhở quan trọng';

  @override
  String get colorAgentNotificationPermissionTitle =>
      'Giữ C.O.L.O.R. Agent chạy nền';

  @override
  String get colorAgentNotificationPermissionMessage =>
      'C.O.L.O.R. Agent chạy cục bộ trên thiết bị. Thông báo giúp C.O.L.O.R. hiển thị tiến độ và tiếp tục xử lý sau khi bạn rời ứng dụng hoặc tắt màn hình. Nếu tắt thông báo, hãy giữ C.O.L.O.R. mở ở nền trước cho đến khi tác vụ hoàn tất.';

  @override
  String get loadDetailFailedRetryShort =>
      'Tải chi tiết thất bại, vui lòng thử lại sau.';

  @override
  String get total => 'Tổng';

  @override
  String get estimatedCost => 'Chi phí ước tính';

  @override
  String get byAgent => 'Theo agent';

  @override
  String get timeUpdated => 'Thời gian cập nhật';

  @override
  String updateFailed(Object error) {
    return 'Cập nhật thất bại: $error';
  }

  @override
  String get locationUpdated => 'Đã cập nhật vị trí';

  @override
  String get confirmDeleteCardMessage => 'Xóa thẻ này? Không thể hoàn tác.';

  @override
  String get cardDetailNotFound => 'Không tìm thấy chi tiết thẻ';

  @override
  String get saySomething => 'Nói gì đó...';

  @override
  String get relatedMemories => 'Bộ nhớ liên quan';

  @override
  String get viewMore => 'Xem thêm';

  @override
  String get relatedRecords => 'Bản ghi liên quan';

  @override
  String get reply => 'Trả lời';

  @override
  String get replySent => 'Đã gửi trả lời';

  @override
  String get insightTemplateGalleryTitle => 'Mẫu thẻ insight';

  @override
  String get timelineTemplateGalleryTitle => 'Mẫu thẻ dòng thời gian';

  @override
  String get categoryTextual => 'Văn bản';

  @override
  String get timelineFilterAll => 'TẤT CẢ';

  @override
  String get insights => 'Insight';

  @override
  String get memoryTitle => 'Bộ nhớ';

  @override
  String get longTermProfile => 'Hồ sơ dài hạn';

  @override
  String get recentBuffer => 'Bộ đệm gần đây';

  @override
  String errorLoadingMemory(Object error) {
    return 'Lỗi tải bộ nhớ: $error';
  }

  @override
  String get agentConfiguration => 'Cấu hình agent';

  @override
  String get resetToDefaults => 'Đặt lại mặc định';

  @override
  String get resetAllAgentConfigurationsTitle =>
      'Đặt lại tất cả cấu hình agent';

  @override
  String get resetAllAgentConfigurationsMessage =>
      'Bạn có chắc muốn đặt lại tất cả cấu hình agent về giá trị mặc định? Không thể hoàn tác.';

  @override
  String get resetButton => 'Đặt lại';

  @override
  String loadDataFailed(Object error) {
    return 'Không thể tải dữ liệu: $error';
  }

  @override
  String saveConfigFailed(Object error) {
    return 'Không thể lưu cấu hình: $error';
  }

  @override
  String get selectLlmClient => 'Chọn LLM Client:';

  @override
  String get agentConfigurationsReset => 'Đã đặt lại cấu hình agent';

  @override
  String resetFailed(Object error) {
    return 'Không thể đặt lại: $error';
  }

  @override
  String get modelConfiguration => 'Cấu hình mô hình';

  @override
  String get resetAllConfigurationsTitle => 'Đặt lại tất cả cấu hình';

  @override
  String get resetAllModelConfigurationsMessage =>
      'Bạn có chắc muốn đặt lại tất cả cấu hình mô hình về giá trị mặc định? Không thể hoàn tác.';

  @override
  String get modelConfigurationsReset => 'Đã đặt lại cấu hình mô hình';

  @override
  String get cannotDeleteDefaultConfiguration =>
      'Không thể xóa cấu hình mặc định';

  @override
  String get cannotDeleteConfigurationTitle => 'Không thể xóa cấu hình';

  @override
  String configUsedByAgentsMessage(Object agentList) {
    return 'Cấu hình này hiện được các agent sau sử dụng:\n\n$agentList\n\nVui lòng gán lại các agent này trước khi xóa.';
  }

  @override
  String get ok => 'OK';

  @override
  String get deleteConfigurationTitle => 'Xóa cấu hình';

  @override
  String confirmDeleteConfigMessage(Object key) {
    return 'Bạn có chắc muốn xóa \"$key\"?';
  }

  @override
  String get defaultLabel => 'Mặc định';

  @override
  String get setAsDefault => 'Đặt làm mặc định';

  @override
  String get invalidJsonInExtraField => 'JSON không hợp lệ trong trường Extra';

  @override
  String get keyAlreadyExists => 'Khóa đã tồn tại';

  @override
  String get resetConfigurationTitle => 'Đặt lại cấu hình';

  @override
  String get resetConfigurationMessage =>
      'Đặt lại cấu hình này về giá trị mặc định ban đầu? Thay đổi hiện tại sẽ mất.';

  @override
  String get configurationResetPressSave =>
      'Đã đặt lại cấu hình. Nhấn Lưu để áp dụng.';

  @override
  String get addConfiguration => 'Thêm cấu hình';

  @override
  String get editConfiguration => 'Chỉnh sửa cấu hình';

  @override
  String get duplicateConfiguration => 'Nhân bản cấu hình';

  @override
  String get duplicate => 'Nhân bản';

  @override
  String get keyIdLabel => 'ID cấu hình';

  @override
  String get keyIdHelper => 'Đặt tên cấu hình này, vd. deepseek hoặc work-gpt.';

  @override
  String get required => 'Bắt buộc';

  @override
  String get clientLabel => 'Nhà cung cấp mô hình';

  @override
  String get providerGroupOpenAi => 'OpenAI';

  @override
  String get providerGroupAnthropic => 'Anthropic';

  @override
  String get providerGroupGoogle => 'Google';

  @override
  String get providerGroupOthers => 'Phổ biến';

  @override
  String get providerOpenAiApiKey => 'API Key';

  @override
  String get providerOpenAiResponses => 'API Key (Responses)';

  @override
  String get providerChatGptOauth => 'ChatGPT Pro/Plus';

  @override
  String get providerClaudeApiKey => 'API Key';

  @override
  String get providerBedrockSecret => 'Bedrock Secret';

  @override
  String get providerGemini => 'Gemini';

  @override
  String get providerGeminiOauth => 'Gemini (Google OAuth)';

  @override
  String get providerKimi => 'Kimi (Moonshot)';

  @override
  String get providerQwen => 'Aliyun';

  @override
  String get providerSeed => 'Volcengine';

  @override
  String get providerZhipu => 'Zhipu GLM';

  @override
  String get providerDeepSeek => 'DeepSeek';

  @override
  String get providerMinimax => 'MiniMax';

  @override
  String get providerOpenRouter => 'OpenRouter';

  @override
  String get providerOllama => 'Ollama (Local)';

  @override
  String get providerMimo => 'Xiaomi MIMO';

  @override
  String get providerColor => 'Dịch vụ proxy C.O.L.O.R.';

  @override
  String get providerCustom => 'Custom Model API';

  @override
  String get providerGroupCustom => 'Custom';

  @override
  String get customProviderBaseUrlHelper =>
      'OpenAI-compatible API endpoint, e.g. https://api.example.com/v1';

  @override
  String get customProviderBaseUrlInvalid => 'Enter a valid http(s) URL';

  @override
  String get colorSignIn => 'Đăng nhập';

  @override
  String get colorCreateAccount => 'Tạo tài khoản';

  @override
  String get colorUsername => 'Tên người dùng';

  @override
  String get colorPassword => 'Mật khẩu';

  @override
  String get colorCreateAccountLink => 'Tạo tài khoản';

  @override
  String get colorSignInLink => 'Đăng nhập thay thế';

  @override
  String get colorTopUp => 'Nạp tiền để bắt đầu dùng C.O.L.O.R. AI';

  @override
  String get colorTopUpSuccess => 'Nạp tiền thành công!';

  @override
  String get colorFillAllFields => 'Vui lòng điền tất cả các trường';

  @override
  String get colorUsernameTooShort => 'Tên người dùng phải có ít nhất 6 ký tự';

  @override
  String get colorAuthFailed => 'Xác thực thất bại';

  @override
  String get colorPaymentFailed => 'Không thể tạo thanh toán';

  @override
  String get colorLogout => 'Đăng xuất';

  @override
  String get colorTopUpButton => 'Nạp tiền';

  @override
  String get colorTopUpChooseAmount => 'Chọn số tiền';

  @override
  String colorTopUpEstimatedRecords(Object range) {
    return 'Khoảng $range bản ghi';
  }

  @override
  String get colorTopUpPlanStarter => 'Khởi đầu';

  @override
  String get colorTopUpPlanEveryday => 'Hàng ngày';

  @override
  String get colorTopUpPlanHighVolume => 'Khối lượng lớn';

  @override
  String get colorTopUpPlanCustom => 'Tín dụng tùy chỉnh';

  @override
  String get colorTopUpPlanStarterSubtitle => 'Phù hợp để thử C.O.L.O.R. AI';

  @override
  String get colorTopUpPlanEverydaySubtitle =>
      'Phù hợp để sắp xếp thường xuyên';

  @override
  String get colorTopUpPlanHighVolumeSubtitle => 'Phù hợp cho lô lớn';

  @override
  String get colorTopUpPlanCustomSubtitle => 'Nhập USD 1-10.000';

  @override
  String get colorTopUpCustomEstimate => 'Ước tính dựa trên số tiền đã nhập';

  @override
  String get colorCustomAmount => 'Số tiền tùy chỉnh';

  @override
  String get colorViewHistory => 'Lịch sử sử dụng';

  @override
  String colorBalanceLabel(Object amount) {
    return 'Số dư: $amount';
  }

  @override
  String get colorConfirmPassword => 'Xác nhận mật khẩu';

  @override
  String get colorPasswordMismatch => 'Mật khẩu không khớp';

  @override
  String colorPayAmount(Object amount) {
    return 'Nạp $amount';
  }

  @override
  String get modelIdLabel => 'Mô hình';

  @override
  String get modelIdHelper => 'vd. gemini-3.1-pro-preview, gpt-4o';

  @override
  String get fetchingModels => 'Đang lấy mô hình...';

  @override
  String get fetchModelsButton => 'Lấy mô hình';

  @override
  String get enterApiKeyFirst => 'Nhập API Key trước để lấy mô hình';

  @override
  String get apiKeyLabel => 'API Key';

  @override
  String get baseUrlLabel => 'Điểm cuối API';

  @override
  String get advancedSettings => 'Cài đặt nâng cao';

  @override
  String get testConnectionSuccess => 'Kết nối thành công';

  @override
  String get testConnectionFailed => 'Kết nối thất bại';

  @override
  String get testTypeText => 'Văn bản';

  @override
  String get testTypeVision => 'Hình ảnh';

  @override
  String get testButton => 'Kiểm tra';

  @override
  String get testing => 'Đang kiểm tra...';

  @override
  String get proxyUrlOptional => 'URL proxy (Tùy chọn)';

  @override
  String get proxyUrlHelper => 'vd. http://127.0.0.1:7890';

  @override
  String get temperatureLabel => 'Temperature';

  @override
  String get topPLabel => 'Top P';

  @override
  String get maxTokensLabel => 'Max Tokens';

  @override
  String get extraParamsJson => 'Tham số bổ sung (JSON)';

  @override
  String get invalidJson => 'JSON không hợp lệ';

  @override
  String get warning => 'Thiết lập chưa hoàn tất';

  @override
  String get invalidConfigurationWarning =>
      'Cấu hình chưa hoàn tất (vd. thiếu API Key hoặc Model ID). Bạn vẫn có thể lưu và cấu hình sau. Tiếp tục?';

  @override
  String invalidModelConfigDetailed(Object agentId, Object configKey) {
    return 'AI Agent \"$agentId\" cần cấu hình mô hình hợp lệ (key: \"$configKey\") để hoạt động. Vui lòng kiểm tra cài đặt mô hình.';
  }

  @override
  String get invalidModelConfigPlain =>
      'Bạn vẫn có thể ghi lại mà không cần AI. Bật AI khi bạn muốn nó sắp xếp và tóm tắt những gì đã lưu.';

  @override
  String get keepRecording => 'Tiếp tục ghi';

  @override
  String get turnOnAi => 'Bật AI';

  @override
  String get discardChangesTitle => 'Rời trang này?';

  @override
  String get discardChangesMessage =>
      'Nếu bạn đã thay đổi, hãy lưu trước khi rời đi.';

  @override
  String get discardButton => 'Bỏ qua';

  @override
  String get chooseLanguage => 'Chọn ngôn ngữ';

  @override
  String get chooseAvatar => 'Chọn avatar';

  @override
  String get configureNow => 'Cấu hình ngay';

  @override
  String get modelNotConfiguredBanner =>
      'Mô hình AI chưa được cấu hình. Thiết lập để mở khóa tất cả tính năng.';

  @override
  String get modelNotConfiguredSubmitHint =>
      'Vui lòng cấu hình mô hình AI trước khi xuất bản';

  @override
  String get processingStatus => 'Đang xử lý';

  @override
  String get waitingForNetworkStatus => 'Đang chờ mạng';

  @override
  String get failedStatus => 'Thất bại';

  @override
  String get failureReason => 'Lý do thất bại';

  @override
  String get unknownError => 'Đã xảy ra lỗi không xác định';

  @override
  String get enableFitness => 'Bật Fitness';

  @override
  String get fitnessBannerMessage =>
      'Cho phép truy cập fitness để theo dõi dữ liệu sức khỏe và hoạt động.';

  @override
  String get fitnessDismissTitle => 'Bỏ qua quyền Fitness?';

  @override
  String get fitnessDismissMessage =>
      'Không có quyền fitness, ứng dụng sẽ không thể tự động thu thập dữ liệu sức khỏe cho insight và ghi tự động.';

  @override
  String get skipAnyway => 'Vẫn bỏ qua';

  @override
  String get proModelHint => 'Mô hình này yêu cầu đăng ký ChatGPT Pro/Plus.';

  @override
  String get searchKnowledgeBase => 'Tìm kiếm cơ sở kiến thức...';

  @override
  String get searchKnowledgeHint => 'Nhập từ khóa để tìm tên tệp hoặc nội dung';

  @override
  String noSearchResults(Object query) {
    return 'Không tìm thấy kết quả cho \"$query\"';
  }

  @override
  String get onlyMarkdownPreview => 'Chỉ hỗ trợ xem trước Markdown';

  @override
  String get backupAndRestore => 'Sao lưu & Khôi phục';

  @override
  String get createBackup => 'Tạo bản sao lưu';

  @override
  String get restoreBackup => 'Khôi phục bản sao lưu';

  @override
  String get backupDescription =>
      'Đóng gói tất cả dữ liệu (thẻ, cơ sở kiến thức, insight, cài đặt) vào tệp .color. Lưu vào iCloud Drive, Google Drive hoặc bất kỳ vị trí nào qua bảng chia sẻ.';

  @override
  String get restoreDescription =>
      'Chọn tệp sao lưu .color để khôi phục tất cả dữ liệu. Sẽ ghi đè dữ liệu hiện tại.';

  @override
  String get selectBackupFile => 'Chọn tệp sao lưu';

  @override
  String get estimatedSize => 'Kích thước ước tính';

  @override
  String get backupComplete => 'Đã tạo bản sao lưu';

  @override
  String backupFailed(Object error) {
    return 'Sao lưu thất bại: $error';
  }

  @override
  String get confirmRestore => 'Xác nhận khôi phục';

  @override
  String get confirmRestoreMessage =>
      'Khôi phục sẽ ghi đè tất cả dữ liệu hiện tại bao gồm thẻ, cơ sở kiến thức, insight và cài đặt. Không thể hoàn tác. Tiếp tục?';

  @override
  String get restoreComplete => 'Khôi phục hoàn tất';

  @override
  String get restoreAppliedHint => 'Đã khôi phục và tải lại dữ liệu.';

  @override
  String get restoreRestartHint =>
      'Dữ liệu đã được khôi phục. Vui lòng khởi động lại ứng dụng để mọi thay đổi có hiệu lực.';

  @override
  String restoreFailed(Object error) {
    return 'Khôi phục thất bại: $error';
  }

  @override
  String get invalidBackupFile =>
      'Tệp sao lưu không hợp lệ. Vui lòng chọn tệp .color.';

  @override
  String get automaticBackup => 'Sao lưu tự động';

  @override
  String get autoBackupDescription =>
      'Khi bật, C.O.L.O.R. tạo tối đa một ảnh chụp cục bộ mỗi ngày sau khi khởi động hoặc khi quay lại nền trước.';

  @override
  String get backupSensitiveSettingsHint =>
      'Khóa API, mã thông báo đăng nhập và khóa ứng dụng không được bao gồm theo mặc định.';

  @override
  String get backupIncludeAiConfigTitle =>
      'Bao gồm cấu hình AI trong bản sao lưu';

  @override
  String get backupIncludeAiConfigSubtitle =>
      'Khi bật, cài đặt mô hình và khóa API được ghi vào bản sao lưu dưới dạng văn bản thuần và được khôi phục cùng bản sao lưu. Chỉ lưu bản sao lưu ở nơi bạn tin cậy.';

  @override
  String get backupLocation => 'Vị trí';

  @override
  String get backupLocationDetails => 'Chi tiết vị trí';

  @override
  String get backupLocationSummary => 'Hiển thị trong ứng dụng';

  @override
  String get backupLocationFullPath => 'Đường dẫn đầy đủ';

  @override
  String get backupLocationUri => 'URI quyền truy cập thư mục';

  @override
  String get copyBackupLocationPath => 'Sao chép đường dẫn';

  @override
  String get backupLocationCopied => 'Đã sao chép vị trí sao lưu';

  @override
  String androidBackupLocationSelected(Object folderName) {
    return 'Thư mục đã chọn: $folderName';
  }

  @override
  String get iosICloudBackupLocation => 'iCloud Drive > C.O.L.O.R. > Backups';

  @override
  String get iosAppDocumentsBackupLocation =>
      'Files > Trên iPhone của tôi > C.O.L.O.R. > Backups';

  @override
  String get autoBackupStatus => 'Trạng thái';

  @override
  String get noAutoBackupYet => 'Chưa có sao lưu tự động';

  @override
  String lastBackupAt(Object time) {
    return 'Sao lưu lần cuối: $time';
  }

  @override
  String get autoBackupRetention => 'Lưu giữ';

  @override
  String autoBackupRetentionDays(Object days) {
    return '$days ngày';
  }

  @override
  String get autoBackupRetentionForever => 'Giữ mãi mãi';

  @override
  String get autoBackupMaxSize => 'Giới hạn dung lượng';

  @override
  String autoBackupRetentionLimitHint(Object size) {
    return 'Dọn dẹp tự động giữ ảnh chụp tự động dưới $size. Ảnh chụp an toàn và xuất thủ công được giữ riêng.';
  }

  @override
  String get createSnapshotNow => 'Sao lưu ngay';

  @override
  String get backupLocationMenu => 'Đổi vị trí';

  @override
  String get defaultBackupLocation => 'Thư mục sao lưu mặc định';

  @override
  String get defaultBackupLocationAndroidDesc =>
      'Dùng thư mục tệp ngoài riêng của C.O.L.O.R.. Không cần quyền lưu trữ.';

  @override
  String get chooseBackupLocation => 'Chọn thư mục sao lưu';

  @override
  String get chooseBackupLocationAndroidDesc =>
      'Chọn thư mục bằng bộ chọn hệ thống Android và cấp C.O.L.O.R. quyền truy cập lâu dài.';

  @override
  String get storedBackups => 'Bản sao lưu đã lưu';

  @override
  String get noStoredBackups =>
      'Sao lưu tự động sẽ xuất hiện ở đây sau ảnh chụp đầu tiên.';

  @override
  String get backupTypeAutoSnapshot => 'Ảnh chụp tự động';

  @override
  String get backupTypeSafetySnapshot => 'Ảnh chụp an toàn';

  @override
  String get backupTypeManualBackup => 'Sao lưu thủ công';

  @override
  String get refresh => 'Làm mới';

  @override
  String get restoreThisBackup => 'Khôi phục bản sao lưu này';

  @override
  String get deleteThisBackup => 'Xóa bản sao lưu này';

  @override
  String get confirmDeleteBackup => 'Xóa bản sao lưu?';

  @override
  String confirmDeleteBackupMessage(Object fileName) {
    return 'Xóa $fileName? Sẽ xóa tệp sao lưu đã lưu và không thể hoàn tác.';
  }

  @override
  String backupDeleted(Object fileName) {
    return 'Đã xóa bản sao lưu: $fileName';
  }

  @override
  String backupDeleteFailed(Object error) {
    return 'Không thể xóa bản sao lưu: $error';
  }

  @override
  String get creatingSafetySnapshot => 'Đang tạo ảnh chụp an toàn...';

  @override
  String autoBackupCreated(Object fileName) {
    return 'Đã tạo ảnh chụp: $fileName';
  }

  @override
  String backupLocationFailed(Object error) {
    return 'Không thể cập nhật vị trí sao lưu: $error';
  }

  @override
  String get backupImportCreatedAt => 'Đã tạo';

  @override
  String get backupImportSourceVersion => 'Phiên bản nguồn';

  @override
  String get backupImportFlavor => 'Bản dựng';

  @override
  String get backupLegacyFormat => 'Sao lưu cũ (không có manifest)';

  @override
  String get restoreInProgress => 'Đang khôi phục bản sao lưu...';

  @override
  String get dataStorage => 'Lưu trữ dữ liệu';

  @override
  String get dataStorageDescriptionAndroid =>
      'Chọn thư mục tùy chỉnh để lưu workspace. Dữ liệu được giữ khi cài lại ứng dụng.';

  @override
  String get dataStorageDescriptionIOS =>
      'Bật iCloud để đồng bộ workspace trên các thiết bị và giữ dữ liệu khi cài lại ứng dụng.';

  @override
  String get storageLocationApp => 'Lưu trữ ứng dụng';

  @override
  String get storageLocationAppDesc =>
      'Dữ liệu lưu trong ứng dụng và sẽ bị xóa khi gỡ cài đặt.';

  @override
  String get storageLocationCustom => 'Lưu trữ thiết bị (thư mục tùy chỉnh)';

  @override
  String get storageLocationCustomDesc =>
      'Lưu dữ liệu trong thư mục bạn chọn. Dữ liệu tồn tại qua cài lại nếu thư mục còn.';

  @override
  String get storageLocationICloud => 'Lưu trên iCloud';

  @override
  String get storageLocationICloudDesc =>
      'Đồng bộ workspace trên thiết bị Apple. Dữ liệu giữ sau khi cài lại.';

  @override
  String storageLocationCurrent(Object location) {
    return 'Hiện tại: $location';
  }

  @override
  String get icloudRequiresCapability =>
      'Đăng nhập iCloud và bật iCloud Drive để dùng lưu trữ iCloud.';

  @override
  String get loadingFromICloud => 'Đang khôi phục dữ liệu từ iCloud…';

  @override
  String get switchingToICloud => 'Đang chuyển sang lưu trữ iCloud…';

  @override
  String get switchingStorage => 'Đang chuyển lưu trữ…';

  @override
  String get customFolderAccessDenied =>
      'Không thể đọc hoặc ghi thư mục này. Vui lòng cấp quyền lưu trữ hoặc chọn thư mục khác.';

  @override
  String get configured => 'Đã cấu hình';

  @override
  String get apiKeyNotSet => 'Chưa đặt API Key — nhấn để cấu hình';

  @override
  String get bottomNavTimeline => 'Dòng thời gian';

  @override
  String get bottomNavLibrary => 'Thư viện';

  @override
  String get aiGeneratedLabel => 'Do AI tạo';

  @override
  String sourceTraceWithCount(Object count) {
    return 'NGUỒN GỐC ($count)';
  }

  @override
  String get deleteAccount => 'Xóa tài khoản';

  @override
  String get deleteAccountDesc =>
      'Xóa vĩnh viễn tất cả dữ liệu cục bộ và đặt lại ứng dụng.';

  @override
  String get deleteAccountConfirmTitle => 'Xóa tài khoản?';

  @override
  String get deleteAccountConfirmMessage =>
      'Sẽ xóa vĩnh viễn tất cả dữ liệu bao gồm thẻ dòng thời gian, cơ sở kiến thức, bản ghi và cài đặt. Không thể hoàn tác.';

  @override
  String deleteAccountTypeName(Object name) {
    return 'Nhập \"$name\" để xác nhận';
  }

  @override
  String get deleteAccountTypeHint => 'Nhập tên người dùng để xác nhận';

  @override
  String get llmConsentTitle => 'Đồng ý chia sẻ dữ liệu';

  @override
  String llmConsentMessage(Object provider) {
    return 'Để bật tính năng AI, C.O.L.O.R. cần gửi dữ liệu của bạn tới $provider để xử lý. Bao gồm:\n\n• Văn bản bạn nhập (ghi chú, chuyển giọng nói)\n• Siêu dữ liệu ảnh và văn bản trích xuất (OCR)\n• Tóm tắt sức khỏe và fitness\n• Nội dung thẻ dòng thời gian\n\nDữ liệu được gửi trực tiếp từ thiết bị tới $provider. C.O.L.O.R. không lưu trữ hoặc chuyển tiếp dữ liệu qua máy chủ khác.\n\nVui lòng xem chính sách quyền riêng tư của $provider về cách họ xử lý dữ liệu.\n\nBạn có đồng ý gửi dữ liệu tới $provider để xử lý AI không?';
  }

  @override
  String get llmConsentAgree => 'Tôi đồng ý';

  @override
  String get llmConsentDecline => 'Từ chối';

  @override
  String get customAgents => 'Agent tùy chỉnh';

  @override
  String get noCustomAgents => 'Chưa cấu hình agent tùy chỉnh.';

  @override
  String get deleteAgent => 'Xóa agent';

  @override
  String deleteAgentConfirm(Object name) {
    return 'Xóa agent tùy chỉnh \"$name\"?';
  }

  @override
  String get deleted => 'Đã xóa';

  @override
  String get saved => 'Đã lưu';

  @override
  String get newAgent => 'Agent mới';

  @override
  String get editAgent => 'Chỉnh sửa agent';

  @override
  String get agentName => 'Tên agent';

  @override
  String get agentNameHint => 'my-custom-agent';

  @override
  String get agentNameRequired => 'Bắt buộc';

  @override
  String get agentNameInvalid => 'Chỉ chữ cái, chữ số và gạch ngang';

  @override
  String get agentNameExists => 'Tên đã tồn tại';

  @override
  String get hostAgentType => 'Loại host agent';

  @override
  String get skillDirectory => 'Thư mục skill';

  @override
  String get skillDirInvalid =>
      'Phải là đường dẫn tương đối (không có / hoặc .. ở đầu)';

  @override
  String get workingDirectory => 'Thư mục làm việc (Tùy chọn)';

  @override
  String get workingDirectoryHint => 'Để trống cho mặc định workspace';

  @override
  String get llmConfig => 'Cấu hình LLM';

  @override
  String get eventType => 'Loại sự kiện';

  @override
  String get executionMode => 'Chế độ thực thi';

  @override
  String get executionModeAsync => 'Bất đồng bộ';

  @override
  String get executionModeSync => 'Đồng bộ';

  @override
  String get dependsOn => 'Phụ thuộc';

  @override
  String get dependsOnHint => 'Chọn phụ thuộc';

  @override
  String get priority => 'Ưu tiên';

  @override
  String get maxRetries => 'Số lần thử lại tối đa';

  @override
  String get systemPromptLabel => 'System Prompt (Tùy chọn)';

  @override
  String get systemPromptHint => 'Hướng dẫn bổ sung thêm vào prompt host agent';

  @override
  String get eventSerializer => 'Event Serializer';

  @override
  String get eventSerializerDefault => 'Mặc định (XML)';

  @override
  String get enabledLabel => 'Đã bật';

  @override
  String get skillsManagement => 'Quản lý skill';

  @override
  String get skillsManagementEmpty => 'Chưa có skill';

  @override
  String get downloadSkill => 'Tải skill';

  @override
  String get downloadFile => 'Tải tệp';

  @override
  String get downloading => 'Đang tải...';

  @override
  String get downloadSuccess => 'Đã tải skill thành công';

  @override
  String downloadFailed(Object error) {
    return 'Tải thất bại: $error';
  }

  @override
  String get deleteConfirm => 'Xác nhận xóa';

  @override
  String deleteConfirmMessage(String name) {
    return 'Bạn có chắc muốn xóa \"$name\"?';
  }

  @override
  String get invalidUrl => 'Vui lòng nhập URL hợp lệ';

  @override
  String get urlHint => 'https://example.com/skill.zip';

  @override
  String get newFolder => 'Thư mục mới';

  @override
  String get newFile => 'Tệp mới';

  @override
  String get folderName => 'Tên thư mục';

  @override
  String get fileName => 'Tên tệp';

  @override
  String get nameRequired => 'Tên là bắt buộc';

  @override
  String get nameInvalid => 'Tên không được chứa / hoặc ..';

  @override
  String createFailed(Object error) {
    return 'Tạo thất bại: $error';
  }

  @override
  String get fileContent => 'Nội dung tệp';

  @override
  String get saveSuccess => 'Đã lưu thành công';

  @override
  String downloadToCurrentDir(String dir) {
    return 'Tệp zip sẽ được giải nén vào thư mục hiện tại: $dir';
  }

  @override
  String get privacyPolicy => 'Chính sách quyền riêng tư';

  @override
  String get privacyPolicyDesc => 'Cách C.O.L.O.R. xử lý dữ liệu của bạn';

  @override
  String get llmAuthError =>
      'Xác thực API thất bại. Vui lòng kiểm tra cấu hình LLM trong Cài đặt.';

  @override
  String get llmBadRequestError =>
      'Yêu cầu bị nhà cung cấp LLM từ chối. Định dạng đầu vào có thể không được mô hình hiện tại hỗ trợ.';

  @override
  String get llmRateLimitError =>
      'Vượt giới hạn tốc độ API. Vui lòng thử lại sau.';

  @override
  String get llmServerError =>
      'Dịch vụ LLM tạm thời không khả dụng. Vui lòng thử lại sau.';

  @override
  String get llmNetworkError =>
      'Kết nối mạng thất bại. Vui lòng kiểm tra kết nối internet.';

  @override
  String get llmUnknownError =>
      'Đã xảy ra lỗi không mong đợi khi xử lý nội dung.';

  @override
  String get llmErrorDialogTitle => 'Xử lý thất bại';

  @override
  String get goToModelConfig => 'Đi tới Cài đặt';

  @override
  String get speechModelDownloadTitle => 'Tải mô hình giọng nói';

  @override
  String speechModelDownloadDesc(Object sizeMB) {
    return 'Cần tải mô hình một lần (~${sizeMB}MB).\n\nSau khi tải, chuyển giọng nói chạy hoàn toàn trên thiết bị.';
  }

  @override
  String get speechModelStartDownload => 'Bắt đầu tải';

  @override
  String get speechModelChooseSource => 'Chọn nguồn tải:';

  @override
  String get speechModelChinaMirror => '🇨🇳 Gương Trung Quốc (Nhanh hơn ở CN)';

  @override
  String get speechModelGithub => '🌐 GitHub (Toàn cầu)';

  @override
  String get speechModelDownloading => 'Đang tải mô hình...';

  @override
  String get speechModelConnecting => 'Đang kết nối...';

  @override
  String get deleteSpeechModel => 'Xóa mô hình giọng nói';

  @override
  String get confirmDeleteSpeechModelMessage =>
      'Xóa tệp mô hình nhận dạng giọng nói cục bộ đã tải? Sẽ được tải lại lần sau khi dùng chuyển giọng nói cục bộ.';

  @override
  String get speechModelDeletedSuccess => 'Đã xóa tệp mô hình giọng nói';

  @override
  String get speechModelNotDownloaded =>
      'Không tìm thấy tệp mô hình giọng nói đã tải';

  @override
  String speechModelDeleteFailed(Object error) {
    return 'Không thể xóa tệp mô hình giọng nói: $error';
  }

  @override
  String get speechNoResult => 'Không phát hiện giọng nói';

  @override
  String get useLocalSpeechToTextTitle => 'Dùng chuyển giọng nói cục bộ';

  @override
  String get useLocalSpeechToTextDesc =>
      'Khi bật, âm thanh được chuyển thành văn bản trên thiết bị trước khi gửi — hữu ích cho mô hình không hỗ trợ đầu vào âm thanh. Khi tắt, âm thanh gốc được gửi trực tiếp tới mô hình.';

  @override
  String get localSpeechModelTitle => 'Mô hình giọng nói';

  @override
  String get localSpeechModelSenseVoice => 'SenseVoice';

  @override
  String get localSpeechModelWhisper => 'Đa ngôn ngữ';

  @override
  String get localSpeechLanguageTitle => 'Ngôn ngữ nói';

  @override
  String get localSpeechLanguageAuto => 'Tự động';

  @override
  String get localSpeechLanguageUnsupported =>
      'Mô hình trên máy này không phủ ngôn ngữ đó. Đa ngôn ngữ gồm tiếng Đức và các ngôn ngữ châu Âu khác. SenseVoice phủ tiếng Trung, Anh, Nhật, Hàn và Quảng Đông.';

  @override
  String get analyzeVocalToneTitle => 'Phân tích giọng';

  @override
  String get analyzeVocalToneDesc =>
      'Mặc định tắt. Khi bật, một câu ngắn về tâm trạng và năng lượng được thêm vào bản nháp giọng trước khi gửi. Mô hình trên máy ở lại trên máy. Âm thanh chỉ được gửi tới mô hình đã cấu hình khi mô hình trên máy không có dấu giọng.';

  @override
  String vocalToneLine(String mood, String energy) {
    return 'Giọng: $mood, $energy.';
  }

  @override
  String get vocalToneMoodHappy => 'vui';

  @override
  String get vocalToneMoodSad => 'buồn';

  @override
  String get vocalToneMoodAngry => 'tức';

  @override
  String get vocalToneMoodCalm => 'bình tĩnh';

  @override
  String get vocalToneMoodTense => 'căng';

  @override
  String get vocalToneMoodDispleased => 'không hài lòng';

  @override
  String get vocalToneMoodSurprised => 'ngạc nhiên';

  @override
  String get vocalToneMoodLaughter => 'cười';

  @override
  String get vocalToneMoodCrying => 'khóc';

  @override
  String get vocalToneEnergyLow => 'năng lượng thấp';

  @override
  String get vocalToneEnergySteady => 'năng lượng đều';

  @override
  String get vocalToneEnergyHigh => 'năng lượng cao';

  @override
  String get pendingAiProcessingHint => 'Thiết lập mô hình AI để xử lý';

  @override
  String get visionBadge => 'Vision';

  @override
  String get notMultimodalHint =>
      'C.O.L.O.R. dựa vào khả năng mô hình đa phương thức để phân tích phương tiện. Nếu bản ghi có ảnh, hãy đảm bảo mô hình đã cấu hình hỗ trợ đầu vào hình ảnh.';

  @override
  String get defaultModelPrefix => 'Mặc định';

  @override
  String get recommendedBadge => 'Đề xuất';

  @override
  String get readOnlyBadge => 'CHAT';

  @override
  String get switchCompanion => 'Đổi đồng hành';

  @override
  String get personaChatInputHint => 'Nhập tin nhắn...';

  @override
  String get today => 'Hôm nay';

  @override
  String get tomorrow => 'Ngày mai';

  @override
  String get yesterday => 'Hôm qua';

  @override
  String get showInsightTextTitle => 'Hiển thị bình luận insight C.O.L.O.R.';

  @override
  String get showInsightTextDesc =>
      'Có hiển thị insight C.O.L.O.R. dưới dạng bình luận ghim trong phần bình luận chi tiết thẻ.';

  @override
  String get enableCharacterAutonomyTitle =>
      'Nhận biết của nhân vật và chủ động liên hệ';

  @override
  String get enableCharacterAutonomyDesc =>
      'Cho phép người bạn đồng hành ghi nhớ các mục mới trong nền và quyết định khi nào nên nhắn cho bạn.';

  @override
  String get enableCharacterCommentTitle => 'Tự động bình luận nhân vật';

  @override
  String get enableCharacterCommentDesc =>
      'Nhân vật tự động bình luận trên bản ghi mới.';

  @override
  String get maxCommentCharactersTitle => 'Số ký tự bình luận tối đa';

  @override
  String get maxCommentCharactersDesc =>
      'Số ký tự có thể bình luận trên mỗi bản ghi.';

  @override
  String replyTo(String name) {
    return 'Trả lời $name';
  }

  @override
  String get cdnSignalsComments => 'Đã nhận trả lời mới';

  @override
  String get cdnSignalsInsight => 'Đã tạo insight mới';

  @override
  String get cdnSignalsBoth => 'Trả lời mới và insight';

  @override
  String get untitledCard => 'Thẻ chưa đặt tên';

  @override
  String get locationContextTitle => 'Ngữ cảnh vị trí';

  @override
  String get locationContextDescription =>
      'Ngữ cảnh thành phố và khu vực hiện tại cho trò chuyện agent';

  @override
  String get locationContextAttachTitle =>
      'Đính kèm vị trí hiện tại vào trò chuyện';

  @override
  String get locationContextAttachDesc =>
      'Dùng GPS thiết bị và mã hóa ngược địa lý để cung cấp ngữ cảnh thành phố, quận và khu vực cho agent.';

  @override
  String get reverseGeocodingProvider => 'Nhà cung cấp mã hóa ngược địa lý';

  @override
  String get amapProviderName => 'Amap';

  @override
  String get amapApiKey => 'Amap API Key';

  @override
  String get amapGcj02Note =>
      'Amap dùng tọa độ GCJ-02. GPS thiết bị được chuyển đổi trước khi mã hóa ngược địa lý.';

  @override
  String get contextGranularity => 'Độ chi tiết ngữ cảnh';

  @override
  String get granularityCity => 'Thành phố';

  @override
  String get granularityDistrict => 'Quận';

  @override
  String get granularityNeighborhood => 'Khu vực';

  @override
  String get granularityStreet => 'Đường';

  @override
  String get granularityFullAddress => 'Ứng viên địa chỉ đầy đủ';

  @override
  String get locationFreshness => 'Độ mới vị trí';

  @override
  String minutesShort(int minutes) {
    return '$minutes phút';
  }

  @override
  String get oneHour => '1 giờ';

  @override
  String get testCurrentLocation => 'Kiểm tra vị trí hiện tại';

  @override
  String locationTestFailed(String error) {
    return 'Thất bại: $error';
  }

  @override
  String get locationDebugGps => 'GPS';

  @override
  String get locationDebugReverseGeocode => 'Mã hóa ngược địa lý';

  @override
  String get locationDebugProvider => 'Nhà cung cấp';

  @override
  String get locationDebugAgentContext => 'Ngữ cảnh agent';

  @override
  String get locationDebugSource => 'Nguồn';

  @override
  String get locationDebugAddressSummary => 'Tóm tắt địa chỉ';

  @override
  String get locationDebugFullAddress => 'Địa chỉ đầy đủ';

  @override
  String get locationDebugCoordinates => 'Tọa độ';

  @override
  String get locationDebugAccuracy => 'Độ chính xác';

  @override
  String get locationDebugReason => 'Lý do';

  @override
  String get locationDebugOk => 'OK';

  @override
  String get locationDebugUnavailable => 'không khả dụng';

  @override
  String get locationDebugInjected => 'đã chèn';

  @override
  String get locationDebugNotInjected => 'chưa chèn';

  @override
  String get locationStatusUpdatedAt => 'Đã cập nhật';

  @override
  String get locationStatusSuccessTitle => 'Vị trí hiện tại đã sẵn sàng';

  @override
  String get locationStatusSuccessBody =>
      'C.O.L.O.R. có thể đính kèm tóm tắt vị trí này khi ngữ cảnh vị trí liên quan.';

  @override
  String get locationStatusApproximateTitle => 'Chỉ vị trí gần đúng';

  @override
  String get locationStatusApproximateBody =>
      'Độ chính xác ở mức thành phố hoặc khu vực. Bạn có thể tiếp tục dùng, hoặc bật Vị trí chính xác trong cài đặt hệ thống để ngữ cảnh chặt hơn.';

  @override
  String get locationStatusServiceDisabledTitle => 'Vị trí hệ thống đã tắt';

  @override
  String get locationStatusServiceDisabledBody =>
      'C.O.L.O.R. chỉ dùng GPS thiết bị và không suy luận vị trí từ mạng hoặc IP. Trên Android, mở Cài đặt Vị trí; trên iOS, bật Cài đặt > Quyền riêng tư & Bảo mật > Dịch vụ vị trí.';

  @override
  String get locationStatusPermissionDeniedTitle => 'Cần quyền vị trí';

  @override
  String get locationStatusPermissionDeniedBody =>
      'Cho phép C.O.L.O.R. dùng vị trí khi kiểm tra hoặc khi cần ngữ cảnh vị trí. Không yêu cầu quyền Luôn luôn.';

  @override
  String get locationStatusPermissionForeverTitle => 'Quyền vị trí bị chặn';

  @override
  String get locationStatusPermissionForeverBody =>
      'Mở cài đặt ứng dụng và cho phép vị trí cho C.O.L.O.R.. Trên iOS, Khi dùng ứng dụng là đủ.';

  @override
  String get locationStatusDisabledTitle => 'Ngữ cảnh vị trí đã tắt';

  @override
  String get locationStatusDisabledBody =>
      'Bật công tắc phía trên và lưu khi bạn muốn C.O.L.O.R. đính kèm vị trí thiết bị vào ngữ cảnh agent.';

  @override
  String get locationStatusGeocodeUnavailableTitle =>
      'GPS hoạt động, tra cứu địa chỉ thất bại';

  @override
  String get locationStatusGeocodeUnavailableBody =>
      'C.O.L.O.R. có tọa độ nhưng sẽ không chèn ngữ cảnh chỉ GPS vào agent. Kiểm tra nhà cung cấp mã hóa ngược địa lý và thử lại.';

  @override
  String get locationStatusUnavailableTitle => 'Vị trí không khả dụng';

  @override
  String get locationStatusUnavailableBody =>
      'Kiểm tra dịch vụ vị trí hệ thống và quyền ứng dụng, rồi thử lại.';

  @override
  String get allowLocationPermissionButton => 'Cho phép quyền vị trí';

  @override
  String get openAppSettingsButton => 'Mở cài đặt ứng dụng';

  @override
  String get openLocationSettingsButton => 'Mở cài đặt vị trí';

  @override
  String get locationSettingsOpenFailed => 'Không thể mở cài đặt hệ thống.';

  @override
  String locationActionFailed(String error) {
    return 'Hành động vị trí thất bại: $error';
  }

  @override
  String get settingsSearchPlaceholder => 'Tìm kiếm cài đặt...';

  @override
  String get settingsSearchEmpty => 'Không tìm thấy cài đặt phù hợp';

  @override
  String get importCharacterCard => 'Nhập nhân vật / kỹ năng';

  @override
  String get firstMessageLabel => 'Tin nhắn đầu tiên';

  @override
  String get firstMessageHint =>
      'Lời chào gửi ở cuộc trò chuyện đầu (tùy chọn)';

  @override
  String get systemPromptOverrideLabel => 'Ghi đè System Prompt';

  @override
  String get systemPromptOverrideHint =>
      'Ghi đè system prompt mặc định (nâng cao, tùy chọn)';

  @override
  String get postHistoryInstructionsLabel => 'Hướng dẫn sau lịch sử';

  @override
  String get postHistoryInstructionsHint =>
      'Hướng dẫn chèn sau lịch sử trò chuyện, trước phản hồi (tùy chọn)';

  @override
  String get mesExampleLabel => 'Ví dụ tin nhắn';

  @override
  String get mesExampleHint =>
      'Hội thoại mẫu thể hiện phong cách nhân vật (tùy chọn)';

  @override
  String get worldBookTitle => 'World Book';

  @override
  String get worldBookSubtitle =>
      'Kiến thức nền được chèn khi từ khóa được kích hoạt';

  @override
  String get characterMemoryTitle => 'Bộ nhớ nhân vật';

  @override
  String get characterMemorySubtitle =>
      'Động lực quan hệ và ký ức tương tác giữa nhân vật và người dùng';

  @override
  String get addTooltip => 'Thêm';

  @override
  String get constantBadge => 'Hằng số';

  @override
  String worldEntryFallbackName(Object index) {
    return 'Mục $index';
  }

  @override
  String keywordsPrefix(Object keys) {
    return 'Từ khóa: $keys';
  }

  @override
  String memoryFallbackName(Object index) {
    return 'Bộ nhớ $index';
  }

  @override
  String get addWorldEntry => 'Thêm mục World Book';

  @override
  String get editWorldEntry => 'Chỉnh sửa mục World Book';

  @override
  String get commentTitleLabel => 'Bình luận / Tiêu đề';

  @override
  String get entryDescriptionHint => 'Mô tả mục (tùy chọn)';

  @override
  String get triggerKeywordsLabel => 'Từ khóa kích hoạt';

  @override
  String get triggerKeywordsHint =>
      'Phân tách bằng dấu phẩy, vd.: magic, spell';

  @override
  String get contentLabel => 'Nội dung';

  @override
  String get worldEntryContentHint =>
      'Kiến thức nền được chèn khi từ khóa kích hoạt';

  @override
  String get enabledCheckbox => 'Đã bật';

  @override
  String get addMemory => 'Thêm bộ nhớ';

  @override
  String get editMemory => 'Chỉnh sửa bộ nhớ';

  @override
  String get memoryLabelField => 'Nhãn';

  @override
  String get memoryLabelHint => 'Định danh duy nhất, vd.: name preference';

  @override
  String get memoryContentHint => 'Nội dung bộ nhớ';

  @override
  String get salienceLabel => 'Mức độ nổi bật: ';

  @override
  String get labelCannotBeEmpty => 'Nhãn không được để trống';

  @override
  String importSuccess(Object name) {
    return 'Đã nhập $name thành công';
  }

  @override
  String importFailed(Object error) {
    return 'Nhập thất bại: $error';
  }

  @override
  String get skillDescriptionLabel => 'Tóm tắt kỹ năng';

  @override
  String skillReferencesCount(Object count) {
    return '$count tệp tham chiếu (được lưu trong không gian làm việc của nhân vật sau khi nhập và đọc khi cần)';
  }

  @override
  String get supportedFormats => 'Định dạng hỗ trợ';

  @override
  String get tavernImportDescription =>
      '• Thẻ nhân vật SillyTavern V2 (.json)\n• Ảnh PNG có thẻ nhúng (.png)\n\nCác trường như persona, world book, v.v. sẽ tự động ánh xạ sang định dạng nhân vật C.O.L.O.R..\n• Kỹ năng tính cách (.md / .zip chứa SKILL.md)\n\nCác trường như persona và world book được tự động ánh xạ sang định dạng C.O.L.O.R.; tệp kỹ năng trở thành một nhân vật và tài liệu tham chiếu được lưu trong không gian làm việc của nhân vật đó.';

  @override
  String get pickCharacterFile => 'Chọn tệp nhân vật';

  @override
  String get repickFile => 'Chọn tệp khác';

  @override
  String get personaSettingSection => 'Persona';

  @override
  String get systemPromptSection => 'System Prompt';

  @override
  String worldEntriesCount(Object count) {
    return 'World Book: $count mục';
  }

  @override
  String fileLabel(Object filename) {
    return 'Tệp: $filename';
  }

  @override
  String conflictWarning(Object names) {
    return 'Nhân vật cùng tên đã tồn tại: $names. Nhập sẽ tạo nhân vật mới mà không ghi đè nhân vật hiện có.';
  }

  @override
  String get setPrimaryCompanionTitle => 'Đặt làm đồng hành chính';

  @override
  String get setPrimaryCompanionSubtitle =>
      'Tự động đặt làm đồng hành chính sau khi nhập';

  @override
  String get confirmImport => 'Xác nhận nhập';

  @override
  String get chatBackground => 'Nền trò chuyện';

  @override
  String get chooseChatBackgroundImage => 'Chọn ảnh nền';

  @override
  String get earlyUpdateSettingsTitle => 'Cập nhật Early access';

  @override
  String get earlyUpdateSettingsDesc =>
      'Kiểm tra pre-release GitHub cho APK Early tương ứng, tải và chuyển cho trình cài Android.';

  @override
  String get earlyUpdateUnsupported =>
      'Cập nhật Early chỉ khả dụng trên bản dựng Android Early.';

  @override
  String get earlyUpdateAutoCheckTitle => 'Tự động kiểm tra cập nhật';

  @override
  String get earlyUpdateAutoCheckDesc =>
      'Kiểm tra khi khởi động tối đa mỗi 12 giờ một lần.';

  @override
  String get earlyUpdateWifiOnlyTitle => 'Chỉ tải trên Wi-Fi';

  @override
  String get earlyUpdateWifiOnlyDesc =>
      'Bỏ qua tải cập nhật khi dùng dữ liệu di động.';

  @override
  String get earlyUpdateAutoInstallTitle => 'Tự động tải và cài đặt';

  @override
  String get earlyUpdateAutoInstallDesc =>
      'Khi tìm thấy bản dựng mới, tải và mở trình cài Android tự động.';

  @override
  String get earlyUpdateCheckNow => 'Kiểm tra ngay';

  @override
  String get earlyUpdateChecking => 'Đang kiểm tra pre-release GitHub...';

  @override
  String get earlyUpdateSkippedMobile =>
      'Đã bỏ qua vì chỉ tải trên Wi-Fi đang bật.';

  @override
  String get earlyUpdateNoUpdate => 'Bạn đã ở bản Early mới nhất.';

  @override
  String earlyUpdateFound(Object version, Object build) {
    return 'Bản Early $version+$build đã có.';
  }

  @override
  String get earlyUpdateDownloadAndInstall => 'Tải và cài đặt';

  @override
  String get earlyUpdateDownloadInProgress => 'Đang tải cập nhật...';

  @override
  String earlyUpdateDownloadingPercent(Object percent) {
    return 'Đang tải cập nhật: $percent%';
  }

  @override
  String get earlyUpdateDownloadReadyToInstall =>
      'Đã tải gói cập nhật. Sẵn sàng cài đặt.';

  @override
  String get earlyUpdateInstallDownloadedPackage => 'Cài gói đã tải';

  @override
  String get earlyUpdateClearDownloadedPackage => 'Xóa gói đã tải';

  @override
  String get earlyUpdateClearDownloadedPackageSuccess =>
      'Đã xóa gói cập nhật đã tải.';

  @override
  String get earlyUpdateInstallStarted => 'Đã mở trình cài Android.';

  @override
  String get earlyUpdateInstallPermissionRequired =>
      'Cho phép C.O.L.O.R. cài ứng dụng không xác định, rồi nhấn tải và cài lại.';

  @override
  String earlyUpdateLastChecked(Object time) {
    return 'Kiểm tra lần cuối: $time';
  }

  @override
  String earlyUpdateCheckFailed(Object error) {
    return 'Kiểm tra cập nhật thất bại: $error';
  }

  @override
  String get earlyUpdateDialogTitle => 'Có bản cập nhật Early';

  @override
  String get earlyUpdateReleaseNotes => 'Ghi chú phát hành';

  @override
  String get dismissAllNotifications => 'Xóa tất cả';

  @override
  String get dismissByType => 'Xóa theo loại';

  @override
  String get dismissTypeSystemAction => 'Nhắc nhở & sự kiện';

  @override
  String get dismissTypeClarification => 'Làm rõ';

  @override
  String get dismissTypeCardUpdate => 'Cập nhật thẻ';

  @override
  String dismissedCount(Object count) {
    return 'Đã xóa $count';
  }

  @override
  String get dataImportTitle => 'Nhập tệp';

  @override
  String get dataImportSettingsDescription =>
      'Đưa tệp cũ vào C.O.L.O.R., rồi quyết định có sắp xếp hay không.';

  @override
  String get dataImportDescription =>
      'Chọn ghi chú cũ, bản ghi xuất, tài liệu hoặc kho lưu trữ ZIP. C.O.L.O.R. lưu bản sao trước và không đụng tệp gốc. Sau khi nhập, bạn có thể quyết định C.O.L.O.R. có giúp sắp xếp không.';

  @override
  String get dataImportSelectFiles => 'Chọn tệp để nhập';

  @override
  String get dataImportImporting => 'Đang lưu tệp...';

  @override
  String get dataImportSuccess => 'Đã lưu tệp trong C.O.L.O.R.';

  @override
  String get dataImportOnlyStored => 'Đã lưu tệp. Chưa bắt đầu sắp xếp.';

  @override
  String get dataImportQueued => 'C.O.L.O.R. sẽ sắp xếp lần nhập này ở nền.';

  @override
  String get dataImportResultTitle => 'Nhập hoàn tất';

  @override
  String dataImportResultSummary(Object count) {
    return 'Đã lưu $count tệp. Bạn có thể sắp xếp ngay hoặc giữ làm nguyên liệu nguồn.';
  }

  @override
  String dataImportRenamedConflicts(Object count) {
    return '$count mục trùng tên đã được đổi tên để tránh ghi đè.';
  }

  @override
  String dataImportSkippedUnsafeEntries(Object count) {
    return '$count mục kho lưu trữ bất thường đã bỏ qua; phần còn lại nhập bình thường.';
  }

  @override
  String get dataImportChooseProcessing => 'Sắp xếp các tệp này';

  @override
  String get dataImportProcessTitle => 'Sắp xếp lần nhập này?';

  @override
  String dataImportProcessPrompt(Object count) {
    return 'Bạn đã nhập $count tệp. Chọn C.O.L.O.R. có sắp xếp ngay hay chỉ giữ bản gốc.';
  }

  @override
  String get dataImportProcessKnowledgeBase => 'Sắp xếp vào cơ sở kiến thức';

  @override
  String get dataImportProcessKnowledgeBaseDesc =>
      'Tốt cho tài liệu, ghi chú, tài liệu dự án và tham chiếu. C.O.L.O.R. trích xuất thông tin hữu ích và nhóm để dùng sau.';

  @override
  String get dataImportProcessTimelineCards => 'Tạo bản ghi dòng thời gian';

  @override
  String get dataImportProcessTimelineCardsDesc =>
      'Tốt cho nhật ký, nhật ký trò chuyện, lịch sử hoạt động và bản xuất cũ. C.O.L.O.R. biến nội dung theo thời gian thành bản ghi khi phù hợp.';

  @override
  String get dataImportImpactNone =>
      'C.O.L.O.R. chỉ giữ các tệp gốc. Không bắt đầu tổ chức AI.';

  @override
  String get dataImportImpactKnowledgeBase =>
      'C.O.L.O.R. đọc các tệp và sắp xếp thông tin dài hạn hữu ích vào cơ sở kiến thức. Không chủ động tạo bản ghi dòng thời gian.';

  @override
  String get dataImportImpactTimelineCards =>
      'C.O.L.O.R. đọc các tệp và tạo bản ghi dòng thời gian cho sự kiện cuộc sống hoặc lịch sử có ngày khi phù hợp. Không chủ động sắp xếp cơ sở kiến thức.';

  @override
  String get dataImportImpactBoth =>
      'C.O.L.O.R. sẽ cố tạo bản ghi dòng thời gian và sắp xếp thông tin tái sử dụng vào cơ sở kiến thức. Tốt nhất cho kho lưu trữ cá nhân đầy đủ.';

  @override
  String get dataImportFinish => 'Chỉ lưu';

  @override
  String get noImages => 'Không có ảnh';

  @override
  String get noMessages => 'Không có tin nhắn';

  @override
  String get sketchContent => 'Nội dung phác thảo';

  @override
  String get emptyFolder => 'Thư mục trống';

  @override
  String get usernameAlreadyTaken => 'Tên người dùng đã được dùng';

  @override
  String get registrationFailed => 'Đăng ký thất bại';

  @override
  String get loginFailed => 'Đăng nhập thất bại';

  @override
  String get paymentCreationFailed => 'Không thể bắt đầu thanh toán';

  @override
  String get completePayment => 'Hoàn tất thanh toán';

  @override
  String get commentReplyToYou => 'Bạn';

  @override
  String get commentAuthorUser => 'Người dùng';

  @override
  String get commentAuthorAi => 'AI';

  @override
  String get authorizationCancelled => 'Đã hủy ủy quyền';

  @override
  String timelineWeekNumberLabel(Object week) {
    return 'Tuần $week';
  }

  @override
  String get timelineWeekLabel => 'Tuần';

  @override
  String get eventCardDefaultTitle => 'Sự kiện';

  @override
  String get memoryNoLongTermYet => 'Chưa có ký ức dài hạn.';

  @override
  String get memoryNoRecentBuffer => 'Không có ký ức gần đây trong bộ đệm.';

  @override
  String get memoryGeneralSubject => 'Chung';

  @override
  String get debugging => 'Gỡ lỗi';

  @override
  String get agentStates => 'Trạng thái tác nhân';

  @override
  String get logLevel => 'Cấp độ: ';

  @override
  String taskIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String taskBizIdLabel(Object bizId) {
    return 'BizID: $bizId';
  }

  @override
  String taskStatusLabel(Object status) {
    return 'Trạng thái: $status';
  }

  @override
  String taskScheduledLabel(Object date) {
    return 'Đã lên lịch: $date';
  }

  @override
  String taskCompletedLabel(Object date) {
    return 'Hoàn thành: $date';
  }

  @override
  String get oauthCouldNotLaunchBrowser => 'Không thể mở trình duyệt cho OAuth';

  @override
  String get authorizationTimedOut => 'Ủy quyền đã hết hạn';

  @override
  String get libraryImportant => 'Tài liệu quan trọng';

  @override
  String get libraryTopics => 'Duyệt theo chủ đề';

  @override
  String get libraryOriginals => 'Tài liệu gốc';

  @override
  String get libraryImport => 'Nhập';

  @override
  String get libraryPin => 'Ghim vào trang chủ';

  @override
  String get libraryUnpin => 'Bỏ ghim';

  @override
  String get libraryHide => 'Ẩn khỏi trang chủ';

  @override
  String get libraryShow => 'Hiện trên trang chủ';

  @override
  String get libraryOpen => 'Mở tài liệu';

  @override
  String get libraryOrganize => 'Sắp xếp tài liệu';

  @override
  String get libraryOrganizeDraft =>
      'Giúp tôi sắp xếp tệp này. Hãy hỏi tôi muốn thay đổi gì và cho tôi xem đề xuất để xác nhận trước khi lưu.';

  @override
  String libraryDocCount(int count) {
    return '$count tệp Markdown';
  }

  @override
  String libraryTaskProgress(int done, int total) {
    return 'Hoàn thành $done/$total';
  }

  @override
  String libraryTopicCount(int count) {
    return '$count tài liệu';
  }

  @override
  String get libraryMove => 'Di chuyển hoặc đổi tên';

  @override
  String get hourlyCheckInNotificationTitle => 'What did you do this hour?';

  @override
  String get hourlyCheckInNotificationBody =>
      'Tap and jot it down — a few words is enough.';

  @override
  String get dailyReviewNotificationTitle => 'Time to review today';

  @override
  String get dailyReviewNotificationBody => 'See where your hours went today.';

  @override
  String get recordModeTitle => 'How should this record be saved?';

  @override
  String get recordModeDescription =>
      'Save it directly as a plain card, or let AI organize it. Both still run automatic classification.';

  @override
  String get recordModeDirectCard => 'Direct card';

  @override
  String get recordModeAiOrganize => 'AI organize';

  @override
  String get directRecordSaved => 'Saved as a card.';

  @override
  String get libraryManageCategories => 'Manage categories';

  @override
  String get libraryAddCategory => 'Add category';

  @override
  String get libraryDeleteCategory => 'Delete category';

  @override
  String get libraryCategoryName => 'Category name';

  @override
  String libraryDeleteCategoryConfirm(String name) {
    return 'Delete category \"$name\"?';
  }

  @override
  String get pkmCategoryBuiltIn => 'Built-in';

  @override
  String get libraryDeleteOrganizedCard => 'Delete organized card';

  @override
  String get libraryDeleteOrganizedCardConfirm =>
      'Delete this organized card? Your original records are kept.';

  @override
  String get saveToDevice => 'Save to device';

  @override
  String get shareAttachment => 'Share attachment';

  @override
  String get scheduledSummaryTitle => 'Scheduled summaries';

  @override
  String get scheduledSummaryIntro =>
      'At the scheduled time AI reads your records from that period and creates an editable summary card.';

  @override
  String get scheduledSummaryCostNote =>
      'Generating a summary calls your configured AI model, uses tokens, and needs a network connection.';

  @override
  String get scheduledSummaryPlatformNote =>
      'Android generates summaries in the background at the scheduled time; iOS catches up when the app is opened.';

  @override
  String get scheduledSummaryModelHint =>
      'AI model is not configured yet. Scheduled summaries will fail until you configure one.';

  @override
  String get scheduledSummaryAddCustom => 'Add custom summary';

  @override
  String get scheduledSummarySave => 'Save settings';

  @override
  String get scheduledSummarySaving => 'Saving…';

  @override
  String get scheduledSummarySaved =>
      'Saved. Scheduled summaries will use the new settings.';

  @override
  String scheduledSummarySaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get scheduledSummaryTime => 'Time';

  @override
  String get scheduledSummaryWeekday => 'Weekday';

  @override
  String get scheduledSummaryMonthDay => 'Day of month';

  @override
  String get scheduledSummaryLastDay => 'Last day of month';

  @override
  String get scheduledSummaryInterval => 'Interval';

  @override
  String get scheduledSummaryUnit => 'Period';

  @override
  String get scheduledSummaryCustomTitle => 'Custom summary';

  @override
  String get scheduledSummaryNameLabel => 'Name';

  @override
  String get scheduledSummaryNameHint => 'e.g. Quarterly review';

  @override
  String get scheduledSummaryDelete => 'Delete';

  @override
  String get scheduledSummaryDeleteConfirm => 'Delete this custom summary?';

  @override
  String get scheduledSummaryCancel => 'Cancel';

  @override
  String get scheduledSummaryConfirm => 'OK';

  @override
  String get scheduledSummaryDay => 'day(s)';

  @override
  String get scheduledSummaryWeek => 'week(s)';

  @override
  String get scheduledSummaryMonth => 'month(s)';

  @override
  String scheduledSummaryEvery(int count, String unit) {
    return 'Every $count $unit';
  }

  @override
  String get scheduledSummaryDaily => 'Daily summary';

  @override
  String get scheduledSummaryWeekly => 'Weekly summary';

  @override
  String get scheduledSummaryMonthly => 'Monthly summary';

  @override
  String scheduledSummaryTagNote(String tag) {
    return 'Generated cards use the #$tag tag.';
  }

  @override
  String scheduledSummaryAtDaily(String time) {
    return 'Every day at $time';
  }

  @override
  String scheduledSummaryAtWeekly(String weekday, String time) {
    return 'Every $weekday at $time';
  }

  @override
  String scheduledSummaryAtMonthly(String day, String time) {
    return 'Every month on $day at $time';
  }

  @override
  String scheduledSummaryAtInterval(int count, String unit, String time) {
    return 'Every $count $unit at $time';
  }

  @override
  String get bottomNavSummary => 'Summary';

  @override
  String get bottomNavAi => 'AI';

  @override
  String get quickNoteDraftRestored => 'Đã khôi phục bản nháp chưa lưu';

  @override
  String get recordImageTitle => 'Ghi chú hình ảnh';

  @override
  String get recordDefaultTitle => 'Ghi chú';

  @override
  String get quickNoteTitle => 'Quick note';

  @override
  String get quickNoteHint => 'Jot down whatever comes to mind…';

  @override
  String get quickNotePolish => 'AI polish';

  @override
  String get quickNotePolishing => 'Polishing…';

  @override
  String get quickNotePolishNoText => 'Write something before polishing';

  @override
  String quickNotePolishFailed(Object error) {
    return 'Polish failed: $error';
  }

  @override
  String get quickNoteEmpty => 'Write something, or add a photo or video';

  @override
  String get quickNoteAddAttachment => 'Add';

  @override
  String get quickNoteChooseSource => 'Choose source';

  @override
  String get quickNoteCamera => 'Camera';

  @override
  String get quickNoteGallery => 'Gallery';

  @override
  String get quickNoteFile => 'File';

  @override
  String get summaryTabEmpty =>
      'Your daily, weekly and monthly summaries will appear here';

  @override
  String get summaryTabSettings => 'Scheduled summary settings';

  @override
  String get undo => 'Undo';

  @override
  String quickNoteMediaLimit(int count) {
    return 'At most $count photos or videos per note';
  }

  @override
  String get quickNoteVideoTooLarge => 'Video is too large (max 100 MB)';

  @override
  String get quickNoteAddImage => 'Add image';

  @override
  String get quickNoteAddVideo => 'Add video';

  @override
  String get summarySearchHint => 'Search summaries…';

  @override
  String get summaryFilterAll => 'All';

  @override
  String get summaryEmptySearch => 'No matching summaries';

  @override
  String get summaryDetailTitle => 'Summary details';

  @override
  String get summaryEdit => 'Edit summary';

  @override
  String get summaryEditHint => 'Edit summary content…';

  @override
  String get summaryEmptyContent => 'Summary content cannot be empty';

  @override
  String get summarySaved => 'Saved';

  @override
  String get summaryRegenerate => 'Regenerate';

  @override
  String get summaryRegenerateConfirm =>
      'Regenerate from this period\'s records? Manual edits will be replaced.';

  @override
  String get summaryRegenerated => 'Regenerated';

  @override
  String get summaryGenerating => 'Generating…';

  @override
  String summaryGenerateFailed(String error) {
    return 'Generation failed: $error';
  }

  @override
  String get summaryDeleteConfirm =>
      'Delete this summary? This cannot be undone.';

  @override
  String get summaryRuleDeleted =>
      'The summary rule was deleted, so it cannot be regenerated.';

  @override
  String get summaryNoRecords => 'No records in this period to summarize';

  @override
  String get scheduledSummaryStorageNote =>
      'Summaries are stored on the Summary tab and are no longer added as card tags.';

  @override
  String get scheduledSummaryDuplicateName =>
      'A summary rule with this name already exists';

  @override
  String get summarySaveFailed => 'Save failed. Please try again.';

  @override
  String get cardEditTitle => 'Edit card';

  @override
  String get cardEditTitleHint => 'Title';

  @override
  String get cardEditContentHint => 'Write content… (Markdown supported)';

  @override
  String get cardEditAddTag => 'Add tag';

  @override
  String get cardEditTagHint => 'Tag name';

  @override
  String get cardEditAddMedia => 'Add image or video';

  @override
  String get cardEditReplaceMedia => 'Replace';

  @override
  String get cardEditSaved => 'Saved automatically';

  @override
  String get cardEditSaving => 'Saving…';

  @override
  String get cardEditSaveFailed => 'Save failed, please try again';

  @override
  String get cardEditTitleEmpty => 'Title cannot be empty';

  @override
  String get cardEditRedo => 'Redo';

  @override
  String get cardEditDone => 'Done';

  @override
  String get cardEditHeading => 'Heading';

  @override
  String get cardEditBold => 'Bold';

  @override
  String get cardEditItalic => 'Italic';

  @override
  String get cardEditStrike => 'Strikethrough';

  @override
  String get cardEditBulletList => 'Bullet list';

  @override
  String get cardEditNumberedList => 'Numbered list';

  @override
  String get cardEditChecklist => 'Checklist';

  @override
  String get cardEditQuote => 'Quote';

  @override
  String get cardEditIndent => 'Indent';

  @override
  String get cardEditOutdent => 'Outdent';

  @override
  String get cardEditUndo => 'Undo';

  @override
  String get allowSelfSignedCert => 'Allow self-signed certificate';

  @override
  String get allowSelfSignedCertHint =>
      'Skip HTTPS certificate validation. Only enable for local or self-hosted services you trust.';

  @override
  String get aiPromptsTitle => 'AI Prompts';

  @override
  String get aiPromptsDescription => 'View and edit all built-in AI prompts';

  @override
  String get promptEditorHint =>
      'Changes take effect on the next call. Keep any placeholder syntax shown by the app. Be careful with prompts that control tool calls or output format.';

  @override
  String get promptDynamicNotice =>
      'This prompt receives runtime context. The content shown is the most recently captured default.';

  @override
  String get promptResetDone => 'Prompt reset to default';

  @override
  String get promptSaved => 'Prompt saved';

  @override
  String get promptCustomized => 'Customized';

  @override
  String get promptSearchHint => 'Search prompts...';

  @override
  String get promptNoResults => 'No matching prompts';

  @override
  String get skinSectionTitle => 'Giao diện';

  @override
  String get skinDefaultName => 'Mặc định';

  @override
  String get skinEyeCareName => 'Dịu mắt';

  @override
  String get skinNightName => 'Đêm';

  @override
  String get tagManagementTitle => 'Quản lý thẻ';

  @override
  String get tagManagementNameRequired => 'Nhập tên thẻ';

  @override
  String get tagManagementDuplicate => 'Thẻ này đã tồn tại';

  @override
  String tagManagementAddFailed(Object error) {
    return 'Không thể thêm thẻ: $error';
  }

  @override
  String tagManagementDeleteTitle(Object tag) {
    return 'Xóa thẻ $tag';
  }

  @override
  String get tagManagementDeleteMessage =>
      'Chỉ xóa định nghĩa thẻ; các thẻ ghi hiện có vẫn giữ thẻ này.';

  @override
  String tagManagementDeleteFailed(Object error) {
    return 'Không thể xóa thẻ: $error';
  }

  @override
  String get tagManagementHint => 'Nhập thẻ mới, ví dụ: Tóm tắt hằng ngày';

  @override
  String get tagManagementAdd => 'Thêm';

  @override
  String get tagManagementEmpty =>
      'Chưa có thẻ nào. Nhập một thẻ ở trên để thêm.';

  @override
  String get settingsWriteFailed => 'Không thể lưu cài đặt vào thiết bị này';

  @override
  String hourlyCheckInSaveFailed(Object error) {
    return 'Không thể lưu: $error';
  }

  @override
  String hourlyCheckInApplyFailed(Object error) {
    return 'Đã lưu cài đặt nhưng không thể lên lịch nhắc nhở: $error';
  }

  @override
  String get hourlyCheckInUnsupported =>
      'Đã lưu nhưng nền tảng này không hỗ trợ nhắc nhở theo lịch';

  @override
  String get hourlyCheckInPermissionWarning =>
      'Đã lưu nhưng thông báo đang tắt. Nhắc nhở có thể không hiển thị — hãy cho phép thông báo trong cài đặt hệ thống.';

  @override
  String get hourlyCheckInExactAlarmWarning =>
      'Đã lưu nhưng báo thức chính xác đang tắt. Nhắc nhở có thể bị trễ.';

  @override
  String get hourlyCheckInSaved => 'Đã lưu. Nhắc nhở sẽ theo lịch mới.';

  @override
  String get hourlyCheckInEnableTitle => 'Bật nhắc nhở theo lịch';

  @override
  String get hourlyCheckInEnableSubtitle => 'Nhắc tôi ghi lại những gì vừa làm';

  @override
  String get hourlyCheckInIntervalTitle => 'Tần suất nhắc nhở';

  @override
  String get hourlyCheckInEveryHour => 'Mỗi giờ';

  @override
  String hourlyCheckInEveryNHours(int hours) {
    return 'Mỗi $hours giờ';
  }

  @override
  String get hourlyCheckInWindowTitle => 'Khung giờ nhắc';

  @override
  String get hourlyCheckInFrom => 'Từ';

  @override
  String get hourlyCheckInTo => 'Đến';

  @override
  String hourlyCheckInActiveTimes(Object times) {
    return 'Giờ nhắc: $times';
  }

  @override
  String get hourlyCheckInTimeSeparator => ', ';

  @override
  String get hourlyCheckInReviewTitle => 'Nhắc tổng kết buổi tối';

  @override
  String get hourlyCheckInReviewSubtitle =>
      'Nhắc mỗi ngày vào giờ cố định để nhìn lại';

  @override
  String get hourlyCheckInReviewTime => 'Giờ tổng kết';

  @override
  String get hourlyCheckInSaving => 'Đang lưu…';

  @override
  String get hourlyCheckInSave => 'Lưu cài đặt';

  @override
  String get cardStillProcessing =>
      'Thẻ này vẫn đang được xử lý. Vui lòng chỉnh sửa sau khi hoàn tất.';

  @override
  String get richNoteUnderline => 'Gạch chân';

  @override
  String get richNoteInlineCode => 'Mã nội tuyến';

  @override
  String get richNoteTextColor => 'Màu chữ';

  @override
  String get richNoteHighlight => 'Tô sáng';

  @override
  String get richNoteLink => 'Liên kết';

  @override
  String get richNoteClearFormatting => 'Xóa định dạng';

  @override
  String get richNoteCodeBlock => 'Khối mã';

  @override
  String get richNoteParagraphNormal => 'Thường';

  @override
  String get richNoteAlign => 'Căn lề';

  @override
  String get richNoteAlignLeft => 'Trái';

  @override
  String get richNoteAlignCenter => 'Giữa';

  @override
  String get richNoteAlignRight => 'Phải';

  @override
  String get richNoteLinkTextLabel => 'Văn bản';

  @override
  String personaEmojiMessage(Object emoji) {
    return 'Tin nhắn emoji: $emoji';
  }

  @override
  String get personaSendMessage => 'Gửi tin nhắn';

  @override
  String get agentStateEmptyHint =>
      'Chưa có tệp trạng thái tác nhân nào. Hãy chạy tác nhân một lần rồi làm mới.';

  @override
  String get agentStateScrollToTop => 'Trên cùng';

  @override
  String get agentStateScrollToBottom => 'Dưới cùng';

  @override
  String get agentStateFilterHint => 'Lọc trong trạng thái này...';

  @override
  String get logViewerSearchHint => 'Tìm kiếm nhật ký...';

  @override
  String get modelConfigRegionLabel => 'Khu vực';

  @override
  String get modelConfigAccessKeyIdLabel => 'ID khóa truy cập';

  @override
  String get modelConfigSecretAccessKeyLabel => 'Khóa truy cập bí mật';

  @override
  String get asyncTaskFailedHint => 'Xử lý thất bại (chạm để xem chi tiết)';

  @override
  String get asyncTaskPayloadLabel => 'Dữ liệu gửi:';

  @override
  String get asyncTaskLastErrorLabel => 'Lỗi gần nhất:';

  @override
  String get asyncTaskResultLabel => 'Kết quả:';

  @override
  String asyncTaskDetailsTitle(Object type) {
    return 'Chi tiết $type';
  }

  @override
  String get relatedTimelines => 'Dòng thời gian liên quan';

  @override
  String get cardTotalLabel => 'TỔNG';

  @override
  String get cardCurrentStreakLabel => 'CHUỖI HIỆN TẠI';

  @override
  String get cardDaysLabel => 'NGÀY';

  @override
  String get cardSnapshotLabel => 'ẢNH CHỤP NHANH';

  @override
  String get videoDefaultTitle => 'Video';

  @override
  String get richNoteHideKeyboard => 'Ẩn bàn phím';

  @override
  String get richNoteMoreFormats => 'Định dạng khác';

  @override
  String get richNoteList => 'Danh sách';

  @override
  String get appTimePickerTitle => 'Choose time';

  @override
  String get appTimePickerWheelMode => 'Wheels';

  @override
  String get appTimePickerKeyboardMode => 'Keyboard';

  @override
  String get appTimePickerManualHint => 'HH:mm';

  @override
  String get appTimePickerInvalidTime => 'Enter a time between 00:00 and 23:59';

  @override
  String get dayStartSettingTitle => 'Day starts at';

  @override
  String get dayStartSettingSubtitle =>
      'Earlier times still count as the previous day. Defaults to 1:00 AM.';

  @override
  String get dayStartExplanation =>
      'For example, at 01:00, 00:30 still belongs to the previous day. Timeline, summaries, hourly stats and todos all use this boundary.';

  @override
  String get dayStartUpdated => 'Day start updated';

  @override
  String get bottomNavTodo => 'To-dos';

  @override
  String get quickNoteButtonTooltip => 'Quick note';

  @override
  String get todoSegmentDaily => 'Daily';

  @override
  String get todoSegmentWeekly => 'Weekly';

  @override
  String get todoSegmentGoals => 'Goals';

  @override
  String get todoAddItem => 'New todo';

  @override
  String get todoAddGoal => 'New goal';

  @override
  String get todoEditItem => 'Edit todo';

  @override
  String get todoEditGoal => 'Edit goal';

  @override
  String get todoEmptyDaily => 'No todos for this day. Tap + to add one.';

  @override
  String get todoEmptyWeekly => 'No todos for this week. Tap + to add one.';

  @override
  String get todoEmptyGoals => 'No long-term goals. Tap + to add one.';

  @override
  String get todoTitleLabel => 'Title';

  @override
  String get todoNoteLabel => 'Note (optional)';

  @override
  String get todoKindLabel => 'Type';

  @override
  String get todoKindDaily => 'Daily todo';

  @override
  String get todoKindWeekly => 'Weekly todo';

  @override
  String get todoKindOnce => 'One-off';

  @override
  String get todoOnceWhenLabel => 'Date & time';

  @override
  String get todoReminderSection => 'Reminder';

  @override
  String get todoReminderEnable => 'Enable reminder';

  @override
  String get todoReminderModeDaily => 'Daily';

  @override
  String get todoReminderModeWeekly => 'Weekly';

  @override
  String get todoReminderModeInterval => 'Interval';

  @override
  String get todoReminderTimeLabel => 'Reminder time';

  @override
  String get todoReminderWeekdaysLabel => 'Days';

  @override
  String get todoIntervalEvery => 'Every';

  @override
  String get todoIntervalUnitMinutes => 'minutes';

  @override
  String get todoIntervalUnitHours => 'hours';

  @override
  String get todoActiveWindowLabel => 'Active hours';

  @override
  String get todoActiveWindowHint => 'Only remind within this window';

  @override
  String get todoReminderAtDue => 'Remind at due time';

  @override
  String get todoReminderPermissionOff =>
      'Notifications are disabled. Reminders may not appear.';

  @override
  String get todoDecrease => 'Decrease';

  @override
  String get todoIncrease => 'Increase';

  @override
  String get todoValidationTitleRequired => 'Enter a title';

  @override
  String get todoValidationOnceTime => 'Choose a date and time';

  @override
  String get todoDeleteItemTitle => 'Delete todo?';

  @override
  String get todoDeleteItemMessage =>
      'Its completion history and reminders will be removed too.';

  @override
  String get todoDeleteGoalTitle => 'Delete goal?';

  @override
  String get todoDeleteGoalMessage =>
      'Its follow-up cards will be deleted as well. This cannot be undone.';

  @override
  String get todoDeleteFollowUpTitle => 'Delete this follow-up?';

  @override
  String get todoDeleteFollowUpMessage => 'This cannot be undone.';

  @override
  String get todoOverdueSection => 'Overdue';

  @override
  String get todoCompletedSection => 'Completed';

  @override
  String get todoHistoryReadOnly => 'History is read-only';

  @override
  String get todoThisWeek => 'This week';

  @override
  String get todoNoReminder => 'No reminder';

  @override
  String todoReminderSummaryDaily(Object time) {
    return 'Daily at $time';
  }

  @override
  String todoReminderSummaryWeekly(Object weekdays, Object time) {
    return 'Every $weekdays at $time';
  }

  @override
  String todoReminderSummaryIntervalMinutes(
      Object minutes, Object start, Object end) {
    return 'Every $minutes min · $start–$end';
  }

  @override
  String todoReminderSummaryIntervalHours(
      Object hours, Object start, Object end) {
    return 'Every $hours h · $start–$end';
  }

  @override
  String get todoGoalStatusActive => 'In progress';

  @override
  String get todoGoalStatusAchieved => 'Achieved';

  @override
  String get todoGoalStatusArchived => 'Archived';

  @override
  String get todoGoalTarget => 'Target date';

  @override
  String get todoGoalTargetNone => 'No target date';

  @override
  String get todoGoalMarkAchieved => 'Mark achieved';

  @override
  String get todoGoalReopen => 'Reopen';

  @override
  String get todoGoalArchive => 'Archive';

  @override
  String get todoGoalRestore => 'Restore';

  @override
  String get todoGoalLogProgress => 'Log progress';

  @override
  String get todoGoalDetailTitle => 'Goal details';

  @override
  String get todoGoalFollowUpHint => 'Write down where this goal stands…';

  @override
  String get todoGoalFollowUpSaved => 'Progress saved';

  @override
  String get todoGoalFollowUpEmpty =>
      'No follow-up cards yet. Log the first step.';

  @override
  String todoGoalFollowUpsCount(Object count) {
    return '$count updates';
  }

  @override
  String get todoFollowUpSection => 'Follow-ups';

  @override
  String get todoReminderNotificationBody =>
      'Open C.O.L.O.R. to check off this todo';

  @override
  String get goalReminderNotificationBody =>
      'Take a moment to log progress on your goal';

  @override
  String get todoNotificationComplete => 'Complete';

  @override
  String get todoNotificationSnooze => 'Snooze 10 min';

  @override
  String get todoCalendarPrevMonth => 'Previous month';

  @override
  String get todoCalendarNextMonth => 'Next month';

  @override
  String get todoCalendarBackToToday => 'Back to today';

  @override
  String todoItemDoneToast(Object title) {
    return 'Done: $title';
  }

  @override
  String get todoOpenGoalFailed => 'Could not open that goal';

  @override
  String get todoOpenItemFailed => 'This todo no longer exists';

  @override
  String get todoDescriptionLabel => 'Description';

  @override
  String get todoLongTermLabel => 'Long-term';

  @override
  String get todoLongTermHint =>
      'Long-term repeats each cycle; off appears only once';

  @override
  String get todoDateLabel => 'Date';

  @override
  String get todoStartDateLabel => 'Start date';

  @override
  String get todoFutureNoComplete => 'Future — can\'t complete early';

  @override
  String get todoListAddForDay => 'Add a todo for this day';

  @override
  String get todoListAddForWeek => 'Add a todo for this week';

  @override
  String todoWeeklyEveryLabel(Object weekday) {
    return 'Every $weekday';
  }

  @override
  String get todoCalendarPickTitle => 'Jump to year & month';

  @override
  String get todoCalendarYearView => 'Year view';

  @override
  String get todoCalendarPrevYear => 'Previous year';

  @override
  String get todoCalendarNextYear => 'Next year';

  @override
  String get todoCalendarBackToMonth => 'Back to month view';

  @override
  String hourlyCheckInNextDayTime(Object time) {
    return 'Next day $time';
  }

  @override
  String get sidePanelMenuTooltip => 'Mở menu';

  @override
  String get moodDiary => 'Nhật ký cảm xúc';

  @override
  String get sidePanelAddTag => 'Thêm thẻ';

  @override
  String get tagListEmpty => 'Chưa có thẻ nào';

  @override
  String get tagRenameTitle => 'Đổi tên thẻ';

  @override
  String get tagRenameHint => 'Nhập tên thẻ mới';

  @override
  String tagRenameFailed(String error) {
    return 'Đổi tên thất bại: $error';
  }

  @override
  String tagDeleteTitle(String tag) {
    return 'Xóa thẻ $tag';
  }

  @override
  String get tagDeleteMessage =>
      'Gỡ thẻ này khỏi mọi thẻ ghi chú; bản thân thẻ ghi chú vẫn còn.';

  @override
  String get moodAdd => 'Thêm cảm xúc';

  @override
  String get moodPickerTitle => 'Bây giờ bạn thấy thế nào?';

  @override
  String get moodCustomTitle => 'Cảm xúc tùy chỉnh';

  @override
  String get moodCustomNameHint => 'Đặt tên cho cảm xúc này';

  @override
  String get moodCustomNameRequired => 'Hãy đặt tên cảm xúc trước';

  @override
  String get moodCustomExisting => 'Cảm xúc tùy chỉnh của tôi';

  @override
  String get moodCustomEmpty => 'Chưa có cảm xúc tùy chỉnh';

  @override
  String moodCustomDeleteTitle(String name) {
    return 'Xóa cảm xúc tùy chỉnh $name';
  }

  @override
  String get moodCustomDeleteMessage =>
      'Cảm xúc đã ghi trước đó không bị ảnh hưởng.';

  @override
  String get moodCustomEmojiLabel => 'Chọn một emoji';

  @override
  String get moodCustomCategoryLabel => 'Thuộc nhóm nào?';

  @override
  String get moodContentHint => 'Viết gì đó (không bắt buộc)';

  @override
  String get moodSubmit => 'Lưu';

  @override
  String get moodEditTitle => 'Sửa cảm xúc';

  @override
  String get moodDayEmptyHint =>
      'Chưa có ghi chép nào. Nhấn «Thêm cảm xúc» bên dưới.';

  @override
  String moodMonthSummary(int days, String mood) {
    return 'Tháng này ghi $days ngày · Xuất hiện nhiều nhất: $mood';
  }

  @override
  String get moodMonthSummaryNoMood => 'Tháng này chưa có ghi chép';

  @override
  String get moodDeleteTitle => 'Xóa ghi chép cảm xúc này?';

  @override
  String moodDayHeader(int month, int day, String weekday) {
    return '$weekday, $day/$month';
  }

  @override
  String get moodCategoryHappy => 'Vui';

  @override
  String get moodCategoryCalm => 'Bình yên';

  @override
  String get moodCategorySad => 'Buồn';

  @override
  String get moodCategoryAngry => 'Tức giận';

  @override
  String get moodCategoryFear => 'Sợ hãi';

  @override
  String get moodCategoryTired => 'Mệt mỏi';

  @override
  String get moodDefaultHappy => 'Vui vẻ,Hào hứng,Hài lòng,Xúc động';

  @override
  String get moodDefaultCalm => 'Bình yên,Thư giãn,An tâm,Mong đợi';

  @override
  String get moodDefaultSad => 'Buồn,Buồn bã,Tủi thân,Cô đơn';

  @override
  String get moodDefaultAngry => 'Tức giận,Bực bội,Không hài lòng,Ghen tị';

  @override
  String get moodDefaultFear => 'Sợ hãi,Lo lắng,Hồi hộp,Bất an';

  @override
  String get moodDefaultTired => 'Mệt mỏi,Buồn ngủ,Chán nản,Thẫn thờ';

  @override
  String get sidePanelAllCards => 'Thẻ';

  @override
  String get sidePanelFriend => 'Bạn của bạn';

  @override
  String get timelineSearchHint => 'Tìm thẻ…';

  @override
  String get timelineEmptyFilter => 'Không có thẻ phù hợp';

  @override
  String get calendarNoRecords => 'Không có bản ghi trong ngày này';

  @override
  String get calendarClearDate => 'Xóa bộ lọc ngày';

  @override
  String get widgetEditorTitle => 'Thẻ màn hình chính';

  @override
  String get widgetTypeNote => 'Ghi chú';

  @override
  String get widgetTypeTodo => 'Danh sách việc cần làm';

  @override
  String get widgetTypeGoal => 'Tiến độ mục tiêu';

  @override
  String get widgetTapToEdit => 'Chạm để chỉnh sửa';

  @override
  String get widgetEmptyTodo => 'Hôm nay không có việc cần làm';

  @override
  String get widgetEmptyGoal => 'Chưa chọn mục tiêu';

  @override
  String get widgetProgressLabel => 'Tiến độ';

  @override
  String get widgetNoteHint => 'Viết gì đó…';

  @override
  String get widgetNoteSavedHint =>
      'Được lưu thành thẻ trong dòng thời gian của bạn';

  @override
  String get widgetSaveAndNew => 'Viết thẻ khác';

  @override
  String get widgetClearContent => 'Xóa nội dung';

  @override
  String get widgetClearContentConfirm =>
      'Thẻ được liên kết sẽ bị làm trống. Xóa nội dung?';

  @override
  String get widgetGoalSelectTitle => 'Chọn mục tiêu';

  @override
  String get widgetNoActiveGoals => 'Không có mục tiêu đang hoạt động';

  @override
  String get widgetTodoReadOnlyHint =>
      'Chỉ hiển thị việc cần làm hôm nay. Chạm vào một mục để mở trong ứng dụng.';

  @override
  String get widgetGoalReadOnlyHint =>
      'Hiển thị tiến độ của mục tiêu đã chọn. Chạm vào mục tiêu để mở chi tiết.';

  @override
  String get widgetSavedToast => 'Đã lưu';

  @override
  String get widgetSaveEmptyNote => 'Hãy viết nội dung trước';

  @override
  String widgetGoalProgressText(Object count, Object target) {
    return '$count theo dõi · mục tiêu $target';
  }

  @override
  String widgetGoalProgressNoTarget(Object count) {
    return '$count theo dõi';
  }

  @override
  String widgetEditorLoadFailed(Object error) {
    return 'Không thể lưu: $error';
  }

  @override
  String get widgetNoteCardMissing =>
      'Thẻ được liên kết không còn tồn tại. Hãy viết nội dung để lưu thẻ mới.';

  @override
  String get featureNotAvailableYet => 'Chưa khả dụng';

  @override
  String get checkForUpdates => 'Kiểm tra cập nhật';

  @override
  String get checkForUpdatesDesc => 'Kiểm tra phiên bản mới hơn';

  @override
  String get quickNoteTimeNow => 'Bây giờ';

  @override
  String get quickNoteAiOrganize => 'Sắp xếp bằng AI';

  @override
  String get quickNoteEnrichTemplate => 'Làm giàu mẫu bằng AI';

  @override
  String get quickNoteTemplate => 'Mẫu thẻ';

  @override
  String get quickNoteTemplateAiOnlyHint => 'Cần bật làm giàu mẫu bằng AI';

  @override
  String get goalProgressTitle => 'Tiến độ mục tiêu';

  @override
  String goalProgressLabel(int percent) {
    return '$percent%';
  }

  @override
  String get goalProgressAuto => 'Tự động';

  @override
  String get goalProgressEdit => 'Điều chỉnh tiến độ';

  @override
  String get goalProgressReset => 'Dùng tự động';

  @override
  String get goalMilestonesTitle => 'Cột mốc';

  @override
  String get goalMilestoneAdd => 'Thêm cột mốc';

  @override
  String get goalMilestoneEmpty =>
      'Chưa có cột mốc. Chia mục tiêu thành các bước nhỏ.';

  @override
  String get goalMilestoneHint => 'Tên cột mốc';

  @override
  String get todoArchive => 'Lưu trữ';

  @override
  String get todoUnarchive => 'Bỏ lưu trữ';

  @override
  String get todoArchiveView => 'Đã lưu trữ';

  @override
  String get todoArchiveEmpty => 'Chưa có mục nào được lưu trữ.';

  @override
  String get todoSearchHint => 'Tìm việc cần làm…';

  @override
  String get todoFilterAll => 'Tất cả';

  @override
  String get todoFilterPending => 'Chưa xong';

  @override
  String get todoFilterDone => 'Đã xong';

  @override
  String get todoSearchEmpty => 'Không có việc phù hợp';

  @override
  String get moodSearchHint => 'Tìm tâm trạng hoặc ghi chú…';

  @override
  String get moodSearchEmpty => 'Không có bản ghi phù hợp';

  @override
  String get moodTrendTitle => 'Xu hướng tâm trạng';

  @override
  String get moodTrendMonth => '30 ngày qua';

  @override
  String get moodTrendYear => '12 tháng qua';

  @override
  String get moodDistributionTitle => 'Phân bố tâm trạng';

  @override
  String moodTrendTotal(int count) {
    return '$count bản ghi';
  }

  @override
  String get moodTrendEmpty => 'Không có bản ghi trong khoảng này';

  @override
  String get summaryManualGenerate => 'Tạo tóm tắt';

  @override
  String get summaryManualToday => 'Tóm tắt hôm nay';

  @override
  String get summaryManualWeek => 'Tóm tắt tuần này';

  @override
  String get summaryManualCustom => 'Khoảng tùy chỉnh';

  @override
  String get summaryManualPickStart => 'Chọn ngày bắt đầu';

  @override
  String get summaryManualPickEnd => 'Chọn ngày kết thúc';

  @override
  String get summaryManualDone => 'Đã tạo tóm tắt';

  @override
  String get personaChatCopy => 'Sao chép';

  @override
  String get personaChatQuote => 'Trích dẫn';

  @override
  String get personaChatCopied => 'Đã sao chép';

  @override
  String get personaChatSearch => 'Tìm trong trò chuyện';

  @override
  String get personaChatSearchHint => 'Tìm tin nhắn…';

  @override
  String get personaChatSearchEmpty => 'Không có tin nhắn phù hợp';

  @override
  String personaChatSearchCount(int count) {
    return '$count kết quả';
  }

  @override
  String get personaChatMenu => 'Thêm';

  @override
  String get personaChatCharacterSettings => 'Cài đặt nhân vật';

  @override
  String get personaChatManageCharacters => 'Quản lý nhân vật';

  @override
  String get personaChatSendImage => 'Gửi ảnh';

  @override
  String get personaChatImageFailed => 'Không gửi được ảnh';

  @override
  String get skillFilesTitle => 'Tệp kỹ năng';

  @override
  String get skillFilesSubtitle =>
      'SKILL.md và tài liệu tham khảo đã nhập. Xóa hoặc thêm tệp.';

  @override
  String get skillFilesEmpty => 'Chưa có tệp kỹ năng. Thêm gói .md hoặc .zip.';

  @override
  String get skillFilesAdd => 'Thêm tệp';

  @override
  String skillFileDeleteConfirm(String name) {
    return 'Xóa \"$name\" khỏi không gian nhân vật?';
  }

  @override
  String skillFilesImportFailed(String error) {
    return 'Thao tác thất bại: $error';
  }

  @override
  String get skillFilesAdded => 'Đã thêm tệp';

  @override
  String get skillFileDeleted => 'Đã xóa tệp';

  @override
  String get skinFollowSystemName => 'Theo hệ thống';

  @override
  String get welcomeEmptySubtitle =>
      'Viết ghi chú đầu tiên hoặc cài đặt AI để sắp xếp giúp bạn.';

  @override
  String get welcomeUseLocal => 'Dùng cục bộ';

  @override
  String get welcomeSetupAi => 'Cài đặt AI';

  @override
  String get welcomeFirstRecord => 'Viết ghi chú đầu tiên';

  @override
  String get exportDataTitle => 'Xuất dữ liệu';

  @override
  String get exportDataSubtitle =>
      'Xuất Markdown dễ đọc, hình ảnh và CSV việc cần làm / cảm xúc';

  @override
  String get exportRangeWeek => '7 ngày qua';

  @override
  String get exportRangeMonth => '30 ngày qua';

  @override
  String get exportRangeCustom => 'Khoảng tùy chỉnh';

  @override
  String get exportPickStart => 'Chọn ngày bắt đầu';

  @override
  String get exportPickEnd => 'Chọn ngày kết thúc';

  @override
  String get exportDone => 'Xuất hoàn tất';

  @override
  String exportFailed(String error) {
    return 'Xuất thất bại: $error';
  }

  @override
  String get friendsTabChats => 'Chats';

  @override
  String get friendsTabContacts => 'Contacts';

  @override
  String get friendsSearchHint => 'Search friends or messages';

  @override
  String get friendsPinChat => 'Pin chat';

  @override
  String get friendsUnpinChat => 'Unpin chat';

  @override
  String get friendsMuteChat => 'Mute notifications';

  @override
  String get friendsUnmuteChat => 'Unmute notifications';

  @override
  String get friendsClearChat => 'Clear chat history';

  @override
  String get friendsClearChatConfirmTitle => 'Clear chat history?';

  @override
  String get friendsClearChatConfirmBody =>
      'Remove all messages with this friend? This cannot be undone.';

  @override
  String get friendsChatCleared => 'Chat history cleared';

  @override
  String get friendsNoMessagesYet => 'Tap to start chatting';

  @override
  String get friendsImageMessagePreview => '[Image]';

  @override
  String get friendsDisabledSection => 'Disabled';

  @override
  String get friendsPrimaryBadge => 'Primary';
}
