import 'dart:async';

/// Runs async tasks keyed by an id one after another, in submission order.
///
/// Used by file-backed stores that perform read-modify-write cycles so two
/// concurrent edits cannot overwrite each other. Errors fail only the task
/// that threw; later tasks keep running.
class KeyedSerialQueue {
  final Map<String, Future<void>> _tails = {};

  Future<T> run<T>(String key, Future<T> Function() action) {
    final completer = Completer<T>();
    final previous = _tails[key] ?? Future<void>.value();
    late final Future<void> next;
    next = previous.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    _tails[key] = next;
    next.whenComplete(() {
      if (identical(_tails[key], next)) {
        _tails.remove(key);
      }
    });
    return completer.future;
  }
}
