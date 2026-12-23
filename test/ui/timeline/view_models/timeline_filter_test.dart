import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/timeline_card_model.dart';
import 'package:color/ui/timeline/view_models/timeline_viewmodel.dart';
import 'package:color/utils/result.dart';

void main() {
  group('TimelineViewModel date and search filters', () {
    test('selected date is passed to the timeline fetcher', () async {
      final calls = <({DateTime? from, DateTime? to})>[];
      final vm = TimelineViewModel.forTest(
        fetchTimelineCards: ({
          int page = 1,
          int limit = 20,
          List<String>? tags,
          DateTime? dateFrom,
          DateTime? dateTo,
        }) async {
          calls.add((from: dateFrom, to: dateTo));
          return const Ok(<TimelineCardModel>[]);
        },
      );
      addTearDown(vm.dispose);

      vm.setSelectedDate(DateTime(2026, 12, 20, 15, 30));
      expect(vm.selectedDate, DateTime(2026, 12, 20));
      await vm.loadCards(refresh: true);
      expect(calls, hasLength(1));
      expect(calls.single.from, DateTime(2026, 12, 20));
      expect(calls.single.to, DateTime(2026, 12, 20));

      vm.setSelectedDate(null);
      expect(vm.selectedDate, isNull);
    });

    test('search filters results in memory by tag and selected day', () async {
      final searchCalls = <String>[];
      final vm = TimelineViewModel.forTest(
        fetchSearchCards: (
          query, {
          int limit = 50,
          int offset = 0,
          String? tag,
          int? fromSeconds,
          int? toSeconds,
        }) async {
          searchCalls.add(query);
          return Ok([
            _card('a', timestamp: DateTime(2026, 12, 20, 9), tags: ['work']),
            _card('b', timestamp: DateTime(2026, 12, 20, 10), tags: ['life']),
            _card('c', timestamp: DateTime(2026, 12, 19, 10), tags: ['work']),
          ]);
        },
      );
      addTearDown(vm.dispose);

      vm.setActiveFilter('work');
      vm.setSelectedDate(DateTime(2026, 12, 20));
      vm.setSearchQuery('  meeting  ');
      expect(vm.searchQuery, 'meeting');
      expect(vm.isSearching, isTrue);

      await vm.loadCards(refresh: true);
      expect(searchCalls, ['meeting']);
      expect(vm.cards.map((c) => c.id), ['a']);
      expect(vm.hasMore, isFalse);
    });

    test('clearFilters resets tag, date and search state', () {
      final vm = TimelineViewModel.forTest();
      addTearDown(vm.dispose);

      vm.setActiveFilter('work');
      vm.setSelectedDate(DateTime(2026, 12, 20));
      vm.setSearchQuery('abc');
      expect(vm.activeFilter, 'work');
      expect(vm.selectedDate, isNotNull);
      expect(vm.searchQuery, 'abc');

      var notified = 0;
      vm.addListener(() => notified++);
      vm.clearFilters();

      expect(vm.activeFilter, 'all');
      expect(vm.selectedDate, isNull);
      expect(vm.searchQuery, isEmpty);
      expect(notified, 1);
    });
  });
}

TimelineCardModel _card(
  String id, {
  required DateTime timestamp,
  required List<String> tags,
}) {
  return TimelineCardModel(
    id: id,
    timestamp: timestamp,
    tags: tags,
    status: 'completed',
    title: id,
    uiConfigs: const [],
  );
}
