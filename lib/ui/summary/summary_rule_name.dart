import 'package:color/domain/models/scheduled_summary_config.dart';
import 'package:color/l10n/app_localizations.dart';

/// Localized display name for built-in summary rules; custom rules keep their
/// stored name.
String localizedSummaryRuleName(
  AppLocalizations l10n,
  String ruleId,
  String fallback,
) {
  return switch (ruleId) {
    ScheduledSummaryRule.dailyId => l10n.scheduledSummaryDaily,
    ScheduledSummaryRule.weeklyId => l10n.scheduledSummaryWeekly,
    ScheduledSummaryRule.monthlyId => l10n.scheduledSummaryMonthly,
    _ => fallback,
  };
}
