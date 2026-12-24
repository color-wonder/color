// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get chatThinkingMessage => 'Обдумывание…';

  @override
  String get preparingSelectedPhotos => 'Подготовка фотографий…';

  @override
  String get selectedPhotosPreparationFailed =>
      'Не удалось подготовить некоторые фотографии. Повторите попытку или удалите отмеченные фотографии.';

  @override
  String get timesLabel => 'Раз';

  @override
  String modelSetAsDefault(Object modelId) {
    return 'Сделать $modelId моделью по умолчанию';
  }

  @override
  String get retry => 'Повторить';

  @override
  String get unknownModel => 'Неизвестная модель';

  @override
  String get notSet => 'Не задано';

  @override
  String get confirmClear => 'Подтвердить очистку';

  @override
  String get confirmClearTokenMessage =>
      'Очистить текущего пользователя? Нужно будет снова ввести ID пользователя.';

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get tokenCleared => 'Пользователь очищен';

  @override
  String clearTokenFailed(Object error) {
    return 'Не удалось очистить пользователя: $error';
  }

  @override
  String get selectDateRangeOptional =>
      'Выберите диапазон дат (необязательно):';

  @override
  String get startDate => 'Дата начала';

  @override
  String get endDate => 'Дата окончания';

  @override
  String get select => 'Выбрать';

  @override
  String get processLimitOptional => 'Лимит обработки (необязательно)';

  @override
  String get leaveEmptyForAll => 'Оставьте пустым, чтобы обработать все';

  @override
  String get startProcessing => 'Начать обработку';

  @override
  String get userIdNotFound => 'ID пользователя не найден';

  @override
  String createTaskFailed(Object error) {
    return 'Не удалось создать задачу: $error';
  }

  @override
  String get reprocessCards => 'Повторно обработать карточки';

  @override
  String get reprocessCardsTaskCreated =>
      'Запрос на повторную обработку поставлен в очередь Super Agent';

  @override
  String get reprocessCardsDownstreamMode => 'Область';

  @override
  String get reprocessCardsCardOnly => 'Только карточки';

  @override
  String get reprocessCardsCardOnlyDesc =>
      'Попросить Super Agent проверить и заново создать выбранные карточки ленты.';

  @override
  String get reprocessCardsRerunDownstream =>
      'Карточки и связанные продолжения';

  @override
  String get reprocessCardsRerunDownstreamDesc =>
      'Попросить Super Agent при необходимости также учесть связанные обновления PKM и инсайтов.';

  @override
  String get reanalyzeMediaAssets => 'Повторно прочитать медиа-вложения';

  @override
  String get reanalyzeMediaAssetsDesc =>
      'Попросить Super Agent снова проверить прикрепленные медиа при пересоздании карточек.';

  @override
  String get regenerateComments => 'Сгенерировать комментарии заново';

  @override
  String get regenerateCommentsTaskCreated =>
      'Задача повторной генерации комментариев создана и выполняется в фоне';

  @override
  String get rebuildSearchIndex => 'Перестроить поисковый индекс';

  @override
  String get rebuildSearchIndexSuccess => 'Поисковый индекс успешно перестроен';

  @override
  String get rebuildSearchIndexFailed =>
      'Не удалось перестроить поисковый индекс';

  @override
  String get clearData => 'Очистить данные';

  @override
  String get confirmClearDataMessage => 'Очистить данные?';

  @override
  String get confirmClearDataDeletesWorkspaceMessage =>
      'Все локальные данные workspace текущего пользователя будут удалены, включая карточки, медиа, файлы знаний, инсайты, память, историю чатов и состояние системы.\\n\\nЭто действие нельзя отменить!';

  @override
  String get clearFailedAgentContexts => 'Очистить сбойный контекст разговора';

  @override
  String get confirmClearFailedAgentContextsMessage =>
      'Очистить сохраненный контекст разговора для агентов Insight и Schedule? Это полезно после смены моделей, когда предыдущие сообщения агента больше несовместимы. Факты, карточки, знания, воспоминания и настройки модели не будут удалены.';

  @override
  String failedAgentContextsCleared(Object count) {
    return 'Очищено сохраненных контекстов разговора: $count';
  }

  @override
  String clearFailedAgentContextsFailed(Object error) {
    return 'Не удалось очистить контекст разговора: $error';
  }

  @override
  String get cloneToTestUser => 'Клонировать в тестового пользователя';

  @override
  String get confirmCloneToTestUserMessage =>
      'Скопировать текущий workspace в нового локального тестового пользователя и переключиться на него. Runtime-состояние агентов не копируется. Данные текущего пользователя не будут изменены.';

  @override
  String get testUserIdLabel => 'ID тестового пользователя';

  @override
  String get testUserIdHelper =>
      'Используйте буквы, цифры, дефис или нижнее подчеркивание.';

  @override
  String get testUserIdInvalid =>
      'Используйте только буквы, цифры, дефис или нижнее подчеркивание.';

  @override
  String get overwriteExistingTestUser =>
      'Заменить существующего тестового пользователя с тем же ID';

  @override
  String testUserCloneSuccess(Object userId) {
    return 'Переключено на тестового пользователя $userId';
  }

  @override
  String testUserCloneFailed(Object error) {
    return 'Не удалось клонировать тестового пользователя: $error';
  }

  @override
  String get dataClearedSuccess => 'Данные успешно очищены';

  @override
  String clearDataFailed(Object error) {
    return 'Не удалось очистить данные: $error';
  }

  @override
  String get personalCenter => 'Личный центр';

  @override
  String get personalSignature => 'Личная подпись';

  @override
  String get personalSignaturePlaceholder =>
      'Нажмите, чтобы добавить личную подпись';

  @override
  String get personalSignatureHint => 'Напишите короткую фразу о себе';

  @override
  String get viewLogs => 'Просмотр логов';

  @override
  String get systemAuthorization => 'Системная авторизация';

  @override
  String get aiCharacterConfig => 'Настройка AI-персонажа';

  @override
  String get modelConfig => 'Настройка модели';

  @override
  String get agentConfig => 'Настройка агента';

  @override
  String get experimentalLab => 'Лаборатории';

  @override
  String get experimentalLabDescription =>
      'Экспериментальные функции, которые позже могут измениться или переместиться.';

  @override
  String get modelUsageStats => 'Статистика использования моделей';

  @override
  String get asyncTaskList => 'Список асинхронных задач';

  @override
  String get clearLocalToken => 'Очистить пользователя';

  @override
  String get insightCardTemplates => 'Шаблоны карточек инсайтов';

  @override
  String get timelineCardTemplates => 'Шаблоны карточек ленты';

  @override
  String get logViewer => 'Просмотр логов';

  @override
  String get autoRefresh => 'Автообновление';

  @override
  String get lineCount => 'Строк: ';

  @override
  String get all => 'Все';

  @override
  String get schedule => 'Расписание';

  @override
  String get appLockConfig => 'Настройка блокировки приложения';

  @override
  String loadStatsFailed(Object error) {
    return 'Не удалось загрузить статистику: $error';
  }

  @override
  String get overview => 'Обзор';

  @override
  String get daily => 'По дням';

  @override
  String get modelStatsByAgent => 'По агентам';

  @override
  String get detail => 'Детали';

  @override
  String get date => 'Дата';

  @override
  String get agent => 'Агент';

  @override
  String get noData => 'Нет данных';

  @override
  String get totalCalls => 'Всего вызовов';

  @override
  String get calls => 'Вызовы';

  @override
  String callsCount(Object count) {
    return '$count вызовов';
  }

  @override
  String get selectDateRange => 'Выберите диапазон дат';

  @override
  String get totalTokens => 'Всего токенов';

  @override
  String get cacheRate => 'Доля кэша';

  @override
  String get promptTokens => 'Токены промпта';

  @override
  String get completionTokens => 'Токены ответа';

  @override
  String get cachedTokens => 'Кэшированные токены';

  @override
  String get thoughtTokens => 'Токены рассуждений';

  @override
  String get prompt => 'Промпт';

  @override
  String get completion => 'Ответ';

  @override
  String get cached => 'Кэшировано';

  @override
  String get thought => 'Рассуждение';

  @override
  String get model => 'Модель';

  @override
  String get scene => 'Сценарий';

  @override
  String get sceneId => 'ID сценария';

  @override
  String get tokenUsage => 'Использование токенов';

  @override
  String get handler => 'Обработчик';

  @override
  String get modelBreakdown => 'Разбивка по моделям';

  @override
  String get callDetails => 'Детали вызова';

  @override
  String recordDetailsTitle(Object scene) {
    return 'Детали записи: $scene';
  }

  @override
  String saveLlmConfigFailed(Object error) {
    return 'Не удалось сохранить конфигурацию LLM: $error';
  }

  @override
  String get webHtmlPreviewUnavailable =>
      'Предпросмотр HTML недоступен в веб-версии. Посмотрите на мобильном устройстве.';

  @override
  String saveUserInfoFailed(Object error) {
    return 'Не удалось сохранить данные пользователя: $error';
  }

  @override
  String get totalEstimatedCost => 'Общая примерная стоимость';

  @override
  String get close => 'Закрыть';

  @override
  String get totalTokenConsumption => 'Общее потребление токенов';

  @override
  String get dataLoadFailedRetry =>
      'Не удалось загрузить данные, повторите позже.';

  @override
  String get timelineLoadFailedRetry =>
      'Не удалось загрузить ленту, повторите позже.';

  @override
  String get newPerspective => 'Новый взгляд';

  @override
  String get startPoint => 'Начало';

  @override
  String get endPoint => 'Конец';

  @override
  String get originalInput => 'Исходный ввод';

  @override
  String get referenceContent => 'Справочный контент';

  @override
  String referenceWithTitle(Object title) {
    return 'Справка: $title';
  }

  @override
  String get actionCenterTitle => 'Ожидающие действия';

  @override
  String get noPendingActions => 'Нет ожидающих действий';

  @override
  String get clarificationNeeded => 'C.O.L.O.R. хочет уточнить';

  @override
  String get clarificationTextHint => 'Введите короткий ответ';

  @override
  String get clarificationTextRequired => 'Сначала добавьте короткий ответ';

  @override
  String get clarificationAnswered => 'Отвечено';

  @override
  String clarificationAnswerPrefix(Object answer) {
    return 'Ответ: $answer';
  }

  @override
  String get answerSaved => 'Ответ сохранен';

  @override
  String get clarificationOtherAnswer => 'Ручной ввод';

  @override
  String get clarificationNotSure => 'Не уверен / предпочитаю не отвечать';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get footprintMap => 'Карта следов';

  @override
  String get waypointPlaces => 'Промежуточные места';

  @override
  String get unknownPlace => 'Неизвестное место';

  @override
  String get selectFromAlbum => 'Выбрать из альбома';

  @override
  String get tellAiWhatHappened => 'Расскажите AI, что произошло...';

  @override
  String recordingWithDuration(Object duration) {
    return 'Запись: $duration';
  }

  @override
  String get playing => 'Воспроизведение...';

  @override
  String get sendLabel => 'Отправить';

  @override
  String attachedImagesMessage(Object count) {
    return 'Отправлено изображений: $count';
  }

  @override
  String get noTaskData => 'Нет данных задачи';

  @override
  String createdAtDate(Object date) {
    return 'Создано: $date';
  }

  @override
  String updatedAtDate(Object date) {
    return 'Обновлено: $date';
  }

  @override
  String durationLabel(Object duration) {
    return 'Длительность: $duration';
  }

  @override
  String retryCount(Object count) {
    return 'Повтор: $count';
  }

  @override
  String get loadDetailFailedRetry =>
      'Не удалось загрузить детали, повторите позже.';

  @override
  String get loadFailed => 'Загрузка не удалась';

  @override
  String loadHistoryFailed(Object error) {
    return 'Не удалось загрузить историю: $error';
  }

  @override
  String get reload => 'Перезагрузить';

  @override
  String get aiInsightDetail => 'Детали инсайта';

  @override
  String relatedRecordsCount(Object count) {
    return 'Связанные записи ($count)';
  }

  @override
  String get noRelatedRecords => 'Связанных записей нет';

  @override
  String get useFingerprintToUnlock => 'Разблокировать отпечатком пальца';

  @override
  String get locked => 'Заблокировано';

  @override
  String get wrongPassword => 'Неверный пароль';

  @override
  String get enterPassword => 'Введите пароль';

  @override
  String get colorLocked => 'C.O.L.O.R. заблокирован';

  @override
  String get calendarShortSun => 'Вс';

  @override
  String get calendarShortMon => 'Пн';

  @override
  String get calendarShortTue => 'Вт';

  @override
  String get calendarShortWed => 'Ср';

  @override
  String get calendarShortThu => 'Чт';

  @override
  String get calendarShortFri => 'Пт';

  @override
  String get calendarShortSat => 'Сб';

  @override
  String noRecordsOnDate(Object date) {
    return 'Нет записей за $date';
  }

  @override
  String get footprintPath => 'Маршрут следов';

  @override
  String get lifeCompositionTable => 'Состав жизни';

  @override
  String get emotionReframe => 'Переосмысление эмоций';

  @override
  String get chronicleOfThings => 'Хроника вещей';

  @override
  String get goalProgress => 'Прогресс целей';

  @override
  String get trendChart => 'График тренда';

  @override
  String get comparisonChart => 'Сравнительный график';

  @override
  String get todayTimeFlow => 'Поток времени сегодня';

  @override
  String get aiInputHint => 'Будь то воспоминания или настоящее, я здесь...';

  @override
  String get refreshSuperAgentStateTooltip =>
      'Очистить контекст C.O.L.O.R. Agent';

  @override
  String get refreshSuperAgentStateTitle =>
      'Очистить исторический контекст C.O.L.O.R. Agent?';

  @override
  String get refreshSuperAgentStateMessage =>
      'Видимая история чата останется, но исторический runtime-контекст C.O.L.O.R. Agent будет очищен, и будущие ответы начнутся с чистого контекста. Постоянная память, файлы базы знаний, карточки и другие сохраненные данные не затрагиваются. Используйте это, если C.O.L.O.R. Agent продолжает вести себя ненормально. Продолжить?';

  @override
  String get refreshSuperAgentStateActiveRunMessage =>
      'Дождитесь завершения текущего сообщения C.O.L.O.R. Agent перед очисткой контекста.';

  @override
  String get refreshSuperAgentStateSuccess =>
      'Контекст C.O.L.O.R. Agent очищен';

  @override
  String refreshSuperAgentStateFailed(Object error) {
    return 'Не удалось очистить контекст C.O.L.O.R. Agent: $error';
  }

  @override
  String get nothingHere => 'Здесь пока ничего нет';

  @override
  String get nothingHereHint =>
      'Нажмите кнопку ниже, чтобы создать первую карточку';

  @override
  String get activityDetail => 'Детали активности';

  @override
  String get noAgentActivityYet => 'Активности агента пока нет';

  @override
  String get processingEllipsis => 'Обработка...';

  @override
  String get agentBackgroundTitle => 'C.O.L.O.R. Agent';

  @override
  String get agentBackgroundPausedTitle => 'C.O.L.O.R. Agent приостановлен';

  @override
  String get agentBackgroundNeedsAttentionTitle =>
      'C.O.L.O.R. Agent требует внимания';

  @override
  String get agentBackgroundStageIdle => 'Ожидание';

  @override
  String get agentBackgroundStageProcessing => 'Обработка';

  @override
  String get agentBackgroundStageQueued => 'В очереди';

  @override
  String get agentBackgroundStageRetrying => 'Ожидание повтора';

  @override
  String get agentBackgroundStagePaused => 'Приостановлено';

  @override
  String get agentBackgroundStageCompleted => 'Завершено';

  @override
  String get agentBackgroundStageNeedsAttention => 'Требует внимания';

  @override
  String get agentBackgroundStageAnalyzingMedia => 'Анализ медиа';

  @override
  String get agentBackgroundStageGeneratingCard => 'Создание карточки';

  @override
  String get agentBackgroundStageUpdatingKnowledge => 'Обновление знаний';

  @override
  String get agentBackgroundStagePreparingComment => 'Подготовка комментария';

  @override
  String get agentBackgroundStageRoutingFollowUps =>
      'Маршрутизация продолжений';

  @override
  String agentBackgroundTaskSummary(
      Object running, Object pending, Object retrying) {
    return 'Выполняется $running, ожидает $pending, повтор $retrying';
  }

  @override
  String agentBackgroundTaskDetail(Object count) {
    return 'Обрабатывается задач в очереди: $count.';
  }

  @override
  String get agentBackgroundNoTasks => 'Нет фоновых задач.';

  @override
  String get agentBackgroundStarting => 'Обработка запускается.';

  @override
  String get agentBackgroundCompletedDetail => 'Все фоновые задачи завершены.';

  @override
  String get agentBackgroundFailedDetail => 'Обработка остановилась с ошибкой.';

  @override
  String get agentBackgroundPausedDetail =>
      'Обработка приостановлена и продолжится позже.';

  @override
  String get agentBackgroundQueuedDetail =>
      'Ожидание следующего шага обработки.';

  @override
  String get agentBackgroundRetryingDetail =>
      'Текущий шаг будет автоматически повторен.';

  @override
  String get agentBackgroundAnalyzeMediaDetail =>
      'Чтение вложений и локального контекста.';

  @override
  String get agentBackgroundGeneratingCardDetail =>
      'Преобразование записи в карточку ленты.';

  @override
  String get agentBackgroundUpdatingKnowledgeDetail =>
      'Обновление локальных знаний и памяти.';

  @override
  String get agentBackgroundPreparingCommentDetail =>
      'Подготовка ответа-последствия от ассистента.';

  @override
  String get agentBackgroundRoutingFollowUpsDetail =>
      'Проверка последующих действий для этой карточки.';

  @override
  String agentBackgroundPausedStatus(Object summary) {
    return 'Приостановлено - $summary';
  }

  @override
  String agentBackgroundNeedsAttentionStatus(Object summary) {
    return 'Требует внимания - $summary';
  }

  @override
  String get settings => 'Настройки';

  @override
  String get languageSettings => 'Язык';

  @override
  String get languageSettingsDesc => 'Изменить язык интерфейса приложения';

  @override
  String get noPendingActionsToast => 'Нет ожидающих действий';

  @override
  String get knowledgeNewDiscovery => 'Новое открытие в знаниях';

  @override
  String discoveredNewInsightsCount(Object count) {
    return 'Найдено новых инсайтов: $count';
  }

  @override
  String updatedExistingInsightsCount(Object count) {
    return 'Обновлено существующих инсайтов: $count';
  }

  @override
  String get sectionNewInsights => 'Новые инсайты';

  @override
  String get sectionUpdatedInsights => 'Обновленные инсайты';

  @override
  String get unnamedInsight => 'Инсайт без названия';

  @override
  String get copiedToClipboard => 'Скопировано в буфер обмена';

  @override
  String get copy => 'Копировать';

  @override
  String get selectedLocation => 'Выбранное место';

  @override
  String get confirmLocationName => 'Подтвердите название места';

  @override
  String get confirmLocationNameHint =>
      'Название можно изменить (координаты останутся прежними)';

  @override
  String get nameLabel => 'Название';

  @override
  String get inputPlaceNameHint => 'Введите название места...';

  @override
  String currentCoordinates(Object lat, Object lng) {
    return 'Координаты: $lat, $lng';
  }

  @override
  String get confirmLocation => 'Подтвердить место';

  @override
  String get welcomeToColor => 'Добро пожаловать в C.O.L.O.R.';

  @override
  String get createUserIdToStart => 'Создайте профиль';

  @override
  String get userIdLabel => 'Ваше имя / никнейм';

  @override
  String get userIdHint => 'Введите имя или никнейм';

  @override
  String get pleaseEnterUserId => 'Введите имя';

  @override
  String get userIdMaxLength => 'Имя не должно превышать 50 символов';

  @override
  String get startUsing => 'Продолжить';

  @override
  String get userIdTip => 'Это будет использоваться для персонализации опыта.';

  @override
  String get setupModelConfigTitle => 'Настройте AI-модель';

  @override
  String get setupModelConfigSubtitle =>
      'C.O.L.O.R. нужна frontier AI-модель, чтобы организовывать записи, анализировать изображения и генерировать инсайты. Выберите один способ подключения.';

  @override
  String get setupModelConfigComplete => 'Готово и перейти';

  @override
  String get aiService => 'Сервис моделей C.O.L.O.R.';

  @override
  String get aiModelHubTitle => 'AI-модели и сервисы';

  @override
  String get aiModelHubSubtitle =>
      'Выберите официальный сервис C.O.L.O.R. или подключите своего провайдера. Расширенная маршрутизация моделей останется доступной при необходимости.';

  @override
  String get aiSetupCurrentStatusTitle => 'Текущая настройка';

  @override
  String get aiSetupStatusNotConfiguredTitle => 'AI-сервис не настроен';

  @override
  String get aiSetupStatusNotConfiguredDescription =>
      'Выберите один способ подключения, чтобы включить AI-организацию записей, медиа и инсайтов.';

  @override
  String get aiSetupStatusColorTitle =>
      'Используется официальный сервис C.O.L.O.R.';

  @override
  String get aiSetupStatusColorDescription =>
      'C.O.L.O.R. будет использовать официальное подключение и API-учетные данные, управляемые вашим аккаунтом C.O.L.O.R..';

  @override
  String get aiSetupStatusCustomTitle =>
      'Используются настройки своего провайдера';

  @override
  String get aiSetupStatusCustomDescription =>
      'C.O.L.O.R. будет использовать настроенные учетные данные провайдера и выбранные роли моделей.';

  @override
  String get aiSetupChooseConnectionTitle => 'Выберите способ подключения';

  @override
  String get aiSetupChooseConnectionDescription =>
      'Начните с варианта, который соответствует тому, как C.O.L.O.R. должен получать доступ к AI-моделям.';

  @override
  String get aiSetupOfficialRouteDescription =>
      'Войдите в C.O.L.O.R., чтобы использовать официальный ИИ-сервис.';

  @override
  String get aiSetupCustomRouteDescription =>
      'Добавьте своего провайдера и API-ключ.';

  @override
  String get aiSetupCustomPageTitle => 'Свой AI-сервис';

  @override
  String get aiSetupCustomPageSubtitle =>
      'Сначала настройте учетные данные провайдера, затем выберите модель, которую должен использовать C.O.L.O.R..';

  @override
  String get aiSetupProviderCredentialsTitle => 'Провайдеры и API-ключи';

  @override
  String get aiSetupProviderCredentialsDescription =>
      'Добавьте или измените OpenAI, Anthropic, DeepSeek, Gemini, OpenRouter, Ollama или другого совместимого провайдера.';

  @override
  String get modelRolesTitle => 'Выберите основную модель';

  @override
  String get modelRolesDescription =>
      'Super Agent использует одну модель для текстового и графического ввода. Расширенные переопределения агентов доступны ниже.';

  @override
  String get textModelRoleTitle => 'Основная модель';

  @override
  String get textModelRoleDescription =>
      'Используется Super Agent для текста, изображений, карточек, знаний, инсайтов, чата, комментариев и памяти.';

  @override
  String get modelConnectionsTitle => 'Провайдеры моделей и API-ключи';

  @override
  String get modelConnectionsDescription =>
      'Подключите официальный сервис C.O.L.O.R. или добавьте учетные данные своего провайдера.';

  @override
  String get relatedAiCapabilitiesTitle =>
      'Расширенные и связанные возможности';

  @override
  String get relatedAiCapabilitiesDescription =>
      'Настройте назначения агентов, провайдера геолокации и поведение распознавания речи.';

  @override
  String get aiSetupServiceCapabilitiesTitle => 'Возможности сервиса';

  @override
  String get aiSetupServiceCapabilitiesDescription =>
      'Выберите провайдеров, которых C.O.L.O.R. использует для смежных AI-возможностей, например речи и обратного геокодирования.';

  @override
  String get aiSetupAdvancedCustomizationTitle =>
      'Расширенная маршрутизация моделей';

  @override
  String get aiSetupAdvancedCustomizationDescription =>
      'Для опытных пользователей, которым нужно, чтобы разные агенты использовали разных провайдеров или конфигурации моделей.';

  @override
  String get locationProviderSettings => 'Провайдер геолокации';

  @override
  String get speechProviderSettings => 'Распознавание речи';

  @override
  String get advancedAgentModelAssignments => 'Назначения моделей агентам';

  @override
  String get openAdvancedAgentModelAssignments =>
      'Переопределить отдельных агентов';

  @override
  String get noConfiguredModelOptions =>
      'Добавьте провайдера или API-ключ перед выбором ролей моделей.';

  @override
  String get modelSlotUpdated => 'Роль модели обновлена';

  @override
  String get aiServiceColorRouteTitle => 'Подключиться через C.O.L.O.R.';

  @override
  String get aiServiceLongDescription =>
      'C.O.L.O.R. использует многоагентную систему, чтобы организовывать жизненные записи, заметки знаний и социальный контекст, находить более глубокие инсайты и обеспечивать AI-компаньона с постоянной памятью. Ваши данные хранятся как обычный текст Markdown, сохраняя свободу и переносимость данных.';

  @override
  String get aiServiceCustomApiRouteTitle => 'У меня есть API-ключ';

  @override
  String get aiServiceCustomModelDescription =>
      'Выберите это сначала, если у вас уже есть API-ключ OpenAI, Anthropic, DeepSeek, Gemini или другого провайдера.';

  @override
  String get enableAiService => 'Подключить через C.O.L.O.R.';

  @override
  String get aiServiceReadyToast => 'AI-организация включена';

  @override
  String get aiServiceSettingsDescription =>
      'Если у вас нет API-ключа, используйте аккаунт C.O.L.O.R. для подключения к основным сервисам моделей.';

  @override
  String get advancedModelConfiguration => 'Настроить API-ключ';

  @override
  String get skipForNow => 'Пропустить сейчас';

  @override
  String get clearAuth => 'Очистить авторизацию';

  @override
  String get authorizing => 'Авторизация...';

  @override
  String authFailed(Object error) {
    return 'Авторизация не удалась: $error';
  }

  @override
  String get authorized => 'Авторизовано';

  @override
  String authorizedAs(Object email) {
    return 'Авторизован как $email';
  }

  @override
  String get authorizedSuccessfully => 'Авторизация успешна';

  @override
  String get reAuthorize => 'Повторная авторизация';

  @override
  String get authorizeWithOpenAi => 'Авторизовать через OpenAI';

  @override
  String get authorizeWithGoogle => 'Авторизовать через Google';

  @override
  String get config => 'Конфигурация';

  @override
  String get calendar => 'Календарь';

  @override
  String get reminders => 'Напоминания';

  @override
  String get writeToSystemFailed => 'Не удалось записать в систему';

  @override
  String permissionRequired(Object name) {
    return 'Требуется разрешение: $name';
  }

  @override
  String permissionRationale(Object name) {
    return 'Разрешите приложению доступ к $name в Настройках, чтобы мы могли создать это для вас.';
  }

  @override
  String get goToSettings => 'Перейти в настройки';

  @override
  String get unknownAction => 'Неизвестное действие';

  @override
  String get discoveredCalendarEvent => 'Найдено событие календаря';

  @override
  String get discoveredReminder => 'Найдено напоминание';

  @override
  String get addToCalendar => 'Добавить в календарь';

  @override
  String get addToReminders => 'Добавить в напоминания';

  @override
  String get systemActionPendingExplanation =>
      'Ещё не добавлено. Нажмите ниже, чтобы запросить разрешение и добавить на устройство.';

  @override
  String addedToSuccess(Object target) {
    return 'Успешно добавлено в $target';
  }

  @override
  String get ignore => 'Игнорировать';

  @override
  String get confirmDelete => 'Подтвердить удаление';

  @override
  String get confirmDeleteSessionMessage =>
      'Удалить этот разговор? Это действие нельзя отменить.';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteSuccess => 'Успешно удалено';

  @override
  String deleteFailed(Object error) {
    return 'Удаление не удалось: $error';
  }

  @override
  String daysAgo(Object count) {
    return '$count дн. назад';
  }

  @override
  String get chatHistory => 'История чатов';

  @override
  String get enterFullScreenTooltip => 'Открыть на весь экран';

  @override
  String get exitFullScreenTooltip => 'Выйти из полноэкранного режима';

  @override
  String get noConversations => 'Нет разговоров';

  @override
  String loadSessionListFailed(Object error) {
    return 'Не удалось загрузить список сессий: $error';
  }

  @override
  String yesterdayAt(Object time) {
    return 'Вчера $time';
  }

  @override
  String get newChat => 'Новый чат';

  @override
  String messageCount(Object count) {
    return 'Сообщений: $count';
  }

  @override
  String get organize => 'Организовать';

  @override
  String get pkmCategoryProject => 'Проект';

  @override
  String get pkmCategoryProjectSubtitle => 'Краткосрочное · Цели · Дедлайны';

  @override
  String get pkmCategoryArea => 'Область';

  @override
  String get pkmCategoryAreaSubtitle =>
      'Долгосрочное · Ответственность · Стандарты';

  @override
  String get pkmCategoryResource => 'Ресурс';

  @override
  String get pkmCategoryResourceSubtitle => 'Интересы · Вдохновение · Запас';

  @override
  String get pkmCategoryArchive => 'Архив';

  @override
  String get pkmCategoryArchiveSubtitle => 'Готово · Неактивно · Справка';

  @override
  String get recentChanges => 'Недавние изменения';

  @override
  String get noRecentChangesInThreeDays => 'За последние 3 дня изменений нет';

  @override
  String get unpinned => 'Не закреплено';

  @override
  String get pinnedStyle => 'Стиль закреплен';

  @override
  String operationFailed(Object error) {
    return 'Операция не удалась: $error';
  }

  @override
  String get refreshingInsightData =>
      'Обновление данных инсайтов, это может занять немного времени...';

  @override
  String refreshFailed(Object error) {
    return 'Обновление не удалось: $error';
  }

  @override
  String get sortUpdated => 'Порядок сортировки обновлен';

  @override
  String sortSaveFailed(Object error) {
    return 'Не удалось сохранить сортировку: $error';
  }

  @override
  String get insightCardDeleted => 'Карточка инсайта удалена';

  @override
  String deleteFailedShort(Object error) {
    return 'Удаление не удалось: $error';
  }

  @override
  String get knowledgeInsight => 'Инсайт знаний';

  @override
  String get completeSort => 'Завершить сортировку';

  @override
  String get noKnowledgeInsight => 'Нет инсайтов знаний';

  @override
  String insightProcessingBacklogMessage(Object count) {
    return 'Фоновые задачи все еще обрабатываются: $count.';
  }

  @override
  String get insightUnavailableMessage =>
      'Этот инсайт еще генерируется или был обновлен. Обновите инсайты и повторите позже.';

  @override
  String get artifactOpen => 'Открыть';

  @override
  String get updating => 'Обновление...';

  @override
  String get update => 'Обновить';

  @override
  String get enabled => 'Включено';

  @override
  String get disabled => 'Отключено';

  @override
  String appLockCooldown(Object seconds) {
    return 'Слишком много попыток. Повторите через $seconds с';
  }

  @override
  String get appLockOn => 'Блокировка приложения включена';

  @override
  String get appLockOff => 'Блокировка приложения отключена';

  @override
  String get enableAppLockFirst => 'Сначала включите блокировку приложения';

  @override
  String get enterFourDigitPassword => 'Введите 4-значный пароль';

  @override
  String get passwordSetAndLockOn =>
      'Пароль задан, блокировка приложения включена';

  @override
  String get appLockSettings => 'Настройки блокировки приложения';

  @override
  String get enableAppLock => 'Включить блокировку приложения';

  @override
  String get enableAppLockSubtitle => 'Пароль требуется при запуске приложения';

  @override
  String get enableBiometrics => 'Включить биометрию';

  @override
  String get biometricsSubtitle =>
      'Использовать Face ID или Touch ID для разблокировки';

  @override
  String get changePassword => 'Изменить пароль';

  @override
  String get setFourDigitPassword => 'Задать 4-значный пароль';

  @override
  String get reenterPasswordToConfirm =>
      'Введите пароль еще раз для подтверждения';

  @override
  String get passwordMismatch => 'Пароли не совпадают. Повторите попытку.';

  @override
  String confirmDeleteCharacter(Object name) {
    return 'Удалить персонажа \"$name\"? Это действие нельзя отменить.';
  }

  @override
  String get configureAiCharacter => 'Настроить AI-персонажа';

  @override
  String get addCharacter => 'Добавить персонажа';

  @override
  String get addCharacterSubtitle =>
      'Выберите AI-персонажей для вашей команды инсайтов. Они будут анализировать данные вашей жизни с разных углов.';

  @override
  String get noCharacters => 'Нет персонажей';

  @override
  String loadCharacterFailed(Object error) {
    return 'Не удалось загрузить персонажей: $error';
  }

  @override
  String get noTags => 'Нет тегов';

  @override
  String get createSuccess => 'Успешно создано';

  @override
  String get updateSuccess => 'Успешно обновлено';

  @override
  String saveFailed(Object error) {
    return 'Сохранение не удалось: $error';
  }

  @override
  String get newCharacter => 'Новый персонаж';

  @override
  String get editCharacter => 'Редактировать персонажа';

  @override
  String get save => 'Сохранить';

  @override
  String get characterName => 'Имя персонажа';

  @override
  String get characterNameHint => 'Дайте персонажу имя';

  @override
  String get pleaseEnterCharacterName => 'Введите имя персонажа';

  @override
  String get tagsLabel => 'Теги';

  @override
  String get tagsHint =>
      'например wisdom, recognition, macro\\nРазделяйте несколько тегов запятыми';

  @override
  String get characterPersonaLabel => 'Персона персонажа';

  @override
  String get characterPersonaHint =>
      'Включите персону, руководство по стилю, пример диалога, фильтры знаний и т. д.\\nИспользуйте ## для заголовков разделов.';

  @override
  String get pleaseEnterCharacterPersona => 'Введите персону персонажа';

  @override
  String permissionRequestError(Object error) {
    return 'Ошибка запроса разрешения: $error';
  }

  @override
  String get permissionRequiredTitle => 'Требуется разрешение';

  @override
  String get permissionPermanentlyDeniedMessage =>
      'Вы навсегда запретили это разрешение или оно требуется системой. Включите его в системных настройках.';

  @override
  String get getting => 'Получение...';

  @override
  String get unauthorized => 'Не авторизовано';

  @override
  String get authorizedGoToSettings =>
      'Авторизовано. Перейдите в системные настройки, чтобы изменить.';

  @override
  String get location => 'Геолокация';

  @override
  String get locationPermissionReason =>
      'Для записи мест и функций, связанных с локацией';

  @override
  String get photos => 'Фото';

  @override
  String get photosPermissionReason =>
      'Для выбора фото, сохранения сгенерированных изображений и т. д.';

  @override
  String get camera => 'Камера';

  @override
  String get cameraPermissionReason => 'Для съемки фото и видео';

  @override
  String get microphone => 'Микрофон';

  @override
  String get microphonePermissionReason =>
      'Для распознавания речи, записи и т. д.';

  @override
  String get calendarPermissionReason =>
      'Для записи расписания и чтения событий календаря';

  @override
  String get remindersPermissionReason =>
      'Для записи и чтения ваших напоминаний';

  @override
  String get fitnessAndMotion => 'Фитнес и движение';

  @override
  String get fitnessPermissionReason => 'Для записи данных здоровья и движения';

  @override
  String get notification => 'Уведомления';

  @override
  String get notificationPermissionReason =>
      'Для отправки расписаний и важных напоминаний';

  @override
  String get colorAgentNotificationPermissionTitle =>
      'Оставить C.O.L.O.R. Agent работать в фоне';

  @override
  String get colorAgentNotificationPermissionMessage =>
      'C.O.L.O.R. Agent работает локально на вашем устройстве. Уведомления позволяют C.O.L.O.R. показывать прогресс и продолжать обработку после выхода из приложения или выключения экрана. Если уведомления отключены, держите C.O.L.O.R. открытым на переднем плане до завершения задачи.';

  @override
  String get loadDetailFailedRetryShort =>
      'Не удалось загрузить детали, повторите позже.';

  @override
  String get total => 'Всего';

  @override
  String get estimatedCost => 'Примерная стоимость';

  @override
  String get byAgent => 'По агентам';

  @override
  String get timeUpdated => 'Время обновлено';

  @override
  String updateFailed(Object error) {
    return 'Обновление не удалось: $error';
  }

  @override
  String get locationUpdated => 'Локация обновлена';

  @override
  String get confirmDeleteCardMessage =>
      'Удалить эту карточку? Это действие нельзя отменить.';

  @override
  String get cardDetailNotFound => 'Детали карточки не найдены';

  @override
  String get saySomething => 'Напишите что-нибудь...';

  @override
  String get relatedMemories => 'Связанные воспоминания';

  @override
  String get viewMore => 'Показать еще';

  @override
  String get relatedRecords => 'Связанные записи';

  @override
  String get reply => 'Ответить';

  @override
  String get replySent => 'Ответ отправлен';

  @override
  String get insightTemplateGalleryTitle => 'Шаблоны карточек инсайтов';

  @override
  String get timelineTemplateGalleryTitle => 'Шаблоны карточек ленты';

  @override
  String get categoryTextual => 'Текстовые';

  @override
  String get timelineFilterAll => 'ВСЕ';

  @override
  String get insights => 'Инсайты';

  @override
  String get memoryTitle => 'Память';

  @override
  String get longTermProfile => 'Долгосрочный профиль';

  @override
  String get recentBuffer => 'Недавний буфер';

  @override
  String errorLoadingMemory(Object error) {
    return 'Ошибка загрузки памяти: $error';
  }

  @override
  String get agentConfiguration => 'Конфигурация агента';

  @override
  String get resetToDefaults => 'Сбросить к умолчаниям';

  @override
  String get resetAllAgentConfigurationsTitle =>
      'Сбросить все конфигурации агентов';

  @override
  String get resetAllAgentConfigurationsMessage =>
      'Вы уверены, что хотите сбросить все конфигурации агентов к значениям по умолчанию? Это действие нельзя отменить.';

  @override
  String get resetButton => 'Сбросить';

  @override
  String loadDataFailed(Object error) {
    return 'Не удалось загрузить данные: $error';
  }

  @override
  String saveConfigFailed(Object error) {
    return 'Не удалось сохранить конфигурацию: $error';
  }

  @override
  String get selectLlmClient => 'Выберите LLM Client:';

  @override
  String get agentConfigurationsReset => 'Конфигурации агентов сброшены';

  @override
  String resetFailed(Object error) {
    return 'Сброс не удался: $error';
  }

  @override
  String get modelConfiguration => 'Конфигурация модели';

  @override
  String get resetAllConfigurationsTitle => 'Сбросить все конфигурации';

  @override
  String get resetAllModelConfigurationsMessage =>
      'Вы уверены, что хотите сбросить все конфигурации моделей к значениям по умолчанию? Это действие нельзя отменить.';

  @override
  String get modelConfigurationsReset => 'Конфигурации моделей сброшены';

  @override
  String get cannotDeleteDefaultConfiguration =>
      'Нельзя удалить конфигурацию по умолчанию';

  @override
  String get cannotDeleteConfigurationTitle => 'Нельзя удалить конфигурацию';

  @override
  String configUsedByAgentsMessage(Object agentList) {
    return 'Эта конфигурация сейчас используется следующими агентами:\\n\\n$agentList\\n\\nПеред удалением переназначьте этих агентов.';
  }

  @override
  String get ok => 'OK';

  @override
  String get deleteConfigurationTitle => 'Удалить конфигурацию';

  @override
  String confirmDeleteConfigMessage(Object key) {
    return 'Вы уверены, что хотите удалить \"$key\"?';
  }

  @override
  String get defaultLabel => 'По умолчанию';

  @override
  String get setAsDefault => 'Сделать по умолчанию';

  @override
  String get invalidJsonInExtraField => 'Недопустимый JSON в поле Extra';

  @override
  String get keyAlreadyExists => 'Ключ уже существует';

  @override
  String get resetConfigurationTitle => 'Сбросить конфигурацию';

  @override
  String get resetConfigurationMessage =>
      'Сбросить эту конфигурацию к начальным значениям по умолчанию? Текущие изменения будут потеряны.';

  @override
  String get configurationResetPressSave =>
      'Конфигурация сброшена. Нажмите Сохранить, чтобы применить.';

  @override
  String get addConfiguration => 'Добавить конфигурацию';

  @override
  String get editConfiguration => 'Редактировать конфигурацию';

  @override
  String get duplicateConfiguration => 'Дублировать конфигурацию';

  @override
  String get duplicate => 'Дублировать';

  @override
  String get keyIdLabel => 'ID конфигурации';

  @override
  String get keyIdHelper =>
      'Назовите эту настройку, например deepseek или work-gpt.';

  @override
  String get required => 'Обязательно';

  @override
  String get clientLabel => 'Провайдер модели';

  @override
  String get providerGroupOpenAi => 'OpenAI';

  @override
  String get providerGroupAnthropic => 'Anthropic';

  @override
  String get providerGroupGoogle => 'Google';

  @override
  String get providerGroupOthers => 'Популярные';

  @override
  String get providerOpenAiApiKey => 'API-ключ';

  @override
  String get providerOpenAiResponses => 'API-ключ (Responses)';

  @override
  String get providerChatGptOauth => 'ChatGPT Pro/Plus';

  @override
  String get providerClaudeApiKey => 'API-ключ';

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
  String get providerOllama => 'Ollama (локально)';

  @override
  String get providerMimo => 'Xiaomi MIMO';

  @override
  String get providerColor => 'Прокси-сервис C.O.L.O.R.';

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
  String get colorSignIn => 'Войти';

  @override
  String get colorCreateAccount => 'Создать аккаунт';

  @override
  String get colorUsername => 'Имя пользователя';

  @override
  String get colorPassword => 'Пароль';

  @override
  String get colorCreateAccountLink => 'Создать аккаунт';

  @override
  String get colorSignInLink => 'Уже есть аккаунт? Войти';

  @override
  String get colorTopUp =>
      'Пополните баланс, чтобы начать использовать C.O.L.O.R. AI';

  @override
  String get colorTopUpSuccess => 'Пополнение успешно!';

  @override
  String get colorFillAllFields => 'Заполните все поля';

  @override
  String get colorUsernameTooShort =>
      'Имя пользователя должно быть не короче 6 символов';

  @override
  String get colorAuthFailed => 'Аутентификация не удалась';

  @override
  String get colorPaymentFailed => 'Не удалось создать платеж';

  @override
  String get colorLogout => 'Выйти';

  @override
  String get colorTopUpButton => 'Пополнить';

  @override
  String get colorTopUpChooseAmount => 'Выберите сумму';

  @override
  String colorTopUpEstimatedRecords(Object range) {
    return 'Около $range записей';
  }

  @override
  String get colorTopUpPlanStarter => 'Стартовый';

  @override
  String get colorTopUpPlanEveryday => 'На каждый день';

  @override
  String get colorTopUpPlanHighVolume => 'Большой объем';

  @override
  String get colorTopUpPlanCustom => 'Свои кредиты';

  @override
  String get colorTopUpPlanStarterSubtitle =>
      'Подходит, чтобы попробовать C.O.L.O.R. AI';

  @override
  String get colorTopUpPlanEverydaySubtitle =>
      'Подходит для регулярной организации';

  @override
  String get colorTopUpPlanHighVolumeSubtitle => 'Подходит для больших пакетов';

  @override
  String get colorTopUpPlanCustomSubtitle => 'Введите USD 1-10 000';

  @override
  String get colorTopUpCustomEstimate => 'Оценка основана на введенной сумме';

  @override
  String get colorCustomAmount => 'Своя сумма';

  @override
  String get colorViewHistory => 'История использования';

  @override
  String colorBalanceLabel(Object amount) {
    return 'Баланс: $amount';
  }

  @override
  String get colorConfirmPassword => 'Подтвердите пароль';

  @override
  String get colorPasswordMismatch => 'Пароли не совпадают';

  @override
  String colorPayAmount(Object amount) {
    return 'Пополнить на $amount';
  }

  @override
  String get modelIdLabel => 'Модель';

  @override
  String get modelIdHelper => 'например gemini-3.1-pro-preview, gpt-4o';

  @override
  String get fetchingModels => 'Получение моделей...';

  @override
  String get fetchModelsButton => 'Получить модели';

  @override
  String get enterApiKeyFirst =>
      'Сначала введите API Key, чтобы получить модели';

  @override
  String get apiKeyLabel => 'API-ключ';

  @override
  String get baseUrlLabel => 'Конечная точка API';

  @override
  String get advancedSettings => 'Расширенные настройки';

  @override
  String get testConnectionSuccess => 'Подключение успешно';

  @override
  String get testConnectionFailed => 'Подключение не удалось';

  @override
  String get testTypeText => 'Текст';

  @override
  String get testTypeVision => 'Зрение';

  @override
  String get testButton => 'Тест';

  @override
  String get testing => 'Тестирование...';

  @override
  String get proxyUrlOptional => 'Proxy URL (необязательно)';

  @override
  String get proxyUrlHelper => 'например http://127.0.0.1:7890';

  @override
  String get temperatureLabel => 'Температура';

  @override
  String get topPLabel => 'Top P';

  @override
  String get maxTokensLabel => 'Макс. токенов';

  @override
  String get extraParamsJson => 'Доп. параметры (JSON)';

  @override
  String get invalidJson => 'Недопустимый JSON';

  @override
  String get warning => 'Неполная настройка';

  @override
  String get invalidConfigurationWarning =>
      'Конфигурация еще не завершена (например, отсутствует API Key или Model ID). Вы все равно можете сохранить ее и настроить позже. Продолжить?';

  @override
  String invalidModelConfigDetailed(Object agentId, Object configKey) {
    return 'AI Agent \"$agentId\" нужна действительная конфигурация модели (ключ: \"$configKey\") для работы. Проверьте настройки модели.';
  }

  @override
  String get invalidModelConfigPlain =>
      'Можно продолжать записи без ИИ. Включите ИИ, когда захотите, чтобы он упорядочивал и кратко пересказывал сохранённое.';

  @override
  String get keepRecording => 'Продолжить запись';

  @override
  String get turnOnAi => 'Включить ИИ';

  @override
  String get discardChangesTitle => 'Покинуть эту страницу?';

  @override
  String get discardChangesMessage =>
      'Если вы внесли изменения, сохраните их перед выходом.';

  @override
  String get discardButton => 'Отбросить';

  @override
  String get chooseLanguage => 'Выбрать язык';

  @override
  String get chooseAvatar => 'Выбрать аватар';

  @override
  String get configureNow => 'Настроить сейчас';

  @override
  String get modelNotConfiguredBanner =>
      'AI-модель еще не настроена. Настройте ее, чтобы открыть все функции.';

  @override
  String get modelNotConfiguredSubmitHint =>
      'Настройте AI-модель перед публикацией';

  @override
  String get processingStatus => 'Обработка';

  @override
  String get waitingForNetworkStatus => 'Ожидание сети';

  @override
  String get failedStatus => 'Сбой';

  @override
  String get failureReason => 'Причина сбоя';

  @override
  String get unknownError => 'Произошла неизвестная ошибка';

  @override
  String get enableFitness => 'Включить фитнес';

  @override
  String get fitnessBannerMessage =>
      'Разрешите доступ к фитнесу, чтобы отслеживать здоровье и активность.';

  @override
  String get fitnessDismissTitle => 'Пропустить доступ к фитнесу?';

  @override
  String get fitnessDismissMessage =>
      'Без разрешения фитнеса приложение не сможет автоматически собирать данные здоровья для инсайтов и автозаписи.';

  @override
  String get skipAnyway => 'Все равно пропустить';

  @override
  String get proModelHint => 'Эта модель требует подписку ChatGPT Pro/Plus.';

  @override
  String get searchKnowledgeBase => 'Поиск в базе знаний...';

  @override
  String get searchKnowledgeHint =>
      'Введите ключевое слово для поиска по именам файлов или содержимому';

  @override
  String noSearchResults(Object query) {
    return 'Нет результатов для \"$query\"';
  }

  @override
  String get onlyMarkdownPreview =>
      'Поддерживается только предпросмотр Markdown';

  @override
  String get backupAndRestore => 'Резервное копирование и восстановление';

  @override
  String get createBackup => 'Создать резервную копию';

  @override
  String get restoreBackup => 'Восстановить резервную копию';

  @override
  String get backupDescription =>
      'Упакуйте все ваши данные (карточки, базу знаний, инсайты, настройки) в файл .color. Сохраните его в iCloud Drive, Google Drive или любое место через share sheet.';

  @override
  String get restoreDescription =>
      'Выберите файл резервной копии .color для восстановления всех данных. Это перезапишет текущие данные.';

  @override
  String get selectBackupFile => 'Выбрать файл резервной копии';

  @override
  String get estimatedSize => 'Примерный размер';

  @override
  String get backupComplete => 'Резервная копия создана';

  @override
  String backupFailed(Object error) {
    return 'Резервное копирование не удалось: $error';
  }

  @override
  String get confirmRestore => 'Подтвердить восстановление';

  @override
  String get confirmRestoreMessage =>
      'Восстановление перезапишет все текущие данные, включая карточки, базу знаний, инсайты и настройки. Это нельзя отменить. Продолжить?';

  @override
  String get restoreComplete => 'Восстановление завершено';

  @override
  String get restoreAppliedHint => 'Данные восстановлены и перезагружены.';

  @override
  String get restoreRestartHint =>
      'Данные восстановлены. Перезапустите приложение, чтобы все изменения вступили в силу.';

  @override
  String restoreFailed(Object error) {
    return 'Восстановление не удалось: $error';
  }

  @override
  String get invalidBackupFile =>
      'Недопустимый файл резервной копии. Выберите файл .color.';

  @override
  String get automaticBackup => 'Автоматическое резервное копирование';

  @override
  String get autoBackupDescription =>
      'Когда включено, C.O.L.O.R. создает не более одного локального снимка в день после запуска или возвращения на передний план.';

  @override
  String get backupSensitiveSettingsHint =>
      'Ключи API, токены входа и блокировка приложения по умолчанию не включаются.';

  @override
  String get backupIncludeAiConfigTitle =>
      'Включать настройки ИИ в резервные копии';

  @override
  String get backupIncludeAiConfigSubtitle =>
      'При включении настройки моделей и ключи API записываются в резервную копию в открытом виде и восстанавливаются вместе с ней. Храните копии только в надежном месте.';

  @override
  String get backupLocation => 'Место';

  @override
  String get backupLocationDetails => 'Сведения о месте';

  @override
  String get backupLocationSummary => 'Показано в приложении';

  @override
  String get backupLocationFullPath => 'Полный путь';

  @override
  String get backupLocationUri => 'URI доступа к папке';

  @override
  String get copyBackupLocationPath => 'Копировать путь';

  @override
  String get backupLocationCopied => 'Место резервной копии скопировано';

  @override
  String androidBackupLocationSelected(Object folderName) {
    return 'Выбранная папка: $folderName';
  }

  @override
  String get iosICloudBackupLocation => 'iCloud Drive > C.O.L.O.R. > Backups';

  @override
  String get iosAppDocumentsBackupLocation =>
      'Files > On My iPhone > C.O.L.O.R. > Backups';

  @override
  String get autoBackupStatus => 'Статус';

  @override
  String get noAutoBackupYet => 'Автоматических резервных копий пока нет';

  @override
  String lastBackupAt(Object time) {
    return 'Последняя копия: $time';
  }

  @override
  String get autoBackupRetention => 'Хранение';

  @override
  String autoBackupRetentionDays(Object days) {
    return '$days дн.';
  }

  @override
  String get autoBackupRetentionForever => 'Хранить всегда';

  @override
  String get autoBackupMaxSize => 'Лимит хранилища';

  @override
  String autoBackupRetentionLimitHint(Object size) {
    return 'Автоматическая очистка удерживает автоматические снимки в пределах $size. Снимки безопасности и ручные экспорты хранятся отдельно.';
  }

  @override
  String get createSnapshotNow => 'Создать копию сейчас';

  @override
  String get backupLocationMenu => 'Изменить место';

  @override
  String get defaultBackupLocation => 'Папка резервных копий по умолчанию';

  @override
  String get defaultBackupLocationAndroidDesc =>
      'Использовать внешнюю папку файлов C.O.L.O.R., специфичную для приложения. Разрешение на хранилище не нужно.';

  @override
  String get chooseBackupLocation => 'Выбрать папку резервных копий';

  @override
  String get chooseBackupLocationAndroidDesc =>
      'Выберите папку системным выборщиком Android и предоставьте C.O.L.O.R. постоянный доступ.';

  @override
  String get storedBackups => 'Сохраненные резервные копии';

  @override
  String get noStoredBackups =>
      'Автоматические копии появятся здесь после первого снимка.';

  @override
  String get backupTypeAutoSnapshot => 'Автоматический снимок';

  @override
  String get backupTypeSafetySnapshot => 'Снимок безопасности';

  @override
  String get backupTypeManualBackup => 'Ручная резервная копия';

  @override
  String get refresh => 'Обновить';

  @override
  String get restoreThisBackup => 'Восстановить эту копию';

  @override
  String get deleteThisBackup => 'Удалить эту копию';

  @override
  String get confirmDeleteBackup => 'Удалить резервную копию?';

  @override
  String confirmDeleteBackupMessage(Object fileName) {
    return 'Удалить $fileName? Это удалит сохраненный файл резервной копии, и действие нельзя отменить.';
  }

  @override
  String backupDeleted(Object fileName) {
    return 'Резервная копия удалена: $fileName';
  }

  @override
  String backupDeleteFailed(Object error) {
    return 'Не удалось удалить резервную копию: $error';
  }

  @override
  String get creatingSafetySnapshot => 'Создание снимка безопасности...';

  @override
  String autoBackupCreated(Object fileName) {
    return 'Снимок создан: $fileName';
  }

  @override
  String backupLocationFailed(Object error) {
    return 'Не удалось обновить место резервной копии: $error';
  }

  @override
  String get backupImportCreatedAt => 'Создано';

  @override
  String get backupImportSourceVersion => 'Версия источника';

  @override
  String get backupImportFlavor => 'Сборка';

  @override
  String get backupLegacyFormat => 'Старая резервная копия (без manifest)';

  @override
  String get restoreInProgress => 'Восстановление резервной копии...';

  @override
  String get dataStorage => 'Хранилище данных';

  @override
  String get dataStorageDescriptionAndroid =>
      'Выберите свою папку для хранения workspace. Данные сохраняются при переустановке приложения.';

  @override
  String get dataStorageDescriptionIOS =>
      'Включите iCloud, чтобы синхронизировать workspace между устройствами и сохранить данные при переустановке приложения.';

  @override
  String get storageLocationApp => 'Хранилище приложения';

  @override
  String get storageLocationAppDesc =>
      'Данные хранятся внутри приложения и будут удалены при его удалении.';

  @override
  String get storageLocationCustom => 'Хранилище устройства (своя папка)';

  @override
  String get storageLocationCustomDesc =>
      'Храните данные в выбранной вами папке. Данные сохранятся после переустановки, если папка останется.';

  @override
  String get storageLocationICloud => 'Хранить в iCloud';

  @override
  String get storageLocationICloudDesc =>
      'Синхронизируйте workspace между устройствами Apple. Данные сохранятся после переустановки.';

  @override
  String storageLocationCurrent(Object location) {
    return 'Сейчас: $location';
  }

  @override
  String get icloudRequiresCapability =>
      'Войдите в iCloud и включите iCloud Drive, чтобы использовать хранилище iCloud.';

  @override
  String get loadingFromICloud => 'Восстановление данных из iCloud…';

  @override
  String get switchingToICloud => 'Переключение на хранилище iCloud…';

  @override
  String get switchingStorage => 'Переключение хранилища…';

  @override
  String get customFolderAccessDenied =>
      'Не удается читать или писать в эту папку. Предоставьте разрешение на хранилище или выберите другое место.';

  @override
  String get configured => 'Настроено';

  @override
  String get apiKeyNotSet => 'API Key не задан — нажмите, чтобы настроить';

  @override
  String get bottomNavTimeline => 'Лента';

  @override
  String get bottomNavLibrary => 'Библиотека';

  @override
  String get aiGeneratedLabel => 'Сгенерировано AI';

  @override
  String sourceTraceWithCount(Object count) {
    return 'СЛЕД ИСТОЧНИКОВ ($count)';
  }

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountDesc =>
      'Навсегда удалить все локальные данные и сбросить приложение.';

  @override
  String get deleteAccountConfirmTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountConfirmMessage =>
      'Это навсегда удалит все ваши данные, включая карточки ленты, базу знаний, записи и настройки. Это действие нельзя отменить.';

  @override
  String deleteAccountTypeName(Object name) {
    return 'Введите \"$name\" для подтверждения';
  }

  @override
  String get deleteAccountTypeHint =>
      'Введите имя пользователя для подтверждения';

  @override
  String get llmConsentTitle => 'Согласие на передачу данных';

  @override
  String llmConsentMessage(Object provider) {
    return 'Чтобы включить AI-функции, C.O.L.O.R. должен отправлять ваши данные в $provider для обработки. Это включает:\\n\\n• Введенный вами текст (заметки, расшифровки голоса)\\n• Метаданные фото и извлеченный текст (OCR)\\n• Сводки здоровья и фитнеса\\n• Содержимое карточек ленты\\n\\nВаши данные отправляются напрямую с вашего устройства в $provider. C.O.L.O.R. не хранит и не передает ваши данные через какой-либо другой сервер.\\n\\nОзнакомьтесь с политикой конфиденциальности $provider, чтобы узнать, как они обрабатывают ваши данные.\\n\\nВы согласны отправлять ваши данные в $provider для AI-обработки?';
  }

  @override
  String get llmConsentAgree => 'Согласен';

  @override
  String get llmConsentDecline => 'Отклонить';

  @override
  String get customAgents => 'Пользовательские агенты';

  @override
  String get noCustomAgents => 'Пользовательские агенты не настроены.';

  @override
  String get deleteAgent => 'Удалить агента';

  @override
  String deleteAgentConfirm(Object name) {
    return 'Удалить пользовательского агента \"$name\"?';
  }

  @override
  String get deleted => 'Удалено';

  @override
  String get saved => 'Сохранено';

  @override
  String get newAgent => 'Новый агент';

  @override
  String get editAgent => 'Редактировать агента';

  @override
  String get agentName => 'Имя агента';

  @override
  String get agentNameHint => 'my-custom-agent';

  @override
  String get agentNameRequired => 'Обязательно';

  @override
  String get agentNameInvalid => 'Только буквы, цифры и дефисы';

  @override
  String get agentNameExists => 'Имя уже существует';

  @override
  String get hostAgentType => 'Тип host-агента';

  @override
  String get skillDirectory => 'Каталог skill';

  @override
  String get skillDirInvalid =>
      'Должен быть относительным путем (без начального / или ..)';

  @override
  String get workingDirectory => 'Рабочий каталог (необязательно)';

  @override
  String get workingDirectoryHint =>
      'Оставьте пустым для workspace по умолчанию';

  @override
  String get llmConfig => 'Конфигурация LLM';

  @override
  String get eventType => 'Тип события';

  @override
  String get executionMode => 'Режим выполнения';

  @override
  String get executionModeAsync => 'Async';

  @override
  String get executionModeSync => 'Sync';

  @override
  String get dependsOn => 'Зависит от';

  @override
  String get dependsOnHint => 'Выберите зависимости';

  @override
  String get priority => 'Приоритет';

  @override
  String get maxRetries => 'Макс. повторов';

  @override
  String get systemPromptLabel => 'System Prompt (необязательно)';

  @override
  String get systemPromptHint =>
      'Дополнительные инструкции, добавляемые к промпту host-агента';

  @override
  String get eventSerializer => 'Сериализатор событий';

  @override
  String get eventSerializerDefault => 'По умолчанию (XML)';

  @override
  String get enabledLabel => 'Включено';

  @override
  String get skillsManagement => 'Управление skills';

  @override
  String get skillsManagementEmpty => 'Skills пока нет';

  @override
  String get downloadSkill => 'Скачать skill';

  @override
  String get downloadFile => 'Скачать файл';

  @override
  String get downloading => 'Загрузка...';

  @override
  String get downloadSuccess => 'Skill успешно скачан';

  @override
  String downloadFailed(Object error) {
    return 'Загрузка не удалась: $error';
  }

  @override
  String get deleteConfirm => 'Подтвердить удаление';

  @override
  String deleteConfirmMessage(String name) {
    return 'Вы уверены, что хотите удалить \"$name\"?';
  }

  @override
  String get invalidUrl => 'Введите действительный URL';

  @override
  String get urlHint => 'https://example.com/skill.zip';

  @override
  String get newFolder => 'Новая папка';

  @override
  String get newFile => 'Новый файл';

  @override
  String get folderName => 'Имя папки';

  @override
  String get fileName => 'Имя файла';

  @override
  String get nameRequired => 'Имя обязательно';

  @override
  String get nameInvalid => 'Имя не может содержать / или ..';

  @override
  String createFailed(Object error) {
    return 'Создание не удалось: $error';
  }

  @override
  String get fileContent => 'Содержимое файла';

  @override
  String get saveSuccess => 'Успешно сохранено';

  @override
  String downloadToCurrentDir(String dir) {
    return 'Zip будет распакован в текущий каталог: $dir';
  }

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get privacyPolicyDesc => 'Как C.O.L.O.R. обрабатывает ваши данные';

  @override
  String get llmAuthError =>
      'Аутентификация API не удалась. Проверьте конфигурацию LLM в настройках.';

  @override
  String get llmBadRequestError =>
      'Запрос был отклонен провайдером LLM. Текущий модель может не поддерживать формат ввода.';

  @override
  String get llmRateLimitError => 'Превышен лимит API. Повторите позже.';

  @override
  String get llmServerError =>
      'Сервис LLM временно недоступен. Повторите позже.';

  @override
  String get llmNetworkError =>
      'Сетевое подключение не удалось. Проверьте интернет-соединение.';

  @override
  String get llmUnknownError =>
      'При обработке вашего контента произошла непредвиденная ошибка.';

  @override
  String get llmErrorDialogTitle => 'Обработка не удалась';

  @override
  String get goToModelConfig => 'Перейти в настройки';

  @override
  String get speechModelDownloadTitle => 'Скачать модель речи';

  @override
  String speechModelDownloadDesc(Object sizeMB) {
    return 'Требуется разовая загрузка модели (~$sizeMB МБ).\\n\\nПосле загрузки транскрибация полностью выполняется на устройстве.';
  }

  @override
  String get speechModelStartDownload => 'Начать загрузку';

  @override
  String get speechModelChooseSource => 'Выберите источник загрузки:';

  @override
  String get speechModelChinaMirror => '🇨🇳 China Mirror (быстрее в CN)';

  @override
  String get speechModelGithub => '🌐 GitHub (Global)';

  @override
  String get speechModelDownloading => 'Загрузка модели...';

  @override
  String get speechModelConnecting => 'Подключение...';

  @override
  String get deleteSpeechModel => 'Удалить модель речи';

  @override
  String get confirmDeleteSpeechModelMessage =>
      'Удалить загруженные файлы локальной модели распознавания речи? Они будут скачаны снова при следующем использовании локального speech-to-text.';

  @override
  String get speechModelDeletedSuccess => 'Файлы модели речи удалены';

  @override
  String get speechModelNotDownloaded =>
      'Загруженные файлы модели речи не найдены';

  @override
  String speechModelDeleteFailed(Object error) {
    return 'Не удалось удалить файлы модели речи: $error';
  }

  @override
  String get speechNoResult => 'Речь не обнаружена';

  @override
  String get useLocalSpeechToTextTitle =>
      'Использовать локальный speech-to-text';

  @override
  String get useLocalSpeechToTextDesc =>
      'Когда включено, аудио транскрибируется на устройстве перед отправкой — полезно для моделей, которые не поддерживают аудиоввод. Когда отключено, исходное аудио отправляется напрямую в модель.';

  @override
  String get localSpeechModelTitle => 'Речевая модель';

  @override
  String get localSpeechModelSenseVoice => 'SenseVoice';

  @override
  String get localSpeechModelWhisper => 'Многоязычная';

  @override
  String get localSpeechLanguageTitle => 'Язык речи';

  @override
  String get localSpeechLanguageAuto => 'Авто';

  @override
  String get localSpeechLanguageUnsupported =>
      'Эта модель на устройстве не покрывает этот язык. Многоязычная включает немецкий и другие европейские языки. SenseVoice покрывает китайский, английский, японский, корейский и кантонский.';

  @override
  String get analyzeVocalToneTitle => 'Анализировать тон голоса';

  @override
  String get analyzeVocalToneDesc =>
      'По умолчанию выключено. Когда включено, короткая заметка о настроении и энергии добавляется в черновик перед отправкой. Модель на устройстве остается на устройстве. Аудио уходит в настроенную модель только если у модели на устройстве нет метки тона.';

  @override
  String vocalToneLine(String mood, String energy) {
    return 'Тон голоса: $mood, $energy.';
  }

  @override
  String get vocalToneMoodHappy => 'радостный';

  @override
  String get vocalToneMoodSad => 'грустный';

  @override
  String get vocalToneMoodAngry => 'злой';

  @override
  String get vocalToneMoodCalm => 'спокойный';

  @override
  String get vocalToneMoodTense => 'напряженный';

  @override
  String get vocalToneMoodDispleased => 'недовольный';

  @override
  String get vocalToneMoodSurprised => 'удивленный';

  @override
  String get vocalToneMoodLaughter => 'смех';

  @override
  String get vocalToneMoodCrying => 'плач';

  @override
  String get vocalToneEnergyLow => 'низкая энергия';

  @override
  String get vocalToneEnergySteady => 'ровная энергия';

  @override
  String get vocalToneEnergyHigh => 'высокая энергия';

  @override
  String get pendingAiProcessingHint => 'Настройте AI-модель для обработки';

  @override
  String get visionBadge => 'Зрение';

  @override
  String get notMultimodalHint =>
      'C.O.L.O.R. полагается на мультимодальные возможности модели для анализа медиа. Если ваши записи содержат изображения, убедитесь, что настроенная модель поддерживает ввод изображений.';

  @override
  String get defaultModelPrefix => 'По умолчанию';

  @override
  String get recommendedBadge => 'Рекомендуется';

  @override
  String get readOnlyBadge => 'CHAT';

  @override
  String get switchCompanion => 'Сменить компаньона';

  @override
  String get personaChatInputHint => 'Введите сообщение...';

  @override
  String get today => 'Сегодня';

  @override
  String get tomorrow => 'Завтра';

  @override
  String get yesterday => 'Вчера';

  @override
  String get showInsightTextTitle =>
      'Показывать комментарий инсайта C.O.L.O.R.';

  @override
  String get showInsightTextDesc =>
      'Показывать ли инсайт C.O.L.O.R. как закрепленный комментарий в разделе комментариев деталей карточки.';

  @override
  String get enableCharacterAutonomyTitle =>
      'Восприятие и инициатива персонажа';

  @override
  String get enableCharacterAutonomyDesc =>
      'Разрешите спутнику запоминать новые записи в фоновом режиме и решать, когда написать вам.';

  @override
  String get enableCharacterCommentTitle => 'Автокомментарии персонажей';

  @override
  String get enableCharacterCommentDesc =>
      'Персонажи автоматически комментируют новые записи.';

  @override
  String get maxCommentCharactersTitle => 'Макс. персонажей для комментариев';

  @override
  String get maxCommentCharactersDesc =>
      'Сколько персонажей могут комментировать каждую запись.';

  @override
  String replyTo(String name) {
    return 'Ответить $name';
  }

  @override
  String get cdnSignalsComments => 'Получен новый ответ';

  @override
  String get cdnSignalsInsight => 'Сгенерирован новый инсайт';

  @override
  String get cdnSignalsBoth => 'Новый ответ и инсайт';

  @override
  String get untitledCard => 'Карточка без названия';

  @override
  String get locationContextTitle => 'Контекст локации';

  @override
  String get locationContextDescription =>
      'Текущий город и район для чата с агентом';

  @override
  String get locationContextAttachTitle => 'Прикреплять текущую локацию к чату';

  @override
  String get locationContextAttachDesc =>
      'Использует GPS устройства и обратное геокодирование, чтобы предоставить агенту контекст города, района и окрестностей.';

  @override
  String get reverseGeocodingProvider => 'Провайдер обратного геокодирования';

  @override
  String get amapProviderName => 'Amap';

  @override
  String get amapApiKey => 'Amap API Key';

  @override
  String get amapGcj02Note =>
      'Amap использует координаты GCJ-02. GPS устройства преобразуется перед обратным геокодированием.';

  @override
  String get contextGranularity => 'Детализация контекста';

  @override
  String get granularityCity => 'Город';

  @override
  String get granularityDistrict => 'Район';

  @override
  String get granularityNeighborhood => 'Окрестности';

  @override
  String get granularityStreet => 'Улица';

  @override
  String get granularityFullAddress => 'Кандидат полного адреса';

  @override
  String get locationFreshness => 'Актуальность локации';

  @override
  String minutesShort(int minutes) {
    return '$minutes мин.';
  }

  @override
  String get oneHour => '1 час';

  @override
  String get testCurrentLocation => 'Проверить текущую локацию';

  @override
  String locationTestFailed(String error) {
    return 'Сбой: $error';
  }

  @override
  String get locationDebugGps => 'GPS';

  @override
  String get locationDebugReverseGeocode => 'Обратное геокодирование';

  @override
  String get locationDebugProvider => 'Провайдер';

  @override
  String get locationDebugAgentContext => 'Контекст агента';

  @override
  String get locationDebugSource => 'Источник';

  @override
  String get locationDebugAddressSummary => 'Сводка адреса';

  @override
  String get locationDebugFullAddress => 'Полный адрес';

  @override
  String get locationDebugCoordinates => 'Координаты';

  @override
  String get locationDebugAccuracy => 'Точность';

  @override
  String get locationDebugReason => 'Причина';

  @override
  String get locationDebugOk => 'OK';

  @override
  String get locationDebugUnavailable => 'недоступно';

  @override
  String get locationDebugInjected => 'внедрено';

  @override
  String get locationDebugNotInjected => 'не внедрено';

  @override
  String get locationStatusUpdatedAt => 'Обновлено';

  @override
  String get locationStatusSuccessTitle => 'Текущая локация готова';

  @override
  String get locationStatusSuccessBody =>
      'C.O.L.O.R. может прикрепить эту сводку локации, когда контекст локации уместен.';

  @override
  String get locationStatusApproximateTitle => 'Только приблизительная локация';

  @override
  String get locationStatusApproximateBody =>
      'Точность похожа на уровень города или района. Можно продолжать использовать ее или включить Точную геопозицию в системных настройках для более плотного контекста.';

  @override
  String get locationStatusServiceDisabledTitle =>
      'Системная геолокация выключена';

  @override
  String get locationStatusServiceDisabledBody =>
      'C.O.L.O.R. использует только GPS устройства и не выводит локацию из сети или IP. На Android откройте настройки Location; на iOS включите Settings > Privacy & Security > Location Services.';

  @override
  String get locationStatusPermissionDeniedTitle =>
      'Нужно разрешение на локацию';

  @override
  String get locationStatusPermissionDeniedBody =>
      'Разрешите C.O.L.O.R. использовать локацию при тестировании или когда нужен контекст локации. Постоянный доступ не запрашивается.';

  @override
  String get locationStatusPermissionForeverTitle =>
      'Разрешение на локацию заблокировано';

  @override
  String get locationStatusPermissionForeverBody =>
      'Откройте настройки приложения и разрешите локацию для C.O.L.O.R.. На iOS достаточно While Using the App.';

  @override
  String get locationStatusDisabledTitle => 'Контекст локации выключен';

  @override
  String get locationStatusDisabledBody =>
      'Включите переключатель выше и сохраните, когда хотите, чтобы C.O.L.O.R. прикреплял локацию устройства к контексту агента.';

  @override
  String get locationStatusGeocodeUnavailableTitle =>
      'GPS работает, поиск адреса не удался';

  @override
  String get locationStatusGeocodeUnavailableBody =>
      'У C.O.L.O.R. есть координаты, но GPS-only контекст не будет внедрен в агента. Проверьте провайдера обратного геокодирования и повторите.';

  @override
  String get locationStatusUnavailableTitle => 'Локация недоступна';

  @override
  String get locationStatusUnavailableBody =>
      'Проверьте системные службы геолокации и разрешение приложения, затем повторите тест.';

  @override
  String get allowLocationPermissionButton => 'Разрешить доступ к локации';

  @override
  String get openAppSettingsButton => 'Открыть настройки приложения';

  @override
  String get openLocationSettingsButton => 'Открыть настройки локации';

  @override
  String get locationSettingsOpenFailed =>
      'Не удалось открыть системные настройки.';

  @override
  String locationActionFailed(String error) {
    return 'Действие с локацией не удалось: $error';
  }

  @override
  String get settingsSearchPlaceholder => 'Поиск настроек...';

  @override
  String get settingsSearchEmpty => 'Подходящие настройки не найдены';

  @override
  String get importCharacterCard => 'Импортировать персонажа / навык';

  @override
  String get firstMessageLabel => 'Первое сообщение';

  @override
  String get firstMessageHint =>
      'Приветствие в первом разговоре (необязательно)';

  @override
  String get systemPromptOverrideLabel => 'Переопределение System Prompt';

  @override
  String get systemPromptOverrideHint =>
      'Переопределить system prompt по умолчанию (расширенно, необязательно)';

  @override
  String get postHistoryInstructionsLabel => 'Инструкции после истории';

  @override
  String get postHistoryInstructionsHint =>
      'Инструкции, внедряемые после истории чата и перед ответом (необязательно)';

  @override
  String get mesExampleLabel => 'Примеры сообщений';

  @override
  String get mesExampleHint =>
      'Примеры диалогов, показывающие стиль персонажа (необязательно)';

  @override
  String get worldBookTitle => 'World Book';

  @override
  String get worldBookSubtitle =>
      'Фоновые знания, внедряемые при срабатывании ключевых слов';

  @override
  String get characterMemoryTitle => 'Память персонажа';

  @override
  String get characterMemorySubtitle =>
      'Динамика отношений и воспоминания взаимодействий между персонажем и пользователем';

  @override
  String get addTooltip => 'Добавить';

  @override
  String get constantBadge => 'Постоянно';

  @override
  String worldEntryFallbackName(Object index) {
    return 'Запись $index';
  }

  @override
  String keywordsPrefix(Object keys) {
    return 'Ключевые слова: $keys';
  }

  @override
  String memoryFallbackName(Object index) {
    return 'Память $index';
  }

  @override
  String get addWorldEntry => 'Добавить запись World Book';

  @override
  String get editWorldEntry => 'Редактировать запись World Book';

  @override
  String get commentTitleLabel => 'Комментарий / Заголовок';

  @override
  String get entryDescriptionHint => 'Описание записи (необязательно)';

  @override
  String get triggerKeywordsLabel => 'Ключевые слова-триггеры';

  @override
  String get triggerKeywordsHint => 'Через запятую, например: magic, spell';

  @override
  String get contentLabel => 'Содержимое';

  @override
  String get worldEntryContentHint =>
      'Фоновые знания, внедряемые при срабатывании ключевых слов';

  @override
  String get enabledCheckbox => 'Включено';

  @override
  String get addMemory => 'Добавить память';

  @override
  String get editMemory => 'Редактировать память';

  @override
  String get memoryLabelField => 'Метка';

  @override
  String get memoryLabelHint =>
      'Уникальный идентификатор, например: предпочтение имени';

  @override
  String get memoryContentHint => 'Содержимое памяти';

  @override
  String get salienceLabel => 'Значимость: ';

  @override
  String get labelCannotBeEmpty => 'Метка не может быть пустой';

  @override
  String importSuccess(Object name) {
    return '$name успешно импортирован';
  }

  @override
  String importFailed(Object error) {
    return 'Импорт не удался: $error';
  }

  @override
  String get skillDescriptionLabel => 'Описание навыка';

  @override
  String skillReferencesCount(Object count) {
    return 'Файлов справки: $count (после импорта сохраняются в рабочей области персонажа и читаются по мере необходимости)';
  }

  @override
  String get supportedFormats => 'Поддерживаемые форматы';

  @override
  String get tavernImportDescription =>
      '• Карточки персонажей SillyTavern V2 (.json)\\n• PNG-изображения со встроенными карточками (.png)\\n\\nПоля вроде persona, world book и т. д. будут автоматически сопоставлены с форматом персонажей C.O.L.O.R..\n• Навыки личности (.md / .zip с SKILL.md)\n\nПоля вроде persona и world book автоматически сопоставляются с форматом C.O.L.O.R.; файлы навыка становятся персонажем, а справочные материалы сохраняются в его рабочей области.';

  @override
  String get pickCharacterFile => 'Выбрать файл персонажа';

  @override
  String get repickFile => 'Выбрать другой файл';

  @override
  String get personaSettingSection => 'Persona';

  @override
  String get systemPromptSection => 'System Prompt';

  @override
  String worldEntriesCount(Object count) {
    return 'World Book: записей $count';
  }

  @override
  String fileLabel(Object filename) {
    return 'Файл: $filename';
  }

  @override
  String conflictWarning(Object names) {
    return 'Персонаж с тем же именем уже существует: $names. Импорт создаст нового персонажа, не перезаписывая существующих.';
  }

  @override
  String get setPrimaryCompanionTitle => 'Сделать основным компаньоном';

  @override
  String get setPrimaryCompanionSubtitle =>
      'Автоматически сделать основным компаньоном после импорта';

  @override
  String get confirmImport => 'Подтвердить импорт';

  @override
  String get chatBackground => 'Фон чата';

  @override
  String get chooseChatBackgroundImage => 'Выбрать фоновое изображение';

  @override
  String get earlyUpdateSettingsTitle => 'Обновления раннего доступа';

  @override
  String get earlyUpdateSettingsDesc =>
      'Проверять pre-release GitHub для подходящего Early APK, скачивать его и передавать установщику Android.';

  @override
  String get earlyUpdateUnsupported =>
      'Ранние обновления доступны только в Android Early build.';

  @override
  String get earlyUpdateAutoCheckTitle => 'Автоматически проверять обновления';

  @override
  String get earlyUpdateAutoCheckDesc =>
      'Проверять при запуске не чаще одного раза в 12 часов.';

  @override
  String get earlyUpdateWifiOnlyTitle => 'Скачивать только по Wi-Fi';

  @override
  String get earlyUpdateWifiOnlyDesc =>
      'Пропускать загрузки обновлений при использовании мобильных данных.';

  @override
  String get earlyUpdateAutoInstallTitle =>
      'Автоматически скачать и установить';

  @override
  String get earlyUpdateAutoInstallDesc =>
      'Когда найдена новая сборка, скачать ее и автоматически открыть установщик Android.';

  @override
  String get earlyUpdateCheckNow => 'Проверить сейчас';

  @override
  String get earlyUpdateChecking => 'Проверка pre-release GitHub...';

  @override
  String get earlyUpdateSkippedMobile =>
      'Пропущено, потому что включены загрузки только по Wi-Fi.';

  @override
  String get earlyUpdateNoUpdate => 'У вас уже последняя Early build.';

  @override
  String earlyUpdateFound(Object version, Object build) {
    return 'Доступна Early build $version+$build.';
  }

  @override
  String get earlyUpdateDownloadAndInstall => 'Скачать и установить';

  @override
  String get earlyUpdateDownloadInProgress => 'Загрузка обновления...';

  @override
  String earlyUpdateDownloadingPercent(Object percent) {
    return 'Загрузка обновления: $percent%';
  }

  @override
  String get earlyUpdateDownloadReadyToInstall =>
      'Пакет обновления скачан. Готов к установке.';

  @override
  String get earlyUpdateInstallDownloadedPackage =>
      'Установить скачанный пакет';

  @override
  String get earlyUpdateClearDownloadedPackage => 'Очистить скачанный пакет';

  @override
  String get earlyUpdateClearDownloadedPackageSuccess =>
      'Скачанный пакет обновления очищен.';

  @override
  String get earlyUpdateInstallStarted => 'Установщик Android открыт.';

  @override
  String get earlyUpdateInstallPermissionRequired =>
      'Разрешите C.O.L.O.R. устанавливать неизвестные приложения, затем снова нажмите скачать и установить.';

  @override
  String earlyUpdateLastChecked(Object time) {
    return 'Последняя проверка: $time';
  }

  @override
  String earlyUpdateCheckFailed(Object error) {
    return 'Проверка обновления не удалась: $error';
  }

  @override
  String get earlyUpdateDialogTitle => 'Доступно Early-обновление';

  @override
  String get earlyUpdateReleaseNotes => 'Примечания к выпуску';

  @override
  String get dismissAllNotifications => 'Очистить все';

  @override
  String get dismissByType => 'Очистить по типу';

  @override
  String get dismissTypeSystemAction => 'Напоминания и события';

  @override
  String get dismissTypeClarification => 'Уточнения';

  @override
  String get dismissTypeCardUpdate => 'Обновления карточек';

  @override
  String dismissedCount(Object count) {
    return 'Очищено: $count';
  }

  @override
  String get dataImportTitle => 'Импорт файлов';

  @override
  String get dataImportSettingsDescription =>
      'Перенесите старые файлы в C.O.L.O.R., а затем решите, нужно ли их упорядочить.';

  @override
  String get dataImportDescription =>
      'Выберите старые заметки, экспортированные записи, документы или ZIP-архивы. C.O.L.O.R. сначала сохранит копию и не изменит исходные файлы. После импорта вы сможете решить, должен ли C.O.L.O.R. помочь с организацией.';

  @override
  String get dataImportSelectFiles => 'Выбрать файлы для импорта';

  @override
  String get dataImportImporting => 'Сохранение файлов...';

  @override
  String get dataImportSuccess => 'Файлы сохранены в C.O.L.O.R.';

  @override
  String get dataImportOnlyStored =>
      'Файлы сохранены. Организация не запущена.';

  @override
  String get dataImportQueued => 'C.O.L.O.R. упорядочит этот импорт в фоне.';

  @override
  String get dataImportResultTitle => 'Импорт завершён';

  @override
  String dataImportResultSummary(Object count) {
    return 'Сохранено файлов: $count. Вы можете упорядочить их сейчас или оставить как исходные материалы.';
  }

  @override
  String dataImportRenamedConflicts(Object count) {
    return 'Элементы с одинаковыми именами переименованы, чтобы ничего не перезаписать. Количество: $count.';
  }

  @override
  String dataImportSkippedUnsafeEntries(Object count) {
    return 'Необычные элементы архива пропущены, остальное импортировано обычным образом. Количество: $count.';
  }

  @override
  String get dataImportChooseProcessing => 'Упорядочить эти файлы';

  @override
  String get dataImportProcessTitle => 'Упорядочить этот импорт?';

  @override
  String dataImportProcessPrompt(Object count) {
    return 'Вы импортировали файлов: $count. Выберите, должен ли C.O.L.O.R. упорядочить их сейчас или просто сохранить оригиналы.';
  }

  @override
  String get dataImportProcessKnowledgeBase => 'Упорядочить в базе знаний';

  @override
  String get dataImportProcessKnowledgeBaseDesc =>
      'Подходит для документов, заметок, проектных материалов и справок. C.O.L.O.R. извлечёт полезную информацию и сгруппирует её для дальнейшего использования.';

  @override
  String get dataImportProcessTimelineCards => 'Создать записи таймлайна';

  @override
  String get dataImportProcessTimelineCardsDesc =>
      'Подходит для дневников, переписок, истории активности и старых экспортов. C.O.L.O.R. превратит содержимое с временным смыслом в записи, когда это уместно.';

  @override
  String get dataImportImpactNone =>
      'C.O.L.O.R. только сохранит эти исходные файлы. Организация с помощью ИИ не начнётся.';

  @override
  String get dataImportImpactKnowledgeBase =>
      'C.O.L.O.R. прочитает эти файлы и упорядочит долгосрочно полезную информацию в базе знаний. Записи таймлайна не будут создаваться автоматически.';

  @override
  String get dataImportImpactTimelineCards =>
      'C.O.L.O.R. прочитает эти файлы и создаст записи таймлайна для жизненных событий или датированной истории, когда это уместно. База знаний не будет упорядочиваться автоматически.';

  @override
  String get dataImportImpactBoth =>
      'C.O.L.O.R. попробует создать записи таймлайна и упорядочить переиспользуемую информацию в базе знаний. Это лучше всего подходит для полного личного архива.';

  @override
  String get dataImportFinish => 'Только сохранить';

  @override
  String get noImages => 'Нет изображений';

  @override
  String get noMessages => 'Нет сообщений';

  @override
  String get sketchContent => 'Эскиз';

  @override
  String get emptyFolder => 'Пустая папка';

  @override
  String get usernameAlreadyTaken => 'Имя пользователя уже занято';

  @override
  String get registrationFailed => 'Не удалось зарегистрироваться';

  @override
  String get loginFailed => 'Не удалось войти';

  @override
  String get paymentCreationFailed => 'Не удалось начать оплату';

  @override
  String get completePayment => 'Завершить оплату';

  @override
  String get commentReplyToYou => 'Вы';

  @override
  String get commentAuthorUser => 'Пользователь';

  @override
  String get commentAuthorAi => 'ИИ';

  @override
  String get authorizationCancelled => 'Авторизация отменена';

  @override
  String timelineWeekNumberLabel(Object week) {
    return 'Неделя $week';
  }

  @override
  String get timelineWeekLabel => 'Неделя';

  @override
  String get eventCardDefaultTitle => 'Событие';

  @override
  String get memoryNoLongTermYet => 'Долговременных воспоминаний пока нет.';

  @override
  String get memoryNoRecentBuffer => 'В буфере пока нет недавних воспоминаний.';

  @override
  String get memoryGeneralSubject => 'Общее';

  @override
  String get debugging => 'Отладка';

  @override
  String get agentStates => 'Состояния агента';

  @override
  String get logLevel => 'Уровень: ';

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
    return 'Статус: $status';
  }

  @override
  String taskScheduledLabel(Object date) {
    return 'Запланировано: $date';
  }

  @override
  String taskCompletedLabel(Object date) {
    return 'Завершено: $date';
  }

  @override
  String get oauthCouldNotLaunchBrowser =>
      'Не удалось запустить браузер для OAuth';

  @override
  String get authorizationTimedOut => 'Время авторизации истекло';

  @override
  String get libraryImportant => 'Важные документы';

  @override
  String get libraryTopics => 'Просмотр по темам';

  @override
  String get libraryOriginals => 'Исходные документы';

  @override
  String get libraryImport => 'Импорт';

  @override
  String get libraryPin => 'Закрепить на главной';

  @override
  String get libraryUnpin => 'Открепить';

  @override
  String get libraryHide => 'Скрыть с главной';

  @override
  String get libraryShow => 'Показать на главной';

  @override
  String get libraryOpen => 'Открыть документ';

  @override
  String get libraryOrganize => 'Упорядочить документ';

  @override
  String get libraryOrganizeDraft =>
      'Помоги мне упорядочить этот файл. Уточни, что изменить, и покажи изменения для подтверждения.';

  @override
  String libraryDocCount(int count) {
    return 'Файлы Markdown: $count';
  }

  @override
  String libraryTaskProgress(int done, int total) {
    return 'Выполнено $done из $total';
  }

  @override
  String libraryTopicCount(int count) {
    return 'Документы: $count';
  }

  @override
  String get libraryMove => 'Переместить или переименовать';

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
  String get quickNoteDraftRestored => 'Восстановлен несохранённый черновик';

  @override
  String get recordImageTitle => 'Заметка с изображением';

  @override
  String get recordDefaultTitle => 'Запись';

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
  String get skinSectionTitle => 'Тема';

  @override
  String get skinDefaultName => 'По умолчанию';

  @override
  String get skinEyeCareName => 'Для глаз';

  @override
  String get skinNightName => 'Ночь';

  @override
  String get tagManagementTitle => 'Управление тегами';

  @override
  String get tagManagementNameRequired => 'Введите название тега';

  @override
  String get tagManagementDuplicate => 'Этот тег уже существует';

  @override
  String tagManagementAddFailed(Object error) {
    return 'Не удалось добавить тег: $error';
  }

  @override
  String tagManagementDeleteTitle(Object tag) {
    return 'Удалить тег $tag';
  }

  @override
  String get tagManagementDeleteMessage =>
      'Удаляется только определение тега; на существующих карточках тег останется.';

  @override
  String tagManagementDeleteFailed(Object error) {
    return 'Не удалось удалить тег: $error';
  }

  @override
  String get tagManagementHint => 'Введите новый тег, например «Итоги дня»';

  @override
  String get tagManagementAdd => 'Добавить';

  @override
  String get tagManagementEmpty =>
      'Тегов пока нет. Введите название выше, чтобы добавить.';

  @override
  String get settingsWriteFailed =>
      'Не удалось сохранить настройки на устройстве';

  @override
  String hourlyCheckInSaveFailed(Object error) {
    return 'Не удалось сохранить: $error';
  }

  @override
  String hourlyCheckInApplyFailed(Object error) {
    return 'Настройки сохранены, но не удалось запланировать напоминания: $error';
  }

  @override
  String get hourlyCheckInUnsupported =>
      'Сохранено, но запланированные напоминания не поддерживаются на этой платформе';

  @override
  String get hourlyCheckInPermissionWarning =>
      'Сохранено, но уведомления отключены. Напоминания могут не появляться — разрешите уведомления в системных настройках.';

  @override
  String get hourlyCheckInExactAlarmWarning =>
      'Сохранено, но точные будильники отключены. Напоминания могут приходить с задержкой.';

  @override
  String get hourlyCheckInSaved =>
      'Сохранено. Напоминания будут работать по новому расписанию.';

  @override
  String get hourlyCheckInEnableTitle => 'Включить регулярные напоминания';

  @override
  String get hourlyCheckInEnableSubtitle =>
      'Напомнит записать, что я только что сделал';

  @override
  String get hourlyCheckInIntervalTitle => 'Как часто напоминать';

  @override
  String get hourlyCheckInEveryHour => 'Каждый час';

  @override
  String hourlyCheckInEveryNHours(int hours) {
    return 'Каждые $hours ч';
  }

  @override
  String get hourlyCheckInWindowTitle => 'Активные часы';

  @override
  String get hourlyCheckInFrom => 'С';

  @override
  String get hourlyCheckInTo => 'До';

  @override
  String hourlyCheckInActiveTimes(Object times) {
    return 'Время напоминаний: $times';
  }

  @override
  String get hourlyCheckInTimeSeparator => ', ';

  @override
  String get hourlyCheckInReviewTitle => 'Вечернее напоминание об итогах';

  @override
  String get hourlyCheckInReviewSubtitle =>
      'Ежедневное напоминание оглянуться назад в заданное время';

  @override
  String get hourlyCheckInReviewTime => 'Время итогов';

  @override
  String get hourlyCheckInSaving => 'Сохранение…';

  @override
  String get hourlyCheckInSave => 'Сохранить настройки';

  @override
  String get cardStillProcessing =>
      'Эта карточка всё ещё обрабатывается. Отредактируйте её после завершения.';

  @override
  String get richNoteUnderline => 'Подчёркнутый';

  @override
  String get richNoteInlineCode => 'Встроенный код';

  @override
  String get richNoteTextColor => 'Цвет текста';

  @override
  String get richNoteHighlight => 'Выделение';

  @override
  String get richNoteLink => 'Ссылка';

  @override
  String get richNoteClearFormatting => 'Очистить форматирование';

  @override
  String get richNoteCodeBlock => 'Блок кода';

  @override
  String get richNoteParagraphNormal => 'Обычный';

  @override
  String get richNoteAlign => 'Выравнивание';

  @override
  String get richNoteAlignLeft => 'По левому краю';

  @override
  String get richNoteAlignCenter => 'По центру';

  @override
  String get richNoteAlignRight => 'По правому краю';

  @override
  String get richNoteLinkTextLabel => 'Текст';

  @override
  String personaEmojiMessage(Object emoji) {
    return 'Сообщение с эмодзи: $emoji';
  }

  @override
  String get personaSendMessage => 'Отправить сообщение';

  @override
  String get agentStateEmptyHint =>
      'Файлов состояния агента пока нет. Запустите агента один раз, затем обновите.';

  @override
  String get agentStateScrollToTop => 'Вверх';

  @override
  String get agentStateScrollToBottom => 'Вниз';

  @override
  String get agentStateFilterHint => 'Фильтр в этом состоянии...';

  @override
  String get logViewerSearchHint => 'Поиск по логам...';

  @override
  String get modelConfigRegionLabel => 'Регион';

  @override
  String get modelConfigAccessKeyIdLabel => 'ID ключа доступа';

  @override
  String get modelConfigSecretAccessKeyLabel => 'Секретный ключ доступа';

  @override
  String get asyncTaskFailedHint =>
      'Ошибка обработки (нажмите для подробностей)';

  @override
  String get asyncTaskPayloadLabel => 'Полезная нагрузка:';

  @override
  String get asyncTaskLastErrorLabel => 'Последняя ошибка:';

  @override
  String get asyncTaskResultLabel => 'Результат:';

  @override
  String asyncTaskDetailsTitle(Object type) {
    return 'Детали $type';
  }

  @override
  String get relatedTimelines => 'Связанные хронологии';

  @override
  String get cardTotalLabel => 'ИТОГО';

  @override
  String get cardCurrentStreakLabel => 'ТЕКУЩАЯ СЕРИЯ';

  @override
  String get cardDaysLabel => 'ДНИ';

  @override
  String get cardSnapshotLabel => 'СНИМОК';

  @override
  String get videoDefaultTitle => 'Видео';

  @override
  String get richNoteHideKeyboard => 'Скрыть клавиатуру';

  @override
  String get richNoteMoreFormats => 'Другие форматы';

  @override
  String get richNoteList => 'Список';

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
  String get sidePanelMenuTooltip => 'Открыть меню';

  @override
  String get moodDiary => 'Дневник настроения';

  @override
  String get sidePanelAddTag => 'Добавить тег';

  @override
  String get tagListEmpty => 'Тегов пока нет';

  @override
  String get tagRenameTitle => 'Переименовать тег';

  @override
  String get tagRenameHint => 'Введите новое название тега';

  @override
  String tagRenameFailed(String error) {
    return 'Не удалось переименовать: $error';
  }

  @override
  String tagDeleteTitle(String tag) {
    return 'Удалить тег $tag';
  }

  @override
  String get tagDeleteMessage =>
      'Уберёт этот тег со всех карточек; сами карточки останутся.';

  @override
  String get moodAdd => 'Добавить настроение';

  @override
  String get moodPickerTitle => 'Как вы себя чувствуете?';

  @override
  String get moodCustomTitle => 'Своё настроение';

  @override
  String get moodCustomNameHint => 'Дайте название этому настроению';

  @override
  String get moodCustomNameRequired => 'Сначала введите название настроения';

  @override
  String get moodCustomExisting => 'Мои настроения';

  @override
  String get moodCustomEmpty => 'Своих настроений пока нет';

  @override
  String moodCustomDeleteTitle(String name) {
    return 'Удалить настроение $name';
  }

  @override
  String get moodCustomDeleteMessage =>
      'Уже записанные настроения не изменятся.';

  @override
  String get moodCustomEmojiLabel => 'Выберите эмодзи';

  @override
  String get moodCustomCategoryLabel => 'К какой группе относится?';

  @override
  String get moodContentHint => 'Напишите что-нибудь (необязательно)';

  @override
  String get moodSubmit => 'Сохранить';

  @override
  String get moodEditTitle => 'Изменить настроение';

  @override
  String get moodDayEmptyHint =>
      'Записей пока нет. Нажмите «Добавить настроение» ниже.';

  @override
  String moodMonthSummary(int days, String mood) {
    return 'Записей за месяц: $days дн. · Чаще всего: $mood';
  }

  @override
  String get moodMonthSummaryNoMood => 'В этом месяце записей пока нет';

  @override
  String get moodDeleteTitle => 'Удалить эту запись настроения?';

  @override
  String moodDayHeader(int month, int day, String weekday) {
    return '$weekday, $day.$month';
  }

  @override
  String get moodCategoryHappy => 'Радость';

  @override
  String get moodCategoryCalm => 'Спокойствие';

  @override
  String get moodCategorySad => 'Грусть';

  @override
  String get moodCategoryAngry => 'Злость';

  @override
  String get moodCategoryFear => 'Страх';

  @override
  String get moodCategoryTired => 'Усталость';

  @override
  String get moodDefaultHappy => 'Радостно,Воодушевлённо,Довольно,Трогательно';

  @override
  String get moodDefaultCalm => 'Спокойно,Расслабленно,Уверенно,С надеждой';

  @override
  String get moodDefaultSad => 'Грустно,Подавленно,Обидно,Одиноко';

  @override
  String get moodDefaultAngry => 'Злюсь,Раздражённо,Недовольно,Завидно';

  @override
  String get moodDefaultFear => 'Страшно,Тревожно,Нервничаю,Неспокойно';

  @override
  String get moodDefaultTired => 'Устал,Сонно,Скучно,Задумчиво';

  @override
  String get sidePanelAllCards => 'Карточки';

  @override
  String get sidePanelFriend => 'Твой друг';

  @override
  String get timelineSearchHint => 'Поиск карточек…';

  @override
  String get timelineEmptyFilter => 'Нет подходящих карточек';

  @override
  String get calendarNoRecords => 'В этот день записей нет';

  @override
  String get calendarClearDate => 'Сбросить фильтр по дате';

  @override
  String get widgetEditorTitle => 'Карточка на главном экране';

  @override
  String get widgetTypeNote => 'Заметка';

  @override
  String get widgetTypeTodo => 'Список дел';

  @override
  String get widgetTypeGoal => 'Прогресс цели';

  @override
  String get widgetTapToEdit => 'Нажмите, чтобы изменить';

  @override
  String get widgetEmptyTodo => 'На сегодня дел нет';

  @override
  String get widgetEmptyGoal => 'Цель ещё не выбрана';

  @override
  String get widgetProgressLabel => 'Прогресс';

  @override
  String get widgetNoteHint => 'Напишите что-нибудь…';

  @override
  String get widgetNoteSavedHint => 'Сохранится как карточка в вашей ленте';

  @override
  String get widgetSaveAndNew => 'Написать ещё';

  @override
  String get widgetClearContent => 'Очистить содержимое';

  @override
  String get widgetClearContentConfirm =>
      'Привязанная карточка станет пустой. Очистить её содержимое?';

  @override
  String get widgetGoalSelectTitle => 'Выберите цель';

  @override
  String get widgetNoActiveGoals => 'Нет активных целей';

  @override
  String get widgetTodoReadOnlyHint =>
      'Показывает только дела на сегодня. Нажмите на пункт, чтобы открыть его в приложении.';

  @override
  String get widgetGoalReadOnlyHint =>
      'Показывает прогресс выбранной цели. Нажмите на цель, чтобы открыть подробности.';

  @override
  String get widgetSavedToast => 'Сохранено';

  @override
  String get widgetSaveEmptyNote => 'Сначала напишите что-нибудь';

  @override
  String widgetGoalProgressText(Object count, Object target) {
    return 'Отслеживаний: $count · цель $target';
  }

  @override
  String widgetGoalProgressNoTarget(Object count) {
    return 'Отслеживаний: $count';
  }

  @override
  String widgetEditorLoadFailed(Object error) {
    return 'Не удалось сохранить: $error';
  }

  @override
  String get widgetNoteCardMissing =>
      'Привязанная карточка больше не существует. Напишите что-нибудь, чтобы сохранить новую.';

  @override
  String get featureNotAvailableYet => 'Пока недоступно';

  @override
  String get checkForUpdates => 'Проверить обновления';

  @override
  String get checkForUpdatesDesc => 'Проверить наличие новой версии';

  @override
  String get quickNoteTimeNow => 'Сейчас';

  @override
  String get quickNoteAiOrganize => 'Сортировка ИИ';

  @override
  String get quickNoteEnrichTemplate => 'Обогатить шаблон ИИ';

  @override
  String get quickNoteTemplate => 'Шаблон карточки';

  @override
  String get quickNoteTemplateAiOnlyHint => 'Требуется включить обогащение ИИ';

  @override
  String get goalProgressTitle => 'Прогресс цели';

  @override
  String goalProgressLabel(int percent) {
    return '$percent%';
  }

  @override
  String get goalProgressAuto => 'Авто';

  @override
  String get goalProgressEdit => 'Изменить прогресс';

  @override
  String get goalProgressReset => 'Вернуть авто';

  @override
  String get goalMilestonesTitle => 'Этапы';

  @override
  String get goalMilestoneAdd => 'Добавить этап';

  @override
  String get goalMilestoneEmpty =>
      'Этапов пока нет. Разбейте цель на небольшие шаги.';

  @override
  String get goalMilestoneHint => 'Название этапа';

  @override
  String get todoArchive => 'В архив';

  @override
  String get todoUnarchive => 'Убрать из архива';

  @override
  String get todoArchiveView => 'В архиве';

  @override
  String get todoArchiveEmpty => 'В архиве пока ничего нет.';

  @override
  String get todoSearchHint => 'Поиск задач…';

  @override
  String get todoFilterAll => 'Все';

  @override
  String get todoFilterPending => 'Открытые';

  @override
  String get todoFilterDone => 'Выполненные';

  @override
  String get todoSearchEmpty => 'Нет подходящих задач';

  @override
  String get moodSearchHint => 'Поиск настроений или заметок…';

  @override
  String get moodSearchEmpty => 'Нет подходящих записей';

  @override
  String get moodTrendTitle => 'Динамика настроения';

  @override
  String get moodTrendMonth => 'Последние 30 дней';

  @override
  String get moodTrendYear => 'Последние 12 месяцев';

  @override
  String get moodDistributionTitle => 'Распределение настроения';

  @override
  String moodTrendTotal(int count) {
    return 'Записей: $count';
  }

  @override
  String get moodTrendEmpty => 'За этот период записей нет';

  @override
  String get summaryManualGenerate => 'Создать сводку';

  @override
  String get summaryManualToday => 'Сводка за сегодня';

  @override
  String get summaryManualWeek => 'Сводка за неделю';

  @override
  String get summaryManualCustom => 'Свой период';

  @override
  String get summaryManualPickStart => 'Выбрать дату начала';

  @override
  String get summaryManualPickEnd => 'Выбрать дату окончания';

  @override
  String get summaryManualDone => 'Сводка создана';

  @override
  String get personaChatCopy => 'Копировать';

  @override
  String get personaChatQuote => 'Цитировать';

  @override
  String get personaChatCopied => 'Скопировано';

  @override
  String get personaChatSearch => 'Поиск по чату';

  @override
  String get personaChatSearchHint => 'Поиск сообщений…';

  @override
  String get personaChatSearchEmpty => 'Нет подходящих сообщений';

  @override
  String personaChatSearchCount(int count) {
    return 'Совпадений: $count';
  }

  @override
  String get personaChatMenu => 'Ещё';

  @override
  String get personaChatCharacterSettings => 'Настройки персонажа';

  @override
  String get personaChatManageCharacters => 'Управление персонажами';

  @override
  String get personaChatSendImage => 'Отправить изображение';

  @override
  String get personaChatImageFailed => 'Не удалось отправить изображение';

  @override
  String get skillFilesTitle => 'Файлы навыка';

  @override
  String get skillFilesSubtitle =>
      'Импортированные SKILL.md и материалы. Удаляйте или добавляйте файлы.';

  @override
  String get skillFilesEmpty =>
      'Файлов навыка пока нет. Добавьте пакет .md или .zip.';

  @override
  String get skillFilesAdd => 'Добавить файл';

  @override
  String skillFileDeleteConfirm(String name) {
    return 'Удалить «$name» из рабочей области персонажа?';
  }

  @override
  String skillFilesImportFailed(String error) {
    return 'Ошибка операции: $error';
  }

  @override
  String get skillFilesAdded => 'Файл добавлен';

  @override
  String get skillFileDeleted => 'Файл удалён';

  @override
  String get skinFollowSystemName => 'Как в системе';

  @override
  String get welcomeEmptySubtitle =>
      'Запишите первую заметку или настройте ИИ, чтобы он всё упорядочил.';

  @override
  String get welcomeUseLocal => 'Использовать локально';

  @override
  String get welcomeSetupAi => 'Настроить ИИ';

  @override
  String get welcomeFirstRecord => 'Написать первую заметку';

  @override
  String get exportDataTitle => 'Экспорт данных';

  @override
  String get exportDataSubtitle =>
      'Экспорт читаемого Markdown, изображений и CSV задач / настроения';

  @override
  String get exportRangeWeek => 'Последние 7 дней';

  @override
  String get exportRangeMonth => 'Последние 30 дней';

  @override
  String get exportRangeCustom => 'Свой период';

  @override
  String get exportPickStart => 'Выбрать начальную дату';

  @override
  String get exportPickEnd => 'Выбрать конечную дату';

  @override
  String get exportDone => 'Экспорт завершён';

  @override
  String exportFailed(String error) {
    return 'Ошибка экспорта: $error';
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
