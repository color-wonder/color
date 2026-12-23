import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart'
    show FlutterQuillLocalizations;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:color/config/dependencies.dart';
import 'package:color/config/app_config.dart';
import 'package:color/config/app_flavor.dart';
import 'package:color/ui/insight/view_models/insight_viewmodel.dart';
import 'package:color/ui/knowledge/view_models/knowledge_base_viewmodel.dart';
import 'package:color/ui/timeline/view_models/timeline_viewmodel.dart';
import 'package:color/ui/character/view_models/persona_avatar_viewmodel.dart';
import 'package:color/ui/timeline/widgets/timeline_screen.dart';
import 'package:color/ui/timeline/widgets/timeline_side_panel.dart';
import 'package:color/ui/mood/widgets/mood_diary_page.dart';
import 'package:color/ui/knowledge/widgets/knowledge_base_screen.dart';
import 'package:color/ui/user_setup/widgets/user_setup_screen.dart';
import 'package:color/ui/app_lock/app_lock_session.dart';
import 'package:color/ui/app_lock/widgets/lock_screen_page.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/widgets/phone_width_frame.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_theme.dart';
import 'package:color/ui/core/themes/bundled_google_fonts.dart';
import 'package:color/ui/core/themes/skin_rebuild_scope.dart';
import 'package:color/ui/core/themes/system_ui_style.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:color/ui/settings/widgets/ai_service_setup_page.dart';
import 'package:color/ui/settings/widgets/invalid_model_config_dialog.dart';
import 'package:color/ui/settings/widgets/model_config_list_page.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/file_import_service.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/agent_background_task_service.dart';
import 'package:color/data/services/local_task_executor.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/data/services/health_service.dart';
import 'package:color/data/services/health_strategies.dart';
import 'package:workmanager/workmanager.dart';
import 'package:health/health.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/ui/main_screen/widgets/main_bottom_bar.dart';
import 'package:color/db/app_database.dart';
import 'package:color/data/services/local_server_service.dart';
import 'package:color/data/services/app_update_service.dart';
import 'package:color/data/services/backup_service.dart';
import 'package:color/data/services/restore_coordinator.dart';
import 'package:color/data/services/app_lock_service.dart';
import 'package:color/data/services/secure_screen_service.dart';
import 'package:go_router/go_router.dart';
import 'package:color/routing/router.dart';
import 'package:color/data/services/onboarding_service.dart';
import 'package:color/ui/main_screen/widgets/share_intent_handler.dart';
import 'package:color/ui/settings/widgets/backup_restore_confirm_dialog.dart';
import 'package:color/ui/settings/view_models/data_import_viewmodel.dart';
import 'package:color/ui/settings/widgets/data_import_page.dart';
import 'package:color/ui/quick_note/quick_note_editor_page.dart';
import 'package:color/ui/todo/todo_screen.dart';
import 'package:color/ui/todo/todo_viewmodel.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/todo_action_service.dart';
import 'package:color/data/services/todo_reminder_service.dart';
import 'package:color/ui/settings/widgets/hourly_checkin_settings_page.dart';
import 'package:color/ui/summary/summary_screen.dart';
import 'package:color/ui/ai/ai_chat_tab.dart';
import 'package:color/ui/calendar/widgets/aggregate_calendar_page.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/routing/routes.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:color/data/services/app_action_link_service.dart';
import 'package:color/data/services/app_action_service.dart';
import 'package:color/data/services/widget_action_service.dart';
import 'package:color/data/services/widget_snapshot_service.dart';
import 'package:color/ui/widget_editor/widget_editor_sheet.dart';
import 'package:color/ui/todo/goal_detail_page.dart';
import 'package:color/data/repositories/get_hourly_stats_card.dart';
import 'package:color/ui/timeline/widgets/timeline_card_detail_screen.dart';
import 'package:color/utils/hourly_stats_entry.dart';
import 'package:color/utils/wakelock_manager.dart';
import 'package:color/utils/result.dart';
import 'package:color/app_startup.dart';
import 'package:color/agent/prompt_registry.dart';
import 'package:color/agent/prompt_catalog.dart';
import 'package:color/utils/pref_keys.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/utils/day_boundary.dart';
import 'package:color/utils/logical_day.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
final GlobalKey<RootShellState> rootShellKey = GlobalKey<RootShellState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureBundledGoogleFonts();

  // Initialize flavor from platform (set by --flavor flag)
  AppFlavor.init(appFlavor);

  await setupLogger();

  // Resolve the saved UI skin before the first frame. Runtime switches go
  // through AppColors.apply -> SkinRebuildScope, which rebuilds the mounted
  // tree in place with the new palette.
  if (await UserStorage.getAppSkinFollowSystem()) {
    AppColors.setFollowSystem(
      true,
      brightness: WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
  } else {
    AppColors.apply(await UserStorage.getAppSkin());
  }
  await DayBoundary.load();

  if (kDebugMode || AppFlavor.isDev) {
    await WakelockManager.acquire('debug_session');
  }

  await initializeStartupServices(
    initL10n: UserStorage.initL10n,
    initWorkmanager: () => Workmanager().initialize(callbackDispatcher),
    initAgentBridge: AgentBackgroundTaskService.instance.initializeNativeBridge,
    startLocalServer: LocalServerService.start,
  );

  registerBuiltInPrompts();
  await PromptRegistry.instance.load();

  // Re-arm the hourly check-in reminders from the saved config so the alarms
  // survive app restarts. Never blocks startup.
  unawaited(RestoreCoordinator.rearmHourlyCheckIn());
  unawaited(RestoreCoordinator.rearmScheduledSummaries());

  // Cancel legacy pedometer background tasks on iOS without wiping newer
  // background registrations such as agent queue processing.
  if (Platform.isIOS) {
    await Workmanager().cancelByUniqueName('workmanager.background.task');
    await Workmanager().cancelByUniqueName('dailyStepSnapshotTask');
  }

  // Set status bar style & enable edge-to-edge
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  applyAppSystemUiOverlayStyle();

  final appRouter = createAppRouter(
    rootNavigatorKey,
    () => RootShell(key: rootShellKey),
  );

  // Initialize quick actions (app icon long-press shortcuts).
  const QuickActions quickActions = QuickActions();
  quickActions.initialize((String shortcutType) {
    AppActionService.instance.handleAction(
      shortcutType,
      source: 'quick_action',
    );
  });
  unawaited(AppActionLinkService.instance.initialize());
  unawaited(WidgetActionService.instance.initialize());

  runApp(
    MultiProvider(
      providers: dependencyProviders,
      child: ColorApp(router: appRouter),
    ),
  );
}

/// Root route content: user check then loading / UserSetupScreen / MainScreen (Compass-style).
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => RootShellState();
}

class RootShellState extends State<RootShell> {
  bool _hasUser = false;
  bool _onboardingComplete = false;
  bool _isChecking = true;
  bool _isLoadingFromICloud = false;
  int _mainScreenEpoch =
      0; // incremented to force full rebuild on storage switch

  @override
  void initState() {
    super.initState();
    _checkUser();
  }

  Future<void> _checkUser() async {
    final hasUser = await UserStorage.hasUser();
    var onboardingDone = await OnboardingService.isOnboardingComplete();

    // Migration: existing users who set up before the onboarding flag was added
    // should be treated as onboarding-complete.
    if (hasUser && !onboardingDone) {
      final configs = await UserStorage.getLLMConfigs();
      final hasValidConfig = configs.any((c) => c.isValid);
      if (hasValidConfig) {
        await OnboardingService.markOnboardingComplete();
        onboardingDone = true;
      }
    }

    if (mounted) {
      setState(() {
        _hasUser = hasUser;
        _onboardingComplete = onboardingDone;
        _isChecking = false;
      });
    }
  }

  void _onUserCreated() async {
    // Check iCloud BEFORE any other awaits to avoid timing issues
    final userId = await UserStorage.getUserId();
    bool isICloud = false;
    if (userId != null) {
      final loc = await UserStorage.getWorkspaceStorageLocation(userId);
      isICloud = loc == StorageLocation.icloud;
    }

    await OnboardingService.markOnboardingComplete();

    if (isICloud && mounted) {
      setState(() => _isLoadingFromICloud = true);
      // Wait for the loading UI to actually render before starting heavy work
      await Future.delayed(AppDurations.ms100);
      await ColorRouter().applyWorkspaceStorageChange(expectedUserId: userId!);
      if (mounted) {
        setState(() {
          _isLoadingFromICloud = false;
          _hasUser = true;
          _onboardingComplete = true;
        });
      }
    } else if (mounted) {
      setState(() {
        _hasUser = true;
        _onboardingComplete = true;
      });
    }
  }

  /// Reset state and re-check user. Called after account deletion or storage switch.
  void resetAndRecheck() {
    setState(() {
      _hasUser = false;
      _onboardingComplete = false;
      _isChecking = true;
      _mainScreenEpoch++;
    });
    _checkUser();
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(body: Center(child: AgentLogoLoading()));
    }
    if (_isLoadingFromICloud) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AgentLogoLoading(),
              const SizedBox(height: AppSpacing.s16),
              Text(
                UserStorage.l10n.loadingFromICloud,
                style: AppTextStyles.size14.copyWith(
                    color: AppColors.primary, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      );
    }
    if (!_hasUser || !_onboardingComplete) {
      return UserSetupScreen(onUserCreated: _onUserCreated);
    }
    return MultiProvider(
      key: ValueKey(_mainScreenEpoch),
      providers: [
        ChangeNotifierProvider<TimelineViewModel>(
          create: (c) =>
              TimelineViewModel(router: c.read<ColorRouter>())..init(),
        ),
        ChangeNotifierProvider<InsightViewModel>(
          create: (c) => InsightViewModel(router: c.read<ColorRouter>()),
        ),
        ChangeNotifierProvider<KnowledgeBaseViewModel>(
          create: (c) => KnowledgeBaseViewModel(router: c.read<ColorRouter>()),
        ),
        ChangeNotifierProvider<PersonaAvatarViewModel>(
          create: (c) => PersonaAvatarViewModel(router: c.read<ColorRouter>()),
        ),
      ],
      child: const MainScreen(),
    );
  }
}

class ColorApp extends StatefulWidget {
  const ColorApp({super.key, required this.router});

  final GoRouter router;

  @override
  State<ColorApp> createState() => _ColorAppState();
}

class _ColorAppState extends State<ColorApp> with WidgetsBindingObserver {
  bool _hasUser = false;
  final AppLockSession _lock = AppLockSession();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkUser();
    _checkLockSettings();
  }

  Future<void> _checkLockSettings() async {
    final isLockEnabled = await AppLockService.instance.isLockEnabled();
    await SecureScreenService.setEnabled(isLockEnabled);
    if (mounted) {
      if (!isLockEnabled) {
        setState(_lock.onLockDisabled);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    AppColors.applyPlatformBrightness(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      unawaited(
        LocalTaskExecutor.instance.recordGracefulShutdown(
          reason: 'app_lifecycle_paused',
        ),
      );
      unawaited(AgentBackgroundTaskService.instance.onAppPaused());
      _lock.notePaused(DateTime.now());
      _checkLockSettingsBeforeLocking();
    } else if (state == AppLifecycleState.resumed) {
      unawaited(LocalTaskExecutor.instance.clearGracefulShutdownMarker());
      unawaited(AgentBackgroundTaskService.instance.onAppResumed());
      ColorRouter().scheduleAutoBackupCheck(trigger: 'foreground');
      _checkGracePeriod();
    } else if (state == AppLifecycleState.detached) {
      unawaited(
        LocalTaskExecutor.instance.recordGracefulShutdown(
          reason: 'app_lifecycle_detached',
        ),
      );
    }
  }

  Future<void> _checkLockSettingsBeforeLocking() async {
    final isLockEnabled = await AppLockService.instance.isLockEnabled();
    if (isLockEnabled && mounted) {
      setState(() {
        _lock.coverOnPause(lockEnabled: true);
      });
    }
  }

  Future<void> _checkGracePeriod() async {
    if (!mounted) return;
    setState(() {
      _lock.onResume(DateTime.now());
    });
  }

  Future<void> _checkUser() async {
    final hasUser = await UserStorage.hasUser();
    if (mounted) {
      setState(() {
        _hasUser = hasUser;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: UserStorage.localeNotifier,
      builder: (context, locale, _) {
        return SkinRebuildScope(
          builder: (context) => MaterialApp.router(
            title: 'C.O.L.O.R.',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: rootScaffoldMessengerKey,
            theme: AppTheme.lightTheme,
            themeMode: ThemeMode
                .light, // Unified light mode, disabling adaptive dark mode
            locale: locale,
            routerConfig: widget.router,
            builder: (context, child) {
              return PhoneWidthFrame(
                child: _AppActionReadiness(
                  canHandleActions: !_lock.isLocked,
                  child: Stack(
                    children: [
                      if (child != null) child,
                      if (_lock.isLocked && _hasUser)
                        _lock.requiresAuth
                            ? LockScreen(
                                onUnlock: () {
                                  setState(_lock.onUnlock);
                                },
                              )
                            : const PrivacyScreen(),
                    ],
                  ),
                ),
              );
            },
            localizationsDelegates: const [
              AppLocalizations.delegate,
              FlutterQuillLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        );
      },
    );
  }
}

class _AppActionReadiness extends InheritedWidget {
  const _AppActionReadiness({
    required this.canHandleActions,
    required super.child,
  });

  final bool canHandleActions;

  static bool of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_AppActionReadiness>()
            ?.canHandleActions ??
        true;
  }

  @override
  bool updateShouldNotify(_AppActionReadiness oldWidget) {
    return canHandleActions != oldWidget.canHandleActions;
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _currentTab = 0;
  bool _aiTabVisited = false;
  final GlobalKey<TimelineScreenState> _timelineKey =
      GlobalKey<TimelineScreenState>();
  final GlobalKey<KnowledgeBaseScreenState> _knowledgeBaseKey =
      GlobalKey<KnowledgeBaseScreenState>();
  final GlobalKey<MoodDiaryPageState> _moodKey =
      GlobalKey<MoodDiaryPageState>();
  final ColorRouter _colorRouter = ColorRouter();
  final EventBusService _eventBus = EventBusService.instance;
  Timer? _memoryButtonTapTimer;
  int _memoryButtonTapCount = 0;
  bool _isRestoringExternalBackup = false;
  bool _isImportingSharedFiles = false;
  Timer? _knowledgeBaseButtonTapTimer;
  int _knowledgeBaseButtonTapCount = 0;
  final Logger _logger = getLogger('MainScreen');

  bool _sidePanelOpen = false;
  final GlobalKey<TodoScreenState> _todoKey = GlobalKey<TodoScreenState>();
  final TodoViewModel _todoViewModel = TodoViewModel();
  StreamSubscription<TodoNotificationIntent>? _todoIntentSubscription;
  Future<void>? _todoInitFuture;
  bool _todoStarted = false;
  bool _isInvalidConfigDialogShowing = false;
  /// The "配置未完成" notice is shown at most once per app session. Background
  /// tasks (character replies, periodic agents, ...) can hit a missing LLM
  /// config repeatedly; re-showing the modal on every retry trapped the user
  /// in an endless popup loop.
  bool _invalidModelConfigDialogShown = false;

  bool _isErrorNotificationDialogShowing = false;
  bool _earlyUpdateCheckStarted = false;
  late final ShareIntentHandler _shareIntentHandler;
  StreamSubscription<String>? _appActionSubscription;
  StreamSubscription<WidgetAction>? _widgetActionSubscription;
  StreamSubscription<void>? _restoreSubscription;
  final List<WidgetAction> _pendingLockedWidgetActions = [];
  final List<TodoNotificationIntent> _pendingLockedTodoIntents = [];
  bool _canHandleAppActions = false;
  bool _hasRequestedInitialAppActionCheck = false;
  bool _isAppActionCheckScheduled = false;

  // Agent Button Position - REMOVED (Moved to Main App)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Init event bus connection and local DB (delay to ensure token is loaded)
    Future.delayed(AppDurations.sec1, () async {
      final userId = await UserStorage.getUserId();
      if (userId != null) {
        if (!AppDatabase.isInitialized) {
          await AppDatabase.init(userId);
        }
        unawaited(_ensureTodoInitialized());
        WidgetSnapshotService.instance.start();
      }
      _eventBus.connect();
    });

    // Health reads compete with Timeline first paint. Wait until the
    // home shell has had a chance to load cards.
    Future.delayed(AppDurations.sec5, () {
      if (!mounted) return;
      _logger.info('initState: Starting comprehensive health check...');
      _checkAndReportHealthData().catchError((error, stackTrace) {
        _logger.severe(
          '❌ Error in _checkAndReportHealthData: $error',
          error,
          stackTrace,
        );
      });
    });

    // Start auto input collection and quantity check
    _logger.info('initState: Starting Auto Input collection check...');

    _eventBus.addHandler(
      EventBusMessageType.invalidModelConfig,
      _handleInvalidModelConfig,
    );
    _eventBus.addHandler(
      EventBusMessageType.errorNotification,
      _handleErrorNotification,
    );

    _shareIntentHandler = ShareIntentHandler(
      logger: _logger,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      onSharedDraft: (data) {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _openQuickNoteEditor(
            initialDraftText: data.text,
            initialImages: data.images,
            initialImageOriginalFilenames: _originalFilenamesFromImages(
              data.images,
            ),
          );
        });
      },
      onBackupFileShared: _handleExternalBackupFile,
      onImportFilesShared: _handleSharedImportFiles,
    )..init();

    AppActionService.instance.attach();
    _appActionSubscription = AppActionService.instance.actionStream.listen((_) {
      _consumeAppActionIfReady(waitForLateAction: false);
    });
    _todoIntentSubscription = TodoActionService.instance.stream.listen((intent) {
      unawaited(_handleTodoIntent(intent));
    });
    TodoActionService.instance.attach();
    WidgetActionService.instance.attach();
    _widgetActionSubscription =
        WidgetActionService.instance.stream.listen((action) {
      unawaited(_handleWidgetAction(action));
    });
    _restoreSubscription = RestoreCoordinator.instance.onRestored.listen((_) {
      if (mounted) _handleDataRestored();
    });
    DayBoundary.notifier.addListener(_handleDayBoundaryChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        if (TodoActionService.instance.hasPendingIntent) {
          final pending = TodoActionService.instance.consumePending();
          if (pending != null) unawaited(_handleTodoIntent(pending));
        }
      }
    });
    _scheduleEarlyUpdateCheck();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final canHandleActions = _AppActionReadiness.of(context);
    _canHandleAppActions = canHandleActions;

    if (!_canHandleAppActions) return;
    _drainLockedActions();
    if (!_hasRequestedInitialAppActionCheck) {
      _hasRequestedInitialAppActionCheck = true;
      _consumeAppActionIfReady(waitForLateAction: true);
      return;
    }
    if (AppActionService.instance.hasPendingAction) {
      _consumeAppActionIfReady(waitForLateAction: false);
    }
  }

  /// Replays widget / todo notification intents that arrived while the app
  /// lock was covering the UI. They stay queued until the user unlocks.
  void _drainLockedActions() {
    if (!_canHandleAppActions) return;
    if (_pendingLockedWidgetActions.isNotEmpty) {
      final actions = List<WidgetAction>.of(_pendingLockedWidgetActions);
      _pendingLockedWidgetActions.clear();
      for (final action in actions) {
        unawaited(_handleWidgetAction(action));
      }
    }
    if (_pendingLockedTodoIntents.isNotEmpty) {
      final intents = List<TodoNotificationIntent>.of(
        _pendingLockedTodoIntents,
      );
      _pendingLockedTodoIntents.clear();
      for (final intent in intents) {
        unawaited(_handleTodoIntent(intent));
      }
    }
  }

  void _scheduleEarlyUpdateCheck() {
    final service = AppUpdateService.instance;
    if (!service.isSupported || _earlyUpdateCheckStarted) return;
    _earlyUpdateCheckStarted = true;
    Future.delayed(AppDurations.sec3, () {
      if (!mounted) return;
      unawaited(_checkEarlyUpdateInBackground());
    });
  }

  Future<void> _checkEarlyUpdateInBackground() async {
    final service = AppUpdateService.instance;
    if (!await service.shouldRunAutoCheck()) return;

    try {
      final settings = await service.loadSettings();
      final result = await service.checkForUpdate(manual: false);
      if (!mounted || result.status != AppUpdateCheckStatus.updateAvailable) {
        return;
      }

      final update = result.update!;
      if (settings.autoDownloadAndInstall) {
        await _downloadAndInstallEarlyUpdate(update);
      } else {
        _showEarlyUpdateDialog(update);
      }
    } catch (e, st) {
      _logger.warning('Early update check failed: $e', e, st);
    }
  }

  void _showEarlyUpdateDialog(AppUpdateInfo update) {
    final context = rootNavigatorKey.currentContext;
    if (context == null) return;

    showDialog<void>(
      context: context,
      builder: (context) {
        final notes = update.releaseNotes.trim();
        return AlertDialog(
          title: Text(UserStorage.l10n.earlyUpdateDialogTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  UserStorage.l10n.earlyUpdateFound(
                    update.versionName,
                    update.buildNumber,
                  ),
                ),
                if (notes.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s12),
                  Text(
                    UserStorage.l10n.earlyUpdateReleaseNotes,
                    style: AppTextStyles.weightSemiBold,
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  Text(notes, maxLines: 8, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(UserStorage.l10n.cancel),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                unawaited(_downloadAndInstallEarlyUpdate(update));
              },
              icon: const Icon(Icons.download, size: AppControlSizes.s18),
              label: Text(UserStorage.l10n.earlyUpdateDownloadAndInstall),
            ),
          ],
        );
      },
    );
  }

  Future<void> _downloadAndInstallEarlyUpdate(AppUpdateInfo update) async {
    final context = rootNavigatorKey.currentContext;
    if (context != null) {
      ToastHelper.showInfo(
        context,
        UserStorage.l10n.earlyUpdateDownloadingPercent(0),
      );
    }

    try {
      final download = await AppUpdateService.instance.downloadUpdate(update);
      final install = await AppUpdateService.instance.installUpdate(
        download.apkPath,
      );
      switch (install.status) {
        case AppUpdateInstallStatus.started:
          ToastHelper.showSuccessWithKey(
            rootScaffoldMessengerKey,
            UserStorage.l10n.earlyUpdateInstallStarted,
          );
        case AppUpdateInstallStatus.permissionRequired:
          ToastHelper.showInfoWithKey(
            rootScaffoldMessengerKey,
            UserStorage.l10n.earlyUpdateInstallPermissionRequired,
          );
        case AppUpdateInstallStatus.unsupported:
          break;
      }
    } catch (e) {
      if (e is AppUpdateWifiRequiredException) {
        ToastHelper.showInfoWithKey(
          rootScaffoldMessengerKey,
          UserStorage.l10n.earlyUpdateSkippedMobile,
        );
      } else {
        ToastHelper.showErrorWithKey(rootScaffoldMessengerKey, e);
      }
    }
  }

  void _handleInvalidModelConfig(EventBusMessage message) {
    if (!mounted) return;
    if (message is! InvalidModelConfigMessage) return;

    // Show at most once per session; repeated background failures stay silent.
    if (_isInvalidConfigDialogShowing || _invalidModelConfigDialogShown) {
      return;
    }

    final context = rootNavigatorKey.currentContext;
    if (context == null) return;

    _invalidModelConfigDialogShown = true;
    setState(() => _isInvalidConfigDialogShowing = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => InvalidModelConfigDialog(
        reason: message.reason,
        detail: message.detail,
        onKeepRecording: () {
          Navigator.of(context).pop();
          if (mounted) {
            setState(() => _isInvalidConfigDialogShowing = false);
          }
        },
        onTurnOnAi: () {
          Navigator.of(context).pop();
          if (mounted) {
            setState(() => _isInvalidConfigDialogShowing = false);
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AppConfig.enableColorModelService
                  ? const AiServiceSetupPage()
                  : const ModelConfigListPage(),
            ),
          );
        },
      ),
    ).then((_) {
      if (mounted) {
        setState(() => _isInvalidConfigDialogShowing = false);
      }
    });
  }

  void _handleErrorNotification(EventBusMessage message) {
    if (!mounted) return;
    if (message is! ErrorNotificationMessage) return;
    if (_isErrorNotificationDialogShowing) return;

    final context = rootNavigatorKey.currentContext;
    if (context == null) return;

    setState(() => _isErrorNotificationDialogShowing = true);

    final isAuthError = message.errorCategory == 'authenticationError';

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        title: Text(UserStorage.l10n.llmErrorDialogTitle),
        content: Text(message.errorMessage),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (mounted) {
                setState(() => _isErrorNotificationDialogShowing = false);
              }
            },
            child: Text(UserStorage.l10n.cancel),
          ),
          if (isAuthError)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (mounted) {
                  setState(() => _isErrorNotificationDialogShowing = false);
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AppConfig.enableColorModelService
                        ? const AiServiceSetupPage()
                        : const ModelConfigListPage(),
                  ),
                );
              },
              child: Text(UserStorage.l10n.goToModelConfig),
            ),
        ],
      ),
    ).then((_) {
      if (mounted) setState(() => _isErrorNotificationDialogShowing = false);
    });
  }

  Future<void> _handleAICoreButtonTap() async {
    if (!mounted) return;
    _openQuickNoteEditor();
  }

  Future<void> _openQuickNoteEditor({
    String? initialDraftText,
    int? initialCaretOffset,
    bool? autofocus,
    List<XFile> initialImages = const [],
    Map<String, String> initialImageOriginalFilenames = const {},
    List<XFile> initialVideos = const [],
    Map<String, String> initialVideoOriginalFilenames = const {},
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.92,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.s24),
            ),
            child: QuickNoteEditorPage(
              initialDraftText: initialDraftText,
              initialCaretOffset: initialCaretOffset,
              autofocus: autofocus,
              initialImages: initialImages,
              initialImageOriginalFilenames: initialImageOriginalFilenames,
              initialVideos: initialVideos,
              initialVideoOriginalFilenames: initialVideoOriginalFilenames,
            ),
          ),
        );
      },
    );
    if (result == true && mounted) {
      setState(() => _currentTab = 0);
      _timelineKey.currentState?.scrollToTopAndRefresh();
    }
  }

  Map<String, String> _originalFilenamesFromImages(List<XFile> images) {
    return {
      for (final image in images)
        if (image.name.trim().isNotEmpty) image.path: image.name,
    };
  }

  /// Check and report health data
  ///
  /// Flow:
  /// 1. Iterate all supported health data types
  /// 2. Check if report conditions are met (e.g. 30/60 min interval, permission, new data)
  /// 3. If met, aggregate data into dailySummary
  /// 4. If any new data, call API to report aggregated data
  /// 5. On success, update last report date for each type
  Future<void> _checkAndReportHealthData() async {
    try {
      _logger.info('=== Starting comprehensive health check ===');

      // Detect if previous pedometer access crashed the app — skip this launch only
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(PrefKeys.pedometerAttempting) == true) {
        _logger.warning(
          'Pedometer crash detected from previous launch, skipping this session',
        );
        await prefs.remove(PrefKeys.pedometerAttempting);
        // Set in-memory flag only — will retry on next app launch
        PedometerFetcher.skipThisSession = true;
      }

      final healthService = HealthService();
      Map<String, Map<String, dynamic>> dailySummary = {};

      // Use only the types registered in HealthService (Android: STEPS only,
      // iOS: all types). This respects the platform-specific strategy config.
      final typesToCheck = healthService.registeredTypes;

      // Skip health data collection if fitness permission is not granted
      // (permissions are now requested via System Authorization page)
      final fitnessStatus = Platform.isIOS
          ? await Permission.sensors.status
          : await Permission.activityRecognition.status;
      _logger.info('Fitness permission status: $fitnessStatus');
      if (!fitnessStatus.isGranted && !fitnessStatus.isLimited) {
        _logger.info(
          'Fitness permission not granted, skipping health data collection',
        );
        return;
      }

      _logger.info(
        'Types to check: ${typesToCheck.map((t) => t.name).toList()}',
      );
      Map<HealthDataType, dynamic> newlyFetchedData = {};

      for (var type in typesToCheck) {
        _logger.info('Checking and preparing $type...');
        final data = await healthService.checkAndPrepareData(type);
        if (data != null) {
          if (data is Map && data.isNotEmpty) {
            newlyFetchedData[type] = data;

            // Merge into dailySummary
            data.forEach((dateStr, val) {
              if (!dailySummary.containsKey(dateStr)) {
                dailySummary[dateStr] = {};
              }

              // Custom merging logic depends on the shape of data
              final typeName = type.name;
              if (val is Map) {
                // If it's already a map (like heart rate min/max), merge directly or nest
                if (type == HealthDataType.HEART_RATE ||
                    type == HealthDataType.RESTING_HEART_RATE) {
                  dailySummary[dateStr]![typeName.toLowerCase()] = val;
                } else if (type == HealthDataType.BLOOD_OXYGEN) {
                  dailySummary[dateStr]!['blood_oxygen'] = val;
                } else if (type == HealthDataType.SLEEP_ASLEEP) {
                  dailySummary[dateStr]!['sleep'] = val;
                } else {
                  dailySummary[dateStr]![typeName.toLowerCase()] = val;
                }
              } else if (val is List) {
                if (type == HealthDataType.BLOOD_PRESSURE_SYSTOLIC ||
                    type == HealthDataType.BLOOD_PRESSURE_DIASTOLIC) {
                  // Merge systolic and diastolic into a single 'blood_pressure' array based on the 'time' key
                  dailySummary[dateStr]!['blood_pressure'] ??= [];
                  List existing = dailySummary[dateStr]!['blood_pressure'];
                  for (var item in val) {
                    var found = existing.where(
                      (e) => e['time'] == item['time'],
                    );
                    if (found.isNotEmpty) {
                      found.first.addAll(item);
                    } else {
                      existing.add(Map<String, dynamic>.from(item));
                    }
                  }
                } else if (type == HealthDataType.WORKOUT) {
                  dailySummary[dateStr]!['workout'] = val;
                } else {
                  dailySummary[dateStr]![typeName.toLowerCase()] = val;
                }
              } else {
                // primitive like int/double
                dailySummary[dateStr]![typeName.toLowerCase()] = val;
              }
            });
          }
        }
      }

      if (dailySummary.isEmpty) {
        _logger.info('No new health data to report');
        return;
      }

      _logger.info(
        'Reporting health summary to server for ${dailySummary.length} days...',
      );
      final success = await _colorRouter.reportDailyHealthSummary(dailySummary);

      if (success) {
        _logger.info('✅ Successfully reported health summary.');
        // Mark success for all types that were fetched
        for (var entry in newlyFetchedData.entries) {
          await healthService.markReportSuccess(entry.key, entry.value);
        }
      } else {
        _logger.warning(
          '❌ Failed to report health summary to server, will retry next time',
        );
      }
    } catch (e, stackTrace) {
      _logger.severe(
        '❌ Failed to check and report health data: $e',
        e,
        stackTrace,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _memoryButtonTapTimer?.cancel();
    _knowledgeBaseButtonTapTimer?.cancel();
    _appActionSubscription?.cancel();
    _todoIntentSubscription?.cancel();
    TodoActionService.instance.detach();
    _widgetActionSubscription?.cancel();
    _restoreSubscription?.cancel();
    WidgetActionService.instance.detach();
    DayBoundary.notifier.removeListener(_handleDayBoundaryChanged);
    _todoViewModel.dispose();
    AppActionService.instance.detach();
    _shareIntentHandler.dispose();
    _eventBus.removeHandler(
      EventBusMessageType.invalidModelConfig,
      _handleInvalidModelConfig,
    );
    _eventBus.removeHandler(
      EventBusMessageType.errorNotification,
      _handleErrorNotification,
    );
    // Note: do not disconnect event bus here; other screens may still use it
    super.dispose();
  }

  /// Drops in-memory caches after a restore replaced storage underneath the
  /// running app. Preferences-backed state is reloaded by RestoreCoordinator.
  void _handleDataRestored() {
    _knowledgeBaseKey.currentState?.scrollToTopAndRefresh();
    _moodKey.currentState?.reload();
    if (_todoStarted) {
      unawaited(_todoViewModel.reload());
      unawaited(TodoReminderService.instance.syncAll());
    }
    WidgetSnapshotService.instance.scheduleSync();
  }

  /// Consume a pending app action (quick action or deep link) once the main UI
  /// is ready and the app-lock overlay is not active.
  void _consumeAppActionIfReady({required bool waitForLateAction}) {
    if (!_canHandleAppActions || _isAppActionCheckScheduled) return;
    _isAppActionCheckScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_canHandleAppActions) {
        _isAppActionCheckScheduled = false;
        return;
      }

      final action = waitForLateAction
          ? await AppActionService.instance.consumePendingAction()
          : AppActionService.instance.consumeIfPending();
      _isAppActionCheckScheduled = false;

      if (!mounted || !_canHandleAppActions) return;
      _handleAppAction(action);
    });
  }

  void _handleAppAction(String? action) {
    if (action == null) return;
    if (action == AppActionService.hourlyCheckInAction) {
      unawaited(_handleHourlyCheckInAction());
      return;
    }
    if (action != AppActionService.quickNoteAction) {
      _logger.info('Ignoring unsupported app action: $action');
      return;
    }

    _logger.info('Quick note app action: opening Super Agent');
    _openQuickNoteEditor(
      initialDraftText: AppActionService.instance.consumePendingDraftText(),
    );
  }

  /// Hourly check-in notification tap: continue today's `#每时统计` card in
  /// place editing when one exists, otherwise start a fresh quick note with
  /// the current time first and the tag at the bottom.
  Future<void> _handleHourlyCheckInAction() async {
    final now = DateTime.now();
    final cardId = await getLatestHourlyStatsCardIdForDay(
      LogicalDay.dateOf(now),
    );
    if (!mounted) return;

    if (cardId == null) {
      final draft = buildHourlyStatsQuickNoteDraft(now);
      _logger.info('Hourly check-in action: opening quick note draft.');
      await _openQuickNoteEditor(
        initialDraftText: draft.text,
        initialCaretOffset: draft.caretOffset,
        autofocus: true,
      );
      return;
    }

    final navigator = rootNavigatorKey.currentState;
    if (navigator == null) return;
    _logger.info('Hourly check-in action: editing latest card $cardId.');
    unawaited(
      navigator.push(
        MaterialPageRoute(
          builder: (_) => TimelineCardDetailScreen(
            cardId: cardId,
            autoStartEditing: true,
          ),
        ),
      ),
    );
  }

  Future<void> _handleExternalBackupFile(String backupFilePath) async {
    if (_isRestoringExternalBackup) return;
    _isRestoringExternalBackup = true;

    try {
      final backupInfo = await BackupService.inspectBackup(backupFilePath);
      if (!mounted) return;

      final confirmed = await _confirmExternalBackupRestore(backupInfo);
      if (confirmed != true || !mounted) return;

      await _restoreExternalBackup(backupInfo.path);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, UserStorage.l10n.restoreFailed(e));
      }
    } finally {
      _isRestoringExternalBackup = false;
    }
  }

  Future<void> _handleSharedImportFiles(List<String> filePaths) async {
    if (_isImportingSharedFiles) return;

    final importPaths = filePaths
        .where((path) => path.trim().isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (importPaths.isEmpty) return;

    _isImportingSharedFiles = true;
    try {
      if (!mounted) return;
      final confirmed = await _confirmSharedFileImport();
      if (confirmed != true || !mounted) return;

      await _importSharedFiles(importPaths);
    } catch (e, stackTrace) {
      _logger.severe('Error importing shared files: $e', e, stackTrace);
      if (mounted) {
        ToastHelper.showError(context, UserStorage.l10n.operationFailed(e));
      }
    } finally {
      _isImportingSharedFiles = false;
    }
  }

  Future<bool?> _confirmSharedFileImport() {
    final dialogContext = rootNavigatorKey.currentContext ?? context;

    return showAppConfirmDialog(
      dialogContext,
      title: UserStorage.l10n.dataImportTitle,
      message: UserStorage.l10n.dataImportDescription,
      confirmLabel: UserStorage.l10n.confirmImport,
      cancelLabel: UserStorage.l10n.cancel,
    );
  }

  Future<void> _importSharedFiles(List<String> filePaths) async {
    final dialogContext = rootNavigatorKey.currentContext ?? context;
    final rootNavigator = Navigator.of(dialogContext, rootNavigator: true);
    var statusText = UserStorage.l10n.dataImportImporting;
    StateSetter? setProgressState;
    var progressDialogOpen = false;

    showDialog<void>(
      context: dialogContext,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          setProgressState = setState;
          return AlertDialog(
            content: Row(
              children: [
                const SizedBox(
                  width: AppSpacing.s24,
                  height: AppSpacing.s24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(child: Text(statusText)),
              ],
            ),
          );
        },
      ),
    );
    progressDialogOpen = true;

    try {
      final result = await _colorRouter.importFilesToUserSettingsImported(
        filePaths,
        onProgress: (status) {
          setProgressState?.call(() {
            statusText = status;
          });
        },
      );

      if (!mounted || !rootNavigator.mounted) return;
      if (progressDialogOpen) {
        rootNavigator.pop();
        progressDialogOpen = false;
      }

      await result.when<Future<void>>(
        onOk: (importResult) async {
          ToastHelper.showSuccess(context, UserStorage.l10n.dataImportSuccess);
          await _chooseSharedImportProcessing(importResult);
        },
        onError: (error, _) async {
          ToastHelper.showError(
            context,
            UserStorage.l10n.operationFailed(error),
          );
        },
      );
    } catch (_) {
      if (mounted && rootNavigator.mounted && progressDialogOpen) {
        rootNavigator.pop();
      }
      rethrow;
    }
  }

  Future<void> _chooseSharedImportProcessing(FileImportResult result) async {
    final dialogContext = rootNavigatorKey.currentContext ?? context;
    final options = await showDialog<ImportProcessingOptions>(
      context: dialogContext,
      builder: (context) => ImportProcessingOptionsDialog(result: result),
    );

    if (!mounted || options == null) return;

    if (!options.hasProcessing) {
      ToastHelper.showSuccess(context, UserStorage.l10n.dataImportOnlyStored);
      return;
    }

    final viewModel = DataImportViewModel(router: _colorRouter);
    final queued = await viewModel.startSuperAgentProcessing(result, options);
    if (!mounted) return;

    if (queued) {
      ToastHelper.showSuccess(context, UserStorage.l10n.dataImportQueued);
    } else {
      ToastHelper.showError(
        context,
        UserStorage.l10n.operationFailed(
          viewModel.errorMessage ?? UserStorage.l10n.unknownError,
        ),
      );
    }
  }

  Future<bool?> _confirmExternalBackupRestore(BackupFileInfo backupInfo) {
    final dialogContext = rootNavigatorKey.currentContext ?? context;

    return showDialog<bool>(
      context: dialogContext,
      builder: (_) => BackupRestoreConfirmDialog(backupInfo: backupInfo),
    );
  }

  Future<void> _restoreExternalBackup(String backupFilePath) async {
    final dialogContext = rootNavigatorKey.currentContext ?? context;
    final rootNavigator = Navigator.of(dialogContext, rootNavigator: true);
    var statusText = UserStorage.l10n.restoreInProgress;
    StateSetter? setProgressState;

    showDialog<void>(
      context: dialogContext,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          setProgressState = setState;
          return AlertDialog(
            content: Row(
              children: [
                const SizedBox(
                  width: AppSpacing.s24,
                  height: AppSpacing.s24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(child: Text(statusText)),
              ],
            ),
          );
        },
      ),
    );

    try {
      await BackupService.restoreBackup(
        backupFilePath,
        onProgress: (status) {
          setProgressState?.call(() {
            statusText = status;
          });
        },
      );
      await RestoreCoordinator.instance.reloadAfterRestore();

      if (!mounted || !rootNavigator.mounted) return;
      rootNavigator.pop();
      await showDialog<void>(
        context: rootNavigator.context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text(UserStorage.l10n.restoreComplete),
          content: Text(UserStorage.l10n.restoreAppliedHint),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: Text(UserStorage.l10n.ok),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted && rootNavigator.mounted) {
        rootNavigator.pop();
      }
      rethrow;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Reset consumed-action dedup so the same shortcut can be triggered
      // on the next foreground session.
      AppActionService.instance.resetConsumed();
    }
    // when app enters foreground, ensure event bus is connected
    if (state == AppLifecycleState.resumed) {
      if (!_eventBus.isConnected) {
        _eventBus.connect();
      }
      if (_todoStarted) {
        unawaited(TodoReminderService.instance.syncAll());
      }
      // Consume any app action that arrived while in background. Use a
      // synchronous check because platform callbacks normally fire before
      // resumed; foreground link events are handled by actionStream.
      if (_canHandleAppActions && AppActionService.instance.hasPendingAction) {
        _consumeAppActionIfReady(waitForLateAction: false);
      }
      WidgetSnapshotService.instance.scheduleSync();
    }
  }

  Future<void> _handleWidgetAction(WidgetAction action) async {
    if (!_canHandleAppActions && action.kind != WidgetActionKind.refresh) {
      _pendingLockedWidgetActions.add(action);
      return;
    }
    switch (action.kind) {
      case WidgetActionKind.edit:
        final widgetId = action.widgetId;
        if (widgetId == null) return;
        await _ensureTodoInitialized();
        if (!mounted) return;
        final sheetContext = rootNavigatorKey.currentContext;
        if (sheetContext == null || !sheetContext.mounted) return;
        await showWidgetEditorSheet(
          context: sheetContext,
          widgetId: widgetId.toString(),
        );
        unawaited(WidgetSnapshotService.instance.syncNow());
      case WidgetActionKind.openTodo:
        await _ensureTodoInitialized();
        if (!mounted) return;
        final itemId = action.itemId;
        DateTime day = DateTime.now();
        if (itemId != null) {
          final item = await TodoRepository.instance.getItem(itemId);
          if (item != null && !item.longTerm) day = item.startDate;
        }
        if (!mounted) return;
        if (_currentTab != 1) setState(() => _currentTab = 1);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _todoKey.currentState?.showDate(day);
        });
      case WidgetActionKind.openGoal:
        final goalId = action.itemId;
        if (goalId == null) return;
        final navigator = rootNavigatorKey.currentState;
        if (navigator == null) return;
        await navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => GoalDetailPage(goalId: goalId),
          ),
        );
      case WidgetActionKind.refresh:
        unawaited(WidgetSnapshotService.instance.syncNow());
      case WidgetActionKind.unknown:
        _logger.info('Ignoring unknown widget action: ${action.rawAction}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final overlayIconBrightness =
        AppColors.isNight ? Brightness.light : Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: overlayIconBrightness,
        systemNavigationBarContrastEnforced: false,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: overlayIconBrightness,
      ),
      child: Scaffold(
        extendBody: true,
        resizeToAvoidBottomInset: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: [
            // Main content wrapped in SafeArea
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Expanded(
                    child: IndexedStack(
                      index: _currentTab,
                      children: [
                        TimelineScreen(
                          key: _timelineKey,
                          viewModel: context.read<TimelineViewModel>(),
                          insightViewModel: context.read<InsightViewModel>(),
                          onInputTap: () {
                            _openQuickNoteEditor();
                          },
                          onOpenSidePanel: _openSidePanel,
                        ),
                        TodoScreen(
                          key: _todoKey,
                          viewModel: _todoViewModel,
                        ),
                        MoodDiaryPage(key: _moodKey, embedded: true),
                        KnowledgeBaseScreen(
                          key: _knowledgeBaseKey,
                          viewModel: context.read<KnowledgeBaseViewModel>(),
                        ),
                        _aiTabVisited
                            ? const AiChatTab()
                            : const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Floating bottom bar overlay
            _buildBottomBar(),

            if (_sidePanelOpen)
              Positioned.fill(
                child: TimelineSidePanel(
                  viewModel: context.read<TimelineViewModel>(),
                  personaAvatarViewModel:
                      context.read<PersonaAvatarViewModel>(),
                  onClose: _closeSidePanel,
                  onInsightTap: _handleSidePanelInsightTap,
                  onTagTap: _handleSidePanelTagTap,
                  onCalendarTap: _handleSidePanelCalendarTap,
                  onFriendTap: _handleSidePanelFriendTap,
                  onSummaryTap: _handleSidePanelSummaryTap,
                  onRemindersTap: _handleSidePanelRemindersTap,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openSidePanel() {
    if (_currentTab != 0 || _sidePanelOpen) return;
    setState(() => _sidePanelOpen = true);
  }

  void _closeSidePanel() {
    if (!_sidePanelOpen) return;
    setState(() => _sidePanelOpen = false);
  }

  void _handleSidePanelInsightTap() {
    if (_currentTab != 0) {
      setState(() => _currentTab = 0);
    }
    _closeSidePanel();
    _timelineKey.currentState?.showInsight();
  }

  void _handleSidePanelTagTap(String tag) {
    if (_currentTab != 0) {
      setState(() => _currentTab = 0);
    }
    _timelineKey.currentState?.applyTagFilter(tag);
  }

  void _handleSidePanelSummaryTap() {
    _closeSidePanel();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(child: const SummaryScreen()),
        ),
      ),
    );
  }

  void _handleSidePanelCalendarTap() {
    _closeSidePanel();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AggregateCalendarPage(
          onOpenTodoDay: _openTodoDayFromCalendar,
          onOpenMoodDay: _openMoodDayFromCalendar,
        ),
      ),
    );
  }

  void _handleSidePanelFriendTap(CharacterModel character) {
    _closeSidePanel();
    context.push('${AppRoutes.personaChat}/${character.id}');
  }

  void _openTodoDayFromCalendar(DateTime day) {
    unawaited(_ensureTodoInitialized());
    if (!mounted) return;
    if (_currentTab != 1) setState(() => _currentTab = 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _todoKey.currentState?.showDate(day);
    });
  }

  void _openMoodDayFromCalendar(String dayKey) {
    if (!mounted) return;
    if (_currentTab != 2) setState(() => _currentTab = 2);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = _moodKey.currentState;
      if (state != null) unawaited(state.showDay(dayKey));
    });
  }

  void _handleSidePanelRemindersTap() {
    _closeSidePanel();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const HourlyCheckInSettingsPage(),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: MainBottomBar(
        currentTab: _currentTab,
        onTimelineTap: _handleTimelineTabTap,
        onTodoTap: _handleTodoTabTap,
        onMoodTap: _handleMoodTabTap,
        onLibraryTap: _handleLibraryTabTap,
        onAiTap: _handleAiTabTap,
        onQuickNoteTap: _handleAICoreButtonTap,
      ),
    );
  }

  Future<void> _ensureTodoInitialized() {
    return _todoInitFuture ??= _initializeTodo();
  }

  Future<void> _initializeTodo() async {
    try {
      final userId = await UserStorage.getUserId();
      if (userId == null || userId.isEmpty) return;
      if (!AppDatabase.isInitialized) {
        await AppDatabase.init(userId);
      }
      TodoRepository.instance.onRemindersChanged =
          TodoReminderService.instance.syncAll;
      if (!_todoStarted) {
        await _todoViewModel.start();
        _todoStarted = true;
      }
      await TodoReminderService.instance.syncAll();
    } catch (e, st) {
      _todoInitFuture = null;
      _logger.warning('Todo initialization failed: $e', st);
    }
  }

  void _handleDayBoundaryChanged() {
    if (!mounted) return;
    setState(() {});
    _timelineKey.currentState?.scrollToTopAndRefresh();
    WidgetSnapshotService.instance.scheduleSync();
    if (_todoStarted) {
      unawaited(TodoReminderService.instance.syncAll());
    }
  }

  Future<void> _handleTodoIntent(TodoNotificationIntent intent) async {
    if (!_canHandleAppActions) {
      _pendingLockedTodoIntents.add(intent);
      return;
    }
    await _ensureTodoInitialized();
    if (!mounted) return;
    setState(() => _currentTab = 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = _todoKey.currentState;
      if (state != null) unawaited(state.handleIntent(intent));
    });
  }

  void _handleTodoTabTap() {
    if (_currentTab != 1) {
      setState(() => _currentTab = 1);
    }
    unawaited(_ensureTodoInitialized());
    if (_todoStarted) {
      unawaited(_todoViewModel.reload());
    }
  }

  void _handleTimelineTabTap() {
    _memoryButtonTapCount++;
    if (_memoryButtonTapCount == 1) {
      setState(() => _currentTab = 0);
      _memoryButtonTapTimer?.cancel();
      _memoryButtonTapTimer = Timer(AppDurations.ms300, () {
        _memoryButtonTapCount = 0;
      });
    } else if (_memoryButtonTapCount == 2) {
      _memoryButtonTapTimer?.cancel();
      _memoryButtonTapCount = 0;
      if (_currentTab == 0) {
        _timelineKey.currentState?.scrollToTopAndRefresh();
      }
    }
  }

  void _handleLibraryTabTap() {
    _knowledgeBaseButtonTapCount++;
    if (_knowledgeBaseButtonTapCount == 1) {
      setState(() => _currentTab = 3);
      unawaited(context.read<KnowledgeBaseViewModel>().ensureLoaded());
      _knowledgeBaseButtonTapTimer?.cancel();
      _knowledgeBaseButtonTapTimer = Timer(
        AppDurations.ms300,
        () {
          _knowledgeBaseButtonTapCount = 0;
        },
      );
    } else if (_knowledgeBaseButtonTapCount == 2) {
      _knowledgeBaseButtonTapTimer?.cancel();
      _knowledgeBaseButtonTapCount = 0;
      if (_currentTab == 3) {
        _knowledgeBaseKey.currentState?.scrollToTopAndRefresh();
      }
    }
  }

  void _handleMoodTabTap() {
    if (_currentTab != 2) {
      setState(() => _currentTab = 2);
    }
    _moodKey.currentState?.reload();
  }

  void _handleAiTabTap() {
    setState(() {
      _currentTab = 4;
      _aiTabVisited = true;
    });
  }
}
