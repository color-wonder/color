import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:color/data/services/mood_diary_service.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/app_feedback.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/mood/widgets/mood_entry_sheet.dart';
import 'package:color/ui/main_screen/widgets/main_bottom_bar.dart';
import 'package:color/ui/mood/widgets/mood_palette.dart';
import 'package:color/ui/mood/widgets/mood_trend_chart.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/durations.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/mood_catalog.dart';
import 'package:color/utils/mood_stats.dart';
import 'package:color/utils/user_storage.dart';

/// Mood diary: one card per day, each day's entries listed in time order.
class MoodDiaryPage extends StatefulWidget {
  /// When true the page is rendered as a bottom-bar tab (no own AppBar).
  const MoodDiaryPage({
    super.key,
    this.embedded = false,
    this.now,
  });

  final bool embedded;

  /// Optional clock override for deterministic tests; defaults to [DateTime.now].
  final DateTime Function()? now;

  @override
  State<MoodDiaryPage> createState() => MoodDiaryPageState();
}

class MoodDiaryPageState extends State<MoodDiaryPage> {
  final _logger = getLogger('MoodDiaryPage');
  String? _userId;
  MoodDiaryData _data = const MoodDiaryData();
  bool _loading = true;
  late DateTime _visibleMonth;
  final Map<String, GlobalKey> _dayKeys = {};
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  MoodTrendRange _trendRange = MoodTrendRange.month;

  DateTime _currentTime() => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    final current = _currentTime();
    _visibleMonth = DateTime(current.year, current.month);
    _load();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Reloads the diary (called when the embedded tab becomes visible).
  Future<void> reload() => _load();

  /// Jumps to [dayKey] (used when opening a day from the aggregate calendar).
  Future<void> showDay(String dayKey) async {
    final date = parseDateKey(dayKey);
    if (!mounted) return;
    setState(() {
      _visibleMonth = DateTime(date.year, date.month);
    });
    await _load();
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scrollToDay(dayKey);
    });
  }

  Future<void> _load() async {
    try {
      final userId = await UserStorage.getUserId();
      if (userId == null) {
        if (!mounted) return;
        setState(() {
          _userId = null;
          _data = const MoodDiaryData();
          _loading = false;
        });
        return;
      }
      final data = await MoodDiaryService.instance.load(userId);
      if (!mounted) return;
      setState(() {
        _userId = userId;
        _data = data;
        _loading = false;
        final activeDays = data.records.map((record) => record.dayKey).toSet();
        _dayKeys.removeWhere((key, _) => !activeDays.contains(key));
      });
    } catch (e, st) {
      // The embedded tab is built at app startup before the workspace file
      // system is ready; never leave the page stuck on its loading spinner.
      _logger.warning('Failed to load mood diary: $e', e, st);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _data = const MoodDiaryData();
      });
    }
  }


  Map<String, List<MoodRecord>> _groupedRecords() {
    final groups = <String, List<MoodRecord>>{};
    final sorted = List<MoodRecord>.from(_data.records)
      ..sort((a, b) => a.timestampMs.compareTo(b.timestampMs));
    for (final record in sorted) {
      groups.putIfAbsent(record.dayKey, () => []).add(record);
    }
    return groups;
  }

  String _monthKey(DateTime month) {
    final m = month.month.toString().padLeft(2, '0');
    return '${month.year}-$m';
  }

  Future<void> _openAdd() async {
    final userId = _userId;
    if (userId == null) return;
    final changed = await showMoodEntrySheet(
      context,
      userId: userId,
      customMoods: _data.customMoods,
      initialDayKey: dateKey(_currentTime()),
      now: widget.now,
    );
    if (changed == true) await _load();
  }

  Future<void> _openEdit(MoodRecord record) async {
    final userId = _userId;
    if (userId == null) return;
    final changed = await showMoodEntrySheet(
      context,
      userId: userId,
      customMoods: _data.customMoods,
      initialDayKey: record.dayKey,
      existing: record,
      now: widget.now,
    );
    if (changed == true) await _load();
  }

  void _scrollToDay(String dayKey) {
    _focusDay(dayKey);
  }

  /// Ensures [dayKey] is visible. Day cards are lazily built, so when the card
  /// is not built yet the list is stepped towards it first.
  Future<void> _focusDay(String dayKey) async {
    var target = _dayKeys[dayKey]?.currentContext;
    if (target == null) {
      await _jumpTowardDay(dayKey);
      if (!mounted) return;
      target = _dayKeys[dayKey]?.currentContext;
    }
    if (target == null || !target.mounted) return;
    Scrollable.ensureVisible(
      target,
      duration: AppDurations.ms300,
      curve: Curves.easeOut,
      alignment: 0.05,
    );
  }

  Future<void> _jumpTowardDay(String dayKey) async {
    final keys = _sortedDayKeys();
    final targetIndex = keys.indexOf(dayKey);
    if (targetIndex < 0 || !_scrollController.hasClients) return;
    for (var attempt = 0; attempt < 24; attempt++) {
      if (_dayKeys[dayKey]?.currentContext != null) return;
      if (!_scrollController.hasClients) return;
      final position = _scrollController.position;
      int? firstBuilt;
      for (var i = 0; i < keys.length; i++) {
        if (_dayKeys[keys[i]]?.currentContext != null) {
          firstBuilt = i;
          break;
        }
      }
      if (firstBuilt == null) return;
      final delta = position.viewportDimension * 0.8;
      final next = firstBuilt <= targetIndex
          ? position.pixels + delta
          : position.pixels - delta;
      final clamped = next.clamp(0.0, position.maxScrollExtent);
      if ((clamped - position.pixels).abs() < 0.5) return;
      _scrollController.jumpTo(clamped);
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  List<String> _sortedDayKeys() {
    final keys = _data.records.map((record) => record.dayKey).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
    return keys;
  }

  bool _recordMatchesQuery(MoodRecord record, String query) {
    if (record.name.toLowerCase().contains(query)) return true;
    if (record.content.toLowerCase().contains(query)) return true;
    return record.dayKey.contains(query);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + delta,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final groups = _groupedRecords();
    final query = _searchQuery.trim().toLowerCase();
    final sortedDayKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    final visibleDayKeys = query.isEmpty
        ? sortedDayKeys
        : sortedDayKeys
            .where(
              (dayKey) => groups[dayKey]!.any(
                (record) => _recordMatchesQuery(record, query),
              ),
            )
            .toList();
    final monthKey = _monthKey(_visibleMonth);
    final monthRecords = _data.records
        .where((record) => record.dayKey.startsWith(monthKey))
        .toList();

    final body = _loading
        ? const Center(child: CircularProgressIndicator())
        : Stack(
              children: [
                Positioned.fill(
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.s16,
                          widget.embedded ? AppSpacing.s8 : AppSpacing.s12,
                          AppSpacing.s16,
                          0,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            _buildSearchField(l10n),
                            const SizedBox(height: AppSpacing.s12),
                            _buildMonthSummary(monthRecords, groups, l10n),
                            const SizedBox(height: AppSpacing.s12),
                            _buildCalendar(groups, l10n),
                            const SizedBox(height: AppSpacing.s16),
                            if (visibleDayKeys.isEmpty)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.s24,
                                ),
                                child: Text(
                                  query.isEmpty
                                      ? l10n.moodDayEmptyHint
                                      : l10n.moodSearchEmpty,
                                  key: const Key('mood_empty_hint'),
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.size14.copyWith(
                                    color: AppColors.textTertiary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                          ]),
                        ),
                      ),
                      if (visibleDayKeys.isNotEmpty)
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s16,
                          ),
                          sliver: SliverList.builder(
                            itemCount: visibleDayKeys.length,
                            itemBuilder: (context, index) {
                              final dayKey = visibleDayKeys[index];
                              return _buildDayCard(
                                dayKey,
                                groups[dayKey]!,
                                l10n,
                              );
                            },
                          ),
                        ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s16,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.s8,
                            ),
                            child: _buildTrendCard(l10n),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: widget.embedded
                              ? AppSpacing.s120 +
                                  MainBottomBar.designHeight
                              : AppSpacing.s120,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: AppSpacing.s20,
                  right: AppSpacing.s20,
                  bottom: widget.embedded ? MainBottomBar.designHeight : 0,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                      child: AppButton(
                        key: const Key('mood_add_button'),
                        label: l10n.moodAdd,
                        icon: Icons.add_rounded,
                        expand: true,
                        onPressed: _openAdd,
                      ),
                    ),
                  ),
                ),
              ],
            );

    if (widget.embedded) {
      return ColoredBox(
        color: AppColors.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s16,
                AppSpacing.s20,
                AppSpacing.s4,
              ),
              child: Text(
                l10n.moodDiary,
                style: AppTextStyles.size26.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.moodDiary),
        backgroundColor: AppColors.cardBackground,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
      ),
      body: body,
    );
  }

  Widget _buildSearchField(AppLocalizationsExt l10n) {
    return TextField(
      key: const Key('mood_search_field'),
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
      style: AppTextStyles.size14.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: l10n.moodSearchHint,
        hintStyle: AppTextStyles.size14.copyWith(color: AppColors.textTertiary),
        prefixIcon: Icon(
          Icons.search,
          size: AppControlSizes.iconMd,
          color: AppColors.textTertiary,
        ),
        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                key: const Key('mood_search_clear'),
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
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.s14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.s14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildTrendCard(AppLocalizationsExt l10n) {
    final now = _currentTime();
    final buckets = buildMoodTrendBuckets(
      _data.records,
      range: _trendRange,
      now: now,
    );
    var total = 0;
    for (final bucket in buckets) {
      total += bucket.count;
    }
    final distribution = moodDistribution(_data.records);
    final emojis = <String, String>{};
    for (final record in _data.records) {
      emojis.putIfAbsent(record.name, () => record.emoji);
    }
    return AppSurface(
      key: const Key('mood_trend_card'),
      padding: const EdgeInsets.all(AppSpacing.s16),
      radius: AppRadius.lgAll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.moodTrendTitle,
            style: AppTextStyles.size15.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppChip(
                key: const Key('mood_trend_month'),
                label: l10n.moodTrendMonth,
                selected: _trendRange == MoodTrendRange.month,
                onSelected: (_) =>
                    setState(() => _trendRange = MoodTrendRange.month),
              ),
              AppChip(
                key: const Key('mood_trend_year'),
                label: l10n.moodTrendYear,
                selected: _trendRange == MoodTrendRange.year,
                onSelected: (_) =>
                    setState(() => _trendRange = MoodTrendRange.year),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          if (total == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Text(
                l10n.moodTrendEmpty,
                textAlign: TextAlign.center,
                style: AppTextStyles.size13.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            )
          else ...[
            Text(
              l10n.moodTrendTotal(total),
              style: AppTextStyles.size12.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            MoodTrendChart(buckets: buckets),
          ],
          if (distribution.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s16),
            Text(
              l10n.moodDistributionTitle,
              style: AppTextStyles.size13.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                for (final entry in distribution.take(8))
                  AppSurface(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s10,
                      vertical: AppSpacing.s4,
                    ),
                    radius: AppRadius.pillAll,
                    color: AppColors.iconBgLight,
                    child: Text(
                      '${emojis[entry.key] ?? ''} ${entry.key} · '
                              '${entry.value}'
                          .trim(),
                      style: AppTextStyles.size12.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMonthSummary(
    List<MoodRecord> monthRecords,
    Map<String, List<MoodRecord>> groups,
    AppLocalizationsExt l10n,
  ) {
    final monthKey = _monthKey(_visibleMonth);
    final days = groups.keys.where((key) => key.startsWith(monthKey)).length;
    String text;
    if (monthRecords.isEmpty) {
      text = l10n.moodMonthSummaryNoMood;
    } else {
      final counts = <String, int>{};
      final emojis = <String, String>{};
      for (final record in monthRecords) {
        counts[record.name] = (counts[record.name] ?? 0) + 1;
        emojis.putIfAbsent(record.name, () => record.emoji);
      }
      var topName = '';
      var topCount = 0;
      counts.forEach((name, count) {
        if (count > topCount) {
          topCount = count;
          topName = name;
        }
      });
      text = l10n.moodMonthSummary(
        days,
        '${emojis[topName] ?? ''} $topName'.trim(),
      );
    }
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      radius: AppRadius.lgAll,
      child: Text(
        text,
        style: AppTextStyles.size14.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
          height: 1.35,
        ),
      ),
    );
  }

  Widget _buildCalendar(
    Map<String, List<MoodRecord>> groups,
    AppLocalizationsExt l10n,
  ) {
    final monthLabel = DateFormat.yM(l10n.localeName).format(_visibleMonth);
    final firstDay = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final leading = firstDay.weekday - 1;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;
    final todayKey = dateKey(_currentTime());
    final weekdays = [
      l10n.calendarShortMon,
      l10n.calendarShortTue,
      l10n.calendarShortWed,
      l10n.calendarShortThu,
      l10n.calendarShortFri,
      l10n.calendarShortSat,
      l10n.calendarShortSun,
    ];

    return AppSurface(
      key: const Key('mood_calendar'),
      padding: const EdgeInsets.all(AppSpacing.s12),
      radius: AppRadius.lgAll,
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('mood_prev_month'),
                tooltip: l10n.todoCalendarPrevMonth,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: AppSpacing.s36,
                  height: AppSpacing.s36,
                ),
                icon: Icon(
                  Icons.chevron_left_rounded,
                  size: AppControlSizes.s22,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => _changeMonth(-1),
              ),
              Expanded(
                child: Text(
                  monthLabel,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.size15.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                key: const Key('mood_next_month'),
                tooltip: l10n.todoCalendarNextMonth,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: AppSpacing.s36,
                  height: AppSpacing.s36,
                ),
                icon: Icon(
                  Icons.chevron_right_rounded,
                  size: AppControlSizes.s22,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => _changeMonth(1),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Row(
            children: [
              for (final weekday in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      weekday,
                      style: AppTextStyles.size12.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: AppSpacing.s4,
              crossAxisSpacing: AppSpacing.s4,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - leading + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }
              final day = DateTime(
                _visibleMonth.year,
                _visibleMonth.month,
                dayNumber,
              );
              final dayKey = dateKey(day);
              final records = groups[dayKey];
              final emojis = records == null
                  ? ''
                  : records.take(2).map((record) => record.emoji).join();
              final isToday = dayKey == todayKey;
              return AppSurface(
                key: ValueKey('mood_calendar_day_$dayKey'),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
                radius: AppRadius.smAll,
                color: isToday
                    ? AppColors.iconBgLight
                    : Colors.transparent,
                onTap: records == null || records.isEmpty
                    ? null
                    : () => _scrollToDay(dayKey),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$dayNumber',
                      style: AppTextStyles.size11.copyWith(
                        color: isToday
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight:
                            isToday ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    if (emojis.isNotEmpty)
                      Text(
                        emojis,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: AppTextStyles.size11.copyWith(height: 1.1),
                      )
                    else
                      const SizedBox(height: AppSpacing.s18),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(
    String dayKey,
    List<MoodRecord> records,
    AppLocalizationsExt l10n,
  ) {
    final day = parseDateKey(dayKey);
    final key = _dayKeys.putIfAbsent(dayKey, GlobalKey.new);
    final timeFormat = DateFormat.Hm(l10n.localeName);
    return Padding(
      key: key,
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: AppSurface(
        padding: const EdgeInsets.all(AppSpacing.s16),
        radius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.moodDayHeader(
                day.month,
                day.day,
                moodWeekdayShort(l10n, day.weekday),
              ),
              style: AppTextStyles.size15.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.s10),
            for (var i = 0; i < records.length; i++) ...[
              if (i > 0)
                Divider(
                  height: AppSpacing.s16,
                  color: AppColors.border.withValues(alpha: 0.35),
                ),
              _buildRecordRow(records[i], timeFormat),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecordRow(MoodRecord record, DateFormat timeFormat) {
    return AppSurface(
      key: ValueKey('mood_record_${record.id}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
      color: Colors.transparent,
      radius: AppRadius.smAll,
      onTap: () => _openEdit(record),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpacing.s48,
            child: Text(
              timeFormat.format(record.time),
              style: AppTextStyles.size12.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
          Text(record.emoji, style: AppTextStyles.size20),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.name,
                  style: AppTextStyles.size14.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (record.content.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s2),
                    child: Text(
                      record.content,
                      style: AppTextStyles.size13.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          AppSurface(
            width: AppSpacing.s8,
            height: AppSpacing.s8,
            padding: EdgeInsets.zero,
            radius: AppRadius.pillAll,
            color: moodCategoryColor(record.category),
          ),
        ],
      ),
    );
  }
}
