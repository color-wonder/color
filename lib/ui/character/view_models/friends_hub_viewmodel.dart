import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/domain/models/persona_chat.dart';
import 'package:color/utils/result.dart';

class FriendsHubViewModel extends ChangeNotifier {
  FriendsHubViewModel({
    required ColorRouter router,
    EventBusService? eventBus,
  })  : _router = router,
        _eventBus = eventBus ?? EventBusService.instance {
    _eventBus.addHandler(
      EventBusMessageType.personaChatMessageAdded,
      _onEvent,
    );
    _eventBus.addHandler(
      EventBusMessageType.personaChatUnreadChanged,
      _onEvent,
    );
    _eventBus.addHandler(
      EventBusMessageType.characterUpdated,
      _onEvent,
    );
  }

  final ColorRouter _router;
  final EventBusService _eventBus;

  List<FriendConversationSummary> conversations = const [];
  List<CharacterModel> allCharacters = const [];
  bool isLoading = true;
  String? errorMessage;
  String _searchQuery = '';
  bool _disposed = false;
  Future<void>? _refreshFuture;
  bool _refreshAgain = false;

  String get searchQuery => _searchQuery;

  int get totalUnreadCount {
    var total = 0;
    for (final item in conversations) {
      if (!item.character.muted) {
        total += item.unreadCount;
      }
    }
    return total;
  }

  List<FriendConversationSummary> get filteredConversations {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return conversations;
    return conversations.where((item) {
      if (item.character.name.toLowerCase().contains(q)) return true;
      final preview = item.lastMessage?.content.toLowerCase() ?? '';
      return preview.contains(q);
    }).toList(growable: false);
  }

  List<CharacterModel> get enabledContacts {
    final q = _searchQuery.trim().toLowerCase();
    final list = allCharacters.where((c) {
      if (!c.enabled) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
    list.sort((a, b) {
      if (a.isPrimaryCompanion != b.isPrimaryCompanion) {
        return a.isPrimaryCompanion ? -1 : 1;
      }
      return a.name.compareTo(b.name);
    });
    return list;
  }

  List<CharacterModel> get disabledContacts {
    final q = _searchQuery.trim().toLowerCase();
    final list = allCharacters.where((c) {
      if (c.enabled) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _notify();
  }

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    await _loadData();
    isLoading = false;
    _notify();
  }

  Future<void> refresh() {
    final running = _refreshFuture;
    if (running != null) {
      _refreshAgain = true;
      return running;
    }
    final future = _runRefreshLoop();
    _refreshFuture = future;
    return future.whenComplete(() {
      if (identical(_refreshFuture, future)) {
        _refreshFuture = null;
      }
    });
  }

  Future<void> _runRefreshLoop() async {
    do {
      _refreshAgain = false;
      await _loadData();
      _notify();
    } while (_refreshAgain && !_disposed);
  }

  Future<void> _loadData() async {
    final convResult = await _router.loadFriendConversations();
    final allResult = await _router.fetchAllPersonaCharacters();
    convResult.when(
      onOk: (value) => conversations = value,
      onError: (error, _) => errorMessage = error.toString(),
    );
    allResult.when(
      onOk: (value) => allCharacters = value,
      onError: (error, _) => errorMessage ??= error.toString(),
    );
  }

  Future<bool> togglePinned(CharacterModel character) async {
    var ok = false;
    final result = await _router.setPersonaPinned(
      character.id,
      !character.pinned,
    );
    result.when(
      onOk: (_) => ok = true,
      onError: (error, _) => errorMessage = error.toString(),
    );
    if (ok) await refresh();
    return ok;
  }

  Future<bool> toggleMuted(CharacterModel character) async {
    var ok = false;
    final result = await _router.setPersonaMuted(
      character.id,
      !character.muted,
    );
    result.when(
      onOk: (_) => ok = true,
      onError: (error, _) => errorMessage = error.toString(),
    );
    if (ok) await refresh();
    return ok;
  }

  Future<bool> clearChat(String characterId) async {
    var ok = false;
    final result = await _router.clearPersonaChatMessages(characterId);
    result.when(
      onOk: (_) => ok = true,
      onError: (error, _) => errorMessage = error.toString(),
    );
    if (ok) await refresh();
    return ok;
  }

  void _onEvent(EventBusMessage _) {
    if (_disposed) return;
    unawaited(refresh());
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _eventBus.removeHandler(
      EventBusMessageType.personaChatMessageAdded,
      _onEvent,
    );
    _eventBus.removeHandler(
      EventBusMessageType.personaChatUnreadChanged,
      _onEvent,
    );
    _eventBus.removeHandler(
      EventBusMessageType.characterUpdated,
      _onEvent,
    );
    super.dispose();
  }
}
