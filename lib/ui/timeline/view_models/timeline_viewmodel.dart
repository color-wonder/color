import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

import 'package:color/domain/models/timeline_card_model.dart';
import 'package:color/domain/models/timeline_card_visibility.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/domain/models/card_detail_model.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/card_attachment_service.dart';
import 'package:color/ui/card_attachments/card_attachment_data.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/command.dart';
import 'package:color/utils/durations.dart';

enum TimelineViewMode { timeline, insight }

typedef TimelineCardsFetcher =
    Future<Result<List<TimelineCardModel>>> Function({
      int page,
      int limit,
      List<String>? tags,
      DateTime? dateFrom,
      DateTime? dateTo,
    });

typedef TimelineSearchFetcher = Future<Result<List<TimelineCardModel>>>
    Function(
      String query, {
      int limit,
      int offset,
      String? tag,
      int? fromSeconds,
      int? toSeconds,
    });
typedef TimelineTagsFetcher = Future<Result<List<TagModel>>> Function();
typedef TimelineAttachmentFetcher =
    Future<List<CardAttachmentData>> Function(String factId);
typedef TimelineAttachmentsPageFetcher =
    Future<Map<String, List<CardAttachmentData>>> Function(List<String> factIds);
typedef PendingAttachmentsFetcher = Future<List<CardAttachmentData>> Function();

/// Upserts a card into a timeline list by stable card id.
///
/// New local submissions and card-added events can describe the same fact, so
/// the in-memory list must be idempotent even when multiple sources race.
@visibleForTesting
List<TimelineCardModel> upsertTimelineCardById(
  List<TimelineCardModel> cards,
  TimelineCardModel card,
) {
  return [card, ...cards.where((existing) => existing.id != card.id)];
}

/// Replaces all existing copies of [updatedCard] while preserving the first
/// loaded position. If the card is not currently visible, the list is unchanged.
@visibleForTesting
List<TimelineCardModel> replaceTimelineCardById(
  List<TimelineCardModel> cards,
  TimelineCardModel updatedCard,
) {
  var inserted = false;
  var found = false;
  final next = <TimelineCardModel>[];

  for (final card in cards) {
    if (card.id != updatedCard.id) {
      next.add(card);
      continue;
    }

    found = true;
    if (!inserted) {
      next.add(updatedCard);
      inserted = true;
    }
  }

  return found ? next : cards;
}

/// Keeps the first occurrence of each card id, preserving timeline order.
@visibleForTesting
List<TimelineCardModel> dedupeTimelineCardsById(List<TimelineCardModel> cards) {
  final seen = <String>{};
  final next = <TimelineCardModel>[];

  for (final card in cards) {
    if (seen.add(card.id)) {
      next.add(card);
    }
  }

  return next;
}

/// Removes retired synthetic cards while preserving normal Timeline order.
@visibleForTesting
List<TimelineCardModel> prepareTimelineCards(List<TimelineCardModel> cards) {
  return dedupeTimelineCardsById(
    cards,
  ).where((card) => !isRetiredTimelineCard(card)).toList();
}

/// ViewModel for the Timeline page. Holds cards, tags, loading state, and
/// delegates data access to [ColorRouter]. Call [init] once after creation.
class TimelineViewModel extends ChangeNotifier {
  TimelineViewModel({
    required ColorRouter router,
    TimelineCardsFetcher? fetchTimelineCards,
    TimelineSearchFetcher? fetchSearchCards,
    Future<void> Function()? ensureSearchIndex,
    TimelineTagsFetcher? fetchTags,
    TimelineAttachmentFetcher? fetchAttachmentForCard,
    TimelineAttachmentsPageFetcher? fetchAttachmentsForCards,
    PendingAttachmentsFetcher? fetchPendingAttachments,
    Duration auxiliaryQueryTimeout = defaultAuxiliaryQueryTimeout,
    bool autoLoad = true,
  }) : this._(
         fetchTimelineCards:
             fetchTimelineCards ??
             (({
               int page = 1,
               int limit = pageLimit,
               List<String>? tags,
               DateTime? dateFrom,
               DateTime? dateTo,
             }) => router.fetchTimelineCards(
               page: page,
               limit: limit,
               tags: tags,
               dateFrom: dateFrom,
               dateTo: dateTo,
             )),
         fetchSearchCards:
             fetchSearchCards ??
             ((
               query, {
               int limit = searchResultLimit,
               int offset = 0,
               String? tag,
               int? fromSeconds,
               int? toSeconds,
             }) =>
                 router.searchCards(
                   query,
                   limit: limit,
                   offset: offset,
                   tag: tag,
                   fromSeconds: fromSeconds,
                   toSeconds: toSeconds,
                 )),
         ensureSearchIndex:
             ensureSearchIndex ?? router.ensureCardFtsIndexed,
         fetchTags: fetchTags ?? router.fetchTags,
         fetchAttachmentForCard:
             fetchAttachmentForCard ??
             CardAttachmentService.instance.getAttachments,
         fetchAttachmentsForCards:
             fetchAttachmentsForCards ??
             CardAttachmentService.instance.getAttachmentsForFacts,
         fetchPendingAttachments:
             fetchPendingAttachments ??
             CardAttachmentService.instance.getPendingAttachments,
         auxiliaryQueryTimeout: auxiliaryQueryTimeout,
         autoLoad: autoLoad,
       );

  @visibleForTesting
  factory TimelineViewModel.forTest({
    TimelineCardsFetcher? fetchTimelineCards,
    TimelineSearchFetcher? fetchSearchCards,
    Future<void> Function()? ensureSearchIndex,
    TimelineTagsFetcher? fetchTags,
    TimelineAttachmentFetcher? fetchAttachmentForCard,
    TimelineAttachmentsPageFetcher? fetchAttachmentsForCards,
    PendingAttachmentsFetcher? fetchPendingAttachments,
    Duration auxiliaryQueryTimeout = defaultAuxiliaryQueryTimeout,
    bool autoLoad = false,
  }) {
    final perCard =
        fetchAttachmentForCard ?? (_) async => const <CardAttachmentData>[];
    return TimelineViewModel._(
      fetchTimelineCards:
          fetchTimelineCards ??
          ({
            int page = 1,
            int limit = pageLimit,
            List<String>? tags,
            DateTime? dateFrom,
            DateTime? dateTo,
          }) async => const Ok(<TimelineCardModel>[]),
      fetchSearchCards: fetchSearchCards ??
          ((
            query, {
            int limit = searchResultLimit,
            int offset = 0,
            String? tag,
            int? fromSeconds,
            int? toSeconds,
          }) async =>
              const Ok(<TimelineCardModel>[])),
      ensureSearchIndex: ensureSearchIndex ?? () async {},
      fetchTags: fetchTags ?? () async => const Ok(<TagModel>[]),
      fetchAttachmentForCard: perCard,
      fetchAttachmentsForCards:
          fetchAttachmentsForCards ??
          (ids) async {
            final map = <String, List<CardAttachmentData>>{};
            for (final id in ids) {
              map[id] = await perCard(id);
            }
            return map;
          },
      fetchPendingAttachments:
          fetchPendingAttachments ?? () async => const <CardAttachmentData>[],
      auxiliaryQueryTimeout: auxiliaryQueryTimeout,
      autoLoad: autoLoad,
    );
  }

  TimelineViewModel._({
    required TimelineCardsFetcher fetchTimelineCards,
    required TimelineSearchFetcher fetchSearchCards,
    required Future<void> Function() ensureSearchIndex,
    required TimelineTagsFetcher fetchTags,
    required TimelineAttachmentFetcher fetchAttachmentForCard,
    required TimelineAttachmentsPageFetcher fetchAttachmentsForCards,
    required PendingAttachmentsFetcher fetchPendingAttachments,
    required Duration auxiliaryQueryTimeout,
    required bool autoLoad,
  }) : _fetchTimelineCards = fetchTimelineCards,
       _fetchSearchCards = fetchSearchCards,
       _ensureSearchIndex = ensureSearchIndex,
       _fetchTags = fetchTags,
       _fetchAttachmentForCard = fetchAttachmentForCard,
       _fetchAttachmentsForCards = fetchAttachmentsForCards,
       _fetchPendingAttachments = fetchPendingAttachments,
       _auxiliaryQueryTimeout = auxiliaryQueryTimeout {
    load = Command0<void>(_loadInitial);
    if (autoLoad) {
      unawaited(load.execute());
    }
  }

  final Logger _logger = getLogger('TimelineViewModel');
  final TimelineCardsFetcher _fetchTimelineCards;
  final TimelineSearchFetcher _fetchSearchCards;
  final Future<void> Function() _ensureSearchIndex;
  final TimelineTagsFetcher _fetchTags;
  final TimelineAttachmentFetcher _fetchAttachmentForCard;
  final TimelineAttachmentsPageFetcher _fetchAttachmentsForCards;
  final PendingAttachmentsFetcher _fetchPendingAttachments;
  final Duration _auxiliaryQueryTimeout;

  static const int pageLimit = 20;
  static const int searchResultLimit = 50;
  static const Duration pollingInterval = AppDurations.sec5;
  static const Duration defaultAuxiliaryQueryTimeout = AppDurations.sec2;
  static const Duration tagsRefreshDelay = AppDurations.ms300;

  // Timeline list state
  List<TimelineCardModel> cards = [];
  List<TagModel> tags = [];
  bool isLoading = false;
  bool hasMore = true;
  int _currentPage = 1;
  int _loadGeneration = 0;
  int? _visibleLoadGeneration;
  String? errorMessage;
  Timer? _tagsRefreshTimer;

  // Card attachments (system actions, clarification requests, etc.)
  // Keyed by factId.
  final Map<String, List<CardAttachmentData>> attachments = {};

  // Pending attachment count for notification badge.
  int pendingAttachmentCount = 0;

  // View mode state
  TimelineViewMode viewMode = TimelineViewMode.timeline;
  String activeFilter = 'all';

  /// Selected civil day from the timeline dropdown calendar (single day).
  DateTime? selectedDate;

  /// Full-text search keyword (trimmed, empty means no search).
  String searchQuery = '';

  bool get isSearching => searchQuery.isNotEmpty;
  bool _searchIndexEnsured = false;

  Timer? _pollingTimer;
  bool _eventBusSetup = false;
  bool _disposed = false;

  late final Command0<void> load;

  Future<Result<void>> _loadInitial({bool notifyLoading = false}) async {
    final generation = ++_loadGeneration;
    final filter = activeFilter;
    final day = selectedDate;
    final query = searchQuery.trim();
    if (notifyLoading) {
      _beginVisibleLoad(generation);
    }
    if (query.isNotEmpty) {
      _logger.info('Timeline search started: query=$query');
      if (!_searchIndexEnsured) {
        _searchIndexEnsured = true;
        try {
          await _ensureSearchIndex();
        } catch (e) {
          _logger.warning('Failed to prepare card search index: $e');
        }
      }
      final searchResult = await _fetchSearchCards(
        query,
        limit: searchResultLimit,
        offset: 0,
        tag: filter == 'all' ? null : filter,
        fromSeconds: _dayStartSeconds(day),
        toSeconds: _dayEndSeconds(day),
      );
      return searchResult.when(
        onOk: (list) async {
          if (_isStaleTimelineLoad(generation, filter)) {
            _finishVisibleLoadIfCurrent(generation);
            return const Ok.v();
          }
          final filtered = prepareTimelineCards(list)
              .where((card) => _cardMatchesFilters(card, filter, day))
              .toList(growable: false);
          _logger.info(
            'Timeline search finished: query=$query raw=${list.length} '
            'filtered=${filtered.length}',
          );
          _currentPage = 1;
          cards = filtered;
          hasMore = list.length >= searchResultLimit;
          _finishVisibleLoadIfCurrent(generation, notify: false);
          errorMessage = null;
          _startPollingIfNeeded();
          notifyListeners();
          _refreshAuxiliaryTimelineState(
            generation: generation,
            filter: filter,
            cardList: filtered,
          );
          return const Ok.v();
        },
        onError: (error, stackTrace) {
          if (_isStaleTimelineLoad(generation, filter)) {
            _finishVisibleLoadIfCurrent(generation);
            return const Ok.v();
          }
          _finishVisibleLoadIfCurrent(generation, notify: false);
          errorMessage = UserStorage.l10n.timelineLoadFailedRetry;
          notifyListeners();
          return Error<void>(error, stackTrace);
        },
      );
    }
    final cardsResult = await _fetchTimelineCards(
      page: 1,
      limit: pageLimit,
      tags: filter == 'all' ? null : [filter],
      dateFrom: day,
      dateTo: day,
    );
    return cardsResult.when(
      onOk: (list) async {
        if (_isStaleTimelineLoad(generation, filter)) {
          _finishVisibleLoadIfCurrent(generation);
          return const Ok.v();
        }
        _currentPage = 1;
        final loadedHasMore = list.length >= pageLimit;
        final nextCards = prepareTimelineCards(list);
        if (_isStaleTimelineLoad(generation, filter)) {
          _finishVisibleLoadIfCurrent(generation);
          return const Ok.v();
        }
        cards = nextCards;
        hasMore = loadedHasMore;
        _finishVisibleLoadIfCurrent(generation, notify: false);
        errorMessage = null;
        _startPollingIfNeeded();
        notifyListeners();
        _refreshAuxiliaryTimelineState(
          generation: generation,
          filter: filter,
          cardList: list,
        );
        return const Ok.v();
      },
      onError: (error, stackTrace) {
        if (_isStaleTimelineLoad(generation, filter)) {
          _finishVisibleLoadIfCurrent(generation);
          return const Ok.v();
        }
        _finishVisibleLoadIfCurrent(generation, notify: false);
        errorMessage = UserStorage.l10n.timelineLoadFailedRetry;
        notifyListeners();
        return Error<void>(error, stackTrace);
      },
    );
  }

  /// Call once after construction to register event bus (initial data via [load]).
  void init() {
    _setupEventBus();
    fetchTags();
  }

  void _setupEventBus() {
    if (_eventBusSetup) return;
    _eventBusSetup = true;
    final eventBus = EventBusService.instance;
    eventBus.addHandler(EventBusMessageType.cardUpdated, _handleCardUpdated);
    eventBus.addHandler(EventBusMessageType.cardAdded, _handleCardAdded);
    eventBus.addHandler(EventBusMessageType.cardRemoved, _handleCardRemoved);
    eventBus.addHandler(
      EventBusMessageType.attachmentsChanged,
      _handleAttachmentsChanged,
    );
    eventBus.addHandler(
      EventBusMessageType.backupRestored,
      _handleBackupRestored,
    );
    eventBus.addHandler(
      EventBusMessageType.tagsChanged,
      _handleTagsChanged,
    );
    eventBus.connect();
  }

  void _handleTagsChanged(EventBusMessage message) {
    if (message is! TagsChangedMessage) return;
    unawaited(_reloadRestoredTimeline());
  }

  void _handleBackupRestored(EventBusMessage message) {
    if (message is! BackupRestoredMessage) return;
    unawaited(_reloadRestoredTimeline());
  }

  Future<void> _reloadRestoredTimeline() async {
    await fetchTags();
    if (_disposed) return;
    if (viewMode == TimelineViewMode.timeline &&
        activeFilter != 'all' &&
        !tags.any((tag) => tag.name == activeFilter)) {
      setActiveFilter('all');
    }
    await loadCards(refresh: true);
  }

  void _handleCardAdded(EventBusMessage message) {
    if (message is CardAddedMessage) {
      List<AssetData>? assets;
      if (message.assets != null && message.assets!.isNotEmpty) {
        assets = message.assets!.map((a) => AssetData.fromJson(a)).toList();
      }
      final newCard = TimelineCardModel(
        id: message.id,
        html: message.html.isEmpty ? null : message.html,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          message.timestamp * 1000,
          isUtc: true,
        ).toLocal(),
        tags: message.tags,
        status: message.status,
        title: message.title,
        uiConfigs: message.uiConfigs,
        assets: assets,
        rawText: message.rawText,
        address: message.address,
      );
      addCard(newCard);
      _scheduleFetchTags();
    }
  }

  void _handleCardUpdated(EventBusMessage message) {
    if (message is CardUpdatedMessage) {
      List<AssetData>? assets;
      if (message.assets != null && message.assets!.isNotEmpty) {
        assets = message.assets!.map((a) => AssetData.fromJson(a)).toList();
      }
      final updatedCard = TimelineCardModel(
        id: message.id,
        html: message.html.isEmpty ? null : message.html,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          message.timestamp * 1000,
          isUtc: true,
        ).toLocal(),
        tags: message.tags,
        status: message.status,
        title: message.title,
        uiConfigs: message.uiConfigs,
        assets: assets,
        rawText: message.rawText,
        address: message.address,
        failureReason: message.failureReason,
      );
      updateCard(updatedCard);
      unawaited(_refreshPendingCount());
      _scheduleFetchTags();
    }
  }

  void _handleCardRemoved(EventBusMessage message) {
    if (message is CardRemovedMessage) {
      removeCardById(message.id);
    }
  }

  void _handleAttachmentsChanged(EventBusMessage message) {
    if (message is AttachmentsChangedMessage) {
      final factId = message.factId;
      if (factId != null && cards.any((c) => c.id == factId)) {
        // Refresh attachments for the specific card
        unawaited(_refreshAttachments(factId));
      } else {
        // Global change (no factId) — refresh all
        unawaited(_loadAttachmentsForCards(cards, notify: true));
      }
      unawaited(_refreshPendingCount());
    }
  }

  Future<bool> _loadAttachmentsForCards(
    List<TimelineCardModel> cardList, {
    int? generation,
    String? filter,
    bool notify = false,
  }) async {
    if (cardList.isEmpty) return false;
    final factIds = cardList.map((c) => c.id).toList();
    final map = await _runAuxiliaryQuery<Map<String, List<CardAttachmentData>>>(
      label: 'load attachments for page',
      query: () => _fetchAttachmentsForCards(factIds),
    );
    if (generation != null &&
        filter != null &&
        _isStaleTimelineLoad(generation, filter)) {
      return false;
    }
    if (map == null || map.isEmpty) return false;
    attachments.addAll(map);
    if (notify) notifyListeners();
    return true;
  }

  Future<void> _refreshAttachments(String factId) async {
    final data = await _runAuxiliaryQuery<List<CardAttachmentData>>(
      label: 'refresh attachments for $factId',
      query: () => _fetchAttachmentForCard(factId),
    );
    if (data == null) return;
    attachments[factId] = data;
    notifyListeners();
  }

  Future<bool> _refreshPendingCount({bool notify = true}) async {
    final pending = await _runAuxiliaryQuery<List<CardAttachmentData>>(
      label: 'refresh pending attachment count',
      query: _fetchPendingAttachments,
    );
    if (pending == null) {
      return false;
    }
    pendingAttachmentCount = pending.length;
    if (notify) notifyListeners();
    return true;
  }

  void _refreshAuxiliaryTimelineState({
    required int generation,
    required String filter,
    required List<TimelineCardModel> cardList,
  }) {
    unawaited(() async {
      final attachmentChanged = await _loadAttachmentsForCards(
        cardList,
        generation: generation,
        filter: filter,
      );
      final pendingChanged = await _refreshPendingCount(notify: false);
      if (_isStaleTimelineLoad(generation, filter)) return;
      if (attachmentChanged || pendingChanged) {
        notifyListeners();
      }
    }());
  }

  Future<T?> _runAuxiliaryQuery<T>({
    required String label,
    required Future<T> Function() query,
  }) async {
    if (_disposed) return null;
    try {
      final result = await query().timeout(_auxiliaryQueryTimeout);
      return _disposed ? null : result;
    } on TimeoutException catch (e, st) {
      _logger.warning('$label timed out', e, st);
    } catch (e, st) {
      _logger.warning('$label failed', e, st);
    }
    return null;
  }

  bool _isQueuedCard(String status) =>
      status == 'processing' || status == 'waiting_for_network';

  void _startPollingIfNeeded() {
    final hasProcessing = cards.any((c) => _isQueuedCard(c.status));
    if (hasProcessing && _pollingTimer == null) {
      _logger.info('Starting polling for processing cards');
      _pollingTimer = Timer.periodic(
        pollingInterval,
        (_) => _pollProcessingCards(),
      );
    } else if (!hasProcessing && _pollingTimer != null) {
      _stopPolling();
    }
  }

  void _checkAndStopPollingIfNeeded() {
    if (!cards.any((c) => _isQueuedCard(c.status)) && _pollingTimer != null) {
      _stopPolling();
    }
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  void _pollProcessingCards() {
    final processingIds = cards
        .where((c) => _isQueuedCard(c.status))
        .map((c) => c.id)
        .toList();
    if (processingIds.isEmpty) {
      _stopPolling();
      return;
    }
    final eventBus = EventBusService.instance;
    if (eventBus.isConnected) {
      eventBus.sendMessage({
        'type': 'check_processing_cards',
        'data': {'card_ids': processingIds},
      });
    }
  }

  /// Refresh timeline and tags (e.g. after pull-to-refresh or scroll-to-top).
  Future<void> refresh() async {
    await load.execute();
    unawaited(fetchTags());
  }

  void addCard(TimelineCardModel card) {
    if (isRetiredTimelineCard(card)) return;
    if (isSearching || selectedDate != null) return;
    cards = upsertTimelineCardById(cards, card);
    if (_isQueuedCard(card.status)) {
      _startPollingIfNeeded();
    }
    notifyListeners();
  }

  void updateCard(TimelineCardModel updatedCard) {
    if (isRetiredTimelineCard(updatedCard)) {
      final previousLength = cards.length;
      cards = cards.where((card) => card.id != updatedCard.id).toList();
      _checkAndStopPollingIfNeeded();
      if (cards.length != previousLength) {
        notifyListeners();
      }
      return;
    }
    cards = replaceTimelineCardById(cards, updatedCard);
    _checkAndStopPollingIfNeeded();
    notifyListeners();
  }

  void removeCardById(String cardId) {
    cards.removeWhere((c) => c.id == cardId);
    _checkAndStopPollingIfNeeded();
    notifyListeners();
  }

  void setActiveFilter(String tag) {
    if (activeFilter == tag) return;
    activeFilter = tag;
    _resetListForFilterChange();
    notifyListeners();
  }

  /// Picks a single civil day (or clears it with `null`) from the dropdown
  /// calendar.
  void setSelectedDate(DateTime? day) {
    final normalized =
        day == null ? null : DateTime(day.year, day.month, day.day);
    if (_sameDay(selectedDate, normalized)) return;
    selectedDate = normalized;
    _resetListForFilterChange();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    final normalized = query.trim();
    if (searchQuery == normalized) return;
    searchQuery = normalized;
    _resetListForFilterChange();
    notifyListeners();
  }

  /// Clears tag, date and search filters (the side panel "Cards" entry).
  void clearFilters() {
    if (activeFilter == 'all' && selectedDate == null && searchQuery.isEmpty) {
      return;
    }
    activeFilter = 'all';
    selectedDate = null;
    searchQuery = '';
    _resetListForFilterChange();
    notifyListeners();
  }

  void _resetListForFilterChange() {
    _loadGeneration++;
    _visibleLoadGeneration = null;
    cards = [];
    attachments.clear();
    hasMore = true;
    _currentPage = 1;
    isLoading = false;
    _stopPolling();
  }

  int? _dayStartSeconds(DateTime? day) => day == null
      ? null
      : DateTime(day.year, day.month, day.day).millisecondsSinceEpoch ~/ 1000;

  int? _dayEndSeconds(DateTime? day) => day == null
      ? null
      : DateTime(day.year, day.month, day.day + 1).millisecondsSinceEpoch ~/
          1000;

  /// Pages through search hits using the SQL pushdown filters so tag / day
  /// filters never truncate the ranked list before pagination.
  Future<void> _loadMoreSearch() async {
    final generation = _loadGeneration;
    final filter = activeFilter;
    final day = selectedDate;
    final query = searchQuery.trim();
    _beginVisibleLoad(generation);
    final result = await _fetchSearchCards(
      query,
      limit: searchResultLimit,
      offset: cards.length,
      tag: filter == 'all' ? null : filter,
      fromSeconds: _dayStartSeconds(day),
      toSeconds: _dayEndSeconds(day),
    );
    switch (result) {
      case Ok(:final value):
        if (_isStaleTimelineLoad(generation, filter)) {
          _finishVisibleLoadIfCurrent(generation);
          return;
        }
        final nextCards = prepareTimelineCards([...cards, ...value])
            .where((card) => _cardMatchesFilters(card, filter, day))
            .toList(growable: false);
        cards = nextCards;
        hasMore = value.length >= searchResultLimit;
        _finishVisibleLoadIfCurrent(generation);
        notifyListeners();
        _refreshAuxiliaryTimelineState(
          generation: generation,
          filter: filter,
          cardList: nextCards,
        );
      case Error(:final error, :final stackTrace):
        if (_isStaleTimelineLoad(generation, filter)) {
          _finishVisibleLoadIfCurrent(generation);
          return;
        }
        _finishVisibleLoadIfCurrent(generation);
        errorMessage = UserStorage.l10n.timelineLoadFailedRetry;
        notifyListeners();
        _logger.warning('Timeline search load more failed: $error', error, stackTrace);
    }
  }

  bool _cardMatchesFilters(
    TimelineCardModel card,
    String tag,
    DateTime? day,
  ) {
    if (tag != 'all' && !card.tags.contains(tag)) return false;
    if (day != null) {
      final timestamp = card.timestamp.toLocal();
      if (timestamp.year != day.year ||
          timestamp.month != day.month ||
          timestamp.day != day.day) {
        return false;
      }
    }
    return true;
  }

  static bool _sameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == b;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void setViewMode(TimelineViewMode mode) {
    if (viewMode == mode) return;
    viewMode = mode;
    notifyListeners();
  }

  Future<void> loadCards({bool refresh = false}) async {
    if (refresh) {
      await _loadInitial(notifyLoading: true);
      return;
    }
    if (isLoading || !hasMore) return;
    final generation = _loadGeneration;
    final filter = activeFilter;
    _beginVisibleLoad(generation);
    final result = await _fetchTimelineCards(
      page: _currentPage,
      limit: pageLimit,
      tags: filter == 'all' ? null : [filter],
      dateFrom: selectedDate,
      dateTo: selectedDate,
    );
    switch (result) {
      case Ok(:final value):
        if (_isStaleTimelineLoad(generation, filter)) {
          _finishVisibleLoadIfCurrent(generation);
          return;
        }
        final newCards = value;
        _currentPage++;
        final loadedHasMore = newCards.length >= pageLimit;
        final nextCards = prepareTimelineCards([...cards, ...newCards]);
        if (_isStaleTimelineLoad(generation, filter)) {
          _finishVisibleLoadIfCurrent(generation);
          return;
        }
        cards = nextCards;
        hasMore = loadedHasMore;
        _startPollingIfNeeded();
        _finishVisibleLoadIfCurrent(generation, notify: false);
        notifyListeners();
        _refreshAuxiliaryTimelineState(
          generation: generation,
          filter: filter,
          cardList: newCards,
        );
        return;
      case Error():
        break;
    }
    _finishVisibleLoadIfCurrent(generation, notify: false);
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (isLoading || !hasMore) return;
    if (isSearching) {
      await _loadMoreSearch();
      return;
    }
    final generation = _loadGeneration;
    final filter = activeFilter;
    _beginVisibleLoad(generation);
    final result = await _fetchTimelineCards(
      page: _currentPage + 1,
      limit: pageLimit,
      tags: filter == 'all' ? null : [filter],
      dateFrom: selectedDate,
      dateTo: selectedDate,
    );
    switch (result) {
      case Ok(:final value):
        if (_isStaleTimelineLoad(generation, filter)) {
          _finishVisibleLoadIfCurrent(generation);
          return;
        }
        final newCards = value;
        _currentPage++;
        final loadedHasMore = newCards.length >= pageLimit;
        final nextCards = prepareTimelineCards([...cards, ...newCards]);
        if (_isStaleTimelineLoad(generation, filter)) {
          _finishVisibleLoadIfCurrent(generation);
          return;
        }
        cards = nextCards;
        hasMore = loadedHasMore;
        _finishVisibleLoadIfCurrent(generation, notify: false);
        notifyListeners();
        _refreshAuxiliaryTimelineState(
          generation: generation,
          filter: filter,
          cardList: newCards,
        );
        return;
      case Error():
        break;
    }
    _finishVisibleLoadIfCurrent(generation, notify: false);
    notifyListeners();
  }

  bool _isStaleTimelineLoad(int generation, String filter) {
    return generation != _loadGeneration || filter != activeFilter;
  }

  void _scheduleFetchTags() {
    _tagsRefreshTimer?.cancel();
    _tagsRefreshTimer = Timer(tagsRefreshDelay, () {
      unawaited(fetchTags());
    });
  }

  int _tagRequest = 0;

  Future<void> fetchTags() async {
    final request = ++_tagRequest;
    try {
      final result = await _fetchTags();
      if (_disposed || request != _tagRequest) return;
      final next = result.when(
        onOk: (t) => t,
        onError: (_, __) => <TagModel>[],
      );
      if (_sameTimelineTags(tags, next)) return;
      tags = next;
    } catch (e, stackTrace) {
      if (_disposed || request != _tagRequest) return;
      _logger.warning('Failed to fetch timeline tags: $e', e, stackTrace);
      if (tags.isEmpty) return;
      tags = <TagModel>[];
    }
    notifyListeners();
  }

  void _beginVisibleLoad(int generation) {
    _visibleLoadGeneration = generation;
    isLoading = true;
    notifyListeners();
  }

  void _finishVisibleLoadIfCurrent(int generation, {bool notify = true}) {
    if (_visibleLoadGeneration != generation) return;
    _visibleLoadGeneration = null;
    isLoading = false;
    if (notify) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _loadGeneration++;
    _visibleLoadGeneration = null;
    _tagsRefreshTimer?.cancel();
    _stopPolling();
    if (_eventBusSetup) {
      final eventBus = EventBusService.instance;
      eventBus.removeHandler(
        EventBusMessageType.cardUpdated,
        _handleCardUpdated,
      );
      eventBus.removeHandler(EventBusMessageType.cardAdded, _handleCardAdded);
      eventBus.removeHandler(
        EventBusMessageType.cardRemoved,
        _handleCardRemoved,
      );
      eventBus.removeHandler(
        EventBusMessageType.attachmentsChanged,
        _handleAttachmentsChanged,
      );
      eventBus.removeHandler(
        EventBusMessageType.backupRestored,
        _handleBackupRestored,
      );
      eventBus.removeHandler(
        EventBusMessageType.tagsChanged,
        _handleTagsChanged,
      );
    }
    super.dispose();
  }
}

@visibleForTesting
bool sameTimelineTags(List<TagModel> current, List<TagModel> next) =>
    _sameTimelineTags(current, next);

bool _sameTimelineTags(List<TagModel> current, List<TagModel> next) {
  if (identical(current, next)) return true;
  if (current.length != next.length) return false;
  for (var i = 0; i < current.length; i++) {
    if (current[i].name != next[i].name ||
        current[i].icon != next[i].icon ||
        current[i].iconType != next[i].iconType) {
      return false;
    }
  }
  return true;
}
