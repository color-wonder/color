import 'package:flutter/material.dart';
import 'package:color/ui/chat/widgets/open_super_agent_dialog.dart';
import 'package:color/ui/core/themes/app_colors.dart';

/// Dedicated AI tab hosting the existing Super Agent conversation UI inline.
class AiChatTab extends StatefulWidget {
  const AiChatTab({super.key});

  @override
  State<AiChatTab> createState() => _AiChatTabState();
}

class _AiChatTabState extends State<AiChatTab> {
  late Future<String?> _sessionIdFuture;

  @override
  void initState() {
    super.initState();
    _sessionIdFuture = latestSuperAgentSessionId();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: buildSuperAgentDialogSessionGate(
        sessionIdFuture: _sessionIdFuture,
        embedded: true,
      ),
    );
  }
}
