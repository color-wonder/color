import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/ui/chat/widgets/agent_chat_dialog.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/durations.dart';

typedef SuperAgentSessionFetcher = Future<Result<List<Map<String, dynamic>>>>
    Function();
typedef SuperAgentSessionExistsChecker = Future<Result<bool>> Function(
  String sessionId,
);

bool _isHomeCompatible(Map<String, dynamic> session) {
  final scene = session['scene']?.toString().trim();
  return scene == null ||
      scene.isEmpty ||
      scene == 'assistant' ||
      scene == 'super_agent_home';
}

@visibleForTesting
String? resolveLatestSuperAgentSessionId({
  required String? cachedSessionId,
  required List<Map<String, dynamic>> sessions,
}) {
  final normalizedCachedSessionId = cachedSessionId?.trim();
  if (normalizedCachedSessionId != null &&
      normalizedCachedSessionId.isNotEmpty) {
    for (final session in sessions) {
      if (session['session_id']?.toString() == normalizedCachedSessionId &&
          _isHomeCompatible(session)) {
        return normalizedCachedSessionId;
      }
    }
  }

  for (final session in sessions) {
    if (session['scene'] == 'super_agent_home') {
      return session['session_id']?.toString();
    }
  }

  // Sessions created before the unified Super Agent entry used the default
  // assistant scene. They remain valid home conversations after reinstall.
  for (final session in sessions) {
    if (_isHomeCompatible(session)) {
      return session['session_id']?.toString();
    }
  }
  return null;
}

Future<String?> latestSuperAgentSessionId({
  SuperAgentSessionFetcher? fetchSessions,
  SuperAgentSessionExistsChecker? sessionExists,
}) async {
  final cachedSessionId = await UserStorage.getLatestSuperAgentHomeSessionId();

  if (cachedSessionId != null) {
    try {
      final existsResult = await (sessionExists?.call(cachedSessionId) ??
          ColorRouter().chatSessionExists(cachedSessionId));
      final cacheStatus = existsResult.when<bool?>(
        onOk: (exists) => exists,
        // Fall back to metadata discovery when the targeted path check is
        // inconclusive. Do not open an unverified session.
        onError: (_, __) => null,
      );
      if (cacheStatus == true) {
        return cachedSessionId;
      }
    } catch (_) {}
  }

  try {
    final result = await (fetchSessions?.call() ??
        ColorRouter().fetchChatSessions(agentName: 'color_agent'));
    final sessionId = result.when(
      onOk: (sessions) => resolveLatestSuperAgentSessionId(
        cachedSessionId: cachedSessionId,
        sessions: sessions,
      ),
      onError: (_, __) => null,
    );
    if (sessionId == null || sessionId.isEmpty) {
      // A missing iCloud file may become available later. Keep an existing
      // pointer for the next recovery attempt, but do not open it unverified.
      if (cachedSessionId == null) {
        await UserStorage.clearLatestSuperAgentHomeSessionId();
      }
      return null;
    }
    await UserStorage.setLatestSuperAgentHomeSessionId(sessionId);
    return sessionId;
  } catch (_) {
    return null;
  }
}

void openSuperAgentDialog(
  BuildContext context, {
  String? initialDraftText,
  List<XFile> initialImages = const [],
  Map<String, String> initialImageOriginalFilenames = const {},
  String? sceneId,
  List<Map<String, String>>? initialRefs,
}) {
  final sessionIdFuture = latestSuperAgentSessionId();
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    barrierColor: Colors.transparent,
    transitionDuration: AppDurations.ms500,
    pageBuilder: (context, animation, secondaryAnimation) {
      return buildSuperAgentDialogSessionGate(
        sessionIdFuture: sessionIdFuture,
        sceneId: sceneId,
        initialRefs: initialRefs,
        initialDraftText: initialDraftText,
        initialImages: initialImages,
        initialImageOriginalFilenames: initialImageOriginalFilenames,
      );
    },
  );
}

Widget buildSuperAgentDialogSessionGate({
  required Future<String?> sessionIdFuture,
  String? initialDraftText,
  List<XFile> initialImages = const [],
  Map<String, String> initialImageOriginalFilenames = const {},
  String? sceneId,
  List<Map<String, String>>? initialRefs,
  bool embedded = false,
}) {
  return FutureBuilder<String?>(
    future: sessionIdFuture,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Material(
          color: Colors.transparent,
          child: Center(
            child: AgentLogoLoading(
              key: ValueKey('super-agent-session-loading'),
              size: 72,
            ),
          ),
        );
      }

      final sessionId = snapshot.data;
      return AgentChatDialog(
        key: ValueKey(sessionId ?? 'super_agent_new_session'),
        initialSessionId: sessionId,
        sceneId: sceneId,
        initialRefs: initialRefs,
        initialDraftText: initialDraftText,
        initialImages: initialImages,
        initialImageOriginalFilenames: initialImageOriginalFilenames,
        embedded: embedded,
      );
    },
  );
}
