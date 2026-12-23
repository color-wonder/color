import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:color/config/app_config.dart';
import 'package:color/domain/models/timeline_card_model.dart';
import 'package:color/db/app_database.dart';
import 'package:color/ui/card_attachments/card_attachment_data.dart';
import 'package:color/ui/card_attachments/card_attachment_factory.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/html_webview_card.dart';
import 'package:color/ui/core/widgets/viewport_gated.dart';
import 'package:color/ui/main_screen/widgets/action_center_sheet.dart';

import 'package:color/ui/core/cards/native_card_factory.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/ui/core/cards/card_action_notification.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/ui/timeline/view_models/timeline_viewmodel.dart';
import 'package:color/ui/timeline/widgets/timeline_card_detail_screen.dart';
import 'package:color/ui/timeline/widgets/timeline_model_config_banner.dart';
import 'package:color/ui/settings/widgets/personal_center_screen.dart';
import 'package:color/ui/insight/view_models/insight_viewmodel.dart';
import 'package:color/ui/insight/widgets/insight_page.dart';
import 'package:color/ui/insight/widgets/insight_detail_page.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/permission_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/ui/settings/widgets/ai_service_setup_page.dart';
import 'package:color/ui/settings/widgets/model_config_list_page.dart';
import 'package:color/ui/settings/widgets/system_authorization_page.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/widgets/color_brand_title.dart';
import 'package:color/ui/core/widgets/character_avatar.dart';
import 'package:color/ui/core/widgets/app_month_calendar.dart';
import 'package:color/ui/core/widgets/date_filter_chip.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/pref_keys.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/app_button.dart';

/// Timeline screen - main memory view. Receives [viewModel] and [insightViewModel] from parent (Compass-style).
class TimelineScreen extends StatefulWidget {
  final TimelineViewModel viewModel;
  final InsightViewModel insightViewModel;
  final VoidCallback onInputTap;
  final VoidCallback? onRefreshAction;

  /// Opens the left side panel (tags / insights / mood diary). Wired by the
  /// main screen; the panel itself lives there so it can cover the bottom bar.
  final VoidCallback? onOpenSidePanel;

  const TimelineScreen({
    super.key,
    required this.viewModel,
    required this.insightViewModel,
    required this.onInputTap,
    this.onRefreshAction,
    this.onOpenSidePanel,
  });

  @override
  State<TimelineScreen> createState() => TimelineScreenState();
}

class TimelineScreenState extends State<TimelineScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _searchText = '';
  bool _calendarExpanded = false;
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  String? _userAvatar;
  bool _showFitnessBanner = false;
  bool _welcomeCardDismissed = true;
  double _sidePanelSwipeDx = 0;

  /// Scroll to top and refresh timeline (called from main screen).
  void scrollToTopAndRefresh() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: AppDurations.ms300,
        curve: Curves.easeOut,
      );
    }
    if (mounted) {
      widget.viewModel.refresh();
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    EventBusService.instance.addHandler(
      EventBusMessageType.profileUpdated,
      _handleProfileUpdated,
    );
    _loadUserAvatar();
    _checkFitnessBanner();
    _loadWelcomeCardState();
  }

  Future<void> _loadWelcomeCardState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dismissed = prefs.getBool(PrefKeys.welcomeCardDismissed) ?? false;
      if (!mounted || dismissed == _welcomeCardDismissed) return;
      setState(() => _welcomeCardDismissed = dismissed);
    } catch (_) {
      // Welcome card state is best effort; keep the default on failure.
    }
  }

  Future<void> _dismissWelcomeCard() async {
    setState(() => _welcomeCardDismissed = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(PrefKeys.welcomeCardDismissed, true);
    } catch (_) {
      // Ignore persistence failures; the card stays hidden for this session.
    }
  }

  void _openWelcomeAiSetup() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AppConfig.enableColorModelService
            ? const AiServiceSetupPage()
            : const ModelConfigListPage(),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    final l10n = UserStorage.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      child: AppSurface(
        key: const Key('timeline_welcome_card'),
        padding: const EdgeInsets.all(AppSpacing.s20),
        color: AppColors.cardBackground,
        radius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowCard,
            blurRadius: 16,
            offset: const Offset(0, AppSpacing.xs),
          ),
        ],
        child: Semantics(
          container: true,
          label: l10n.welcomeToColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.welcomeToColor,
                style: AppTextStyles.size17.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.welcomeEmptySubtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.size14.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.s20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  AppButton(
                    key: const Key('welcome_use_local'),
                    label: l10n.welcomeUseLocal,
                    variant: AppButtonVariant.outline,
                    onPressed: _dismissWelcomeCard,
                  ),
                  AppButton(
                    key: const Key('welcome_setup_ai'),
                    label: l10n.welcomeSetupAi,
                    variant: AppButtonVariant.outline,
                    onPressed: _openWelcomeAiSetup,
                  ),
                  AppButton(
                    key: const Key('welcome_first_record'),
                    label: l10n.welcomeFirstRecord,
                    onPressed: widget.onInputTap,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _checkFitnessBanner() async {
    // Fitness permission banner is temporarily hidden — may be re-enabled in the future.
    return;
    // ignore: dead_code
    final prefs = await SharedPreferences.getInstance();
    final dismissed = prefs.getBool(PrefKeys.fitnessBannerDismissed) ?? false;
    if (dismissed) {
      if (mounted && _showFitnessBanner) {
        setState(() => _showFitnessBanner = false);
      }
      return;
    }
    final granted = await PermissionUtils.isFitnessPermissionGranted();
    if (mounted && _showFitnessBanner != !granted) {
      setState(() => _showFitnessBanner = !granted);
    }
  }

  Future<void> _dismissFitnessBanner() async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: UserStorage.l10n.fitnessDismissTitle,
      message: UserStorage.l10n.fitnessDismissMessage,
      confirmLabel: UserStorage.l10n.skipAnyway,
      cancelLabel: MaterialLocalizations.of(context).cancelButtonLabel,
      destructive: true,
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PrefKeys.fitnessBannerDismissed, true);
    if (mounted) {
      setState(() => _showFitnessBanner = false);
    }
  }

  Future<void> _loadUserAvatar() async {
    final avatar = await ColorRouter().getUserAvatar();
    if (mounted) {
      setState(() => _userAvatar = avatar);
    }
  }

  void _handleProfileUpdated(EventBusMessage message) {
    if (mounted) {
      _loadUserAvatar();
    }
  }

  @override
  void dispose() {
    EventBusService.instance.removeHandler(
      EventBusMessageType.profileUpdated,
      _handleProfileUpdated,
    );
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final vm = widget.viewModel;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      if (!vm.isLoading && vm.hasMore) {
        vm.loadMore();
      }
    }
  }

  /// Opens the standalone Insights page.
  void showInsight() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InsightPage(viewModel: widget.insightViewModel),
      ),
    );
  }

  /// Applies the `all` filter (clears tag, date and search) or a tag filter
  /// from the side panel.
  void applyTagFilter(String tag) {
    final vm = widget.viewModel;
    vm.setViewMode(TimelineViewMode.timeline);
    if (tag == 'all') {
      vm.clearFilters();
      _searchController.clear();
      if (_searchText.isNotEmpty) {
        setState(() => _searchText = '');
      }
    } else {
      vm.setActiveFilter(tag);
    }
    unawaited(vm.loadCards(refresh: true));
  }

  void _onSearchChanged(String value) {
    setState(() => _searchText = value);
    _searchDebounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _applySearch('');
      return;
    }
    _searchDebounce = Timer(
      AppDurations.ms300,
      () => _applySearch(trimmed),
    );
  }

  void _applySearch(String query) {
    final vm = widget.viewModel;
    if (vm.searchQuery == query) return;
    vm.setSearchQuery(query);
    unawaited(vm.loadCards(refresh: true));
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() => _searchText = '');
    _applySearch('');
  }

  void _toggleCalendar() {
    setState(() {
      _calendarExpanded = !_calendarExpanded;
      if (_calendarExpanded) {
        final base = widget.viewModel.selectedDate ?? DateTime.now();
        _focusedMonth = DateTime(base.year, base.month);
      }
    });
  }

  void _changeCalendarMonth(int delta) {
    setState(() => _focusedMonth = shiftCalendarMonth(_focusedMonth, delta));
  }

  void _selectCalendarDay(DateTime day) {
    final vm = widget.viewModel;
    final current = vm.selectedDate;
    final sameDay = current != null && dateKey(current) == dateKey(day);
    vm.setSelectedDate(sameDay ? null : day);
    setState(() {
      if (!sameDay) {
        _focusedMonth = DateTime(day.year, day.month);
      }
      _calendarExpanded = false;
    });
    unawaited(vm.loadCards(refresh: true));
  }

  void _clearDateFilter() {
    widget.viewModel.setSelectedDate(null);
    unawaited(widget.viewModel.loadCards(refresh: true));
  }

  Widget _buildChromeHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20, AppSpacing.s20, AppSpacing.s20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Row(
              children: [
                if (widget.onOpenSidePanel != null) ...[
                  GestureDetector(
                    key: const Key('timeline_menu_button'),
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onOpenSidePanel,
                    child: SizedBox(
                      width: AppSpacing.s36,
                      height: AppSpacing.s36,
                      child: Icon(
                        Icons.menu_rounded,
                        size: AppControlSizes.s22,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s4),
                ],
                const Flexible(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: ColorBrandTitle(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Header actions: notification, companion, user avatar
          SizedBox(
            height: AppSpacing.s36,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Notification button
                if (AppDatabase.isInitialized)
                  ListenableBuilder(
                    listenable: widget.viewModel,
                    builder: (context, _) {
                      final pendingCount =
                          widget.viewModel.pendingAttachmentCount;
                      return GestureDetector(
                        onTap: () {
                          if (pendingCount > 0) {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => const ActionCenterSheet(),
                            );
                          } else {
                            ToastHelper.showSuccess(context,
                                UserStorage.l10n.noPendingActionsToast);
                          }
                        },
                        child: SizedBox(
                          width: AppSpacing.s36,
                          height: AppSpacing.s36,
                          child: Stack(
                            children: [
                              Center(
                                child: SvgPicture.asset(
                                  'assets/icons/notification_bell.svg',
                                  width: 19,
                                  height: 20,
                                ),
                              ),
                              if (pendingCount > 0)
                                PositionedDirectional(
                                  top: 6,
                                  end: 6,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(width: AppSpacing.s6),
                // Avatar button
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet<String>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const PersonalCenterScreen(),
                    ).then((message) {
                      _checkFitnessBanner();
                      _loadUserAvatar();
                      if (!mounted || message == null) return;
                      ToastHelper.showInfo(context, message);
                    });
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.avatarPaperBg,
                      border: Border.all(
                        color: AppColors.border,
                        width: 1,
                      ),
                    ),
                    child: CharacterAvatar(
                      avatar: _userAvatar ?? UserStorage.defaultAvatarSeed,
                      name: '',
                      size: 32,
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchArea() {
    final l10n = UserStorage.l10n;
    final vm = widget.viewModel;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s12,
        AppSpacing.s20,
        AppSpacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('timeline_search_field'),
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  style: AppTextStyles.size14
                      .copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: l10n.timelineSearchHint,
                    hintStyle: AppTextStyles.size14
                        .copyWith(color: AppColors.textTertiary),
                    prefixIcon: Icon(
                      Icons.search,
                      size: AppControlSizes.iconMd,
                      color: AppColors.textTertiary,
                    ),
                    suffixIcon: _searchText.isEmpty
                        ? null
                        : IconButton(
                            key: const Key('timeline_search_clear'),
                            icon: Icon(
                              Icons.close_rounded,
                              size: AppControlSizes.s18,
                              color: AppColors.textTertiary,
                            ),
                            onPressed: _clearSearch,
                          ),
                    filled: true,
                    fillColor: AppColors.cardBackground,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.s14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.s14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              IconButton(
                key: const Key('timeline_calendar_button'),
                tooltip: l10n.calendar,
                onPressed: _toggleCalendar,
                icon: Icon(
                  Icons.calendar_month_outlined,
                  color: _calendarExpanded || vm.selectedDate != null
                      ? AppColors.primary
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: AppDurations.ms200,
            curve: Curves.easeOut,
            child: _calendarExpanded
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s8),
                    child: AppSurface(
                      key: const Key('timeline_calendar_panel'),
                      padding: const EdgeInsets.all(AppSpacing.s12),
                      radius: AppRadius.xlAll,
                      color: AppColors.cardBackground,
                      border: Border.all(color: AppColors.border),
                      child: AppMonthCalendar(
                        month: _focusedMonth,
                        selectedDay: vm.selectedDate,
                        today: DateTime.now(),
                        onSelectDay: _selectCalendarDay,
                        onPreviousMonth: () => _changeCalendarMonth(-1),
                        onNextMonth: () => _changeCalendarMonth(1),
                        dayKeyPrefix: 'timeline_calendar_day',
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          if (vm.selectedDate != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: DateFilterChip(
                  key: const Key('timeline_date_chip'),
                  date: vm.selectedDate!,
                  onClear: _clearDateFilter,
                  clearButtonKey: const Key('timeline_date_chip_clear'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildChromeHeader(),
        ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) => _buildSearchArea(),
        ),
        const SizedBox(height: AppSpacing.s8),
        Expanded(
          child: ListenableBuilder(
            listenable:
                Listenable.merge([widget.viewModel, widget.viewModel.load]),
            builder: (context, _) {
              final vm = widget.viewModel;
              return Column(
                children: [
                  TimelineModelConfigBanner(
                    onConfigureTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AppConfig.enableColorModelService
                                  ? const AiServiceSetupPage()
                                  : const ModelConfigListPage(),
                        ),
                      );
                    },
                  ),
                  if (_showFitnessBanner)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s24, 0, AppSpacing.s24, AppSpacing.s12),
                      child: AppSurface(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s16,
                            vertical: AppSpacing.s14),
                        radius: BorderRadius.circular(AppRadius.s16),
                        border: Border.all(
                            color:
                                AppColors.cardBackground.withValues(alpha: 0.6),
                            width: 0.5,
                          ),
                        boxShadow: [
                            BoxShadow(
                              color: AppColors.shadowCard,
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                            BoxShadow(
                              color: AppColors.success.withValues(alpha: 0.08),
                              blurRadius: 24,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.cardBackground.withValues(alpha: 0.92),
                              AppColors.cardBackground.withValues(alpha: 0.82),
                            ],
                          ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const SystemAuthorizationPage(),
                                  ),
                                ).then((_) {
                                              _checkFitnessBanner();
                                });
                              },
                              child: AppSurface(
                                width: 36,
                                height: 36,
                                padding: EdgeInsets.zero,
                                radius: BorderRadius.circular(AppRadius.s10),
                                gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.successLight,
                                      AppColors.success,
                                    ],
                                  ),
                                child: Icon(Icons.favorite_rounded,
                                    size: AppControlSizes.s18, color: AppColors.onPrimary),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const SystemAuthorizationPage(),
                                    ),
                                  ).then((_) {
                                                  _checkFitnessBanner();
                                  });
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      UserStorage.l10n.enableFitness,
                                      style: AppTextStyles.size14.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                          letterSpacing: -0.2),
                                    ),
                                    const SizedBox(height: AppSpacing.s2),
                                    Text(
                                      UserStorage.l10n.fitnessBannerMessage,
                                      style: AppTextStyles.size12.copyWith(
                                          color: AppColors.textSecondary
                                              .withValues(alpha: 0.9),
                                          height: 1.3),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            GestureDetector(
                              onTap: _dismissFitnessBanner,
                              child: AppSurface(
                                width: 28,
                                height: 28,
                                padding: EdgeInsets.zero,
                                color: AppColors.textTertiary
                                      .withValues(alpha: 0.1),
                                radius: BorderRadius.circular(AppRadius.s8),
                                child: Icon(Icons.close_rounded,
                                    size: AppControlSizes.s14, color: AppColors.textTertiary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // Content
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onHorizontalDragStart: (_) => _sidePanelSwipeDx = 0,
                      onHorizontalDragUpdate: (details) =>
                          _sidePanelSwipeDx += details.delta.dx,
                      onHorizontalDragEnd: (_) {
                        final dx = _sidePanelSwipeDx;
                        _sidePanelSwipeDx = 0;
                        if (dx > AppSpacing.s48 &&
                            widget.onOpenSidePanel != null) {
                          widget.onOpenSidePanel!.call();
                        }
                      },
                      child: NotificationListener<CardActionNotification>(
                        onNotification: (notification) {
                          final action = notification.action;
                          if (action['action'] == 'filter_tag' &&
                              action['tag'] != null) {
                            final tag = action['tag'] as String;
                            if (tag == 'insight') {
                              showInsight();
                            } else {
                              applyTagFilter(tag);
                            }
                            return true;
                          } else if (action['action'] == 'navigate_to_card' &&
                              action['card_id'] != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => InsightDetailPage(
                                    id: action['card_id'] as String),
                              ),
                            );
                            return true;
                          } else if (action['action'] == 'refresh_timeline') {
                            vm.refresh();
                            return true;
                          } else if (action['action'] == 'delete_card' &&
                              action['card_id'] != null) {
                            vm.removeCardById(action['card_id'] as String);
                            return true;
                          }
                          return false;
                        },
                        child: _buildTimelineBody(vm),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineBody(TimelineViewModel vm) {
    if ((vm.isLoading || vm.load.running) && vm.cards.isEmpty) {
      return const Center(child: AgentLogoLoading(size: 72));
    }

    return _buildTimelineContent(vm);
  }

  Widget _buildTimelineContent(TimelineViewModel vm) {
    if (vm.errorMessage != null) {
      return RefreshIndicator(
        onRefresh: () async {
          await vm.refresh();
          widget.onRefreshAction?.call();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off, size: AppControlSizes.s48, color: AppColors.textTertiary),
                  const SizedBox(height: AppSpacing.s12),
                  Text(
                    vm.errorMessage!,
                    style: AppTextStyles.size14
                        .copyWith(color: AppColors.textTertiary),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  ElevatedButton(
                    onPressed: () => vm.loadCards(refresh: true),
                    child: Text(UserStorage.l10n.reload),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (!AppDatabase.isInitialized) {
      return _buildTimelineList(vm);
    }

    if (vm.cards.isEmpty && (vm.isLoading || vm.load.running)) {
      return const Center(child: AgentLogoLoading(size: 72));
    }
    return _buildTimelineList(vm);
  }

  Widget _buildTimelineList(
    TimelineViewModel vm,
  ) {
    final entries = _buildTimelineFeedEntries(vm);

    if (entries.isEmpty) {
      final filteredEmpty = vm.isSearching ||
          vm.selectedDate != null ||
          vm.activeFilter != 'all';
      return RefreshIndicator(
        onRefresh: () async {
          await vm.refresh();
          widget.onRefreshAction?.call();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (filteredEmpty)
                    Text(
                      UserStorage.l10n.timelineEmptyFilter,
                      style: AppTextStyles.size15.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    )
                  else if (!_welcomeCardDismissed) ...[
                    _buildWelcomeCard(),
                  ] else ...[
                    const Text(
                      '📝',
                      style: AppTextStyles.size48,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      UserStorage.l10n.nothingHere,
                      style: AppTextStyles.size17.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          letterSpacing: -0.2),
                    ),
                    const SizedBox(height: AppSpacing.s6),
                    Text(
                      UserStorage.l10n.nothingHereHint,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.size14.copyWith(
                          color: AppColors.textTertiary, height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await vm.refresh();
        widget.onRefreshAction?.call();
      },
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s220),
        cacheExtent: 400,
        itemCount: entries.length + (vm.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= entries.length) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.s16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final entry = entries[index];
          final card = entry.card;
          return TimelineEntryItem(
            key: ValueKey(card.id),
            card: card,
            attachments: vm.attachments[card.id] ?? const [],
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TimelineCardDetailScreen(
                    cardId: card.id,
                  ),
                ),
              );
              if (!mounted) return;
              if (result == true) {
                vm.loadCards(refresh: true);
              } else if (result is Map &&
                  result['action'] == 'filter_tag' &&
                  result['tag'] != null) {
                vm.setActiveFilter(result['tag'] as String);
                vm.loadCards(refresh: true);
              }
            },
          );
        },
      ),
    );
  }

  List<_TimelineFeedEntry> _buildTimelineFeedEntries(
    TimelineViewModel vm,
  ) {
    final entries = <_TimelineFeedEntry>[
      for (var i = 0; i < vm.cards.length; i++)
        _TimelineFeedEntry(card: vm.cards[i]),
    ];
    return entries;
  }
}

class _TimelineFeedEntry {
  const _TimelineFeedEntry({
    required this.card,
  });

  final TimelineCardModel card;
}

class TimelineEntryItem extends StatefulWidget {
  final TimelineCardModel card;
  final VoidCallback onTap;
  final List<CardAttachmentData> attachments;

  const TimelineEntryItem({
    super.key,
    required this.card,
    required this.onTap,
    required this.attachments,
  });

  @override
  State<TimelineEntryItem> createState() => _TimelineEntryItemState();
}

class _TimelineEntryItemState extends State<TimelineEntryItem> {
  bool _isClassicMode = false;

  void _toggleClassicMode() {
    setState(() {
      _isClassicMode = !_isClassicMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final onTap = widget.onTap;

    // Determine the template config list to display
    List<UiConfig> displayConfigs = [];

    if (_isClassicMode) {
      // Use classic_card template
      final audioAssets = card.assets?.where((a) => a.isAudio).toList() ?? [];
      displayConfigs.add(UiConfig(
        templateId: 'classic_card',
        data: <String, dynamic>{
          'content': card.rawText ?? '',
          'images':
              card.assets?.where((a) => a.isImage).map((a) => a.url).toList() ??
                  [],
          'audioUrl': audioAssets.isNotEmpty ? audioAssets.first.url : null,
          'tags': card.tags,
        },
      ));
    } else {
      // Use the original template config list
      displayConfigs = card.uiConfigs;
    }

    final isAlreadyClassic = card.uiConfigs.length == 1 &&
        card.uiConfigs.first.templateId == 'classic_card';

    final canToggleClassic = !isAlreadyClassic;

    // Check for single compact card
    bool isSingleCompactCard = false;
    if (displayConfigs.length == 1 && !_isClassicMode) {
      final config = displayConfigs.first;
      if (config.templateId == 'compact_card' ||
          config.templateId == 'compact') {
        isSingleCompactCard = true;
      }
    }

    if (isSingleCompactCard) {
      final config = displayConfigs.first;
      final content = Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s20),
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s20),
            child: NativeCardFactory.build(
              status: card.status,
              templateId: config.templateId,
              data: config.data,
              title: card.title ?? '',
              tags: card.tags,
              onTap: onTap,
              cardId: card.id,
              configIndex: 0,
              failureReason: card.failureReason,
              onUpdate: (cardId, configIndex, data) {
                ColorRouter().updateCardUiConfig(cardId, configIndex, data);
              },
            ),
          ),
        ),
      );

      if (!AppDatabase.isInitialized) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTimestampHeader(),
            content,
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTimestampHeader(),
          content,
          ...widget.attachments.map((a) => Padding(
                key: ValueKey(a.id),
                padding: const EdgeInsets.only(bottom: AppSpacing.s20),
                child: CardAttachmentFactory.build(a),
              )),
        ],
      );
    }

    final normalContent = Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s20),
      child: GestureDetector(
        onTap: onTap,
        onLongPress: canToggleClassic ? _toggleClassicMode : null,
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Content Loop
            if (card.html != null && !_isClassicMode)
              ViewportGated(
                placeholder: const SizedBox(height: AppSpacing.s160),
                builder: (context) => HtmlWebViewCard(
                  html: card.html!,
                  config: HtmlWebViewConfig.timeline(),
                  onContentTap: onTap,
                ),
              )
            else if (displayConfigs.isNotEmpty)
              ...displayConfigs.asMap().entries.map((entry) {
                final index = entry.key;
                final config = entry.value;
                final isLast = index == displayConfigs.length - 1;

                if (config.templateId == 'legacy_html') {
                  final html = config.data['html'] as String?;
                  if (html != null && html.isNotEmpty) {
                    return Padding(
                      padding:
                          EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.s8),
                      child: ViewportGated(
                        placeholder: const SizedBox(height: AppSpacing.s160),
                        builder: (context) => HtmlWebViewCard(
                          html: html,
                          config: HtmlWebViewConfig.timeline(),
                          onContentTap: onTap,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }

                final cardWidget = NativeCardFactory.build(
                  status: card.status,
                  templateId: config.templateId,
                  data: config.data,
                  title: card.title ?? '',
                  tags: card.tags,
                  onTap: onTap,
                  cardId: card.id,
                  configIndex: index,
                  overrideTitle: index == 0,
                  failureReason: card.failureReason,
                  onUpdate: (cardId, configIndex, data) {
                    ColorRouter().updateCardUiConfig(cardId, configIndex, data);
                  },
                );

                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.s8),
                  child: cardWidget,
                );
              })
            else
              const SizedBox.shrink(),
          ],
        ),
      ),
    );

    if (!AppDatabase.isInitialized) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTimestampHeader(),
          normalContent,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTimestampHeader(),
        normalContent,
        ...widget.attachments.map((a) => Padding(
              key: ValueKey(a.id),
              padding: const EdgeInsets.only(bottom: AppSpacing.s20),
              child: CardAttachmentFactory.build(a),
            )),
      ],
    );
  }

  Widget _buildTimestampHeader() {
    final card = widget.card;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s20),
      child: Row(
        children: [
          Text(
            card.displayTime(UserStorage.l10n),
            style: AppTextStyles.size12.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textTertiary,
                letterSpacing: -0.15),
          ),
          const SizedBox(width: AppSpacing.s16),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (card.status == 'processing' &&
                    card.uiConfigs.isNotEmpty &&
                    card.uiConfigs.first.templateId != 'classic_card') ...[
                  Icon(Icons.auto_awesome_outlined,
                      size: AppControlSizes.s11, color: AppColors.textTertiary),
                  const SizedBox(width: AppSpacing.s3),
                  Flexible(
                    child: Text(
                      UserStorage.l10n.pendingAiProcessingHint,
                      style: AppTextStyles.size11
                          .copyWith(color: AppColors.textTertiary),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ] else if (card.address != null &&
                    card.address!.isNotEmpty) ...[
                  Icon(
                    Icons.location_on_outlined,
                    size: AppControlSizes.s14,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  Flexible(
                    child: Text(
                      card.address!.toUpperCase(),
                      style: AppTextStyles.size12.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textTertiary,
                          letterSpacing: 0.5),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
