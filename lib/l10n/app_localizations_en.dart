// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get chatThinkingMessage => 'Thinking…';

  @override
  String get preparingSelectedPhotos => 'Preparing photos…';

  @override
  String get selectedPhotosPreparationFailed =>
      'Could not prepare photos. Retry or remove the marked photos.';

  @override
  String get timesLabel => 'Times';

  @override
  String modelSetAsDefault(Object modelId) {
    return 'Set $modelId as default model';
  }

  @override
  String get retry => 'Retry';

  @override
  String get unknownModel => 'Unknown model';

  @override
  String get notSet => 'Not set';

  @override
  String get confirmClear => 'Confirm clear';

  @override
  String get confirmClearTokenMessage =>
      'Clear current user? You will need to enter user ID again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get tokenCleared => 'User cleared';

  @override
  String clearTokenFailed(Object error) {
    return 'Failed to clear user: $error';
  }

  @override
  String get selectDateRangeOptional => 'Select date range (optional):';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String get select => 'Select';

  @override
  String get processLimitOptional => 'Process limit (optional)';

  @override
  String get leaveEmptyForAll => 'Leave empty to process all';

  @override
  String get startProcessing => 'Start processing';

  @override
  String get userIdNotFound => 'User ID not found';

  @override
  String createTaskFailed(Object error) {
    return 'Failed to create task: $error';
  }

  @override
  String get reprocessCards => 'Reprocess cards';

  @override
  String get reprocessCardsTaskCreated =>
      'Reprocess request queued in Super Agent';

  @override
  String get reprocessCardsDownstreamMode => 'Scope';

  @override
  String get reprocessCardsCardOnly => 'Cards only';

  @override
  String get reprocessCardsCardOnlyDesc =>
      'Ask Super Agent to review and regenerate the selected timeline cards.';

  @override
  String get reprocessCardsRerunDownstream => 'Cards and related follow-ups';

  @override
  String get reprocessCardsRerunDownstreamDesc =>
      'Ask Super Agent to also consider related PKM and insight updates when needed.';

  @override
  String get reanalyzeMediaAssets => 'Re-read media attachments';

  @override
  String get reanalyzeMediaAssetsDesc =>
      'Ask Super Agent to inspect attached media again when regenerating cards.';

  @override
  String get regenerateComments => 'Regenerate comments';

  @override
  String get regenerateCommentsTaskCreated =>
      'Regenerate comments task created, running in background';

  @override
  String get rebuildSearchIndex => 'Rebuild search index';

  @override
  String get rebuildSearchIndexSuccess => 'Search index rebuilt successfully';

  @override
  String get rebuildSearchIndexFailed => 'Failed to rebuild search index';

  @override
  String get clearData => 'Clear data';

  @override
  String get confirmClearDataMessage => 'Clear data?';

  @override
  String get confirmClearDataDeletesWorkspaceMessage =>
      'All local workspace data for the current user will be deleted, including cards, media, knowledge files, insights, memory, chat history, and system state.\n\nThis action cannot be undone!';

  @override
  String get clearFailedAgentContexts => 'Clear failed conversation context';

  @override
  String get confirmClearFailedAgentContextsMessage =>
      'Clear the saved conversation context for Insight and Schedule agents? This is useful after changing models when previous agent messages are no longer compatible. Facts, cards, knowledge, memories, and model settings will not be deleted.';

  @override
  String failedAgentContextsCleared(Object count) {
    return 'Cleared $count saved conversation context(s)';
  }

  @override
  String clearFailedAgentContextsFailed(Object error) {
    return 'Failed to clear conversation context: $error';
  }

  @override
  String get cloneToTestUser => 'Clone to test user';

  @override
  String get confirmCloneToTestUserMessage =>
      'Copy the current workspace into a new local test user and switch to it. Agent runtime state is not copied. Your current user data will not be modified.';

  @override
  String get testUserIdLabel => 'Test user ID';

  @override
  String get testUserIdHelper => 'Use letters, numbers, hyphen, or underscore.';

  @override
  String get testUserIdInvalid =>
      'Use only letters, numbers, hyphen, or underscore.';

  @override
  String get overwriteExistingTestUser =>
      'Replace existing test user with the same ID';

  @override
  String testUserCloneSuccess(Object userId) {
    return 'Switched to test user $userId';
  }

  @override
  String testUserCloneFailed(Object error) {
    return 'Failed to clone test user: $error';
  }

  @override
  String get dataClearedSuccess => 'Data cleared successfully';

  @override
  String clearDataFailed(Object error) {
    return 'Failed to clear data: $error';
  }

  @override
  String get personalCenter => 'Personal center';

  @override
  String get personalSignature => 'Personal signature';

  @override
  String get personalSignaturePlaceholder => 'Tap to add a personal signature';

  @override
  String get personalSignatureHint => 'Write a short line about yourself';

  @override
  String get viewLogs => 'View logs';

  @override
  String get systemAuthorization => 'System authorization';

  @override
  String get aiCharacterConfig => 'AI character config';

  @override
  String get modelConfig => 'Model config';

  @override
  String get agentConfig => 'Agent config';

  @override
  String get experimentalLab => 'Labs';

  @override
  String get experimentalLabDescription =>
      'Experimental features that may change or move later.';

  @override
  String get modelUsageStats => 'Model usage stats';

  @override
  String get asyncTaskList => 'Async task list';

  @override
  String get clearLocalToken => 'Clear user';

  @override
  String get insightCardTemplates => 'Insight card templates';

  @override
  String get timelineCardTemplates => 'Timeline card templates';

  @override
  String get logViewer => 'Log viewer';

  @override
  String get autoRefresh => 'Auto refresh';

  @override
  String get lineCount => 'Line count: ';

  @override
  String get all => 'All';

  @override
  String get schedule => 'Schedule';

  @override
  String get appLockConfig => 'App lock config';

  @override
  String loadStatsFailed(Object error) {
    return 'Failed to load stats: $error';
  }

  @override
  String get overview => 'Overview';

  @override
  String get daily => 'Daily';

  @override
  String get modelStatsByAgent => 'By agent';

  @override
  String get detail => 'Detail';

  @override
  String get date => 'Date';

  @override
  String get agent => 'Agent';

  @override
  String get noData => 'No data';

  @override
  String get totalCalls => 'Total calls';

  @override
  String get calls => 'Calls';

  @override
  String callsCount(Object count) {
    return '$count calls';
  }

  @override
  String get selectDateRange => 'Select date range';

  @override
  String get totalTokens => 'Total tokens';

  @override
  String get cacheRate => 'Cache rate';

  @override
  String get promptTokens => 'Prompt tokens';

  @override
  String get completionTokens => 'Completion tokens';

  @override
  String get cachedTokens => 'Cached tokens';

  @override
  String get thoughtTokens => 'Thought tokens';

  @override
  String get prompt => 'Prompt';

  @override
  String get completion => 'Completion';

  @override
  String get cached => 'Cached';

  @override
  String get thought => 'Thought';

  @override
  String get model => 'Model';

  @override
  String get scene => 'Scene';

  @override
  String get sceneId => 'Scene ID';

  @override
  String get tokenUsage => 'Token usage';

  @override
  String get handler => 'Handler';

  @override
  String get modelBreakdown => 'Model breakdown';

  @override
  String get callDetails => 'Call details';

  @override
  String recordDetailsTitle(Object scene) {
    return 'Record details: $scene';
  }

  @override
  String saveLlmConfigFailed(Object error) {
    return 'Failed to save LLM config: $error';
  }

  @override
  String get webHtmlPreviewUnavailable =>
      'HTML preview is not available on web. Please view on mobile.';

  @override
  String saveUserInfoFailed(Object error) {
    return 'Failed to save user info: $error';
  }

  @override
  String get totalEstimatedCost => 'Total estimated cost';

  @override
  String get close => 'Close';

  @override
  String get totalTokenConsumption => 'Total token consumption';

  @override
  String get dataLoadFailedRetry => 'Data load failed, please retry later.';

  @override
  String get timelineLoadFailedRetry =>
      'Timeline load failed, please retry later.';

  @override
  String get newPerspective => 'New perspective';

  @override
  String get startPoint => 'Start';

  @override
  String get endPoint => 'End';

  @override
  String get originalInput => 'Original input';

  @override
  String get referenceContent => 'Reference content';

  @override
  String referenceWithTitle(Object title) {
    return 'Reference: $title';
  }

  @override
  String get actionCenterTitle => 'Pending actions';

  @override
  String get noPendingActions => 'No pending actions';

  @override
  String get clarificationNeeded => 'C.O.L.O.R. wants to confirm';

  @override
  String get clarificationTextHint => 'Type a short answer';

  @override
  String get clarificationTextRequired => 'Add a short answer first';

  @override
  String get clarificationAnswered => 'Answered';

  @override
  String clarificationAnswerPrefix(Object answer) {
    return 'Answer: $answer';
  }

  @override
  String get answerSaved => 'Answer saved';

  @override
  String get clarificationOtherAnswer => 'Manual input';

  @override
  String get clarificationNotSure => 'Not sure / prefer not to say';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get footprintMap => 'Footprint map';

  @override
  String get waypointPlaces => 'Waypoint places';

  @override
  String get unknownPlace => 'Unknown place';

  @override
  String get selectFromAlbum => 'Select from album';

  @override
  String get tellAiWhatHappened => 'Tell AI what happened...';

  @override
  String recordingWithDuration(Object duration) {
    return 'Recording: $duration';
  }

  @override
  String get playing => 'Playing...';

  @override
  String get sendLabel => 'Send';

  @override
  String attachedImagesMessage(Object count) {
    return 'Sent $count image(s)';
  }

  @override
  String get noTaskData => 'No task data';

  @override
  String createdAtDate(Object date) {
    return 'Created: $date';
  }

  @override
  String updatedAtDate(Object date) {
    return 'Updated: $date';
  }

  @override
  String durationLabel(Object duration) {
    return 'Duration: $duration';
  }

  @override
  String retryCount(Object count) {
    return 'Retry: $count';
  }

  @override
  String get loadDetailFailedRetry => 'Load detail failed, please retry later.';

  @override
  String get loadFailed => 'Load failed';

  @override
  String loadHistoryFailed(Object error) {
    return 'Failed to load history: $error';
  }

  @override
  String get reload => 'Reload';

  @override
  String get aiInsightDetail => 'Insight Detail';

  @override
  String relatedRecordsCount(Object count) {
    return 'Related records ($count)';
  }

  @override
  String get noRelatedRecords => 'No related records';

  @override
  String get useFingerprintToUnlock => 'Use fingerprint to unlock';

  @override
  String get locked => 'Locked';

  @override
  String get wrongPassword => 'Wrong password';

  @override
  String get enterPassword => 'Enter password';

  @override
  String get colorLocked => 'C.O.L.O.R. is locked';

  @override
  String get calendarShortSun => 'Sun';

  @override
  String get calendarShortMon => 'Mon';

  @override
  String get calendarShortTue => 'Tue';

  @override
  String get calendarShortWed => 'Wed';

  @override
  String get calendarShortThu => 'Thu';

  @override
  String get calendarShortFri => 'Fri';

  @override
  String get calendarShortSat => 'Sat';

  @override
  String noRecordsOnDate(Object date) {
    return 'No records on $date';
  }

  @override
  String get footprintPath => 'Footprint path';

  @override
  String get lifeCompositionTable => 'Life composition';

  @override
  String get emotionReframe => 'Emotion reframe';

  @override
  String get chronicleOfThings => 'Chronicle of things';

  @override
  String get goalProgress => 'Goal progress';

  @override
  String get trendChart => 'Trend chart';

  @override
  String get comparisonChart => 'Comparison chart';

  @override
  String get todayTimeFlow => 'Today\'s time flow';

  @override
  String get aiInputHint =>
      'Whether it\'s memories or the present, I\'m here...';

  @override
  String get refreshSuperAgentStateTooltip => 'Clear C.O.L.O.R. Agent context';

  @override
  String get refreshSuperAgentStateTitle =>
      'Clear C.O.L.O.R. Agent history context?';

  @override
  String get refreshSuperAgentStateMessage =>
      'The visible chat history will stay, but C.O.L.O.R. Agent\'s historical runtime context will be cleared and future replies will start from a fresh context. Persistent memory, knowledge base files, cards, and other saved data are not affected. Use this when C.O.L.O.R. Agent keeps behaving abnormally. Continue?';

  @override
  String get refreshSuperAgentStateActiveRunMessage =>
      'Wait until the current C.O.L.O.R. Agent message finishes before clearing context.';

  @override
  String get refreshSuperAgentStateSuccess =>
      'C.O.L.O.R. Agent context cleared';

  @override
  String refreshSuperAgentStateFailed(Object error) {
    return 'Failed to clear C.O.L.O.R. Agent context: $error';
  }

  @override
  String get nothingHere => 'Nothing here yet';

  @override
  String get nothingHereHint =>
      'Tap the button below to create your first card';

  @override
  String get activityDetail => 'Activity Detail';

  @override
  String get noAgentActivityYet => 'No agent activity yet';

  @override
  String get processingEllipsis => 'Processing...';

  @override
  String get agentBackgroundTitle => 'C.O.L.O.R. Agent';

  @override
  String get agentBackgroundPausedTitle => 'C.O.L.O.R. Agent paused';

  @override
  String get agentBackgroundNeedsAttentionTitle =>
      'C.O.L.O.R. Agent needs attention';

  @override
  String get agentBackgroundStageIdle => 'Idle';

  @override
  String get agentBackgroundStageProcessing => 'Processing';

  @override
  String get agentBackgroundStageQueued => 'Queued';

  @override
  String get agentBackgroundStageRetrying => 'Waiting to retry';

  @override
  String get agentBackgroundStagePaused => 'Paused';

  @override
  String get agentBackgroundStageCompleted => 'Completed';

  @override
  String get agentBackgroundStageNeedsAttention => 'Needs attention';

  @override
  String get agentBackgroundStageAnalyzingMedia => 'Analyzing media';

  @override
  String get agentBackgroundStageGeneratingCard => 'Generating card';

  @override
  String get agentBackgroundStageUpdatingKnowledge => 'Updating knowledge';

  @override
  String get agentBackgroundStagePreparingComment => 'Preparing comment';

  @override
  String get agentBackgroundStageRoutingFollowUps => 'Routing follow-ups';

  @override
  String agentBackgroundTaskSummary(
      Object running, Object pending, Object retrying) {
    return 'Running $running, Pending $pending, Retry $retrying';
  }

  @override
  String agentBackgroundTaskDetail(Object count) {
    return 'Processing $count queued task(s).';
  }

  @override
  String get agentBackgroundNoTasks => 'No background tasks.';

  @override
  String get agentBackgroundStarting => 'Processing is starting.';

  @override
  String get agentBackgroundCompletedDetail => 'All background tasks finished.';

  @override
  String get agentBackgroundFailedDetail => 'Processing stopped with an error.';

  @override
  String get agentBackgroundPausedDetail =>
      'Processing is paused and will continue later.';

  @override
  String get agentBackgroundQueuedDetail =>
      'Waiting for the next processing step.';

  @override
  String get agentBackgroundRetryingDetail =>
      'The current step will retry automatically.';

  @override
  String get agentBackgroundAnalyzeMediaDetail =>
      'Reading attachments and local context.';

  @override
  String get agentBackgroundGeneratingCardDetail =>
      'Turning the record into a timeline card.';

  @override
  String get agentBackgroundUpdatingKnowledgeDetail =>
      'Updating local knowledge and memory.';

  @override
  String get agentBackgroundPreparingCommentDetail =>
      'Preparing an assistant follow-up.';

  @override
  String get agentBackgroundRoutingFollowUpsDetail =>
      'Checking follow-up actions for this card.';

  @override
  String agentBackgroundPausedStatus(Object summary) {
    return 'Paused - $summary';
  }

  @override
  String agentBackgroundNeedsAttentionStatus(Object summary) {
    return 'Needs attention - $summary';
  }

  @override
  String get settings => 'Settings';

  @override
  String get languageSettings => 'Language';

  @override
  String get languageSettingsDesc => 'Change the app display language';

  @override
  String get noPendingActionsToast => 'No pending actions';

  @override
  String get knowledgeNewDiscovery => 'Knowledge new discovery';

  @override
  String discoveredNewInsightsCount(Object count) {
    return 'Discovered $count new insight(s)';
  }

  @override
  String updatedExistingInsightsCount(Object count) {
    return 'Updated $count existing insight(s)';
  }

  @override
  String get sectionNewInsights => 'New insights';

  @override
  String get sectionUpdatedInsights => 'Updated insights';

  @override
  String get unnamedInsight => 'Unnamed insight';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get copy => 'Copy';

  @override
  String get selectedLocation => 'Selected location';

  @override
  String get confirmLocationName => 'Confirm location name';

  @override
  String get confirmLocationNameHint =>
      'You can edit the name (coordinates stay the same)';

  @override
  String get nameLabel => 'Name';

  @override
  String get inputPlaceNameHint => 'Enter place name...';

  @override
  String currentCoordinates(Object lat, Object lng) {
    return 'Coordinates: $lat, $lng';
  }

  @override
  String get confirmLocation => 'Confirm location';

  @override
  String get welcomeToColor => 'Welcome to C.O.L.O.R.';

  @override
  String get createUserIdToStart => 'Create your profile';

  @override
  String get userIdLabel => 'Your Name / Nickname';

  @override
  String get userIdHint => 'Enter your name or nickname';

  @override
  String get pleaseEnterUserId => 'Please enter your name';

  @override
  String get userIdMaxLength => 'Name must not exceed 50 characters';

  @override
  String get startUsing => 'Continue';

  @override
  String get userIdTip => 'This will be used to personalize your experience.';

  @override
  String get setupModelConfigTitle => 'Set up an AI model';

  @override
  String get setupModelConfigSubtitle =>
      'C.O.L.O.R. needs a frontier AI model to organize records, analyze images, and generate insights. Choose one connection method.';

  @override
  String get setupModelConfigComplete => 'Complete & Go';

  @override
  String get aiService => 'C.O.L.O.R. Model Service';

  @override
  String get aiModelHubTitle => 'AI models and services';

  @override
  String get aiModelHubSubtitle =>
      'Choose C.O.L.O.R.\'s official service or bring your own provider. Advanced model routing stays available when you need it.';

  @override
  String get aiSetupCurrentStatusTitle => 'Current setup';

  @override
  String get aiSetupStatusNotConfiguredTitle => 'AI service is not configured';

  @override
  String get aiSetupStatusNotConfiguredDescription =>
      'Choose one connection method to enable AI organization for records, media, and insights.';

  @override
  String get aiSetupStatusColorTitle => 'Using C.O.L.O.R. official service';

  @override
  String get aiSetupStatusColorDescription =>
      'C.O.L.O.R. will use the official connection and API credentials managed by your C.O.L.O.R. account.';

  @override
  String get aiSetupStatusCustomTitle => 'Using custom provider settings';

  @override
  String get aiSetupStatusCustomDescription =>
      'C.O.L.O.R. will use your configured provider credentials and model role selections.';

  @override
  String get aiSetupChooseConnectionTitle => 'Choose a connection method';

  @override
  String get aiSetupChooseConnectionDescription =>
      'Start with the path that matches how you want C.O.L.O.R. to access AI models.';

  @override
  String get aiSetupOfficialRouteDescription =>
      'Sign in to C.O.L.O.R. to use the official AI service.';

  @override
  String get aiSetupCustomRouteDescription =>
      'Add your own provider and API key.';

  @override
  String get aiSetupCustomPageTitle => 'Custom AI service';

  @override
  String get aiSetupCustomPageSubtitle =>
      'Configure provider credentials first, then choose the model C.O.L.O.R. should use.';

  @override
  String get aiSetupProviderCredentialsTitle => 'Provider and API keys';

  @override
  String get aiSetupProviderCredentialsDescription =>
      'Add or edit OpenAI, Anthropic, DeepSeek, Gemini, OpenRouter, Ollama, or another compatible provider.';

  @override
  String get modelRolesTitle => 'Choose primary model';

  @override
  String get modelRolesDescription =>
      'Super Agent uses one model for text and image inputs. Advanced agent overrides stay available below.';

  @override
  String get textModelRoleTitle => 'Primary model';

  @override
  String get textModelRoleDescription =>
      'Used by Super Agent for text, images, cards, knowledge, insights, chat, comments, and memory.';

  @override
  String get modelConnectionsTitle => 'Model providers and API keys';

  @override
  String get modelConnectionsDescription =>
      'Connect C.O.L.O.R.\'s official service or add your own provider credentials.';

  @override
  String get relatedAiCapabilitiesTitle => 'Advanced and related capabilities';

  @override
  String get relatedAiCapabilitiesDescription =>
      'Fine-tune agent assignments, location provider, and speech transcription behavior.';

  @override
  String get aiSetupServiceCapabilitiesTitle => 'Service capabilities';

  @override
  String get aiSetupServiceCapabilitiesDescription =>
      'Choose the providers C.O.L.O.R. uses for adjacent AI-powered capabilities such as speech and reverse geocoding.';

  @override
  String get aiSetupAdvancedCustomizationTitle => 'Advanced model routing';

  @override
  String get aiSetupAdvancedCustomizationDescription =>
      'For power users who want individual agents to use different providers or model configs.';

  @override
  String get locationProviderSettings => 'Location provider';

  @override
  String get speechProviderSettings => 'Speech transcription';

  @override
  String get advancedAgentModelAssignments => 'Agent model assignments';

  @override
  String get openAdvancedAgentModelAssignments => 'Override individual agents';

  @override
  String get noConfiguredModelOptions =>
      'Add a provider or API key before choosing model roles.';

  @override
  String get modelSlotUpdated => 'Model role updated';

  @override
  String get aiServiceColorRouteTitle => 'Connect through C.O.L.O.R.';

  @override
  String get aiServiceLongDescription =>
      'C.O.L.O.R. uses a multi-agent system to organize life records, knowledge notes, and social context, discover deeper insights, and provide AI companionship with persistent memory. Your data is stored as plain-text Markdown, preserving data freedom and portability.';

  @override
  String get aiServiceCustomApiRouteTitle => 'I have an API key';

  @override
  String get aiServiceCustomModelDescription =>
      'Choose this first if you already have an API key from OpenAI, Anthropic, DeepSeek, Gemini, or another provider.';

  @override
  String get enableAiService => 'Connect with C.O.L.O.R.';

  @override
  String get aiServiceReadyToast => 'AI organization is on';

  @override
  String get aiServiceSettingsDescription =>
      'If you do not have an API key, use a C.O.L.O.R. account to connect to mainstream model services.';

  @override
  String get advancedModelConfiguration => 'Configure API key';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get clearAuth => 'Clear auth';

  @override
  String get authorizing => 'Authorizing...';

  @override
  String authFailed(Object error) {
    return 'Auth failed: $error';
  }

  @override
  String get authorized => 'Authorized';

  @override
  String authorizedAs(Object email) {
    return 'Authorized as $email';
  }

  @override
  String get authorizedSuccessfully => 'Authorized successfully';

  @override
  String get reAuthorize => 'Re-authorize';

  @override
  String get authorizeWithOpenAi => 'Authorize with OpenAI';

  @override
  String get authorizeWithGoogle => 'Authorize with Google';

  @override
  String get config => 'Config';

  @override
  String get calendar => 'Calendar';

  @override
  String get reminders => 'Reminders';

  @override
  String get writeToSystemFailed => 'Failed to write to system';

  @override
  String permissionRequired(Object name) {
    return '$name permission required';
  }

  @override
  String permissionRationale(Object name) {
    return 'Please allow the app to access your $name in Settings so we can create it for you.';
  }

  @override
  String get goToSettings => 'Go to Settings';

  @override
  String get unknownAction => 'Unknown action';

  @override
  String get discoveredCalendarEvent => 'Calendar event awaiting confirmation';

  @override
  String get discoveredReminder => 'Reminder awaiting confirmation';

  @override
  String get addToCalendar => 'Add to calendar';

  @override
  String get addToReminders => 'Add to reminders';

  @override
  String get systemActionPendingExplanation =>
      'Not added yet. Tap below to request permission and add it to your device.';

  @override
  String addedToSuccess(Object target) {
    return 'Successfully added to $target';
  }

  @override
  String get ignore => 'Ignore';

  @override
  String get confirmDelete => 'Confirm delete';

  @override
  String get confirmDeleteSessionMessage =>
      'Delete this conversation? This cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get deleteSuccess => 'Deleted successfully';

  @override
  String deleteFailed(Object error) {
    return 'Delete failed: $error';
  }

  @override
  String daysAgo(Object count) {
    return '$count days ago';
  }

  @override
  String get chatHistory => 'Chat history';

  @override
  String get enterFullScreenTooltip => 'Enter full screen';

  @override
  String get exitFullScreenTooltip => 'Exit full screen';

  @override
  String get noConversations => 'No conversations';

  @override
  String loadSessionListFailed(Object error) {
    return 'Failed to load session list: $error';
  }

  @override
  String yesterdayAt(Object time) {
    return 'Yesterday $time';
  }

  @override
  String get newChat => 'New chat';

  @override
  String messageCount(Object count) {
    return '$count messages';
  }

  @override
  String get organize => 'Organize';

  @override
  String get pkmCategoryProject => 'Project';

  @override
  String get pkmCategoryProjectSubtitle => 'Short-term · Goals · Deadlines';

  @override
  String get pkmCategoryArea => 'Area';

  @override
  String get pkmCategoryAreaSubtitle =>
      'Long-term · Responsibility · Standards';

  @override
  String get pkmCategoryResource => 'Resource';

  @override
  String get pkmCategoryResourceSubtitle => 'Interests · Inspiration · Reserve';

  @override
  String get pkmCategoryArchive => 'Archive';

  @override
  String get pkmCategoryArchiveSubtitle => 'Done · Dormant · Reference';

  @override
  String get recentChanges => 'Recent changes';

  @override
  String get noRecentChangesInThreeDays => 'No changes in the last 3 days';

  @override
  String get unpinned => 'Unpinned';

  @override
  String get pinnedStyle => 'Style pinned';

  @override
  String operationFailed(Object error) {
    return 'Operation failed: $error';
  }

  @override
  String get refreshingInsightData =>
      'Refreshing insight data, this may take a moment...';

  @override
  String refreshFailed(Object error) {
    return 'Refresh failed: $error';
  }

  @override
  String get sortUpdated => 'Sort order updated';

  @override
  String sortSaveFailed(Object error) {
    return 'Failed to save sort: $error';
  }

  @override
  String get insightCardDeleted => 'Insight card deleted';

  @override
  String deleteFailedShort(Object error) {
    return 'Delete failed: $error';
  }

  @override
  String get knowledgeInsight => 'Knowledge insight';

  @override
  String get completeSort => 'Complete sort';

  @override
  String get noKnowledgeInsight => 'No knowledge insight';

  @override
  String insightProcessingBacklogMessage(Object count) {
    return '$count background tasks are still processing.';
  }

  @override
  String get insightUnavailableMessage =>
      'This insight is still being generated or was updated. Refresh insights and try again later.';

  @override
  String get artifactOpen => 'Open';

  @override
  String get updating => 'Updating...';

  @override
  String get update => 'Update';

  @override
  String get enabled => 'Enabled';

  @override
  String get disabled => 'Disabled';

  @override
  String appLockCooldown(Object seconds) {
    return 'Too many attempts. Try again in ${seconds}s';
  }

  @override
  String get appLockOn => 'App lock enabled';

  @override
  String get appLockOff => 'App lock disabled';

  @override
  String get enableAppLockFirst => 'Please enable app lock first';

  @override
  String get enterFourDigitPassword => 'Enter 4-digit password';

  @override
  String get passwordSetAndLockOn => 'Password set and app lock enabled';

  @override
  String get appLockSettings => 'App lock settings';

  @override
  String get enableAppLock => 'Enable app lock';

  @override
  String get enableAppLockSubtitle =>
      'Password required when launching the app';

  @override
  String get enableBiometrics => 'Enable biometrics';

  @override
  String get biometricsSubtitle => 'Use Face ID or Touch ID to unlock';

  @override
  String get changePassword => 'Change password';

  @override
  String get setFourDigitPassword => 'Set 4-digit password';

  @override
  String get reenterPasswordToConfirm => 'Re-enter password to confirm';

  @override
  String get passwordMismatch => 'Passwords do not match. Please try again.';

  @override
  String confirmDeleteCharacter(Object name) {
    return 'Delete character \"$name\"? This cannot be undone.';
  }

  @override
  String get configureAiCharacter => 'Configure AI character';

  @override
  String get addCharacter => 'Add character';

  @override
  String get addCharacterSubtitle =>
      'Choose AI characters to join your insight team. They will analyze your life data from different angles.';

  @override
  String get noCharacters => 'No characters';

  @override
  String loadCharacterFailed(Object error) {
    return 'Failed to load characters: $error';
  }

  @override
  String get noTags => 'No tags';

  @override
  String get createSuccess => 'Created successfully';

  @override
  String get updateSuccess => 'Updated successfully';

  @override
  String saveFailed(Object error) {
    return 'Save failed: $error';
  }

  @override
  String get newCharacter => 'New character';

  @override
  String get editCharacter => 'Edit character';

  @override
  String get save => 'Save';

  @override
  String get characterName => 'Character name';

  @override
  String get characterNameHint => 'Give your character a name';

  @override
  String get pleaseEnterCharacterName => 'Please enter character name';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get tagsHint =>
      'e.g. wisdom, recognition, macro\nSeparate multiple tags with commas';

  @override
  String get characterPersonaLabel => 'Character persona';

  @override
  String get characterPersonaHint =>
      'Include persona, style guide, example dialogue, knowledge filters, etc.\nUse ## for section headers.';

  @override
  String get pleaseEnterCharacterPersona => 'Please enter character persona';

  @override
  String permissionRequestError(Object error) {
    return 'Permission request error: $error';
  }

  @override
  String get permissionRequiredTitle => 'Permission required';

  @override
  String get permissionPermanentlyDeniedMessage =>
      'You have permanently denied this permission or the system requires it. Please enable it in system settings.';

  @override
  String get getting => 'Getting...';

  @override
  String get unauthorized => 'Unauthorized';

  @override
  String get authorizedGoToSettings =>
      'Authorized. Go to system settings to change.';

  @override
  String get location => 'Location';

  @override
  String get locationPermissionReason =>
      'For recording places and location-related features';

  @override
  String get photos => 'Photos';

  @override
  String get photosPermissionReason =>
      'For selecting photos, saving generated images, etc.';

  @override
  String get camera => 'Camera';

  @override
  String get cameraPermissionReason => 'For taking photos and videos';

  @override
  String get microphone => 'Microphone';

  @override
  String get microphonePermissionReason =>
      'For voice recognition, recording, etc.';

  @override
  String get calendarPermissionReason =>
      'For recording schedule and reading calendar events';

  @override
  String get remindersPermissionReason =>
      'For recording and reading your reminders';

  @override
  String get fitnessAndMotion => 'Fitness & motion';

  @override
  String get fitnessPermissionReason => 'For recording health and motion data';

  @override
  String get notification => 'Notification';

  @override
  String get notificationPermissionReason =>
      'For sending schedule and important reminders';

  @override
  String get colorAgentNotificationPermissionTitle =>
      'Keep C.O.L.O.R. Agent running in the background';

  @override
  String get colorAgentNotificationPermissionMessage =>
      'C.O.L.O.R. Agent runs locally on your device. Notifications let C.O.L.O.R. show progress and keep processing after you leave the app or turn off the screen. If notifications are off, keep C.O.L.O.R. open in the foreground until the task finishes.';

  @override
  String get loadDetailFailedRetryShort =>
      'Load detail failed, please retry later.';

  @override
  String get total => 'Total';

  @override
  String get estimatedCost => 'Estimated cost';

  @override
  String get byAgent => 'By Agent';

  @override
  String get timeUpdated => 'Time updated';

  @override
  String updateFailed(Object error) {
    return 'Update failed: $error';
  }

  @override
  String get locationUpdated => 'Location updated';

  @override
  String get confirmDeleteCardMessage =>
      'Delete this card? This cannot be undone.';

  @override
  String get cardDetailNotFound => 'Card detail not found';

  @override
  String get saySomething => 'Say something...';

  @override
  String get relatedMemories => 'Related memories';

  @override
  String get viewMore => 'View more';

  @override
  String get relatedRecords => 'Related records';

  @override
  String get reply => 'Reply';

  @override
  String get replySent => 'Reply sent';

  @override
  String get insightTemplateGalleryTitle => 'Insight card templates';

  @override
  String get timelineTemplateGalleryTitle => 'Timeline card templates';

  @override
  String get categoryTextual => 'Textual';

  @override
  String get timelineFilterAll => 'ALL';

  @override
  String get insights => 'Insights';

  @override
  String get memoryTitle => 'Memory';

  @override
  String get longTermProfile => 'Long-term Profile';

  @override
  String get recentBuffer => 'Recent Buffer';

  @override
  String errorLoadingMemory(Object error) {
    return 'Error loading memory: $error';
  }

  @override
  String get agentConfiguration => 'Agent Configuration';

  @override
  String get resetToDefaults => 'Reset to Defaults';

  @override
  String get resetAllAgentConfigurationsTitle =>
      'Reset All Agent Configurations';

  @override
  String get resetAllAgentConfigurationsMessage =>
      'Are you sure you want to reset all agent configurations to their default values? This action cannot be undone.';

  @override
  String get resetButton => 'Reset';

  @override
  String loadDataFailed(Object error) {
    return 'Failed to load data: $error';
  }

  @override
  String saveConfigFailed(Object error) {
    return 'Failed to save config: $error';
  }

  @override
  String get selectLlmClient => 'Select LLM Client:';

  @override
  String get agentConfigurationsReset => 'Agent configurations reset';

  @override
  String resetFailed(Object error) {
    return 'Failed to reset: $error';
  }

  @override
  String get modelConfiguration => 'Model Configuration';

  @override
  String get resetAllConfigurationsTitle => 'Reset All Configurations';

  @override
  String get resetAllModelConfigurationsMessage =>
      'Are you sure you want to reset all model configurations to their default values? This action cannot be undone.';

  @override
  String get modelConfigurationsReset => 'Model configurations reset';

  @override
  String get cannotDeleteDefaultConfiguration =>
      'Cannot delete default configuration';

  @override
  String get cannotDeleteConfigurationTitle => 'Cannot Delete Configuration';

  @override
  String configUsedByAgentsMessage(Object agentList) {
    return 'This configuration is currently used by the following agents:\n\n$agentList\n\nPlease reassign these agents before deleting.';
  }

  @override
  String get ok => 'OK';

  @override
  String get deleteConfigurationTitle => 'Delete Configuration';

  @override
  String confirmDeleteConfigMessage(Object key) {
    return 'Are you sure you want to delete \"$key\"?';
  }

  @override
  String get defaultLabel => 'Default';

  @override
  String get setAsDefault => 'Set as default';

  @override
  String get invalidJsonInExtraField => 'Invalid JSON in Extra field';

  @override
  String get keyAlreadyExists => 'Key already exists';

  @override
  String get resetConfigurationTitle => 'Reset Configuration';

  @override
  String get resetConfigurationMessage =>
      'Reset this configuration to its initial default values? Current changes will be lost.';

  @override
  String get configurationResetPressSave =>
      'Configuration reset. Press Save to apply.';

  @override
  String get addConfiguration => 'Add Configuration';

  @override
  String get editConfiguration => 'Edit Configuration';

  @override
  String get duplicateConfiguration => 'Duplicate Configuration';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get keyIdLabel => 'Config ID';

  @override
  String get keyIdHelper => 'Name this setup, such as deepseek or work-gpt.';

  @override
  String get required => 'Required';

  @override
  String get clientLabel => 'Model provider';

  @override
  String get providerGroupOpenAi => 'OpenAI';

  @override
  String get providerGroupAnthropic => 'Anthropic';

  @override
  String get providerGroupGoogle => 'Google';

  @override
  String get providerGroupOthers => 'Popular';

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
  String get providerColor => 'C.O.L.O.R. proxy service';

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
  String get colorSignIn => 'Sign In';

  @override
  String get colorCreateAccount => 'Create Account';

  @override
  String get colorUsername => 'Username';

  @override
  String get colorPassword => 'Password';

  @override
  String get colorCreateAccountLink => 'Create account';

  @override
  String get colorSignInLink => 'Sign in instead';

  @override
  String get colorTopUp => 'Top up to start using C.O.L.O.R. AI';

  @override
  String get colorTopUpSuccess => 'Top up successful!';

  @override
  String get colorFillAllFields => 'Please fill in all fields';

  @override
  String get colorUsernameTooShort => 'Username must be at least 6 characters';

  @override
  String get colorAuthFailed => 'Authentication failed';

  @override
  String get colorPaymentFailed => 'Failed to create payment';

  @override
  String get colorLogout => 'Logout';

  @override
  String get colorTopUpButton => 'Top up';

  @override
  String get colorTopUpChooseAmount => 'Choose an amount';

  @override
  String colorTopUpEstimatedRecords(Object range) {
    return 'About $range records';
  }

  @override
  String get colorTopUpPlanStarter => 'Starter';

  @override
  String get colorTopUpPlanEveryday => 'Everyday';

  @override
  String get colorTopUpPlanHighVolume => 'High volume';

  @override
  String get colorTopUpPlanCustom => 'Custom credits';

  @override
  String get colorTopUpPlanStarterSubtitle => 'Good for trying C.O.L.O.R. AI';

  @override
  String get colorTopUpPlanEverydaySubtitle => 'Good for regular organizing';

  @override
  String get colorTopUpPlanHighVolumeSubtitle => 'Good for larger batches';

  @override
  String get colorTopUpPlanCustomSubtitle => 'Enter USD 1-10,000';

  @override
  String get colorTopUpCustomEstimate =>
      'Estimate is based on the amount entered';

  @override
  String get colorCustomAmount => 'Custom Amount';

  @override
  String get colorViewHistory => 'Usage History';

  @override
  String colorBalanceLabel(Object amount) {
    return 'Balance: $amount';
  }

  @override
  String get colorConfirmPassword => 'Confirm Password';

  @override
  String get colorPasswordMismatch => 'Passwords do not match';

  @override
  String colorPayAmount(Object amount) {
    return 'Top up $amount';
  }

  @override
  String get modelIdLabel => 'Model';

  @override
  String get modelIdHelper => 'e.g. gemini-3.1-pro-preview, gpt-4o';

  @override
  String get fetchingModels => 'Fetching models...';

  @override
  String get fetchModelsButton => 'Fetch Models';

  @override
  String get enterApiKeyFirst => 'Enter API Key first to fetch models';

  @override
  String get apiKeyLabel => 'API Key';

  @override
  String get baseUrlLabel => 'API endpoint';

  @override
  String get advancedSettings => 'Advanced Settings';

  @override
  String get testConnectionSuccess => 'Connection Successful';

  @override
  String get testConnectionFailed => 'Connection Failed';

  @override
  String get testTypeText => 'Text';

  @override
  String get testTypeVision => 'Vision';

  @override
  String get testButton => 'Test';

  @override
  String get testing => 'Testing...';

  @override
  String get proxyUrlOptional => 'Proxy URL (Optional)';

  @override
  String get proxyUrlHelper => 'e.g. http://127.0.0.1:7890';

  @override
  String get temperatureLabel => 'Temperature';

  @override
  String get topPLabel => 'Top P';

  @override
  String get maxTokensLabel => 'Max Tokens';

  @override
  String get extraParamsJson => 'Extra Params (JSON)';

  @override
  String get invalidJson => 'Invalid JSON';

  @override
  String get warning => 'Incomplete Setup';

  @override
  String get invalidConfigurationWarning =>
      'The configuration is not complete yet (e.g., API Key or Model ID is missing). You can still save and configure it later. Continue?';

  @override
  String invalidModelConfigDetailed(Object agentId, Object configKey) {
    return 'AI Agent \"$agentId\" needs a valid model configuration (key: \"$configKey\") to operate. Please check the model settings.';
  }

  @override
  String get invalidModelConfigPlain =>
      'You can keep recording without AI. Turn AI on when you want it to organize and summarize what you save.';

  @override
  String get keepRecording => 'Keep recording';

  @override
  String get turnOnAi => 'Turn on AI';

  @override
  String get discardChangesTitle => 'Leave this page?';

  @override
  String get discardChangesMessage =>
      'If you made any changes, please save them before leaving.';

  @override
  String get discardButton => 'Discard';

  @override
  String get chooseLanguage => 'Choose Language';

  @override
  String get chooseAvatar => 'Choose Avatar';

  @override
  String get configureNow => 'Configure Now';

  @override
  String get modelNotConfiguredBanner =>
      'AI model not configured yet. Set it up to unlock all features.';

  @override
  String get modelNotConfiguredSubmitHint =>
      'Please configure an AI model before publishing';

  @override
  String get processingStatus => 'Processing';

  @override
  String get waitingForNetworkStatus => 'Waiting for network';

  @override
  String get failedStatus => 'Failed';

  @override
  String get failureReason => 'Failure Reason';

  @override
  String get unknownError => 'Unknown error occurred';

  @override
  String get enableFitness => 'Enable Fitness';

  @override
  String get fitnessBannerMessage =>
      'Allow fitness access to track your health and activity data.';

  @override
  String get fitnessDismissTitle => 'Skip Fitness Access?';

  @override
  String get fitnessDismissMessage =>
      'Without fitness permission, the app won\'t be able to automatically collect your health data for insights and auto-recording.';

  @override
  String get skipAnyway => 'Skip Anyway';

  @override
  String get proModelHint =>
      'This model requires a ChatGPT Pro/Plus subscription.';

  @override
  String get searchKnowledgeBase => 'Search knowledge base...';

  @override
  String get searchKnowledgeHint =>
      'Enter keyword to search file names or content';

  @override
  String noSearchResults(Object query) {
    return 'No results found for \"$query\"';
  }

  @override
  String get onlyMarkdownPreview => 'Only Markdown preview supported';

  @override
  String get backupAndRestore => 'Backup & Restore';

  @override
  String get createBackup => 'Create Backup';

  @override
  String get restoreBackup => 'Restore Backup';

  @override
  String get backupDescription =>
      'Pack all your data (cards, knowledge base, insights, settings) into a .color file. Save it to iCloud Drive, Google Drive, or any location via the share sheet.';

  @override
  String get restoreDescription =>
      'Select a .color backup file to restore all data. This will overwrite current data.';

  @override
  String get selectBackupFile => 'Select Backup File';

  @override
  String get estimatedSize => 'Estimated size';

  @override
  String get backupComplete => 'Backup created';

  @override
  String backupFailed(Object error) {
    return 'Backup failed: $error';
  }

  @override
  String get confirmRestore => 'Confirm Restore';

  @override
  String get confirmRestoreMessage =>
      'Restoring will overwrite all current data including cards, knowledge base, insights, and settings. This cannot be undone. Continue?';

  @override
  String get restoreComplete => 'Restore complete';

  @override
  String get restoreAppliedHint => 'Data restored and reloaded.';

  @override
  String get restoreRestartHint =>
      'Data has been restored. Please restart the app for all changes to take effect.';

  @override
  String restoreFailed(Object error) {
    return 'Restore failed: $error';
  }

  @override
  String get invalidBackupFile =>
      'Invalid backup file. Please select a .color file.';

  @override
  String get automaticBackup => 'Automatic Backup';

  @override
  String get autoBackupDescription =>
      'When enabled, C.O.L.O.R. creates at most one local snapshot per day after startup or when returning to the foreground.';

  @override
  String get backupSensitiveSettingsHint =>
      'API keys, sign-in tokens and app lock are not included by default.';

  @override
  String get backupIncludeAiConfigTitle =>
      'Include AI configuration in backups';

  @override
  String get backupIncludeAiConfigSubtitle =>
      'When on, model settings and API keys are written to the backup in plain text and restored with it. Keep backups somewhere you trust.';

  @override
  String get backupLocation => 'Location';

  @override
  String get backupLocationDetails => 'Location details';

  @override
  String get backupLocationSummary => 'Shown in app';

  @override
  String get backupLocationFullPath => 'Full path';

  @override
  String get backupLocationUri => 'Folder access URI';

  @override
  String get copyBackupLocationPath => 'Copy path';

  @override
  String get backupLocationCopied => 'Backup location copied';

  @override
  String androidBackupLocationSelected(Object folderName) {
    return 'Selected folder: $folderName';
  }

  @override
  String get iosICloudBackupLocation => 'iCloud Drive > C.O.L.O.R. > Backups';

  @override
  String get iosAppDocumentsBackupLocation =>
      'Files > On My iPhone > C.O.L.O.R. > Backups';

  @override
  String get autoBackupStatus => 'Status';

  @override
  String get noAutoBackupYet => 'No automatic backup yet';

  @override
  String lastBackupAt(Object time) {
    return 'Last backup: $time';
  }

  @override
  String get autoBackupRetention => 'Retention';

  @override
  String autoBackupRetentionDays(Object days) {
    return '$days days';
  }

  @override
  String get autoBackupRetentionForever => 'Keep forever';

  @override
  String get autoBackupMaxSize => 'Storage cap';

  @override
  String autoBackupRetentionLimitHint(Object size) {
    return 'Automatic cleanup keeps automatic snapshots under $size. Safety snapshots and manual exports are kept separately.';
  }

  @override
  String get createSnapshotNow => 'Back up now';

  @override
  String get backupLocationMenu => 'Change location';

  @override
  String get defaultBackupLocation => 'Default backup folder';

  @override
  String get defaultBackupLocationAndroidDesc =>
      'Use C.O.L.O.R.\'s app-specific external files folder. No storage permission needed.';

  @override
  String get chooseBackupLocation => 'Choose backup folder';

  @override
  String get chooseBackupLocationAndroidDesc =>
      'Pick a folder with Android\'s system picker and grant C.O.L.O.R. persistent access.';

  @override
  String get storedBackups => 'Stored Backups';

  @override
  String get noStoredBackups =>
      'Automatic backups will appear here after the first snapshot.';

  @override
  String get backupTypeAutoSnapshot => 'Automatic snapshot';

  @override
  String get backupTypeSafetySnapshot => 'Safety snapshot';

  @override
  String get backupTypeManualBackup => 'Manual backup';

  @override
  String get refresh => 'Refresh';

  @override
  String get restoreThisBackup => 'Restore this backup';

  @override
  String get deleteThisBackup => 'Delete this backup';

  @override
  String get confirmDeleteBackup => 'Delete backup?';

  @override
  String confirmDeleteBackupMessage(Object fileName) {
    return 'Delete $fileName? This removes the stored backup file and cannot be undone.';
  }

  @override
  String backupDeleted(Object fileName) {
    return 'Backup deleted: $fileName';
  }

  @override
  String backupDeleteFailed(Object error) {
    return 'Could not delete backup: $error';
  }

  @override
  String get creatingSafetySnapshot => 'Creating safety snapshot...';

  @override
  String autoBackupCreated(Object fileName) {
    return 'Snapshot created: $fileName';
  }

  @override
  String backupLocationFailed(Object error) {
    return 'Could not update backup location: $error';
  }

  @override
  String get backupImportCreatedAt => 'Created';

  @override
  String get backupImportSourceVersion => 'Source version';

  @override
  String get backupImportFlavor => 'Build';

  @override
  String get backupLegacyFormat => 'Legacy backup (no manifest)';

  @override
  String get restoreInProgress => 'Restoring backup...';

  @override
  String get dataStorage => 'Data Storage';

  @override
  String get dataStorageDescriptionAndroid =>
      'Choose a custom folder to store your workspace. Data is kept when you reinstall the app.';

  @override
  String get dataStorageDescriptionIOS =>
      'Turn on iCloud to sync your workspace across devices and keep data when you reinstall the app.';

  @override
  String get storageLocationApp => 'App storage';

  @override
  String get storageLocationAppDesc =>
      'Data is stored inside the app and will be removed when you uninstall.';

  @override
  String get storageLocationCustom => 'Device storage (custom folder)';

  @override
  String get storageLocationCustomDesc =>
      'Store data in a folder you choose. Data persists across reinstall if the folder remains.';

  @override
  String get storageLocationICloud => 'Store in iCloud';

  @override
  String get storageLocationICloudDesc =>
      'Sync your workspace across Apple devices. Data stays after reinstall.';

  @override
  String storageLocationCurrent(Object location) {
    return 'Current: $location';
  }

  @override
  String get icloudRequiresCapability =>
      'Sign in to iCloud and turn on iCloud Drive to use iCloud storage.';

  @override
  String get loadingFromICloud => 'Restoring data from iCloud…';

  @override
  String get switchingToICloud => 'Switching to iCloud storage…';

  @override
  String get switchingStorage => 'Switching storage…';

  @override
  String get customFolderAccessDenied =>
      'Cannot read or write this folder. Please grant storage permission or choose another location.';

  @override
  String get configured => 'Configured';

  @override
  String get apiKeyNotSet => 'API Key not set — tap to configure';

  @override
  String get bottomNavTimeline => 'Timeline';

  @override
  String get bottomNavLibrary => 'Library';

  @override
  String get aiGeneratedLabel => 'AI Generated';

  @override
  String sourceTraceWithCount(Object count) {
    return 'SOURCE TRACE ($count)';
  }

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountDesc =>
      'Permanently delete all local data and reset the app.';

  @override
  String get deleteAccountConfirmTitle => 'Delete Account?';

  @override
  String get deleteAccountConfirmMessage =>
      'This will permanently delete all your data including timeline cards, knowledge base, recordings, and settings. This action cannot be undone.';

  @override
  String deleteAccountTypeName(Object name) {
    return 'Type \"$name\" to confirm';
  }

  @override
  String get deleteAccountTypeHint => 'Enter your username to confirm';

  @override
  String get llmConsentTitle => 'Data Sharing Consent';

  @override
  String llmConsentMessage(Object provider) {
    return 'To enable AI features, C.O.L.O.R. needs to send your data to $provider for processing. This includes:\n\n• Text you enter (notes, voice transcriptions)\n• Photo metadata and extracted text (OCR)\n• Health and fitness summaries\n• Timeline card content\n\nYour data is sent directly from your device to $provider. C.O.L.O.R. does not store or relay your data through any other server.\n\nPlease review $provider\'s privacy policy for how they handle your data.\n\nDo you agree to send your data to $provider for AI processing?';
  }

  @override
  String get llmConsentAgree => 'I Agree';

  @override
  String get llmConsentDecline => 'Decline';

  @override
  String get customAgents => 'Custom Agents';

  @override
  String get noCustomAgents => 'No custom agents configured.';

  @override
  String get deleteAgent => 'Delete Agent';

  @override
  String deleteAgentConfirm(Object name) {
    return 'Delete custom agent \"$name\"?';
  }

  @override
  String get deleted => 'Deleted';

  @override
  String get saved => 'Saved';

  @override
  String get newAgent => 'New Agent';

  @override
  String get editAgent => 'Edit Agent';

  @override
  String get agentName => 'Agent Name';

  @override
  String get agentNameHint => 'my-custom-agent';

  @override
  String get agentNameRequired => 'Required';

  @override
  String get agentNameInvalid => 'Only letters, digits, and hyphens';

  @override
  String get agentNameExists => 'Name already exists';

  @override
  String get hostAgentType => 'Host Agent Type';

  @override
  String get skillDirectory => 'Skill Directory';

  @override
  String get skillDirInvalid => 'Must be a relative path (no leading / or ..)';

  @override
  String get workingDirectory => 'Working Directory (optional)';

  @override
  String get workingDirectoryHint => 'Leave empty for workspace default';

  @override
  String get llmConfig => 'LLM Config';

  @override
  String get eventType => 'Event Type';

  @override
  String get executionMode => 'Execution Mode';

  @override
  String get executionModeAsync => 'Async';

  @override
  String get executionModeSync => 'Sync';

  @override
  String get dependsOn => 'Depends On';

  @override
  String get dependsOnHint => 'Select dependencies';

  @override
  String get priority => 'Priority';

  @override
  String get maxRetries => 'Max Retries';

  @override
  String get systemPromptLabel => 'System Prompt (optional)';

  @override
  String get systemPromptHint =>
      'Additional instructions appended to host agent prompt';

  @override
  String get eventSerializer => 'Event Serializer';

  @override
  String get eventSerializerDefault => 'Default (XML)';

  @override
  String get enabledLabel => 'Enabled';

  @override
  String get skillsManagement => 'Skills Management';

  @override
  String get skillsManagementEmpty => 'No skills yet';

  @override
  String get downloadSkill => 'Download Skill';

  @override
  String get downloadFile => 'Download file';

  @override
  String get downloading => 'Downloading...';

  @override
  String get downloadSuccess => 'Skill downloaded successfully';

  @override
  String downloadFailed(Object error) {
    return 'Download failed: $error';
  }

  @override
  String get deleteConfirm => 'Confirm Delete';

  @override
  String deleteConfirmMessage(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String get invalidUrl => 'Please enter a valid URL';

  @override
  String get urlHint => 'https://example.com/skill.zip';

  @override
  String get newFolder => 'New Folder';

  @override
  String get newFile => 'New File';

  @override
  String get folderName => 'Folder Name';

  @override
  String get fileName => 'File Name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get nameInvalid => 'Name cannot contain / or ..';

  @override
  String createFailed(Object error) {
    return 'Create failed: $error';
  }

  @override
  String get fileContent => 'File Content';

  @override
  String get saveSuccess => 'Saved successfully';

  @override
  String downloadToCurrentDir(String dir) {
    return 'The zip will be extracted to current directory: $dir';
  }

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get privacyPolicyDesc => 'How C.O.L.O.R. handles your data';

  @override
  String get llmAuthError =>
      'API authentication failed. Please check your LLM configuration in Settings.';

  @override
  String get llmBadRequestError =>
      'The request was rejected by the LLM provider. The input format may not be supported by the current model.';

  @override
  String get llmRateLimitError =>
      'API rate limit exceeded. Please try again later.';

  @override
  String get llmServerError =>
      'LLM service is temporarily unavailable. Please try again later.';

  @override
  String get llmNetworkError =>
      'Network connection failed. Please check your internet connection.';

  @override
  String get llmUnknownError =>
      'An unexpected error occurred while processing your content.';

  @override
  String get llmErrorDialogTitle => 'Processing Failed';

  @override
  String get goToModelConfig => 'Go to Settings';

  @override
  String get speechModelDownloadTitle => 'Download Speech Model';

  @override
  String speechModelDownloadDesc(Object sizeMB) {
    return 'A one-time model download (~${sizeMB}MB) is required.\n\nOnce downloaded, transcription runs entirely on-device.';
  }

  @override
  String get speechModelStartDownload => 'Start Download';

  @override
  String get speechModelChooseSource => 'Choose download source:';

  @override
  String get speechModelChinaMirror => '🇨🇳 China Mirror (Faster in CN)';

  @override
  String get speechModelGithub => '🌐 GitHub (Global)';

  @override
  String get speechModelDownloading => 'Downloading model...';

  @override
  String get speechModelConnecting => 'Connecting...';

  @override
  String get deleteSpeechModel => 'Delete speech model';

  @override
  String get confirmDeleteSpeechModelMessage =>
      'Delete the downloaded local speech recognition model files? They will be downloaded again the next time local speech-to-text is used.';

  @override
  String get speechModelDeletedSuccess => 'Speech model files deleted';

  @override
  String get speechModelNotDownloaded =>
      'No downloaded speech model files found';

  @override
  String speechModelDeleteFailed(Object error) {
    return 'Failed to delete speech model files: $error';
  }

  @override
  String get speechNoResult => 'No speech detected';

  @override
  String get useLocalSpeechToTextTitle => 'Use local speech to text';

  @override
  String get useLocalSpeechToTextDesc =>
      'When enabled, audio is transcribed on-device before sending — useful for models that do not support audio input. When disabled, audio is transcribed by your configured cloud model (requires audio input support).';

  @override
  String get localSpeechModelTitle => 'Speech model';

  @override
  String get localSpeechModelSenseVoice => 'SenseVoice';

  @override
  String get localSpeechModelWhisper => 'Multilingual';

  @override
  String get localSpeechLanguageTitle => 'Spoken language';

  @override
  String get localSpeechLanguageAuto => 'Auto';

  @override
  String get localSpeechLanguageUnsupported =>
      'This on-device model does not cover that language. Multilingual includes German and other European languages. SenseVoice covers Chinese, English, Japanese, Korean, and Cantonese.';

  @override
  String get analyzeVocalToneTitle => 'Analyze vocal tone';

  @override
  String get analyzeVocalToneDesc =>
      'Off by default. When on, a short note about mood and energy is added to the voice draft before you send it. An on device model stays on device. Audio goes to your configured model only when that on device model has no tone tag.';

  @override
  String vocalToneLine(String mood, String energy) {
    return 'Vocal tone: $mood, $energy.';
  }

  @override
  String get vocalToneMoodHappy => 'happy';

  @override
  String get vocalToneMoodSad => 'sad';

  @override
  String get vocalToneMoodAngry => 'angry';

  @override
  String get vocalToneMoodCalm => 'calm';

  @override
  String get vocalToneMoodTense => 'tense';

  @override
  String get vocalToneMoodDispleased => 'displeased';

  @override
  String get vocalToneMoodSurprised => 'surprised';

  @override
  String get vocalToneMoodLaughter => 'laughter';

  @override
  String get vocalToneMoodCrying => 'crying';

  @override
  String get vocalToneEnergyLow => 'low energy';

  @override
  String get vocalToneEnergySteady => 'steady energy';

  @override
  String get vocalToneEnergyHigh => 'high energy';

  @override
  String get pendingAiProcessingHint => 'Set up AI model to process';

  @override
  String get visionBadge => 'Vision';

  @override
  String get notMultimodalHint =>
      'C.O.L.O.R. relies on multimodal model capabilities for media analysis. If your records contain images, please make sure the model you configured supports image input.';

  @override
  String get defaultModelPrefix => 'Default';

  @override
  String get recommendedBadge => 'Recommended';

  @override
  String get readOnlyBadge => 'CHAT';

  @override
  String get switchCompanion => 'Switch companion';

  @override
  String get personaChatInputHint => 'Type a message...';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get showInsightTextTitle => 'Show C.O.L.O.R. insight comment';

  @override
  String get showInsightTextDesc =>
      'Whether to show the C.O.L.O.R. insight as a pinned comment in the card detail comment section.';

  @override
  String get enableCharacterAutonomyTitle =>
      'Character perception and proactive contact';

  @override
  String get enableCharacterAutonomyDesc =>
      'Let your companion remember new entries in the background and decide when to reach out.';

  @override
  String get enableCharacterCommentTitle => 'Character auto-comment';

  @override
  String get enableCharacterCommentDesc =>
      'Characters automatically comment on new records.';

  @override
  String get maxCommentCharactersTitle => 'Max commenting characters';

  @override
  String get maxCommentCharactersDesc =>
      'How many characters can comment on each record.';

  @override
  String replyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String get cdnSignalsComments => 'New reply received';

  @override
  String get cdnSignalsInsight => 'New insight generated';

  @override
  String get cdnSignalsBoth => 'New reply and insight';

  @override
  String get untitledCard => 'Untitled card';

  @override
  String get locationContextTitle => 'Location Context';

  @override
  String get locationContextDescription =>
      'Current city and neighborhood context for agent chat';

  @override
  String get locationContextAttachTitle => 'Attach current location to chat';

  @override
  String get locationContextAttachDesc =>
      'Uses device GPS and reverse geocoding to provide city, district, and neighborhood context to the agent.';

  @override
  String get reverseGeocodingProvider => 'Reverse geocoding provider';

  @override
  String get amapProviderName => 'Amap';

  @override
  String get amapApiKey => 'Amap API Key';

  @override
  String get amapGcj02Note =>
      'Amap uses GCJ-02 coordinates. Device GPS is converted before reverse geocoding.';

  @override
  String get contextGranularity => 'Context granularity';

  @override
  String get granularityCity => 'City';

  @override
  String get granularityDistrict => 'District';

  @override
  String get granularityNeighborhood => 'Neighborhood';

  @override
  String get granularityStreet => 'Street';

  @override
  String get granularityFullAddress => 'Full address candidate';

  @override
  String get locationFreshness => 'Location freshness';

  @override
  String minutesShort(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get oneHour => '1 hour';

  @override
  String get testCurrentLocation => 'Test current location';

  @override
  String locationTestFailed(String error) {
    return 'Failed: $error';
  }

  @override
  String get locationDebugGps => 'GPS';

  @override
  String get locationDebugReverseGeocode => 'Reverse geocode';

  @override
  String get locationDebugProvider => 'Provider';

  @override
  String get locationDebugAgentContext => 'Agent context';

  @override
  String get locationDebugSource => 'Source';

  @override
  String get locationDebugAddressSummary => 'Address summary';

  @override
  String get locationDebugFullAddress => 'Full address';

  @override
  String get locationDebugCoordinates => 'Coordinates';

  @override
  String get locationDebugAccuracy => 'Accuracy';

  @override
  String get locationDebugReason => 'Reason';

  @override
  String get locationDebugOk => 'OK';

  @override
  String get locationDebugUnavailable => 'unavailable';

  @override
  String get locationDebugInjected => 'injected';

  @override
  String get locationDebugNotInjected => 'not injected';

  @override
  String get locationStatusUpdatedAt => 'Updated';

  @override
  String get locationStatusSuccessTitle => 'Current location is ready';

  @override
  String get locationStatusSuccessBody =>
      'C.O.L.O.R. can attach this location summary when location context is relevant.';

  @override
  String get locationStatusApproximateTitle => 'Approximate location only';

  @override
  String get locationStatusApproximateBody =>
      'Accuracy looks city or area level. You can keep using it, or enable Precise Location in system settings for a tighter context.';

  @override
  String get locationStatusServiceDisabledTitle => 'System location is off';

  @override
  String get locationStatusServiceDisabledBody =>
      'C.O.L.O.R. only uses device GPS and will not infer location from network or IP. On Android, open Location settings; on iOS, enable Settings > Privacy & Security > Location Services.';

  @override
  String get locationStatusPermissionDeniedTitle =>
      'Location permission is needed';

  @override
  String get locationStatusPermissionDeniedBody =>
      'Allow C.O.L.O.R. to use location while testing or when location context is needed. Always access is not requested.';

  @override
  String get locationStatusPermissionForeverTitle =>
      'Location permission is blocked';

  @override
  String get locationStatusPermissionForeverBody =>
      'Open app settings and allow location for C.O.L.O.R.. On iOS, While Using the App is enough.';

  @override
  String get locationStatusDisabledTitle => 'Location Context is off';

  @override
  String get locationStatusDisabledBody =>
      'Turn on the switch above and save when you want C.O.L.O.R. to attach device location to agent context.';

  @override
  String get locationStatusGeocodeUnavailableTitle =>
      'GPS works, address lookup failed';

  @override
  String get locationStatusGeocodeUnavailableBody =>
      'C.O.L.O.R. has coordinates but will not inject GPS-only context into the agent. Check the reverse geocoding provider and try again.';

  @override
  String get locationStatusUnavailableTitle => 'Location unavailable';

  @override
  String get locationStatusUnavailableBody =>
      'Check system location services and app permission, then test again.';

  @override
  String get allowLocationPermissionButton => 'Allow location permission';

  @override
  String get openAppSettingsButton => 'Open app settings';

  @override
  String get openLocationSettingsButton => 'Open location settings';

  @override
  String get locationSettingsOpenFailed => 'Could not open system settings.';

  @override
  String locationActionFailed(String error) {
    return 'Location action failed: $error';
  }

  @override
  String get settingsSearchPlaceholder => 'Search settings...';

  @override
  String get settingsSearchEmpty => 'No matching settings found';

  @override
  String get importCharacterCard => 'Import character / skill';

  @override
  String get firstMessageLabel => 'First Message';

  @override
  String get firstMessageHint =>
      'Greeting sent on first conversation (optional)';

  @override
  String get systemPromptOverrideLabel => 'System Prompt Override';

  @override
  String get systemPromptOverrideHint =>
      'Override default system prompt (advanced, optional)';

  @override
  String get postHistoryInstructionsLabel => 'Post-History Instructions';

  @override
  String get postHistoryInstructionsHint =>
      'Instructions injected after chat history, before reply (optional)';

  @override
  String get mesExampleLabel => 'Message Examples';

  @override
  String get mesExampleHint =>
      'Example dialogues showing character style (optional)';

  @override
  String get worldBookTitle => 'World Book';

  @override
  String get worldBookSubtitle =>
      'Background knowledge injected when keywords are triggered';

  @override
  String get characterMemoryTitle => 'Character Memory';

  @override
  String get characterMemorySubtitle =>
      'Relationship dynamics and interaction memories between character and user';

  @override
  String get addTooltip => 'Add';

  @override
  String get constantBadge => 'Constant';

  @override
  String worldEntryFallbackName(Object index) {
    return 'Entry $index';
  }

  @override
  String keywordsPrefix(Object keys) {
    return 'Keywords: $keys';
  }

  @override
  String memoryFallbackName(Object index) {
    return 'Memory $index';
  }

  @override
  String get addWorldEntry => 'Add World Book Entry';

  @override
  String get editWorldEntry => 'Edit World Book Entry';

  @override
  String get commentTitleLabel => 'Comment / Title';

  @override
  String get entryDescriptionHint => 'Entry description (optional)';

  @override
  String get triggerKeywordsLabel => 'Trigger Keywords';

  @override
  String get triggerKeywordsHint => 'Comma-separated, e.g.: magic, spell';

  @override
  String get contentLabel => 'Content';

  @override
  String get worldEntryContentHint =>
      'Background knowledge injected when keywords trigger';

  @override
  String get enabledCheckbox => 'Enabled';

  @override
  String get addMemory => 'Add Memory';

  @override
  String get editMemory => 'Edit Memory';

  @override
  String get memoryLabelField => 'Label';

  @override
  String get memoryLabelHint => 'Unique identifier, e.g.: name preference';

  @override
  String get memoryContentHint => 'Memory content';

  @override
  String get salienceLabel => 'Salience: ';

  @override
  String get labelCannotBeEmpty => 'Label cannot be empty';

  @override
  String importSuccess(Object name) {
    return '$name imported successfully';
  }

  @override
  String importFailed(Object error) {
    return 'Import failed: $error';
  }

  @override
  String get skillDescriptionLabel => 'Skill summary';

  @override
  String skillReferencesCount(Object count) {
    return '$count reference files (stored in the character workspace after import, read on demand)';
  }

  @override
  String get supportedFormats => 'Supported Formats';

  @override
  String get tavernImportDescription =>
      '• SillyTavern V2 character cards (.json)\n• PNG images with embedded cards (.png)\n\nFields like persona, world book, etc. will be automatically mapped to C.O.L.O.R. character format.\n• Persona skills (.md / .zip containing SKILL.md)\n\nCharacter fields such as persona and world book are mapped to C.O.L.O.R. format automatically; skill files become a character and their reference files are stored in the character workspace.';

  @override
  String get pickCharacterFile => 'Pick Character File';

  @override
  String get repickFile => 'Pick Another File';

  @override
  String get personaSettingSection => 'Persona';

  @override
  String get systemPromptSection => 'System Prompt';

  @override
  String worldEntriesCount(Object count) {
    return 'World Book: $count entries';
  }

  @override
  String fileLabel(Object filename) {
    return 'File: $filename';
  }

  @override
  String conflictWarning(Object names) {
    return 'Character with same name already exists: $names. Importing will create a new character without overwriting existing ones.';
  }

  @override
  String get setPrimaryCompanionTitle => 'Set as Primary Companion';

  @override
  String get setPrimaryCompanionSubtitle =>
      'Automatically set as your primary companion after import';

  @override
  String get confirmImport => 'Confirm Import';

  @override
  String get chatBackground => 'Chat Background';

  @override
  String get chooseChatBackgroundImage => 'Choose background image';

  @override
  String get earlyUpdateSettingsTitle => 'Early access updates';

  @override
  String get earlyUpdateSettingsDesc =>
      'Check GitHub pre-releases for the matching Early APK, download it, and hand it to Android\'s installer.';

  @override
  String get earlyUpdateUnsupported =>
      'Early updates are only available in the Android Early build.';

  @override
  String get earlyUpdateAutoCheckTitle => 'Auto check for updates';

  @override
  String get earlyUpdateAutoCheckDesc =>
      'Check at startup at most once every 12 hours.';

  @override
  String get earlyUpdateWifiOnlyTitle => 'Download on Wi-Fi only';

  @override
  String get earlyUpdateWifiOnlyDesc =>
      'Skip update downloads while using mobile data.';

  @override
  String get earlyUpdateAutoInstallTitle => 'Auto download and install';

  @override
  String get earlyUpdateAutoInstallDesc =>
      'When a new build is found, download it and open the Android installer automatically.';

  @override
  String get earlyUpdateCheckNow => 'Check now';

  @override
  String get earlyUpdateChecking => 'Checking GitHub pre-releases...';

  @override
  String get earlyUpdateSkippedMobile =>
      'Skipped because Wi-Fi-only downloads are enabled.';

  @override
  String get earlyUpdateNoUpdate =>
      'You are already on the latest Early build.';

  @override
  String earlyUpdateFound(Object version, Object build) {
    return 'Early build $version+$build is available.';
  }

  @override
  String get earlyUpdateDownloadAndInstall => 'Download and install';

  @override
  String get earlyUpdateDownloadInProgress => 'Downloading update...';

  @override
  String earlyUpdateDownloadingPercent(Object percent) {
    return 'Downloading update: $percent%';
  }

  @override
  String get earlyUpdateDownloadReadyToInstall =>
      'Update package downloaded. Ready to install.';

  @override
  String get earlyUpdateInstallDownloadedPackage =>
      'Install downloaded package';

  @override
  String get earlyUpdateClearDownloadedPackage => 'Clear downloaded package';

  @override
  String get earlyUpdateClearDownloadedPackageSuccess =>
      'Downloaded update package cleared.';

  @override
  String get earlyUpdateInstallStarted => 'Android installer opened.';

  @override
  String get earlyUpdateInstallPermissionRequired =>
      'Allow C.O.L.O.R. to install unknown apps, then tap download and install again.';

  @override
  String earlyUpdateLastChecked(Object time) {
    return 'Last checked: $time';
  }

  @override
  String earlyUpdateCheckFailed(Object error) {
    return 'Update check failed: $error';
  }

  @override
  String get earlyUpdateDialogTitle => 'Early update available';

  @override
  String get earlyUpdateReleaseNotes => 'Release notes';

  @override
  String get dismissAllNotifications => 'Clear all';

  @override
  String get dismissByType => 'Clear by type';

  @override
  String get dismissTypeSystemAction => 'Reminders & events';

  @override
  String get dismissTypeClarification => 'Clarifications';

  @override
  String get dismissTypeCardUpdate => 'Card updates';

  @override
  String dismissedCount(Object count) {
    return '$count cleared';
  }

  @override
  String get dataImportTitle => 'Import files';

  @override
  String get dataImportSettingsDescription =>
      'Bring old files into C.O.L.O.R., then decide whether to organize them.';

  @override
  String get dataImportDescription =>
      'Choose old notes, exported records, documents, or ZIP archives. C.O.L.O.R. saves a copy first and leaves the original files untouched. After import, you can decide whether C.O.L.O.R. should help organize them.';

  @override
  String get dataImportSelectFiles => 'Choose files to import';

  @override
  String get dataImportImporting => 'Saving files...';

  @override
  String get dataImportSuccess => 'Files saved in C.O.L.O.R.';

  @override
  String get dataImportOnlyStored => 'Files saved. No organization started.';

  @override
  String get dataImportQueued =>
      'C.O.L.O.R. will organize this import in the background.';

  @override
  String get dataImportResultTitle => 'Import complete';

  @override
  String dataImportResultSummary(Object count) {
    return '$count files have been saved. You can organize them now or leave them as original source material.';
  }

  @override
  String dataImportRenamedConflicts(Object count) {
    return '$count item(s) had the same name and were renamed to avoid overwriting anything.';
  }

  @override
  String dataImportSkippedUnsafeEntries(Object count) {
    return '$count unusual archive item(s) were skipped; the rest was imported normally.';
  }

  @override
  String get dataImportChooseProcessing => 'Organize these files';

  @override
  String get dataImportProcessTitle => 'Organize this import?';

  @override
  String dataImportProcessPrompt(Object count) {
    return 'You imported $count files. Choose whether C.O.L.O.R. should organize them now, or just keep the originals.';
  }

  @override
  String get dataImportProcessKnowledgeBase => 'Organize into knowledge base';

  @override
  String get dataImportProcessKnowledgeBaseDesc =>
      'Best for documents, notes, project material, and references. C.O.L.O.R. will extract useful information and group it for later use.';

  @override
  String get dataImportProcessTimelineCards => 'Create timeline records';

  @override
  String get dataImportProcessTimelineCardsDesc =>
      'Best for diaries, chat logs, activity history, and old exports. C.O.L.O.R. will turn time-based content into records when it makes sense.';

  @override
  String get dataImportImpactNone =>
      'C.O.L.O.R. will only keep these original files. No AI organization will start.';

  @override
  String get dataImportImpactKnowledgeBase =>
      'C.O.L.O.R. will read these files and organize useful long-term information into the knowledge base. It will not proactively create timeline records.';

  @override
  String get dataImportImpactTimelineCards =>
      'C.O.L.O.R. will read these files and create timeline records for life events or dated history when appropriate. It will not proactively organize the knowledge base.';

  @override
  String get dataImportImpactBoth =>
      'C.O.L.O.R. will try to create timeline records and organize reusable information into the knowledge base. This is best for a complete personal archive.';

  @override
  String get dataImportFinish => 'Just save them';

  @override
  String get noImages => 'No images';

  @override
  String get noMessages => 'No messages';

  @override
  String get sketchContent => 'Sketch content';

  @override
  String get emptyFolder => 'Empty folder';

  @override
  String get usernameAlreadyTaken => 'Username already taken';

  @override
  String get registrationFailed => 'Registration failed';

  @override
  String get loginFailed => 'Login failed';

  @override
  String get paymentCreationFailed => 'Could not start payment';

  @override
  String get completePayment => 'Complete payment';

  @override
  String get commentReplyToYou => 'You';

  @override
  String get commentAuthorUser => 'User';

  @override
  String get commentAuthorAi => 'AI';

  @override
  String get authorizationCancelled => 'Authorization cancelled';

  @override
  String timelineWeekNumberLabel(Object week) {
    return 'Week $week';
  }

  @override
  String get timelineWeekLabel => 'Week';

  @override
  String get eventCardDefaultTitle => 'Event';

  @override
  String get memoryNoLongTermYet => 'No long-term memories yet.';

  @override
  String get memoryNoRecentBuffer => 'No recent memories in buffer.';

  @override
  String get memoryGeneralSubject => 'General';

  @override
  String get debugging => 'Debugging';

  @override
  String get agentStates => 'Agent States';

  @override
  String get logLevel => 'Level: ';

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
    return 'Status: $status';
  }

  @override
  String taskScheduledLabel(Object date) {
    return 'Scheduled: $date';
  }

  @override
  String taskCompletedLabel(Object date) {
    return 'Completed: $date';
  }

  @override
  String get oauthCouldNotLaunchBrowser => 'Could not launch browser for OAuth';

  @override
  String get authorizationTimedOut => 'Authorization timed out';

  @override
  String get libraryImportant => 'Important documents';

  @override
  String get libraryTopics => 'Browse by topic';

  @override
  String get libraryOriginals => 'Original documents';

  @override
  String get libraryImport => 'Import';

  @override
  String get libraryPin => 'Pin to home';

  @override
  String get libraryUnpin => 'Unpin';

  @override
  String get libraryHide => 'Hide from home';

  @override
  String get libraryShow => 'Show on home again';

  @override
  String get libraryOpen => 'Open document';

  @override
  String get libraryOrganize => 'Organize this document';

  @override
  String get libraryOrganizeDraft =>
      'Help me organize the following knowledge file. First ask what I want to change, then show the proposed changes for my confirmation.';

  @override
  String libraryDocCount(int count) {
    return '$count Markdown files';
  }

  @override
  String libraryTaskProgress(int done, int total) {
    return '$done/$total complete';
  }

  @override
  String libraryTopicCount(int count) {
    return '$count documents';
  }

  @override
  String get libraryMove => 'Move or rename';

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
  String get quickNoteDraftRestored => 'Restored your unsaved draft';

  @override
  String get recordImageTitle => 'Image note';

  @override
  String get recordDefaultTitle => 'Note';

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
  String get skinSectionTitle => 'Skin';

  @override
  String get skinDefaultName => 'Default';

  @override
  String get skinEyeCareName => 'Eye Care';

  @override
  String get skinNightName => 'Night';

  @override
  String get tagManagementTitle => 'Manage tags';

  @override
  String get tagManagementNameRequired => 'Enter a tag name';

  @override
  String get tagManagementDuplicate => 'This tag already exists';

  @override
  String tagManagementAddFailed(Object error) {
    return 'Couldn\'t add tag: $error';
  }

  @override
  String tagManagementDeleteTitle(Object tag) {
    return 'Delete tag $tag';
  }

  @override
  String get tagManagementDeleteMessage =>
      'Only the tag definition is removed. Existing cards keep this tag.';

  @override
  String tagManagementDeleteFailed(Object error) {
    return 'Couldn\'t delete tag: $error';
  }

  @override
  String get tagManagementHint => 'Enter a new tag, e.g. Daily summary';

  @override
  String get tagManagementAdd => 'Add';

  @override
  String get tagManagementEmpty => 'No tags yet. Enter one above to add it.';

  @override
  String get settingsWriteFailed => 'Couldn\'t write settings to this device';

  @override
  String hourlyCheckInSaveFailed(Object error) {
    return 'Couldn\'t save: $error';
  }

  @override
  String hourlyCheckInApplyFailed(Object error) {
    return 'Settings saved, but scheduling reminders failed: $error';
  }

  @override
  String get hourlyCheckInUnsupported =>
      'Saved, but scheduled reminders aren\'t supported on this platform';

  @override
  String get hourlyCheckInPermissionWarning =>
      'Saved, but notifications are disabled. Reminders may not appear — allow notifications in system settings.';

  @override
  String get hourlyCheckInExactAlarmWarning =>
      'Saved, but exact alarms are disabled. Reminders may arrive late.';

  @override
  String get hourlyCheckInSaved =>
      'Saved. Reminders will follow the new schedule.';

  @override
  String get hourlyCheckInEnableTitle => 'Enable scheduled check-ins';

  @override
  String get hourlyCheckInEnableSubtitle =>
      'Remind me to jot down what I just did';

  @override
  String get hourlyCheckInIntervalTitle => 'How often to remind';

  @override
  String get hourlyCheckInEveryHour => 'Every hour';

  @override
  String hourlyCheckInEveryNHours(int hours) {
    return 'Every $hours hours';
  }

  @override
  String get hourlyCheckInWindowTitle => 'Active hours';

  @override
  String get hourlyCheckInFrom => 'From';

  @override
  String get hourlyCheckInTo => 'To';

  @override
  String hourlyCheckInActiveTimes(Object times) {
    return 'Reminder times: $times';
  }

  @override
  String get hourlyCheckInTimeSeparator => ', ';

  @override
  String get hourlyCheckInReviewTitle => 'Evening review reminder';

  @override
  String get hourlyCheckInReviewSubtitle => 'A daily nudge to look back';

  @override
  String get hourlyCheckInReviewTime => 'Review time';

  @override
  String get hourlyCheckInSaving => 'Saving…';

  @override
  String get hourlyCheckInSave => 'Save settings';

  @override
  String get cardStillProcessing =>
      'This card is still processing. Please edit it after it completes.';

  @override
  String get richNoteUnderline => 'Underline';

  @override
  String get richNoteInlineCode => 'Inline code';

  @override
  String get richNoteTextColor => 'Text color';

  @override
  String get richNoteHighlight => 'Highlight';

  @override
  String get richNoteLink => 'Link';

  @override
  String get richNoteClearFormatting => 'Clear formatting';

  @override
  String get richNoteCodeBlock => 'Code block';

  @override
  String get richNoteParagraphNormal => 'Normal';

  @override
  String get richNoteAlign => 'Align';

  @override
  String get richNoteAlignLeft => 'Left';

  @override
  String get richNoteAlignCenter => 'Center';

  @override
  String get richNoteAlignRight => 'Right';

  @override
  String get richNoteLinkTextLabel => 'Text';

  @override
  String personaEmojiMessage(Object emoji) {
    return 'Emoji message: $emoji';
  }

  @override
  String get personaSendMessage => 'Send message';

  @override
  String get agentStateEmptyHint =>
      'No agent state files yet. Run an agent once, then refresh.';

  @override
  String get agentStateScrollToTop => 'Top';

  @override
  String get agentStateScrollToBottom => 'Bottom';

  @override
  String get agentStateFilterHint => 'Filter inside this state...';

  @override
  String get logViewerSearchHint => 'Search logs...';

  @override
  String get modelConfigRegionLabel => 'Region';

  @override
  String get modelConfigAccessKeyIdLabel => 'Access Key ID';

  @override
  String get modelConfigSecretAccessKeyLabel => 'Secret Access Key';

  @override
  String get asyncTaskFailedHint => 'Failed with error (tap to see details)';

  @override
  String get asyncTaskPayloadLabel => 'Payload:';

  @override
  String get asyncTaskLastErrorLabel => 'Last error:';

  @override
  String get asyncTaskResultLabel => 'Result:';

  @override
  String asyncTaskDetailsTitle(Object type) {
    return '$type Details';
  }

  @override
  String get relatedTimelines => 'Related Timelines';

  @override
  String get cardTotalLabel => 'TOTAL';

  @override
  String get cardCurrentStreakLabel => 'CURRENT STREAK';

  @override
  String get cardDaysLabel => 'DAYS';

  @override
  String get cardSnapshotLabel => 'SNAPSHOT';

  @override
  String get videoDefaultTitle => 'Video';

  @override
  String get richNoteHideKeyboard => 'Hide keyboard';

  @override
  String get richNoteMoreFormats => 'More formatting';

  @override
  String get richNoteList => 'List';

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
  String get sidePanelMenuTooltip => 'Open menu';

  @override
  String get moodDiary => 'Mood diary';

  @override
  String get sidePanelAddTag => 'Add tag';

  @override
  String get tagListEmpty => 'No tags yet';

  @override
  String get tagRenameTitle => 'Rename tag';

  @override
  String get tagRenameHint => 'Enter a new tag name';

  @override
  String tagRenameFailed(String error) {
    return 'Rename failed: $error';
  }

  @override
  String tagDeleteTitle(String tag) {
    return 'Delete tag $tag';
  }

  @override
  String get tagDeleteMessage =>
      'Removes this tag from all cards; the cards themselves stay.';

  @override
  String get moodAdd => 'Add mood';

  @override
  String get moodPickerTitle => 'How are you feeling right now?';

  @override
  String get moodCustomTitle => 'Custom mood';

  @override
  String get moodCustomNameHint => 'Give this mood a name';

  @override
  String get moodCustomNameRequired => 'Give the mood a name first';

  @override
  String get moodCustomExisting => 'My custom moods';

  @override
  String get moodCustomEmpty => 'No custom moods yet';

  @override
  String moodCustomDeleteTitle(String name) {
    return 'Delete custom mood $name';
  }

  @override
  String get moodCustomDeleteMessage =>
      'Moods you already recorded are not affected.';

  @override
  String get moodCustomEmojiLabel => 'Pick an emoji';

  @override
  String get moodCustomCategoryLabel => 'Which group does it belong to?';

  @override
  String get moodContentHint => 'Write something (optional)';

  @override
  String get moodSubmit => 'Save';

  @override
  String get moodEditTitle => 'Edit mood';

  @override
  String get moodDayEmptyHint =>
      'No moods yet. Tap \"Add mood\" below to record your first one.';

  @override
  String moodMonthSummary(int days, String mood) {
    return 'Recorded $days days this month · Most frequent: $mood';
  }

  @override
  String get moodMonthSummaryNoMood => 'No entries this month yet';

  @override
  String get moodDeleteTitle => 'Delete this mood entry?';

  @override
  String moodDayHeader(int month, int day, String weekday) {
    return '$weekday, $month/$day';
  }

  @override
  String get moodCategoryHappy => 'Happy';

  @override
  String get moodCategoryCalm => 'Calm';

  @override
  String get moodCategorySad => 'Sad';

  @override
  String get moodCategoryAngry => 'Angry';

  @override
  String get moodCategoryFear => 'Scared';

  @override
  String get moodCategoryTired => 'Tired';

  @override
  String get moodDefaultHappy => 'Happy,Excited,Content,Touched';

  @override
  String get moodDefaultCalm => 'Calm,Relaxed,At ease,Hopeful';

  @override
  String get moodDefaultSad => 'Sad,Down,Upset,Lonely';

  @override
  String get moodDefaultAngry => 'Angry,Irritable,Displeased,Jealous';

  @override
  String get moodDefaultFear => 'Scared,Anxious,Nervous,Uneasy';

  @override
  String get moodDefaultTired => 'Tired,Sleepy,Bored,Spaced out';

  @override
  String get sidePanelAllCards => 'Cards';

  @override
  String get sidePanelFriend => 'Your Friend';

  @override
  String get timelineSearchHint => 'Search cards…';

  @override
  String get timelineEmptyFilter => 'No matching cards';

  @override
  String get calendarNoRecords => 'No records on this day';

  @override
  String get calendarClearDate => 'Clear date filter';

  @override
  String get widgetEditorTitle => 'Home card';

  @override
  String get widgetTypeNote => 'Note';

  @override
  String get widgetTypeTodo => 'To-do list';

  @override
  String get widgetTypeGoal => 'Goal progress';

  @override
  String get widgetTapToEdit => 'Tap to edit';

  @override
  String get widgetEmptyTodo => 'No to-dos today';

  @override
  String get widgetEmptyGoal => 'No goal selected yet';

  @override
  String get widgetProgressLabel => 'Progress';

  @override
  String get widgetNoteHint => 'Write something…';

  @override
  String get widgetNoteSavedHint => 'Saved as a card in your timeline';

  @override
  String get widgetSaveAndNew => 'Write another';

  @override
  String get widgetClearContent => 'Clear content';

  @override
  String get widgetClearContentConfirm =>
      'This will empty the bound card. Clear its content?';

  @override
  String get widgetGoalSelectTitle => 'Choose a goal';

  @override
  String get widgetNoActiveGoals => 'No active goals';

  @override
  String get widgetTodoReadOnlyHint =>
      'Shows today\'s to-dos only. Tap an item to open it in the app.';

  @override
  String get widgetGoalReadOnlyHint =>
      'Shows the chosen goal\'s progress. Tap the goal to open its details.';

  @override
  String get widgetSavedToast => 'Saved';

  @override
  String get widgetSaveEmptyNote => 'Write something first';

  @override
  String widgetGoalProgressText(Object count, Object target) {
    return '$count follow-ups · target $target';
  }

  @override
  String widgetGoalProgressNoTarget(Object count) {
    return '$count follow-ups';
  }

  @override
  String widgetEditorLoadFailed(Object error) {
    return 'Could not save: $error';
  }

  @override
  String get widgetNoteCardMissing =>
      'The bound card no longer exists. Write something to save a new one.';

  @override
  String get featureNotAvailableYet => 'Not available yet';

  @override
  String get checkForUpdates => 'Check for Updates';

  @override
  String get checkForUpdatesDesc => 'Check for a newer version';

  @override
  String get quickNoteTimeNow => 'Now';

  @override
  String get quickNoteAiOrganize => 'Organize with AI';

  @override
  String get quickNoteEnrichTemplate => 'AI enrich template';

  @override
  String get quickNoteTemplate => 'Card template';

  @override
  String get quickNoteTemplateAiOnlyHint =>
      'Needs AI enrich template to fill this card';

  @override
  String get goalProgressTitle => 'Goal progress';

  @override
  String goalProgressLabel(int percent) {
    return '$percent%';
  }

  @override
  String get goalProgressAuto => 'Auto';

  @override
  String get goalProgressEdit => 'Adjust progress';

  @override
  String get goalProgressReset => 'Use auto progress';

  @override
  String get goalMilestonesTitle => 'Milestones';

  @override
  String get goalMilestoneAdd => 'Add milestone';

  @override
  String get goalMilestoneEmpty =>
      'No milestones yet. Break the goal into small steps.';

  @override
  String get goalMilestoneHint => 'Milestone name';

  @override
  String get todoArchive => 'Archive';

  @override
  String get todoUnarchive => 'Unarchive';

  @override
  String get todoArchiveView => 'Archived';

  @override
  String get todoArchiveEmpty => 'No archived items yet.';

  @override
  String get todoSearchHint => 'Search todos…';

  @override
  String get todoFilterAll => 'All';

  @override
  String get todoFilterPending => 'Open';

  @override
  String get todoFilterDone => 'Done';

  @override
  String get todoSearchEmpty => 'No matching todos';

  @override
  String get moodSearchHint => 'Search moods or notes…';

  @override
  String get moodSearchEmpty => 'No matching mood entries';

  @override
  String get moodTrendTitle => 'Mood trend';

  @override
  String get moodTrendMonth => 'Last 30 days';

  @override
  String get moodTrendYear => 'Last 12 months';

  @override
  String get moodDistributionTitle => 'Mood distribution';

  @override
  String moodTrendTotal(int count) {
    return '$count entries';
  }

  @override
  String get moodTrendEmpty => 'No entries in this range';

  @override
  String get summaryManualGenerate => 'Generate summary';

  @override
  String get summaryManualToday => 'Today\'s summary';

  @override
  String get summaryManualWeek => 'This week\'s summary';

  @override
  String get summaryManualCustom => 'Custom range';

  @override
  String get summaryManualPickStart => 'Pick start date';

  @override
  String get summaryManualPickEnd => 'Pick end date';

  @override
  String get summaryManualDone => 'Summary generated';

  @override
  String get personaChatCopy => 'Copy';

  @override
  String get personaChatQuote => 'Quote';

  @override
  String get personaChatCopied => 'Copied';

  @override
  String get personaChatSearch => 'Search chat';

  @override
  String get personaChatSearchHint => 'Search messages…';

  @override
  String get personaChatSearchEmpty => 'No matching messages';

  @override
  String personaChatSearchCount(int count) {
    return '$count matches';
  }

  @override
  String get personaChatMenu => 'More';

  @override
  String get personaChatCharacterSettings => 'Character settings';

  @override
  String get personaChatManageCharacters => 'Manage characters';

  @override
  String get personaChatSendImage => 'Send image';

  @override
  String get personaChatImageFailed => 'Could not send image';

  @override
  String get skillFilesTitle => 'Skill files';

  @override
  String get skillFilesSubtitle =>
      'Imported SKILL.md and references. Remove or add files.';

  @override
  String get skillFilesEmpty =>
      'No skill files yet. Add a .md or .zip bundle to import.';

  @override
  String get skillFilesAdd => 'Add skill file';

  @override
  String skillFileDeleteConfirm(String name) {
    return 'Delete \"$name\" from the character workspace?';
  }

  @override
  String skillFilesImportFailed(String error) {
    return 'Skill file operation failed: $error';
  }

  @override
  String get skillFilesAdded => 'Skill file added';

  @override
  String get skillFileDeleted => 'Skill file deleted';

  @override
  String get skinFollowSystemName => 'Follow system';

  @override
  String get welcomeEmptySubtitle =>
      'Write your first note, or set up AI to organize things for you.';

  @override
  String get welcomeUseLocal => 'Use locally';

  @override
  String get welcomeSetupAi => 'Set up AI';

  @override
  String get welcomeFirstRecord => 'Write first note';

  @override
  String get exportDataTitle => 'Export data';

  @override
  String get exportDataSubtitle =>
      'Export readable Markdown, images and todo / mood CSV files';

  @override
  String get exportRangeWeek => 'Last 7 days';

  @override
  String get exportRangeMonth => 'Last 30 days';

  @override
  String get exportRangeCustom => 'Custom range';

  @override
  String get exportPickStart => 'Pick start date';

  @override
  String get exportPickEnd => 'Pick end date';

  @override
  String get exportDone => 'Export complete';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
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
