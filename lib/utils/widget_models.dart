import 'dart:convert';

/// Pure data models for the home-screen card widget bridge.
///
/// The Dart side builds [WidgetSnapshot] JSON and the native provider renders
/// it; per-instance [WidgetConfig] JSON decides which type / card / goal that
/// widget shows. Keep field names in sync with
/// `android/.../widget/ColorCardWidgetProvider.kt`.
enum WidgetType { note, todo, goal }

WidgetType? widgetTypeFromWire(Object? value) {
  final raw = value?.toString();
  for (final type in WidgetType.values) {
    if (type.name == raw) return type;
  }
  return null;
}

/// Per-widget-instance configuration stored natively as
/// `color_widget_config_<widgetId>`.
class WidgetConfig {
  const WidgetConfig({
    this.type = WidgetType.note,
    this.cardId,
    this.goalId,
    this.updatedAt = 0,
  });

  final WidgetType type;

  /// Bound timeline card id for [WidgetType.note], `null` before first save.
  final String? cardId;

  /// Selected goal id for [WidgetType.goal], `null` when not chosen yet.
  final int? goalId;
  final int updatedAt;

  factory WidgetConfig.fromJson(Map<String, dynamic> json) {
    final rawGoalId = json['goalId'];
    final rawCardId = json['cardId'];
    return WidgetConfig(
      type: widgetTypeFromWire(json['type']) ?? WidgetType.note,
      cardId: rawCardId is String && rawCardId.isNotEmpty ? rawCardId : null,
      goalId: rawGoalId is num ? rawGoalId.toInt() : null,
      updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }

  static WidgetConfig? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return WidgetConfig.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'cardId': cardId,
        'goalId': goalId,
        'updatedAt': updatedAt,
      };

  String toJsonString() => jsonEncode(toJson());

  WidgetConfig copyWith({
    WidgetType? type,
    String? cardId,
    bool clearCardId = false,
    int? goalId,
    bool clearGoalId = false,
    int? updatedAt,
  }) {
    return WidgetConfig(
      type: type ?? this.type,
      cardId: clearCardId ? null : (cardId ?? this.cardId),
      goalId: clearGoalId ? null : (goalId ?? this.goalId),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// ARB-generated desktop labels bundled into the snapshot so the native
/// layout never hardcodes Chinese / English copy.
class WidgetLabels {
  const WidgetLabels({
    required this.tapToEdit,
    required this.emptyTodo,
    required this.emptyGoal,
    required this.progress,
  });

  final String tapToEdit;
  final String emptyTodo;
  final String emptyGoal;
  final String progress;

  factory WidgetLabels.fromJson(Map<String, dynamic> json) {
    return WidgetLabels(
      tapToEdit: json['tapToEdit']?.toString() ?? '',
      emptyTodo: json['emptyTodo']?.toString() ?? '',
      emptyGoal: json['emptyGoal']?.toString() ?? '',
      progress: json['progress']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'tapToEdit': tapToEdit,
        'emptyTodo': emptyTodo,
        'emptyGoal': emptyGoal,
        'progress': progress,
      };
}

class WidgetNote {
  const WidgetNote({required this.text, this.title = ''});

  final String text;
  final String title;

  factory WidgetNote.fromJson(Map<String, dynamic> json) {
    return WidgetNote(
      text: json['text']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'text': text, 'title': title};
}

class WidgetTodoEntry {
  const WidgetTodoEntry({
    required this.id,
    required this.title,
    required this.dateKey,
    this.done = false,
  });

  final int id;
  final String title;
  final String dateKey;
  final bool done;

  factory WidgetTodoEntry.fromJson(Map<String, dynamic> json) {
    return WidgetTodoEntry(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      dateKey: json['dateKey']?.toString() ?? '',
      done: json['done'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateKey': dateKey,
        'done': done,
      };
}

class WidgetGoalEntry {
  const WidgetGoalEntry({
    required this.id,
    required this.title,
    required this.status,
    required this.progress,
    required this.progressText,
  });

  final int id;
  final String title;
  final String status;

  /// Time-based progress in `0..1`, or `null` when the goal has no target
  /// date (the native card hides the progress bar then).
  final double? progress;
  final String progressText;

  factory WidgetGoalEntry.fromJson(Map<String, dynamic> json) {
    final rawProgress = json['progress'];
    return WidgetGoalEntry(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      progress: rawProgress is num ? rawProgress.toDouble() : null,
      progressText: json['progressText']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'status': status,
        'progress': progress,
        'progressText': progressText,
      };
}

class WidgetSnapshot {
  const WidgetSnapshot({
    required this.generatedAt,
    required this.labels,
    this.notes = const {},
    this.todos = const [],
    this.goals = const [],
  });

  final int generatedAt;
  final WidgetLabels labels;

  /// Only cards bound by some widget instance, keyed by card id.
  final Map<String, WidgetNote> notes;
  final List<WidgetTodoEntry> todos;
  final List<WidgetGoalEntry> goals;

  factory WidgetSnapshot.fromJson(Map<String, dynamic> json) {
    final rawNotes = json['notes'];
    final notes = <String, WidgetNote>{};
    if (rawNotes is Map) {
      for (final entry in rawNotes.entries) {
        final value = entry.value;
        if (value is Map) {
          notes[entry.key.toString()] =
              WidgetNote.fromJson(Map<String, dynamic>.from(value));
        }
      }
    }
    return WidgetSnapshot(
      generatedAt: (json['generatedAt'] as num?)?.toInt() ?? 0,
      labels: WidgetLabels.fromJson(
        json['labels'] is Map
            ? Map<String, dynamic>.from(json['labels'] as Map)
            : const {},
      ),
      notes: notes,
      todos: _list(json['todos'])
          .map((item) => WidgetTodoEntry.fromJson(item))
          .toList(growable: false),
      goals: _list(json['goals'])
          .map((item) => WidgetGoalEntry.fromJson(item))
          .toList(growable: false),
    );
  }

  /// Empty snapshot used as a safe baseline before the first real build.
  factory WidgetSnapshot.empty({required WidgetLabels labels}) {
    return WidgetSnapshot(
      generatedAt: 0,
      labels: labels,
      notes: const {},
      todos: const [],
      goals: const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'generatedAt': generatedAt,
        'labels': labels.toJson(),
        'notes': notes.map((key, value) => MapEntry(key, value.toJson())),
        'todos': todos.map((todo) => todo.toJson()).toList(growable: false),
        'goals': goals.map((goal) => goal.toJson()).toList(growable: false),
      };

  String toJsonString() => jsonEncode(toJson());

  static List<Map<String, dynamic>> _list(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }
}
