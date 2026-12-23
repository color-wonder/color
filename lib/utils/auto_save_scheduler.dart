import 'dart:async';

/// Revision based auto-save scheduler for editors.
///
/// - [markDirty] bumps a revision and starts (or restarts) the debounce timer.
///   Pass `immediate: true` for discrete edits (tags, media) that should be
///   written right away.
/// - Only one save runs at a time. If the debounce fires while a save is in
///   flight, the latest revision is saved immediately after the active save
///   finishes instead of being dropped.
/// - [flush] cancels the debounce, waits for the active save and keeps saving
///   until the saved revision catches up with the latest revision, or a save
///   fails.
/// - A failed save keeps the revision dirty; nothing retries until the next
///   [markDirty] or [flush].
class AutoSaveScheduler {
  AutoSaveScheduler({
    required this.debounce,
    required this.onSave,
    this.onChanged,
  });

  /// How long typing pauses before a save starts.
  final Duration debounce;

  /// Persists the current state. Return `true` when the snapshot is saved
  /// (or when there was nothing new to write), `false` on failure.
  final Future<bool> Function() onSave;

  /// Called whenever [isDirty] / [isSaving] / [hasSaved] may have changed.
  final void Function()? onChanged;

  int _revision = 0;
  int _savedRevision = 0;
  bool _hasSaved = false;
  bool _saving = false;
  bool _pendingSave = false;
  bool _disposed = false;
  Timer? _debounceTimer;
  Future<bool>? _activeSave;

  /// Latest revision that has been marked dirty.
  int get revision => _revision;

  /// Whether there are changes newer than the last successful save.
  bool get isDirty => _savedRevision < _revision;

  /// Whether a save call is currently running.
  bool get isSaving => _saving;

  /// Whether at least one save has completed successfully.
  bool get hasSaved => _hasSaved;

  /// Marks the editor content as changed.
  void markDirty({bool immediate = false}) {
    if (_disposed) return;
    _revision++;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    if (immediate) {
      _pendingSave = true;
      _startIfIdle();
    } else {
      _debounceTimer = Timer(debounce, () {
        _debounceTimer = null;
        _pendingSave = true;
        _startIfIdle();
      });
    }
    onChanged?.call();
  }

  void _startIfIdle() {
    if (_disposed || _saving || !_pendingSave) return;
    if (!isDirty) {
      _pendingSave = false;
      return;
    }
    _startSave();
  }

  Future<bool> _startSave() {
    _pendingSave = false;
    _saving = true;
    final capturedRevision = _revision;
    final future = _runSave(capturedRevision);
    _activeSave = future;
    onChanged?.call();
    future.whenComplete(() {
      if (identical(_activeSave, future)) {
        _activeSave = null;
        _saving = false;
      }
      if (_disposed) return;
      if (isDirty && _pendingSave) {
        _startSave();
      } else if (!isDirty) {
        _pendingSave = false;
      }
      onChanged?.call();
    });
    return future;
  }

  Future<bool> _runSave(int capturedRevision) async {
    bool ok = false;
    try {
      ok = await onSave();
    } catch (_) {
      ok = false;
    }
    if (ok) {
      if (capturedRevision > _savedRevision) {
        _savedRevision = capturedRevision;
      }
      _hasSaved = true;
    }
    return ok;
  }

  /// Cancels any pending debounce and resolves once every revision is saved.
  ///
  /// Returns `false` when a save fails or the scheduler was disposed while a
  /// save was in flight.
  Future<bool> flush() async {
    if (_disposed) return false;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    while (true) {
      final active = _activeSave;
      if (active != null) {
        final ok = await active;
        if (_disposed) return false;
        if (!ok) return false;
        continue;
      }
      if (!isDirty) {
        _pendingSave = false;
        return true;
      }
      final future = _startSave();
      final ok = await future;
      if (_disposed) return false;
      if (!ok) return false;
    }
  }

  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _pendingSave = false;
  }
}
