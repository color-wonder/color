import 'package:flutter/material.dart';

/// Unified modal bottom sheet: card background and top radius come from
/// `AppTheme`'s bottomSheetTheme, with keyboard inset handling. Pages should
/// call this instead of configuring `showModalBottomSheet` shape / colors
/// individually. Custom transparent sheets may still use
/// `showModalBottomSheet` directly with a `// health-guard: allow <原因>` mark.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool showDragHandle = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    showDragHandle: showDragHandle,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SafeArea(top: false, child: builder(sheetContext)),
      );
    },
  );
}
