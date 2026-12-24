import 'package:color/data/services/character_conversation_service.dart';
import 'package:color/data/services/character_history_acquaintance_service.dart';
import 'package:color/data/services/character_service.dart';
import 'package:color/data/services/persona_chat_service.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/domain/models/persona_chat.dart';
import 'package:color/utils/tavern_macro.dart';

class PersonaChatRepository {
  PersonaChatRepository({
    PersonaChatService? chatService,
    CharacterConversationService? conversationService,
    CharacterHistoryAcquaintanceService? historyAcquaintanceService,
    CharacterService? characterService,
  })  : _chatService = chatService ?? PersonaChatService.instance,
        _conversationService =
            conversationService ?? CharacterConversationService.instance,
        _historyAcquaintanceService = historyAcquaintanceService ??
            CharacterHistoryAcquaintanceService.instance,
        _characterService = characterService ?? CharacterService.instance;

  final PersonaChatService _chatService;
  final CharacterConversationService _conversationService;
  final CharacterHistoryAcquaintanceService _historyAcquaintanceService;
  final CharacterService _characterService;

  Future<PersonaAvatarSummary> loadAvatarSummary(String userId) async {
    final characterFuture = _characterService.getPrimaryCompanion(userId);
    final allCharacters = await _characterService.getAllCharacters(userId);
    var unreadCount = 0;
    for (final c in allCharacters) {
      if (!c.enabled || c.muted) continue;
      unreadCount += await _chatService.getUnreadCount(c.id, userId: userId);
    }
    return PersonaAvatarSummary(
      character: await characterFuture,
      unreadCount: unreadCount,
    );
  }

  Future<List<FriendConversationSummary>> loadConversationSummaries(
    String userId,
  ) async {
    final characters = await _characterService.getAllCharacters(userId);
    final enabled = characters.where((c) => c.enabled).toList(growable: false);
    final summaries = <FriendConversationSummary>[];
    for (final character in enabled) {
      final lastMsg = await _chatService.getLastMessage(
        character.id,
        userId: userId,
      );
      final unread = await _chatService.getUnreadCount(
        character.id,
        userId: userId,
      );
      summaries.add(
        FriendConversationSummary(
          character: character,
          lastMessage: lastMsg == null ? null : _toDomain(lastMsg),
          unreadCount: unread,
        ),
      );
    }
    summaries.sort((a, b) {
      if (a.character.pinned != b.character.pinned) {
        return a.character.pinned ? -1 : 1;
      }
      final aTime = a.lastMessage?.timestamp;
      final bTime = b.lastMessage?.timestamp;
      if (aTime != null && bTime != null) {
        final cmp = bTime.compareTo(aTime);
        if (cmp != 0) return cmp;
      } else if (aTime != null || bTime != null) {
        return aTime != null ? -1 : 1;
      }
      return a.character.name.compareTo(b.character.name);
    });
    return summaries;
  }

  Future<List<CharacterModel>> getAllCharacters(String userId) {
    return _characterService.getAllCharacters(userId);
  }

  Future<int> clearMessages(String characterId, {String? userId}) {
    return _chatService.clearMessages(characterId, userId: userId);
  }

  Future<CharacterModel?> setPinned(
    String userId,
    String characterId,
    bool pinned,
  ) {
    return _characterService.setPinned(userId, characterId, pinned);
  }

  Future<CharacterModel?> setMuted(
    String userId,
    String characterId,
    bool muted,
  ) {
    return _characterService.setMuted(userId, characterId, muted);
  }

  Future<PersonaChatThreadModel> loadThread({
    required String userId,
    required String characterId,
    required int limit,
    String? userAvatar,
  }) async {
    final character = await _characterService.getCharacter(userId, characterId);
    if (character == null) {
      throw StateError('Character $characterId was not found.');
    }
    if (character.enabled) {
      await _historyAcquaintanceService.ensureScheduled(
        userId: userId,
        character: character,
      );
    }
    var page = await _chatService.getMessagePage(
      characterId,
      limit: limit,
      userId: userId,
    );
    final firstMessage = character.firstMessage?.trim();
    if (page.messages.isEmpty &&
        firstMessage != null &&
        firstMessage.isNotEmpty) {
      await _chatService.addCharacterMessage(
        characterId,
        TavernMacro.resolve(
          firstMessage,
          userName: userId,
          charName: character.name,
        ),
        isRead: true,
        contactEpisodeId: 'greeting:first_message',
        userId: userId,
      );
      page = await _chatService.getMessagePage(
        characterId,
        limit: limit,
        userId: userId,
      );
    }
    final pending = await _chatService.getPendingUserMessages(
      characterId,
      limit: 1,
      userId: userId,
    );
    return PersonaChatThreadModel(
      character: character,
      userId: userId,
      userAvatar: userAvatar,
      messages: page.messages.map(_toDomain).toList(growable: false),
      olderCursor: page.olderCursor,
      newestCursor: page.newestCursor,
      hasPendingReply: pending.isNotEmpty,
    );
  }

  Future<PersonaChatMessagePageModel> getMessagePage(
    String characterId, {
    required int limit,
    int? beforeCursor,
    String? userId,
  }) async {
    final page = await _chatService.getMessagePage(
      characterId,
      limit: limit,
      beforeCursor: beforeCursor,
      userId: userId,
    );
    return _toPage(page);
  }

  Future<PersonaChatMessagePageModel> getMessagesAfter(
    String characterId, {
    required int afterCursor,
    String? userId,
  }) async {
    final page = await _chatService.getMessagesAfter(
      characterId,
      afterCursor: afterCursor,
      userId: userId,
    );
    return _toPage(page);
  }

  Future<int> sendMessage({
    required String userId,
    required String characterId,
    required String content,
    DateTime? timestamp,
  }) {
    return _conversationService.sendUserMessage(
      userId: userId,
      characterId: characterId,
      content: content,
      timestamp: timestamp,
    );
  }

  Future<int> sendImageMessage({
    required String userId,
    required String characterId,
    required String imagePath,
    DateTime? timestamp,
  }) {
    return _conversationService.sendUserImageMessage(
      userId: userId,
      characterId: characterId,
      imagePath: imagePath,
      timestamp: timestamp,
    );
  }

  Future<int> markAllRead(String characterId, {String? userId}) {
    return _chatService.markAllRead(characterId, userId: userId);
  }

  Future<List<CharacterModel>> getEnabledCharacters(String userId) async {
    final characters = await _characterService.getAllCharacters(userId);
    return characters.where((character) => character.enabled).toList();
  }

  Future<void> setPrimaryCharacter(String userId, String characterId) {
    return _characterService.setPrimaryCompanion(userId, characterId);
  }

  static PersonaChatMessageModel _toDomain(PersonaChatMessage row) {
    return PersonaChatMessageModel(
      id: row.id,
      characterId: row.characterId,
      isFromCharacter: row.isFromCharacter,
      content: row.content,
      factId: row.factId,
      isRead: row.isRead,
      timestamp: row.timestamp,
      messageType: row.messageType,
      origin: row.origin,
      turnId: row.contactEpisodeId,
    );
  }

  static PersonaChatMessagePageModel _toPage(PersonaChatMessagePage page) {
    return PersonaChatMessagePageModel(
      messages: page.messages.map(_toDomain).toList(growable: false),
      olderCursor: page.olderCursor,
      newestCursor: page.newestCursor,
    );
  }
}
