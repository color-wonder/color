import 'package:flutter/material.dart';
import 'package:color/data/services/scheduled_summary_service.dart';
import 'package:color/data/services/summary_migration_service.dart';
import 'package:color/data/services/summary_store.dart';
import 'package:color/domain/models/scheduled_summary_config.dart';
import 'package:color/domain/models/summary_record.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/settings/widgets/scheduled_summary_settings_page.dart';
import 'package:color/ui/summary/summary_detail_page.dart';
import 'package:color/ui/summary/summary_rule_name.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_month_calendar.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/date_filter_chip.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/durations.dart';
import 'package:color/utils/error_message_util.dart';
import 'package:color/utils/logical_day.dart';

/// Summary tab: standalone AI summaries with search, rule filter, view, edit,
/// delete and regenerate. Summaries are not timeline cards and have no tags.
class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _logger = getLogger('SummaryScreen');
  final TextEditingController _searchController = TextEditingController();

  List<SummaryRecord> _records = const [];
  List<ScheduledSummaryRule> _rules = const [];
  String _selectedRuleId = 'all';
  String _query = '';
  bool _loading = true;
  bool _generating = false;
  DateTime? _selectedDate;
  bool _calendarExpanded = false;
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final userId = await UserStorage.getUserId();
      if (userId == null || userId.isEmpty) {
        if (!mounted) return;
        setState(() {
          _records = const [];
          _rules = const [];
          _loading = false;
        });
        return;
      }
      try {
        await SummaryMigrationService.instance.migrateLegacyCards(userId);
      } catch (e) {
        _logger.warning('Legacy summary migration failed: $e');
      }
      final rules = await UserStorage.getScheduledSummaryRules();
      final records = await SummaryStore.instance.listSummaries(userId);
      if (!mounted) return;
      setState(() {
        _rules = rules;
        _records = records;
        _loading = false;
        final knownIds = {
          ...rules.map((rule) => rule.id),
          ...records.map((record) => record.ruleId),
        };
        if (_selectedRuleId != 'all' && !knownIds.contains(_selectedRuleId)) {
          _selectedRuleId = 'all';
        }
      });
    } catch (e, st) {
      _logger.warning('Failed to load summaries: $e', e, st);
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  List<SummaryRecord> get _filtered {
    final keyword = _query.trim().toLowerCase();
    return _records.where((record) {
      if (_selectedRuleId != 'all' && record.ruleId != _selectedRuleId) {
        return false;
      }
      if (_selectedDate != null) {
        final occurrence = record.occurrence.toLocal();
        if (occurrence.year != _selectedDate!.year ||
            occurrence.month != _selectedDate!.month ||
            occurrence.day != _selectedDate!.day) {
          return false;
        }
      }
      if (keyword.isEmpty) return true;
      return record.title.toLowerCase().contains(keyword) ||
          record.ruleName.toLowerCase().contains(keyword) ||
          record.content.toLowerCase().contains(keyword);
    }).toList(growable: false);
  }

  void _toggleCalendar() {
    setState(() {
      _calendarExpanded = !_calendarExpanded;
      if (_calendarExpanded) {
        final base = _selectedDate ?? DateTime.now();
        _focusedMonth = DateTime(base.year, base.month);
      }
    });
  }

  void _changeCalendarMonth(int delta) {
    final next = shiftCalendarMonth(_focusedMonth, delta);
    setState(() => _focusedMonth = next);
  }

  void _selectCalendarDay(DateTime day) {
    final sameDay =
        _selectedDate != null && dateKey(_selectedDate!) == dateKey(day);
    setState(() {
      _selectedDate = sameDay ? null : DateTime(day.year, day.month, day.day);
      if (!sameDay) {
        _focusedMonth = DateTime(day.year, day.month);
      }
      _calendarExpanded = false;
    });
  }

  void _clearDateFilter() {
    setState(() => _selectedDate = null);
  }

  List<({String id, String label})> _filterRules() {
    final l = UserStorage.l10n;
    final seen = <String>{};
    final items = <({String id, String label})>[];
    for (final rule in _rules) {
      if (!seen.add(rule.id)) continue;
      items.add((
        id: rule.id,
        label: localizedSummaryRuleName(l, rule.id, rule.displayName),
      ));
    }
    for (final record in _records) {
      if (!seen.add(record.ruleId)) continue;
      items.add((
        id: record.ruleId,
        label: localizedSummaryRuleName(l, record.ruleId, record.ruleName),
      ));
    }
    return items;
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ScheduledSummarySettingsPage(),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  Future<void> _openManualGenerate() async {
    final l = UserStorage.l10n;
    final choice = await showAppSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s8,
          AppSpacing.s20,
          AppSpacing.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.summaryManualGenerate,
              style: AppTextStyles.size16.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            ListTile(
              key: const Key('summary_generate_today'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.today_outlined, color: AppColors.primary),
              title: Text(l.summaryManualToday),
              onTap: () => Navigator.of(sheetContext).pop('today'),
            ),
            ListTile(
              key: const Key('summary_generate_week'),
              contentPadding: EdgeInsets.zero,
              leading:
                  Icon(Icons.date_range_outlined, color: AppColors.primary),
              title: Text(l.summaryManualWeek),
              onTap: () => Navigator.of(sheetContext).pop('week'),
            ),
            ListTile(
              key: const Key('summary_generate_custom'),
              contentPadding: EdgeInsets.zero,
              leading:
                  Icon(Icons.edit_calendar_outlined, color: AppColors.primary),
              title: Text(l.summaryManualCustom),
              onTap: () => Navigator.of(sheetContext).pop('custom'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'custom') {
      await _generateCustomRange();
    } else {
      await _generateForRuleId(
        choice == 'week'
            ? ScheduledSummaryRule.weeklyId
            : ScheduledSummaryRule.dailyId,
      );
    }
  }

  Future<void> _generateForRuleId(String ruleId) async {
    final userId = await UserStorage.getUserId();
    if (userId == null || !mounted) return;
    final rules = await UserStorage.getScheduledSummaryRules();
    ScheduledSummaryRule? rule;
    for (final candidate in rules) {
      if (candidate.id == ruleId) {
        rule = candidate;
        break;
      }
    }
    if (rule == null) return;
    final resolved = rule;
    await _runGeneration(
      () => ScheduledSummaryService.instance.generateForRule(
        rule: resolved,
        occurrence: DateTime.now(),
        userId: userId,
      ),
    );
  }

  Future<void> _generateCustomRange() async {
    final l = UserStorage.l10n;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = DateTime(now.year - 5, 1, 1);
    final start = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: firstDate,
      lastDate: today,
      helpText: l.summaryManualPickStart,
    );
    if (start == null || !mounted) return;
    final end = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: start,
      lastDate: today,
      helpText: l.summaryManualPickEnd,
    );
    if (end == null || !mounted) return;
    final userId = await UserStorage.getUserId();
    if (userId == null || !mounted) return;
    final rangeStart = LogicalDay.physicalStart(start);
    final rangeEnd = LogicalDay.physicalEnd(end);
    await _runGeneration(
      () => ScheduledSummaryService.instance.generateForRange(
        start: rangeStart,
        end: rangeEnd,
        ruleName: l.summaryManualCustom,
        userId: userId,
      ),
    );
  }

  Future<void> _runGeneration(Future<String> Function() action) async {
    final l = UserStorage.l10n;
    if (_generating) return;
    setState(() => _generating = true);
    try {
      await action();
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      setState(() => _generating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.summaryManualDone)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _generating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.summaryGenerateFailed(errorMessageText(e)))),
      );
    }
  }


  Future<void> _openDetail(SummaryRecord record) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SummaryDetailPage(record: record),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = UserStorage.l10n;
    final filtered = _filtered;
    final filterRules = _filterRules();
    return ColoredBox(
      color: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20, AppSpacing.s16, AppSpacing.s12, AppSpacing.s8),
            child: Row(
              children: [
                if (Navigator.canPop(context))
                  IconButton(
                    key: const Key('summary_back_button'),
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                Expanded(
                  child: Text(
                    l.bottomNavSummary,
                    style: AppTextStyles.size26.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary),
                  ),
                ),
                IconButton(
                  key: const Key('summary_generate_button'),
                  tooltip: l.summaryManualGenerate,
                  onPressed: _generating ? null : _openManualGenerate,
                  icon: Icon(
                    Icons.auto_awesome_outlined,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  tooltip: l.refresh,
                  onPressed: _load,
                  icon: Icon(Icons.refresh, color: AppColors.textPrimary),
                ),
                IconButton(
                  tooltip: l.summaryTabSettings,
                  icon: Icon(Icons.tune, color: AppColors.textPrimary),
                  onPressed: _openSettings,
                ),
              ],
            ),
          ),
          if (_generating)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              child: LinearProgressIndicator(),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('summary_search_field'),
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        style: AppTextStyles.size14
                            .copyWith(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: l.summarySearchHint,
                          hintStyle: AppTextStyles.size14
                              .copyWith(color: AppColors.textTertiary),
                          prefixIcon: Icon(
                            Icons.search,
                            size: AppControlSizes.iconMd,
                            color: AppColors.textTertiary,
                          ),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  key: const Key('summary_search_clear'),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: AppControlSizes.s18,
                                    color: AppColors.textTertiary,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                          filled: true,
                          fillColor: AppColors.cardBackground,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.s12),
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
                      key: const Key('summary_calendar_button'),
                      tooltip: l.calendar,
                      onPressed: _toggleCalendar,
                      icon: Icon(
                        Icons.calendar_month_outlined,
                        color: _calendarExpanded || _selectedDate != null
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
                            key: const Key('summary_calendar_panel'),
                            padding: const EdgeInsets.all(AppSpacing.s12),
                            radius: AppRadius.xlAll,
                            color: AppColors.cardBackground,
                            border: Border.all(color: AppColors.border),
                            child: AppMonthCalendar(
                              month: _focusedMonth,
                              selectedDay: _selectedDate,
                              today: DateTime.now(),
                              onSelectDay: _selectCalendarDay,
                              onPreviousMonth: () => _changeCalendarMonth(-1),
                              onNextMonth: () => _changeCalendarMonth(1),
                              dayKeyPrefix: 'summary_calendar_day',
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (_selectedDate != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: DateFilterChip(
                        key: const Key('summary_date_chip'),
                        date: _selectedDate!,
                        onClear: _clearDateFilter,
                        clearButtonKey:
                            const Key('summary_date_chip_clear'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_records.isNotEmpty)
            SizedBox(
              height: AppSpacing.s40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.s8),
                    child: ChoiceChip(
                      label: Text(l.summaryFilterAll),
                      selected: _selectedRuleId == 'all',
                      onSelected: (_) =>
                          setState(() => _selectedRuleId = 'all'),
                    ),
                  ),
                  for (final item in filterRules)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.s8),
                      child: ChoiceChip(
                        label: Text(item.label),
                        selected: _selectedRuleId == item.id,
                        onSelected: (_) =>
                            setState(() => _selectedRuleId = item.id),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _records.isEmpty
                    ? _buildEmpty(l)
                    : filtered.isEmpty
                        ? Center(
                            child: Text(
                              l.summaryEmptySearch,
                              style: AppTextStyles.size14
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                  AppSpacing.s20,
                                  AppSpacing.s12,
                                  AppSpacing.s20,
                                  AppSpacing.s140),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: AppSpacing.s12),
                              itemBuilder: (context, index) => _buildCard(
                                context,
                                filtered[index],
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(AppLocalizations l) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSurface(
              width: 72,
              height: 72,
              padding: EdgeInsets.zero,
              color: AppColors.iconBgLight,
              radius: BorderRadius.circular(AppRadius.s22),
              child: Icon(
                Icons.summarize_outlined,
                size: AppControlSizes.s36,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.s18),
            Text(
              l.summaryTabEmpty,
              textAlign: TextAlign.center,
              style: AppTextStyles.size15
                  .copyWith(height: 1.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.s18),
            OutlinedButton.icon(
              onPressed: _openSettings,
              icon: const Icon(Icons.schedule_outlined, size: AppControlSizes.s18),
              label: Text(l.summaryTabSettings),
            ),
          ],
        ),
      ),
    );
  }

  static String _plainPreview(String content) {
    return content
        .replaceAll(RegExp(r'```.*?```', dotAll: true), ' ')
        .replaceAll(RegExp(r'^#{1,6}\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^\s*[-*+]\s+', multiLine: true), '')
        .replaceAll(RegExp(r'^\s*\d+\.\s+', multiLine: true), '')
        .replaceAll(RegExp(r'\*\*|__|`'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Widget _buildCard(BuildContext context, SummaryRecord record) {
    final l = UserStorage.l10n;
    final ruleName =
        localizedSummaryRuleName(l, record.ruleId, record.ruleName);
    final content = _plainPreview(record.content);
    final preview =
        content.length > 180 ? '${content.substring(0, 180)}…' : content;
    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(AppRadius.s16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openDetail(record),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppSurface(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s9, vertical: AppSpacing.s3),
                    color: AppColors.iconBgLight,
                    radius: BorderRadius.circular(AppRadius.pill),
                    child: Text(
                      ruleName,
                      style: AppTextStyles.size11.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      record.periodLabel,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.size11
                          .copyWith(color: AppColors.textTertiary),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: AppControlSizes.s18,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s10),
              Text(
                record.title.isEmpty ? ruleName : record.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.size16.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    color: AppColors.textPrimary),
              ),
              if (preview.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s6),
                Text(
                  preview,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.size13
                      .copyWith(height: 1.5, color: AppColors.textSecondary),
                ),
              ],
              const SizedBox(height: AppSpacing.s10),
              Text(
                record.updatedAtLabel,
                style: AppTextStyles.size11
                    .copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
