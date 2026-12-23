/// 全项目 SharedPreferences key 的集中清单。
///
/// `UserStorage` 管用户数据的键；这里是其余设备本地状态 / 凭证 / 功能开关的键。
/// 新增偏好键时先在这里登记再引用，不要在业务代码里手写字面量。
abstract final class PrefKeys {
  // ── 提示词覆盖 ──
  static const String promptOverrides = 'color_prompt_overrides_v1';

  // ── 第三方账号凭证（设备本地，不进备份） ──
  static const String geminiAccessToken = 'gemini_access_token';
  static const String geminiRefreshToken = 'gemini_refresh_token';
  static const String geminiEmail = 'gemini_email';
  static const String geminiExpiresAt = 'gemini_expires_at';
  static const String geminiProjectId = 'gemini_project_id';
  static const String openaiAccessToken = 'openai_access_token';
  static const String openaiRefreshToken = 'openai_refresh_token';
  static const String openaiAccountId = 'openai_account_id';
  static const String openaiExpiresAt = 'openai_expires_at';
  static const String cloudAuthToken = 'color_cloud_auth_token';
  static const String cloudUserId = 'color_cloud_user_id';
  static const String cloudUsername = 'color_cloud_username';

  // ── 引导 / 早期更新 ──
  static const String onboardingComplete = 'onboarding_complete';
  static const String earlyUpdateSettings = 'early_update_settings';

  // ── 应用锁 ──
  static const String appLockEnabled = 'app_lock_enabled';
  static const String appLockPassword = 'app_lock_password';
  static const String appLockBiometricsEnabled = 'app_lock_biometrics_enabled';

  /// 连续输错 PIN 的次数与冷却截止时间（设备本地，不进备份）。
  static const String appLockFailedAttempts = 'app_lock_failed_attempts';
  static const String appLockLockedUntilMs = 'app_lock_locked_until_ms';

  // ── 健康 / 计步 ──
  static const String pedometerAttempting = 'pedometer_attempting';
  static const String dailyStepSnapshots = 'daily_step_snapshots';

  // ── 桌面卡片小组件（原生侧私有 prefs 文件 `color_widget_store`，键在此登记备查） ──
  /// 每个桌面卡片实例的配置前缀，完整键为 `color_widget_config_<widgetId>`。
  static const String widgetConfigPrefix = 'color_widget_config_';

  /// Dart 生成并由桌面 Provider 渲染的整份快照 JSON。
  static const String widgetSnapshot = 'color_widget_snapshot';

  // ── 时间线 / 发布 ──
  static const String fitnessBannerDismissed = 'fitness_banner_dismissed';
  static const String lastPublishTimestamp = 'last_publish_timestamp';

  /// 健康报告上次执行时间的键。
  static String lastReportTime(String suffix) => 'last_report_time_$suffix';

  /// 健康报告上次执行日期的键。
  static String lastReportedDate(String suffix) => 'last_reported_date_$suffix';

  // ── 随手记草稿与开关（设备本地，不进备份） ──
  /// 随手记未保存草稿前缀，完整键为 `color_quick_note_draft_<userId>`。
  static const String quickNoteDraftPrefix = 'color_quick_note_draft_';

  /// 随手记「后台 AI 整理」开关上次选择（默认开）。
  static const String quickNoteAiOrganizeEnabled =
      'color_quick_note_ai_organize_enabled';

  /// 随手记「AI 自动丰富卡片模板」开关上次选择（默认关）。
  static const String quickNoteEnrichTemplateEnabled =
      'color_quick_note_enrich_template_enabled';

  /// 首页新用户欢迎卡是否已选择「先本地使用」而收起（设备本地）。
  static const String welcomeCardDismissed = 'welcome_card_dismissed';

  // ── 备份内容选项（设备本地，不进备份） ──
  /// 是否在备份中携带 AI 模型配置（含 API Key，明文）。默认关。
  static const String backupIncludeAiConfig = 'color_backup_include_ai_config';

  /// 含凭证或只对当前设备有意义的键：不导出到备份，恢复旧备份时也跳过。
  ///
  /// 这里的键一旦跨设备恢复，轻则失效（本机路径、调度游标），重则把
  /// API Key / 登录 token / 应用锁配置带到别人的设备上。
  static bool isDeviceLocalKey(String key) {
    if (_deviceLocalExactKeys.contains(key)) return true;
    return _deviceLocalKeyPrefixes.any(key.startsWith);
  }

  static const Set<String> _deviceLocalExactKeys = {
    geminiAccessToken,
    geminiRefreshToken,
    geminiEmail,
    geminiExpiresAt,
    geminiProjectId,
    openaiAccessToken,
    openaiRefreshToken,
    openaiAccountId,
    openaiExpiresAt,
    cloudAuthToken,
    cloudUserId,
    cloudUsername,
    onboardingComplete,
    earlyUpdateSettings,
    appLockEnabled,
    appLockPassword,
    appLockBiometricsEnabled,
    appLockFailedAttempts,
    appLockLockedUntilMs,
    pedometerAttempting,
    quickNoteAiOrganizeEnabled,
    quickNoteEnrichTemplateEnabled,
    welcomeCardDismissed,
    backupIncludeAiConfig,
  };

  static const List<String> _deviceLocalKeyPrefixes = [
    quickNoteDraftPrefix,
    'last_report_time_',
    'last_reported_date_',
    'scheduled_summary_last_occurrence_',
    'scheduled_summary_last_attempt_',
  ];
}
