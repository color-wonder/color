import 'package:flutter/foundation.dart';

import 'package:color/data/repositories/color_router.dart';
import 'package:color/utils/result.dart';

/// ViewModel for the Memory page. Holds memory data and delegates to [ColorRouter].
class MemoryViewModel extends ChangeNotifier {
  MemoryViewModel({required ColorRouter router}) : _router = router;

  final ColorRouter _router;

  Map<String, dynamic>? memoryData;
  bool isLoading = true;
  String? error;

  Future<void> loadMemory() async {
    isLoading = true;
    error = null;
    notifyListeners();
    final result = await _router.getMemory();
    result.when(
      onOk: (data) {
        memoryData = data;
        error = null;
      },
      onError: (e, __) => error = e.toString(),
    );
    isLoading = false;
    notifyListeners();
  }
}
