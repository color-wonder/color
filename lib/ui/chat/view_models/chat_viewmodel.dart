import 'package:flutter/foundation.dart';

import 'package:color/data/repositories/color_router.dart';
import 'package:color/utils/result.dart';

/// ViewModel for the Chat history page. Holds session list and delegates to [ColorRouter].
class ChatViewModel extends ChangeNotifier {
  ChatViewModel({
    required ColorRouter router,
    this.agentName,
  }) : _router = router;

  final ColorRouter _router;
  final String? agentName;

  List<Map<String, dynamic>> sessions = [];
  bool isLoading = false;

  Future<void> loadSessions() async {
    isLoading = true;
    notifyListeners();
    final result = await _router.fetchChatSessions(agentName: agentName);
    result.when(
      onOk: (list) => sessions = list,
      onError: (_, __) {},
    );
    isLoading = false;
    notifyListeners();
  }

  Future<void> deleteSession(String sessionId, int index) async {
    await _router.deleteChatSession(sessionId);
    if (index >= 0 && index < sessions.length) {
      sessions.removeAt(index);
      notifyListeners();
    }
  }
}
