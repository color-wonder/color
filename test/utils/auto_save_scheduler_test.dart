import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/utils/auto_save_scheduler.dart';

Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  test('debounces rapid changes and saves once', () async {
    var saves = 0;
    final scheduler = AutoSaveScheduler(
      debounce: const Duration(milliseconds: 40),
      onSave: () async {
        saves++;
        return true;
      },
    );
    addTearDown(scheduler.dispose);

    scheduler.markDirty();
    scheduler.markDirty();
    scheduler.markDirty();
    await _wait(15);
    expect(saves, 0);
    expect(scheduler.isDirty, isTrue);

    await _wait(80);
    expect(saves, 1);
    expect(scheduler.isDirty, isFalse);
    expect(scheduler.hasSaved, isTrue);
  });

  test('a change during an in-flight save is saved right after it', () async {
    final firstStarted = Completer<void>();
    final releaseFirst = Completer<bool>();
    var saves = 0;
    var lastSavedRevision = -1;
    late final AutoSaveScheduler scheduler;
    scheduler = AutoSaveScheduler(
      debounce: const Duration(milliseconds: 20),
      onSave: () {
        saves++;
        final callNumber = saves;
        if (callNumber == 1) {
          lastSavedRevision = scheduler.revision;
          firstStarted.complete();
          return releaseFirst.future;
        }
        lastSavedRevision = scheduler.revision;
        return Future.value(true);
      },
    );
    addTearDown(scheduler.dispose);

    scheduler.markDirty(immediate: true);
    await firstStarted.future;
    expect(scheduler.isSaving, isTrue);

    // Change while the first save is still running; the debounce fires during
    // the save and must not be dropped.
    scheduler.markDirty();
    await _wait(35);
    expect(saves, 1);

    releaseFirst.complete(true);
    await _wait(35);
    expect(saves, 2);
    expect(lastSavedRevision, 2);
    expect(scheduler.isDirty, isFalse);
  });

  test('flush waits for an active save and persists the latest revision',
      () async {
    final firstStarted = Completer<void>();
    final releaseFirst = Completer<bool>();
    final savedPayloadRevisions = <int>[];
    late final AutoSaveScheduler scheduler;
    scheduler = AutoSaveScheduler(
      debounce: const Duration(milliseconds: 500),
      onSave: () async {
        final currentRevision = scheduler.revision;
        if (savedPayloadRevisions.isEmpty) {
          firstStarted.complete();
          final ok = await releaseFirst.future;
          if (!ok) return false;
          savedPayloadRevisions.add(currentRevision);
          return true;
        }
        savedPayloadRevisions.add(currentRevision);
        return true;
      },
    );
    addTearDown(scheduler.dispose);

    scheduler.markDirty();
    final firstSave = scheduler.flush();
    await firstStarted.future;
    scheduler.markDirty();

    releaseFirst.complete(true);
    final flushed = await firstSave;
    expect(flushed, isTrue);
    expect(savedPayloadRevisions, [1, 2]);
    expect(scheduler.isDirty, isFalse);
  });

  test('flush without changes does not call onSave', () async {
    var saves = 0;
    final scheduler = AutoSaveScheduler(
      debounce: const Duration(milliseconds: 500),
      onSave: () async {
        saves++;
        return true;
      },
    );
    addTearDown(scheduler.dispose);

    expect(await scheduler.flush(), isTrue);
    expect(saves, 0);
    expect(scheduler.hasSaved, isFalse);
  });

  test('failed save keeps the revision dirty and retries on next markDirty',
      () async {
    var shouldFail = true;
    var saves = 0;
    final scheduler = AutoSaveScheduler(
      debounce: const Duration(milliseconds: 20),
      onSave: () async {
        saves++;
        return !shouldFail;
      },
    );
    addTearDown(scheduler.dispose);

    scheduler.markDirty(immediate: true);
    await _wait(20);
    expect(saves, 1);
    expect(scheduler.isDirty, isTrue);
    expect(scheduler.hasSaved, isFalse);

    // A failing flush returns false and stays dirty.
    expect(await scheduler.flush(), isFalse);
    expect(saves, 2);
    expect(scheduler.isDirty, isTrue);

    shouldFail = false;
    scheduler.markDirty(immediate: true);
    await _wait(20);
    expect(saves, 3);
    expect(scheduler.isDirty, isFalse);
  });

  test('immediate change skips the debounce', () async {
    var saves = 0;
    final scheduler = AutoSaveScheduler(
      debounce: const Duration(milliseconds: 500),
      onSave: () async {
        saves++;
        return true;
      },
    );
    addTearDown(scheduler.dispose);

    scheduler.markDirty(immediate: true);
    await _wait(15);
    expect(saves, 1);
    expect(scheduler.isDirty, isFalse);
  });

  test('dispose cancels pending debounce', () async {
    var saves = 0;
    final scheduler = AutoSaveScheduler(
      debounce: const Duration(milliseconds: 20),
      onSave: () async {
        saves++;
        return true;
      },
    );

    scheduler.markDirty();
    scheduler.dispose();
    await _wait(50);
    expect(saves, 0);
    expect(await scheduler.flush(), isFalse);
  });
}
