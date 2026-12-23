import 'dart:async';

import 'package:flutter/material.dart';

import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/insight/view_models/insight_viewmodel.dart';
import 'package:color/ui/insight/widgets/insight_screen.dart';
import 'package:color/utils/user_storage.dart';

/// Standalone Insights page pushed from the timeline side panel.
class InsightPage extends StatefulWidget {
  const InsightPage({super.key, required this.viewModel});

  final InsightViewModel viewModel;

  @override
  State<InsightPage> createState() => _InsightPageState();
}

class _InsightPageState extends State<InsightPage> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.viewModel.ensureLoaded());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(UserStorage.l10n.insights),
        backgroundColor: AppColors.cardBackground,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
      ),
      body: InsightScreen(
        viewModel: widget.viewModel,
        isEmbedded: true,
      ),
    );
  }
}
