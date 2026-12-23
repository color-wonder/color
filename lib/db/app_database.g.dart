// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TasksTable extends Tasks with TableInfo<$TasksTable, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
      'run_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _priorityMeta =
      const VerificationMeta('priority');
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
      'priority', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _scheduledAtMeta =
      const VerificationMeta('scheduledAt');
  @override
  late final GeneratedColumn<int> scheduledAt = GeneratedColumn<int>(
      'scheduled_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _maxRetriesMeta =
      const VerificationMeta('maxRetries');
  @override
  late final GeneratedColumn<int> maxRetries = GeneratedColumn<int>(
      'max_retries', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
      'error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
      'result', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bizIdMeta = const VerificationMeta('bizId');
  @override
  late final GeneratedColumn<String> bizId = GeneratedColumn<String>(
      'biz_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dependenciesMeta =
      const VerificationMeta('dependencies');
  @override
  late final GeneratedColumn<String> dependencies = GeneratedColumn<String>(
      'dependencies', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        type,
        payload,
        runId,
        status,
        priority,
        createdAt,
        scheduledAt,
        completedAt,
        updatedAt,
        retryCount,
        maxRetries,
        error,
        result,
        bizId,
        dependencies
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(Insertable<Task> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    }
    if (data.containsKey('run_id')) {
      context.handle(
          _runIdMeta, runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta,
          priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
          _scheduledAtMeta,
          scheduledAt.isAcceptableOrUnknown(
              data['scheduled_at']!, _scheduledAtMeta));
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('max_retries')) {
      context.handle(
          _maxRetriesMeta,
          maxRetries.isAcceptableOrUnknown(
              data['max_retries']!, _maxRetriesMeta));
    }
    if (data.containsKey('error')) {
      context.handle(
          _errorMeta, error.isAcceptableOrUnknown(data['error']!, _errorMeta));
    }
    if (data.containsKey('result')) {
      context.handle(_resultMeta,
          result.isAcceptableOrUnknown(data['result']!, _resultMeta));
    }
    if (data.containsKey('biz_id')) {
      context.handle(
          _bizIdMeta, bizId.isAcceptableOrUnknown(data['biz_id']!, _bizIdMeta));
    }
    if (data.containsKey('dependencies')) {
      context.handle(
          _dependenciesMeta,
          dependencies.isAcceptableOrUnknown(
              data['dependencies']!, _dependenciesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload']),
      runId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}run_id']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      priority: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}priority'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at']),
      scheduledAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}scheduled_at']),
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}completed_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at']),
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      maxRetries: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}max_retries'])!,
      error: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error']),
      result: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}result']),
      bizId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}biz_id']),
      dependencies: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dependencies']),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class Task extends DataClass implements Insertable<Task> {
  final String id;
  final String type;
  final String? payload;
  final String? runId;
  final String status;
  final int priority;
  final int? createdAt;
  final int? scheduledAt;
  final int? completedAt;
  final int? updatedAt;
  final int retryCount;
  final int maxRetries;
  final String? error;
  final String? result;
  final String? bizId;
  final String? dependencies;
  const Task(
      {required this.id,
      required this.type,
      this.payload,
      this.runId,
      required this.status,
      required this.priority,
      this.createdAt,
      this.scheduledAt,
      this.completedAt,
      this.updatedAt,
      required this.retryCount,
      required this.maxRetries,
      this.error,
      this.result,
      this.bizId,
      this.dependencies});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    if (!nullToAbsent || runId != null) {
      map['run_id'] = Variable<String>(runId);
    }
    map['status'] = Variable<String>(status);
    map['priority'] = Variable<int>(priority);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<int>(createdAt);
    }
    if (!nullToAbsent || scheduledAt != null) {
      map['scheduled_at'] = Variable<int>(scheduledAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(updatedAt);
    }
    map['retry_count'] = Variable<int>(retryCount);
    map['max_retries'] = Variable<int>(maxRetries);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    if (!nullToAbsent || result != null) {
      map['result'] = Variable<String>(result);
    }
    if (!nullToAbsent || bizId != null) {
      map['biz_id'] = Variable<String>(bizId);
    }
    if (!nullToAbsent || dependencies != null) {
      map['dependencies'] = Variable<String>(dependencies);
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      type: Value(type),
      payload: payload == null && nullToAbsent
          ? const Value.absent()
          : Value(payload),
      runId:
          runId == null && nullToAbsent ? const Value.absent() : Value(runId),
      status: Value(status),
      priority: Value(priority),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      scheduledAt: scheduledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      retryCount: Value(retryCount),
      maxRetries: Value(maxRetries),
      error:
          error == null && nullToAbsent ? const Value.absent() : Value(error),
      result:
          result == null && nullToAbsent ? const Value.absent() : Value(result),
      bizId:
          bizId == null && nullToAbsent ? const Value.absent() : Value(bizId),
      dependencies: dependencies == null && nullToAbsent
          ? const Value.absent()
          : Value(dependencies),
    );
  }

  factory Task.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      payload: serializer.fromJson<String?>(json['payload']),
      runId: serializer.fromJson<String?>(json['runId']),
      status: serializer.fromJson<String>(json['status']),
      priority: serializer.fromJson<int>(json['priority']),
      createdAt: serializer.fromJson<int?>(json['createdAt']),
      scheduledAt: serializer.fromJson<int?>(json['scheduledAt']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
      updatedAt: serializer.fromJson<int?>(json['updatedAt']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      maxRetries: serializer.fromJson<int>(json['maxRetries']),
      error: serializer.fromJson<String?>(json['error']),
      result: serializer.fromJson<String?>(json['result']),
      bizId: serializer.fromJson<String?>(json['bizId']),
      dependencies: serializer.fromJson<String?>(json['dependencies']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'payload': serializer.toJson<String?>(payload),
      'runId': serializer.toJson<String?>(runId),
      'status': serializer.toJson<String>(status),
      'priority': serializer.toJson<int>(priority),
      'createdAt': serializer.toJson<int?>(createdAt),
      'scheduledAt': serializer.toJson<int?>(scheduledAt),
      'completedAt': serializer.toJson<int?>(completedAt),
      'updatedAt': serializer.toJson<int?>(updatedAt),
      'retryCount': serializer.toJson<int>(retryCount),
      'maxRetries': serializer.toJson<int>(maxRetries),
      'error': serializer.toJson<String?>(error),
      'result': serializer.toJson<String?>(result),
      'bizId': serializer.toJson<String?>(bizId),
      'dependencies': serializer.toJson<String?>(dependencies),
    };
  }

  Task copyWith(
          {String? id,
          String? type,
          Value<String?> payload = const Value.absent(),
          Value<String?> runId = const Value.absent(),
          String? status,
          int? priority,
          Value<int?> createdAt = const Value.absent(),
          Value<int?> scheduledAt = const Value.absent(),
          Value<int?> completedAt = const Value.absent(),
          Value<int?> updatedAt = const Value.absent(),
          int? retryCount,
          int? maxRetries,
          Value<String?> error = const Value.absent(),
          Value<String?> result = const Value.absent(),
          Value<String?> bizId = const Value.absent(),
          Value<String?> dependencies = const Value.absent()}) =>
      Task(
        id: id ?? this.id,
        type: type ?? this.type,
        payload: payload.present ? payload.value : this.payload,
        runId: runId.present ? runId.value : this.runId,
        status: status ?? this.status,
        priority: priority ?? this.priority,
        createdAt: createdAt.present ? createdAt.value : this.createdAt,
        scheduledAt: scheduledAt.present ? scheduledAt.value : this.scheduledAt,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
        retryCount: retryCount ?? this.retryCount,
        maxRetries: maxRetries ?? this.maxRetries,
        error: error.present ? error.value : this.error,
        result: result.present ? result.value : this.result,
        bizId: bizId.present ? bizId.value : this.bizId,
        dependencies:
            dependencies.present ? dependencies.value : this.dependencies,
      );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      payload: data.payload.present ? data.payload.value : this.payload,
      runId: data.runId.present ? data.runId.value : this.runId,
      status: data.status.present ? data.status.value : this.status,
      priority: data.priority.present ? data.priority.value : this.priority,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      scheduledAt:
          data.scheduledAt.present ? data.scheduledAt.value : this.scheduledAt,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      maxRetries:
          data.maxRetries.present ? data.maxRetries.value : this.maxRetries,
      error: data.error.present ? data.error.value : this.error,
      result: data.result.present ? data.result.value : this.result,
      bizId: data.bizId.present ? data.bizId.value : this.bizId,
      dependencies: data.dependencies.present
          ? data.dependencies.value
          : this.dependencies,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('runId: $runId, ')
          ..write('status: $status, ')
          ..write('priority: $priority, ')
          ..write('createdAt: $createdAt, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('maxRetries: $maxRetries, ')
          ..write('error: $error, ')
          ..write('result: $result, ')
          ..write('bizId: $bizId, ')
          ..write('dependencies: $dependencies')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      type,
      payload,
      runId,
      status,
      priority,
      createdAt,
      scheduledAt,
      completedAt,
      updatedAt,
      retryCount,
      maxRetries,
      error,
      result,
      bizId,
      dependencies);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task &&
          other.id == this.id &&
          other.type == this.type &&
          other.payload == this.payload &&
          other.runId == this.runId &&
          other.status == this.status &&
          other.priority == this.priority &&
          other.createdAt == this.createdAt &&
          other.scheduledAt == this.scheduledAt &&
          other.completedAt == this.completedAt &&
          other.updatedAt == this.updatedAt &&
          other.retryCount == this.retryCount &&
          other.maxRetries == this.maxRetries &&
          other.error == this.error &&
          other.result == this.result &&
          other.bizId == this.bizId &&
          other.dependencies == this.dependencies);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<String> id;
  final Value<String> type;
  final Value<String?> payload;
  final Value<String?> runId;
  final Value<String> status;
  final Value<int> priority;
  final Value<int?> createdAt;
  final Value<int?> scheduledAt;
  final Value<int?> completedAt;
  final Value<int?> updatedAt;
  final Value<int> retryCount;
  final Value<int> maxRetries;
  final Value<String?> error;
  final Value<String?> result;
  final Value<String?> bizId;
  final Value<String?> dependencies;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.payload = const Value.absent(),
    this.runId = const Value.absent(),
    this.status = const Value.absent(),
    this.priority = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.maxRetries = const Value.absent(),
    this.error = const Value.absent(),
    this.result = const Value.absent(),
    this.bizId = const Value.absent(),
    this.dependencies = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String type,
    this.payload = const Value.absent(),
    this.runId = const Value.absent(),
    required String status,
    this.priority = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.maxRetries = const Value.absent(),
    this.error = const Value.absent(),
    this.result = const Value.absent(),
    this.bizId = const Value.absent(),
    this.dependencies = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        type = Value(type),
        status = Value(status);
  static Insertable<Task> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? payload,
    Expression<String>? runId,
    Expression<String>? status,
    Expression<int>? priority,
    Expression<int>? createdAt,
    Expression<int>? scheduledAt,
    Expression<int>? completedAt,
    Expression<int>? updatedAt,
    Expression<int>? retryCount,
    Expression<int>? maxRetries,
    Expression<String>? error,
    Expression<String>? result,
    Expression<String>? bizId,
    Expression<String>? dependencies,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (payload != null) 'payload': payload,
      if (runId != null) 'run_id': runId,
      if (status != null) 'status': status,
      if (priority != null) 'priority': priority,
      if (createdAt != null) 'created_at': createdAt,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (retryCount != null) 'retry_count': retryCount,
      if (maxRetries != null) 'max_retries': maxRetries,
      if (error != null) 'error': error,
      if (result != null) 'result': result,
      if (bizId != null) 'biz_id': bizId,
      if (dependencies != null) 'dependencies': dependencies,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith(
      {Value<String>? id,
      Value<String>? type,
      Value<String?>? payload,
      Value<String?>? runId,
      Value<String>? status,
      Value<int>? priority,
      Value<int?>? createdAt,
      Value<int?>? scheduledAt,
      Value<int?>? completedAt,
      Value<int?>? updatedAt,
      Value<int>? retryCount,
      Value<int>? maxRetries,
      Value<String?>? error,
      Value<String?>? result,
      Value<String?>? bizId,
      Value<String?>? dependencies,
      Value<int>? rowid}) {
    return TasksCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      runId: runId ?? this.runId,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      retryCount: retryCount ?? this.retryCount,
      maxRetries: maxRetries ?? this.maxRetries,
      error: error ?? this.error,
      result: result ?? this.result,
      bizId: bizId ?? this.bizId,
      dependencies: dependencies ?? this.dependencies,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<int>(scheduledAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (maxRetries.present) {
      map['max_retries'] = Variable<int>(maxRetries.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (bizId.present) {
      map['biz_id'] = Variable<String>(bizId.value);
    }
    if (dependencies.present) {
      map['dependencies'] = Variable<String>(dependencies.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('runId: $runId, ')
          ..write('status: $status, ')
          ..write('priority: $priority, ')
          ..write('createdAt: $createdAt, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('maxRetries: $maxRetries, ')
          ..write('error: $error, ')
          ..write('result: $result, ')
          ..write('bizId: $bizId, ')
          ..write('dependencies: $dependencies, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KvStoreTable extends KvStore with TableInfo<$KvStoreTable, KvStoreData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KvStoreTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bucketMeta = const VerificationMeta('bucket');
  @override
  late final GeneratedColumn<String> bucket = GeneratedColumn<String>(
      'bucket', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [key, value, bucket, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kv_store';
  @override
  VerificationContext validateIntegrity(Insertable<KvStoreData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    }
    if (data.containsKey('bucket')) {
      context.handle(_bucketMeta,
          bucket.isAcceptableOrUnknown(data['bucket']!, _bucketMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KvStoreData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KvStoreData(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value']),
      bucket: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bucket']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $KvStoreTable createAlias(String alias) {
    return $KvStoreTable(attachedDatabase, alias);
  }
}

class KvStoreData extends DataClass implements Insertable<KvStoreData> {
  final String key;
  final String? value;
  final String? bucket;
  final int? updatedAt;
  const KvStoreData(
      {required this.key, this.value, this.bucket, this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    if (!nullToAbsent || bucket != null) {
      map['bucket'] = Variable<String>(bucket);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(updatedAt);
    }
    return map;
  }

  KvStoreCompanion toCompanion(bool nullToAbsent) {
    return KvStoreCompanion(
      key: Value(key),
      value:
          value == null && nullToAbsent ? const Value.absent() : Value(value),
      bucket:
          bucket == null && nullToAbsent ? const Value.absent() : Value(bucket),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory KvStoreData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KvStoreData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String?>(json['value']),
      bucket: serializer.fromJson<String?>(json['bucket']),
      updatedAt: serializer.fromJson<int?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String?>(value),
      'bucket': serializer.toJson<String?>(bucket),
      'updatedAt': serializer.toJson<int?>(updatedAt),
    };
  }

  KvStoreData copyWith(
          {String? key,
          Value<String?> value = const Value.absent(),
          Value<String?> bucket = const Value.absent(),
          Value<int?> updatedAt = const Value.absent()}) =>
      KvStoreData(
        key: key ?? this.key,
        value: value.present ? value.value : this.value,
        bucket: bucket.present ? bucket.value : this.bucket,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  KvStoreData copyWithCompanion(KvStoreCompanion data) {
    return KvStoreData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      bucket: data.bucket.present ? data.bucket.value : this.bucket,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KvStoreData(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('bucket: $bucket, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, bucket, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KvStoreData &&
          other.key == this.key &&
          other.value == this.value &&
          other.bucket == this.bucket &&
          other.updatedAt == this.updatedAt);
}

class KvStoreCompanion extends UpdateCompanion<KvStoreData> {
  final Value<String> key;
  final Value<String?> value;
  final Value<String?> bucket;
  final Value<int?> updatedAt;
  final Value<int> rowid;
  const KvStoreCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.bucket = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KvStoreCompanion.insert({
    required String key,
    this.value = const Value.absent(),
    this.bucket = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<KvStoreData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<String>? bucket,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (bucket != null) 'bucket': bucket,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KvStoreCompanion copyWith(
      {Value<String>? key,
      Value<String?>? value,
      Value<String?>? bucket,
      Value<int?>? updatedAt,
      Value<int>? rowid}) {
    return KvStoreCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      bucket: bucket ?? this.bucket,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (bucket.present) {
      map['bucket'] = Variable<String>(bucket.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KvStoreCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('bucket: $bucket, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AgentActivityMessagesTable extends AgentActivityMessages
    with TableInfo<$AgentActivityMessagesTable, AgentActivityMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AgentActivityMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
      'icon', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _agentNameMeta =
      const VerificationMeta('agentName');
  @override
  late final GeneratedColumn<String> agentName = GeneratedColumn<String>(
      'agent_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Unknown'));
  static const VerificationMeta _agentIdMeta =
      const VerificationMeta('agentId');
  @override
  late final GeneratedColumn<String> agentId = GeneratedColumn<String>(
      'agent_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sceneMeta = const VerificationMeta('scene');
  @override
  late final GeneratedColumn<String> scene = GeneratedColumn<String>(
      'scene', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sceneIdMeta =
      const VerificationMeta('sceneId');
  @override
  late final GeneratedColumn<String> sceneId = GeneratedColumn<String>(
      'scene_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        type,
        title,
        content,
        icon,
        agentName,
        agentId,
        scene,
        sceneId,
        userId,
        timestamp
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'agent_activity_messages';
  @override
  VerificationContext validateIntegrity(
      Insertable<AgentActivityMessage> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    }
    if (data.containsKey('icon')) {
      context.handle(
          _iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    }
    if (data.containsKey('agent_name')) {
      context.handle(_agentNameMeta,
          agentName.isAcceptableOrUnknown(data['agent_name']!, _agentNameMeta));
    }
    if (data.containsKey('agent_id')) {
      context.handle(_agentIdMeta,
          agentId.isAcceptableOrUnknown(data['agent_id']!, _agentIdMeta));
    }
    if (data.containsKey('scene')) {
      context.handle(
          _sceneMeta, scene.isAcceptableOrUnknown(data['scene']!, _sceneMeta));
    }
    if (data.containsKey('scene_id')) {
      context.handle(_sceneIdMeta,
          sceneId.isAcceptableOrUnknown(data['scene_id']!, _sceneIdMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AgentActivityMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AgentActivityMessage(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content']),
      icon: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon']),
      agentName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}agent_name'])!,
      agentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}agent_id']),
      scene: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scene']),
      sceneId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scene_id']),
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id']),
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
    );
  }

  @override
  $AgentActivityMessagesTable createAlias(String alias) {
    return $AgentActivityMessagesTable(attachedDatabase, alias);
  }
}

class AgentActivityMessage extends DataClass
    implements Insertable<AgentActivityMessage> {
  final int id;
  final String type;
  final String title;
  final String? content;
  final String? icon;
  final String agentName;
  final String? agentId;
  final String? scene;
  final String? sceneId;
  final String? userId;
  final DateTime timestamp;
  const AgentActivityMessage(
      {required this.id,
      required this.type,
      required this.title,
      this.content,
      this.icon,
      required this.agentName,
      this.agentId,
      this.scene,
      this.sceneId,
      this.userId,
      required this.timestamp});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || content != null) {
      map['content'] = Variable<String>(content);
    }
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['agent_name'] = Variable<String>(agentName);
    if (!nullToAbsent || agentId != null) {
      map['agent_id'] = Variable<String>(agentId);
    }
    if (!nullToAbsent || scene != null) {
      map['scene'] = Variable<String>(scene);
    }
    if (!nullToAbsent || sceneId != null) {
      map['scene_id'] = Variable<String>(sceneId);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['timestamp'] = Variable<DateTime>(timestamp);
    return map;
  }

  AgentActivityMessagesCompanion toCompanion(bool nullToAbsent) {
    return AgentActivityMessagesCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      content: content == null && nullToAbsent
          ? const Value.absent()
          : Value(content),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      agentName: Value(agentName),
      agentId: agentId == null && nullToAbsent
          ? const Value.absent()
          : Value(agentId),
      scene:
          scene == null && nullToAbsent ? const Value.absent() : Value(scene),
      sceneId: sceneId == null && nullToAbsent
          ? const Value.absent()
          : Value(sceneId),
      userId:
          userId == null && nullToAbsent ? const Value.absent() : Value(userId),
      timestamp: Value(timestamp),
    );
  }

  factory AgentActivityMessage.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AgentActivityMessage(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String?>(json['content']),
      icon: serializer.fromJson<String?>(json['icon']),
      agentName: serializer.fromJson<String>(json['agentName']),
      agentId: serializer.fromJson<String?>(json['agentId']),
      scene: serializer.fromJson<String?>(json['scene']),
      sceneId: serializer.fromJson<String?>(json['sceneId']),
      userId: serializer.fromJson<String?>(json['userId']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String?>(content),
      'icon': serializer.toJson<String?>(icon),
      'agentName': serializer.toJson<String>(agentName),
      'agentId': serializer.toJson<String?>(agentId),
      'scene': serializer.toJson<String?>(scene),
      'sceneId': serializer.toJson<String?>(sceneId),
      'userId': serializer.toJson<String?>(userId),
      'timestamp': serializer.toJson<DateTime>(timestamp),
    };
  }

  AgentActivityMessage copyWith(
          {int? id,
          String? type,
          String? title,
          Value<String?> content = const Value.absent(),
          Value<String?> icon = const Value.absent(),
          String? agentName,
          Value<String?> agentId = const Value.absent(),
          Value<String?> scene = const Value.absent(),
          Value<String?> sceneId = const Value.absent(),
          Value<String?> userId = const Value.absent(),
          DateTime? timestamp}) =>
      AgentActivityMessage(
        id: id ?? this.id,
        type: type ?? this.type,
        title: title ?? this.title,
        content: content.present ? content.value : this.content,
        icon: icon.present ? icon.value : this.icon,
        agentName: agentName ?? this.agentName,
        agentId: agentId.present ? agentId.value : this.agentId,
        scene: scene.present ? scene.value : this.scene,
        sceneId: sceneId.present ? sceneId.value : this.sceneId,
        userId: userId.present ? userId.value : this.userId,
        timestamp: timestamp ?? this.timestamp,
      );
  AgentActivityMessage copyWithCompanion(AgentActivityMessagesCompanion data) {
    return AgentActivityMessage(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      icon: data.icon.present ? data.icon.value : this.icon,
      agentName: data.agentName.present ? data.agentName.value : this.agentName,
      agentId: data.agentId.present ? data.agentId.value : this.agentId,
      scene: data.scene.present ? data.scene.value : this.scene,
      sceneId: data.sceneId.present ? data.sceneId.value : this.sceneId,
      userId: data.userId.present ? data.userId.value : this.userId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AgentActivityMessage(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('icon: $icon, ')
          ..write('agentName: $agentName, ')
          ..write('agentId: $agentId, ')
          ..write('scene: $scene, ')
          ..write('sceneId: $sceneId, ')
          ..write('userId: $userId, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, title, content, icon, agentName,
      agentId, scene, sceneId, userId, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AgentActivityMessage &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.content == this.content &&
          other.icon == this.icon &&
          other.agentName == this.agentName &&
          other.agentId == this.agentId &&
          other.scene == this.scene &&
          other.sceneId == this.sceneId &&
          other.userId == this.userId &&
          other.timestamp == this.timestamp);
}

class AgentActivityMessagesCompanion
    extends UpdateCompanion<AgentActivityMessage> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> title;
  final Value<String?> content;
  final Value<String?> icon;
  final Value<String> agentName;
  final Value<String?> agentId;
  final Value<String?> scene;
  final Value<String?> sceneId;
  final Value<String?> userId;
  final Value<DateTime> timestamp;
  const AgentActivityMessagesCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.icon = const Value.absent(),
    this.agentName = const Value.absent(),
    this.agentId = const Value.absent(),
    this.scene = const Value.absent(),
    this.sceneId = const Value.absent(),
    this.userId = const Value.absent(),
    this.timestamp = const Value.absent(),
  });
  AgentActivityMessagesCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String title,
    this.content = const Value.absent(),
    this.icon = const Value.absent(),
    this.agentName = const Value.absent(),
    this.agentId = const Value.absent(),
    this.scene = const Value.absent(),
    this.sceneId = const Value.absent(),
    this.userId = const Value.absent(),
    required DateTime timestamp,
  })  : type = Value(type),
        title = Value(title),
        timestamp = Value(timestamp);
  static Insertable<AgentActivityMessage> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? icon,
    Expression<String>? agentName,
    Expression<String>? agentId,
    Expression<String>? scene,
    Expression<String>? sceneId,
    Expression<String>? userId,
    Expression<DateTime>? timestamp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (icon != null) 'icon': icon,
      if (agentName != null) 'agent_name': agentName,
      if (agentId != null) 'agent_id': agentId,
      if (scene != null) 'scene': scene,
      if (sceneId != null) 'scene_id': sceneId,
      if (userId != null) 'user_id': userId,
      if (timestamp != null) 'timestamp': timestamp,
    });
  }

  AgentActivityMessagesCompanion copyWith(
      {Value<int>? id,
      Value<String>? type,
      Value<String>? title,
      Value<String?>? content,
      Value<String?>? icon,
      Value<String>? agentName,
      Value<String?>? agentId,
      Value<String?>? scene,
      Value<String?>? sceneId,
      Value<String?>? userId,
      Value<DateTime>? timestamp}) {
    return AgentActivityMessagesCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      icon: icon ?? this.icon,
      agentName: agentName ?? this.agentName,
      agentId: agentId ?? this.agentId,
      scene: scene ?? this.scene,
      sceneId: sceneId ?? this.sceneId,
      userId: userId ?? this.userId,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (agentName.present) {
      map['agent_name'] = Variable<String>(agentName.value);
    }
    if (agentId.present) {
      map['agent_id'] = Variable<String>(agentId.value);
    }
    if (scene.present) {
      map['scene'] = Variable<String>(scene.value);
    }
    if (sceneId.present) {
      map['scene_id'] = Variable<String>(sceneId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AgentActivityMessagesCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('icon: $icon, ')
          ..write('agentName: $agentName, ')
          ..write('agentId: $agentId, ')
          ..write('scene: $scene, ')
          ..write('sceneId: $sceneId, ')
          ..write('userId: $userId, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }
}

class $CardCacheTable extends CardCache
    with TableInfo<$CardCacheTable, CardCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _factIdMeta = const VerificationMeta('factId');
  @override
  late final GeneratedColumn<String> factId = GeneratedColumn<String>(
      'fact_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cardPathMeta =
      const VerificationMeta('cardPath');
  @override
  late final GeneratedColumn<String> cardPath = GeneratedColumn<String>(
      'card_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<int> timestamp = GeneratedColumn<int>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
      'tags', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [factId, cardPath, timestamp, tags];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_cache';
  @override
  VerificationContext validateIntegrity(Insertable<CardCacheData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('fact_id')) {
      context.handle(_factIdMeta,
          factId.isAcceptableOrUnknown(data['fact_id']!, _factIdMeta));
    } else if (isInserting) {
      context.missing(_factIdMeta);
    }
    if (data.containsKey('card_path')) {
      context.handle(_cardPathMeta,
          cardPath.isAcceptableOrUnknown(data['card_path']!, _cardPathMeta));
    } else if (isInserting) {
      context.missing(_cardPathMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('tags')) {
      context.handle(
          _tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));
    } else if (isInserting) {
      context.missing(_tagsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {factId};
  @override
  CardCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardCacheData(
      factId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fact_id'])!,
      cardPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_path'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}timestamp'])!,
      tags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags'])!,
    );
  }

  @override
  $CardCacheTable createAlias(String alias) {
    return $CardCacheTable(attachedDatabase, alias);
  }
}

class CardCacheData extends DataClass implements Insertable<CardCacheData> {
  final String factId;
  final String cardPath;
  final int timestamp;
  final String tags;
  const CardCacheData(
      {required this.factId,
      required this.cardPath,
      required this.timestamp,
      required this.tags});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['fact_id'] = Variable<String>(factId);
    map['card_path'] = Variable<String>(cardPath);
    map['timestamp'] = Variable<int>(timestamp);
    map['tags'] = Variable<String>(tags);
    return map;
  }

  CardCacheCompanion toCompanion(bool nullToAbsent) {
    return CardCacheCompanion(
      factId: Value(factId),
      cardPath: Value(cardPath),
      timestamp: Value(timestamp),
      tags: Value(tags),
    );
  }

  factory CardCacheData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardCacheData(
      factId: serializer.fromJson<String>(json['factId']),
      cardPath: serializer.fromJson<String>(json['cardPath']),
      timestamp: serializer.fromJson<int>(json['timestamp']),
      tags: serializer.fromJson<String>(json['tags']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'factId': serializer.toJson<String>(factId),
      'cardPath': serializer.toJson<String>(cardPath),
      'timestamp': serializer.toJson<int>(timestamp),
      'tags': serializer.toJson<String>(tags),
    };
  }

  CardCacheData copyWith(
          {String? factId, String? cardPath, int? timestamp, String? tags}) =>
      CardCacheData(
        factId: factId ?? this.factId,
        cardPath: cardPath ?? this.cardPath,
        timestamp: timestamp ?? this.timestamp,
        tags: tags ?? this.tags,
      );
  CardCacheData copyWithCompanion(CardCacheCompanion data) {
    return CardCacheData(
      factId: data.factId.present ? data.factId.value : this.factId,
      cardPath: data.cardPath.present ? data.cardPath.value : this.cardPath,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      tags: data.tags.present ? data.tags.value : this.tags,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardCacheData(')
          ..write('factId: $factId, ')
          ..write('cardPath: $cardPath, ')
          ..write('timestamp: $timestamp, ')
          ..write('tags: $tags')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(factId, cardPath, timestamp, tags);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardCacheData &&
          other.factId == this.factId &&
          other.cardPath == this.cardPath &&
          other.timestamp == this.timestamp &&
          other.tags == this.tags);
}

class CardCacheCompanion extends UpdateCompanion<CardCacheData> {
  final Value<String> factId;
  final Value<String> cardPath;
  final Value<int> timestamp;
  final Value<String> tags;
  final Value<int> rowid;
  const CardCacheCompanion({
    this.factId = const Value.absent(),
    this.cardPath = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.tags = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardCacheCompanion.insert({
    required String factId,
    required String cardPath,
    required int timestamp,
    required String tags,
    this.rowid = const Value.absent(),
  })  : factId = Value(factId),
        cardPath = Value(cardPath),
        timestamp = Value(timestamp),
        tags = Value(tags);
  static Insertable<CardCacheData> custom({
    Expression<String>? factId,
    Expression<String>? cardPath,
    Expression<int>? timestamp,
    Expression<String>? tags,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (factId != null) 'fact_id': factId,
      if (cardPath != null) 'card_path': cardPath,
      if (timestamp != null) 'timestamp': timestamp,
      if (tags != null) 'tags': tags,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardCacheCompanion copyWith(
      {Value<String>? factId,
      Value<String>? cardPath,
      Value<int>? timestamp,
      Value<String>? tags,
      Value<int>? rowid}) {
    return CardCacheCompanion(
      factId: factId ?? this.factId,
      cardPath: cardPath ?? this.cardPath,
      timestamp: timestamp ?? this.timestamp,
      tags: tags ?? this.tags,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (factId.present) {
      map['fact_id'] = Variable<String>(factId.value);
    }
    if (cardPath.present) {
      map['card_path'] = Variable<String>(cardPath.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<int>(timestamp.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardCacheCompanion(')
          ..write('factId: $factId, ')
          ..write('cardPath: $cardPath, ')
          ..write('timestamp: $timestamp, ')
          ..write('tags: $tags, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SystemActionsTable extends SystemActions
    with TableInfo<$SystemActionsTable, SystemAction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SystemActionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionTypeMeta =
      const VerificationMeta('actionType');
  @override
  late final GeneratedColumn<String> actionType = GeneratedColumn<String>(
      'action_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionDataMeta =
      const VerificationMeta('actionData');
  @override
  late final GeneratedColumn<String> actionData = GeneratedColumn<String>(
      'action_data', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _factIdMeta = const VerificationMeta('factId');
  @override
  late final GeneratedColumn<String> factId = GeneratedColumn<String>(
      'fact_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, actionType, actionData, status, factId, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'system_actions';
  @override
  VerificationContext validateIntegrity(Insertable<SystemAction> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('action_type')) {
      context.handle(
          _actionTypeMeta,
          actionType.isAcceptableOrUnknown(
              data['action_type']!, _actionTypeMeta));
    } else if (isInserting) {
      context.missing(_actionTypeMeta);
    }
    if (data.containsKey('action_data')) {
      context.handle(
          _actionDataMeta,
          actionData.isAcceptableOrUnknown(
              data['action_data']!, _actionDataMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('fact_id')) {
      context.handle(_factIdMeta,
          factId.isAcceptableOrUnknown(data['fact_id']!, _factIdMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SystemAction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SystemAction(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      actionType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action_type'])!,
      actionData: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action_data']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      factId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fact_id']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $SystemActionsTable createAlias(String alias) {
    return $SystemActionsTable(attachedDatabase, alias);
  }
}

class SystemAction extends DataClass implements Insertable<SystemAction> {
  final String id;
  final String actionType;
  final String? actionData;
  final String status;
  final String? factId;
  final int? createdAt;
  final int? updatedAt;
  const SystemAction(
      {required this.id,
      required this.actionType,
      this.actionData,
      required this.status,
      this.factId,
      this.createdAt,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['action_type'] = Variable<String>(actionType);
    if (!nullToAbsent || actionData != null) {
      map['action_data'] = Variable<String>(actionData);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || factId != null) {
      map['fact_id'] = Variable<String>(factId);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<int>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(updatedAt);
    }
    return map;
  }

  SystemActionsCompanion toCompanion(bool nullToAbsent) {
    return SystemActionsCompanion(
      id: Value(id),
      actionType: Value(actionType),
      actionData: actionData == null && nullToAbsent
          ? const Value.absent()
          : Value(actionData),
      status: Value(status),
      factId:
          factId == null && nullToAbsent ? const Value.absent() : Value(factId),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory SystemAction.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SystemAction(
      id: serializer.fromJson<String>(json['id']),
      actionType: serializer.fromJson<String>(json['actionType']),
      actionData: serializer.fromJson<String?>(json['actionData']),
      status: serializer.fromJson<String>(json['status']),
      factId: serializer.fromJson<String?>(json['factId']),
      createdAt: serializer.fromJson<int?>(json['createdAt']),
      updatedAt: serializer.fromJson<int?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'actionType': serializer.toJson<String>(actionType),
      'actionData': serializer.toJson<String?>(actionData),
      'status': serializer.toJson<String>(status),
      'factId': serializer.toJson<String?>(factId),
      'createdAt': serializer.toJson<int?>(createdAt),
      'updatedAt': serializer.toJson<int?>(updatedAt),
    };
  }

  SystemAction copyWith(
          {String? id,
          String? actionType,
          Value<String?> actionData = const Value.absent(),
          String? status,
          Value<String?> factId = const Value.absent(),
          Value<int?> createdAt = const Value.absent(),
          Value<int?> updatedAt = const Value.absent()}) =>
      SystemAction(
        id: id ?? this.id,
        actionType: actionType ?? this.actionType,
        actionData: actionData.present ? actionData.value : this.actionData,
        status: status ?? this.status,
        factId: factId.present ? factId.value : this.factId,
        createdAt: createdAt.present ? createdAt.value : this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  SystemAction copyWithCompanion(SystemActionsCompanion data) {
    return SystemAction(
      id: data.id.present ? data.id.value : this.id,
      actionType:
          data.actionType.present ? data.actionType.value : this.actionType,
      actionData:
          data.actionData.present ? data.actionData.value : this.actionData,
      status: data.status.present ? data.status.value : this.status,
      factId: data.factId.present ? data.factId.value : this.factId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SystemAction(')
          ..write('id: $id, ')
          ..write('actionType: $actionType, ')
          ..write('actionData: $actionData, ')
          ..write('status: $status, ')
          ..write('factId: $factId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, actionType, actionData, status, factId, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SystemAction &&
          other.id == this.id &&
          other.actionType == this.actionType &&
          other.actionData == this.actionData &&
          other.status == this.status &&
          other.factId == this.factId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SystemActionsCompanion extends UpdateCompanion<SystemAction> {
  final Value<String> id;
  final Value<String> actionType;
  final Value<String?> actionData;
  final Value<String> status;
  final Value<String?> factId;
  final Value<int?> createdAt;
  final Value<int?> updatedAt;
  final Value<int> rowid;
  const SystemActionsCompanion({
    this.id = const Value.absent(),
    this.actionType = const Value.absent(),
    this.actionData = const Value.absent(),
    this.status = const Value.absent(),
    this.factId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SystemActionsCompanion.insert({
    required String id,
    required String actionType,
    this.actionData = const Value.absent(),
    required String status,
    this.factId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        actionType = Value(actionType),
        status = Value(status);
  static Insertable<SystemAction> custom({
    Expression<String>? id,
    Expression<String>? actionType,
    Expression<String>? actionData,
    Expression<String>? status,
    Expression<String>? factId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (actionType != null) 'action_type': actionType,
      if (actionData != null) 'action_data': actionData,
      if (status != null) 'status': status,
      if (factId != null) 'fact_id': factId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SystemActionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? actionType,
      Value<String?>? actionData,
      Value<String>? status,
      Value<String?>? factId,
      Value<int?>? createdAt,
      Value<int?>? updatedAt,
      Value<int>? rowid}) {
    return SystemActionsCompanion(
      id: id ?? this.id,
      actionType: actionType ?? this.actionType,
      actionData: actionData ?? this.actionData,
      status: status ?? this.status,
      factId: factId ?? this.factId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (actionType.present) {
      map['action_type'] = Variable<String>(actionType.value);
    }
    if (actionData.present) {
      map['action_data'] = Variable<String>(actionData.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (factId.present) {
      map['fact_id'] = Variable<String>(factId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SystemActionsCompanion(')
          ..write('id: $id, ')
          ..write('actionType: $actionType, ')
          ..write('actionData: $actionData, ')
          ..write('status: $status, ')
          ..write('factId: $factId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClarificationRequestsTable extends ClarificationRequests
    with TableInfo<$ClarificationRequestsTable, ClarificationRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClarificationRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _questionMeta =
      const VerificationMeta('question');
  @override
  late final GeneratedColumn<String> question = GeneratedColumn<String>(
      'question', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _responseTypeMeta =
      const VerificationMeta('responseType');
  @override
  late final GeneratedColumn<String> responseType = GeneratedColumn<String>(
      'response_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _optionsMeta =
      const VerificationMeta('options');
  @override
  late final GeneratedColumn<String> options = GeneratedColumn<String>(
      'options', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _answerDataMeta =
      const VerificationMeta('answerData');
  @override
  late final GeneratedColumn<String> answerData = GeneratedColumn<String>(
      'answer_data', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _entityLabelMeta =
      const VerificationMeta('entityLabel');
  @override
  late final GeneratedColumn<String> entityLabel = GeneratedColumn<String>(
      'entity_label', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _evidenceFactIdsMeta =
      const VerificationMeta('evidenceFactIds');
  @override
  late final GeneratedColumn<String> evidenceFactIds = GeneratedColumn<String>(
      'evidence_fact_ids', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
      'reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _impactMeta = const VerificationMeta('impact');
  @override
  late final GeneratedColumn<String> impact = GeneratedColumn<String>(
      'impact', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _confidenceMeta =
      const VerificationMeta('confidence');
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
      'confidence', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _proposedMemoryMeta =
      const VerificationMeta('proposedMemory');
  @override
  late final GeneratedColumn<String> proposedMemory = GeneratedColumn<String>(
      'proposed_memory', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _resolutionTargetMeta =
      const VerificationMeta('resolutionTarget');
  @override
  late final GeneratedColumn<String> resolutionTarget = GeneratedColumn<String>(
      'resolution_target', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceAgentMeta =
      const VerificationMeta('sourceAgent');
  @override
  late final GeneratedColumn<String> sourceAgent = GeneratedColumn<String>(
      'source_agent', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dedupeKeyMeta =
      const VerificationMeta('dedupeKey');
  @override
  late final GeneratedColumn<String> dedupeKey = GeneratedColumn<String>(
      'dedupe_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _factIdMeta = const VerificationMeta('factId');
  @override
  late final GeneratedColumn<String> factId = GeneratedColumn<String>(
      'fact_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
      'error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _answeredAtMeta =
      const VerificationMeta('answeredAt');
  @override
  late final GeneratedColumn<int> answeredAt = GeneratedColumn<int>(
      'answered_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _expiresAtMeta =
      const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
      'expires_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        question,
        responseType,
        options,
        status,
        answerData,
        entityType,
        entityLabel,
        evidenceFactIds,
        reason,
        impact,
        confidence,
        proposedMemory,
        resolutionTarget,
        sourceAgent,
        dedupeKey,
        factId,
        error,
        createdAt,
        updatedAt,
        answeredAt,
        expiresAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clarification_requests';
  @override
  VerificationContext validateIntegrity(
      Insertable<ClarificationRequest> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('question')) {
      context.handle(_questionMeta,
          question.isAcceptableOrUnknown(data['question']!, _questionMeta));
    } else if (isInserting) {
      context.missing(_questionMeta);
    }
    if (data.containsKey('response_type')) {
      context.handle(
          _responseTypeMeta,
          responseType.isAcceptableOrUnknown(
              data['response_type']!, _responseTypeMeta));
    } else if (isInserting) {
      context.missing(_responseTypeMeta);
    }
    if (data.containsKey('options')) {
      context.handle(_optionsMeta,
          options.isAcceptableOrUnknown(data['options']!, _optionsMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('answer_data')) {
      context.handle(
          _answerDataMeta,
          answerData.isAcceptableOrUnknown(
              data['answer_data']!, _answerDataMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    }
    if (data.containsKey('entity_label')) {
      context.handle(
          _entityLabelMeta,
          entityLabel.isAcceptableOrUnknown(
              data['entity_label']!, _entityLabelMeta));
    }
    if (data.containsKey('evidence_fact_ids')) {
      context.handle(
          _evidenceFactIdsMeta,
          evidenceFactIds.isAcceptableOrUnknown(
              data['evidence_fact_ids']!, _evidenceFactIdsMeta));
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta,
          reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    }
    if (data.containsKey('impact')) {
      context.handle(_impactMeta,
          impact.isAcceptableOrUnknown(data['impact']!, _impactMeta));
    }
    if (data.containsKey('confidence')) {
      context.handle(
          _confidenceMeta,
          confidence.isAcceptableOrUnknown(
              data['confidence']!, _confidenceMeta));
    }
    if (data.containsKey('proposed_memory')) {
      context.handle(
          _proposedMemoryMeta,
          proposedMemory.isAcceptableOrUnknown(
              data['proposed_memory']!, _proposedMemoryMeta));
    }
    if (data.containsKey('resolution_target')) {
      context.handle(
          _resolutionTargetMeta,
          resolutionTarget.isAcceptableOrUnknown(
              data['resolution_target']!, _resolutionTargetMeta));
    }
    if (data.containsKey('source_agent')) {
      context.handle(
          _sourceAgentMeta,
          sourceAgent.isAcceptableOrUnknown(
              data['source_agent']!, _sourceAgentMeta));
    }
    if (data.containsKey('dedupe_key')) {
      context.handle(_dedupeKeyMeta,
          dedupeKey.isAcceptableOrUnknown(data['dedupe_key']!, _dedupeKeyMeta));
    }
    if (data.containsKey('fact_id')) {
      context.handle(_factIdMeta,
          factId.isAcceptableOrUnknown(data['fact_id']!, _factIdMeta));
    }
    if (data.containsKey('error')) {
      context.handle(
          _errorMeta, error.isAcceptableOrUnknown(data['error']!, _errorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('answered_at')) {
      context.handle(
          _answeredAtMeta,
          answeredAt.isAcceptableOrUnknown(
              data['answered_at']!, _answeredAtMeta));
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta,
          expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClarificationRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClarificationRequest(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      question: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}question'])!,
      responseType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}response_type'])!,
      options: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}options']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      answerData: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}answer_data']),
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type']),
      entityLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_label']),
      evidenceFactIds: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}evidence_fact_ids']),
      reason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason']),
      impact: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}impact']),
      confidence: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}confidence']),
      proposedMemory: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}proposed_memory']),
      resolutionTarget: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}resolution_target']),
      sourceAgent: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_agent']),
      dedupeKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dedupe_key']),
      factId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fact_id']),
      error: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at']),
      answeredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}answered_at']),
      expiresAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}expires_at']),
    );
  }

  @override
  $ClarificationRequestsTable createAlias(String alias) {
    return $ClarificationRequestsTable(attachedDatabase, alias);
  }
}

class ClarificationRequest extends DataClass
    implements Insertable<ClarificationRequest> {
  final String id;
  final String question;
  final String responseType;
  final String? options;
  final String status;
  final String? answerData;
  final String? entityType;
  final String? entityLabel;
  final String? evidenceFactIds;
  final String? reason;
  final String? impact;
  final double? confidence;
  final String? proposedMemory;
  final String? resolutionTarget;
  final String? sourceAgent;
  final String? dedupeKey;
  final String? factId;
  final String? error;
  final int? createdAt;
  final int? updatedAt;
  final int? answeredAt;
  final int? expiresAt;
  const ClarificationRequest(
      {required this.id,
      required this.question,
      required this.responseType,
      this.options,
      required this.status,
      this.answerData,
      this.entityType,
      this.entityLabel,
      this.evidenceFactIds,
      this.reason,
      this.impact,
      this.confidence,
      this.proposedMemory,
      this.resolutionTarget,
      this.sourceAgent,
      this.dedupeKey,
      this.factId,
      this.error,
      this.createdAt,
      this.updatedAt,
      this.answeredAt,
      this.expiresAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['question'] = Variable<String>(question);
    map['response_type'] = Variable<String>(responseType);
    if (!nullToAbsent || options != null) {
      map['options'] = Variable<String>(options);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || answerData != null) {
      map['answer_data'] = Variable<String>(answerData);
    }
    if (!nullToAbsent || entityType != null) {
      map['entity_type'] = Variable<String>(entityType);
    }
    if (!nullToAbsent || entityLabel != null) {
      map['entity_label'] = Variable<String>(entityLabel);
    }
    if (!nullToAbsent || evidenceFactIds != null) {
      map['evidence_fact_ids'] = Variable<String>(evidenceFactIds);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || impact != null) {
      map['impact'] = Variable<String>(impact);
    }
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<double>(confidence);
    }
    if (!nullToAbsent || proposedMemory != null) {
      map['proposed_memory'] = Variable<String>(proposedMemory);
    }
    if (!nullToAbsent || resolutionTarget != null) {
      map['resolution_target'] = Variable<String>(resolutionTarget);
    }
    if (!nullToAbsent || sourceAgent != null) {
      map['source_agent'] = Variable<String>(sourceAgent);
    }
    if (!nullToAbsent || dedupeKey != null) {
      map['dedupe_key'] = Variable<String>(dedupeKey);
    }
    if (!nullToAbsent || factId != null) {
      map['fact_id'] = Variable<String>(factId);
    }
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<int>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(updatedAt);
    }
    if (!nullToAbsent || answeredAt != null) {
      map['answered_at'] = Variable<int>(answeredAt);
    }
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<int>(expiresAt);
    }
    return map;
  }

  ClarificationRequestsCompanion toCompanion(bool nullToAbsent) {
    return ClarificationRequestsCompanion(
      id: Value(id),
      question: Value(question),
      responseType: Value(responseType),
      options: options == null && nullToAbsent
          ? const Value.absent()
          : Value(options),
      status: Value(status),
      answerData: answerData == null && nullToAbsent
          ? const Value.absent()
          : Value(answerData),
      entityType: entityType == null && nullToAbsent
          ? const Value.absent()
          : Value(entityType),
      entityLabel: entityLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(entityLabel),
      evidenceFactIds: evidenceFactIds == null && nullToAbsent
          ? const Value.absent()
          : Value(evidenceFactIds),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
      impact:
          impact == null && nullToAbsent ? const Value.absent() : Value(impact),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      proposedMemory: proposedMemory == null && nullToAbsent
          ? const Value.absent()
          : Value(proposedMemory),
      resolutionTarget: resolutionTarget == null && nullToAbsent
          ? const Value.absent()
          : Value(resolutionTarget),
      sourceAgent: sourceAgent == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceAgent),
      dedupeKey: dedupeKey == null && nullToAbsent
          ? const Value.absent()
          : Value(dedupeKey),
      factId:
          factId == null && nullToAbsent ? const Value.absent() : Value(factId),
      error:
          error == null && nullToAbsent ? const Value.absent() : Value(error),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      answeredAt: answeredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(answeredAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
    );
  }

  factory ClarificationRequest.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClarificationRequest(
      id: serializer.fromJson<String>(json['id']),
      question: serializer.fromJson<String>(json['question']),
      responseType: serializer.fromJson<String>(json['responseType']),
      options: serializer.fromJson<String?>(json['options']),
      status: serializer.fromJson<String>(json['status']),
      answerData: serializer.fromJson<String?>(json['answerData']),
      entityType: serializer.fromJson<String?>(json['entityType']),
      entityLabel: serializer.fromJson<String?>(json['entityLabel']),
      evidenceFactIds: serializer.fromJson<String?>(json['evidenceFactIds']),
      reason: serializer.fromJson<String?>(json['reason']),
      impact: serializer.fromJson<String?>(json['impact']),
      confidence: serializer.fromJson<double?>(json['confidence']),
      proposedMemory: serializer.fromJson<String?>(json['proposedMemory']),
      resolutionTarget: serializer.fromJson<String?>(json['resolutionTarget']),
      sourceAgent: serializer.fromJson<String?>(json['sourceAgent']),
      dedupeKey: serializer.fromJson<String?>(json['dedupeKey']),
      factId: serializer.fromJson<String?>(json['factId']),
      error: serializer.fromJson<String?>(json['error']),
      createdAt: serializer.fromJson<int?>(json['createdAt']),
      updatedAt: serializer.fromJson<int?>(json['updatedAt']),
      answeredAt: serializer.fromJson<int?>(json['answeredAt']),
      expiresAt: serializer.fromJson<int?>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'question': serializer.toJson<String>(question),
      'responseType': serializer.toJson<String>(responseType),
      'options': serializer.toJson<String?>(options),
      'status': serializer.toJson<String>(status),
      'answerData': serializer.toJson<String?>(answerData),
      'entityType': serializer.toJson<String?>(entityType),
      'entityLabel': serializer.toJson<String?>(entityLabel),
      'evidenceFactIds': serializer.toJson<String?>(evidenceFactIds),
      'reason': serializer.toJson<String?>(reason),
      'impact': serializer.toJson<String?>(impact),
      'confidence': serializer.toJson<double?>(confidence),
      'proposedMemory': serializer.toJson<String?>(proposedMemory),
      'resolutionTarget': serializer.toJson<String?>(resolutionTarget),
      'sourceAgent': serializer.toJson<String?>(sourceAgent),
      'dedupeKey': serializer.toJson<String?>(dedupeKey),
      'factId': serializer.toJson<String?>(factId),
      'error': serializer.toJson<String?>(error),
      'createdAt': serializer.toJson<int?>(createdAt),
      'updatedAt': serializer.toJson<int?>(updatedAt),
      'answeredAt': serializer.toJson<int?>(answeredAt),
      'expiresAt': serializer.toJson<int?>(expiresAt),
    };
  }

  ClarificationRequest copyWith(
          {String? id,
          String? question,
          String? responseType,
          Value<String?> options = const Value.absent(),
          String? status,
          Value<String?> answerData = const Value.absent(),
          Value<String?> entityType = const Value.absent(),
          Value<String?> entityLabel = const Value.absent(),
          Value<String?> evidenceFactIds = const Value.absent(),
          Value<String?> reason = const Value.absent(),
          Value<String?> impact = const Value.absent(),
          Value<double?> confidence = const Value.absent(),
          Value<String?> proposedMemory = const Value.absent(),
          Value<String?> resolutionTarget = const Value.absent(),
          Value<String?> sourceAgent = const Value.absent(),
          Value<String?> dedupeKey = const Value.absent(),
          Value<String?> factId = const Value.absent(),
          Value<String?> error = const Value.absent(),
          Value<int?> createdAt = const Value.absent(),
          Value<int?> updatedAt = const Value.absent(),
          Value<int?> answeredAt = const Value.absent(),
          Value<int?> expiresAt = const Value.absent()}) =>
      ClarificationRequest(
        id: id ?? this.id,
        question: question ?? this.question,
        responseType: responseType ?? this.responseType,
        options: options.present ? options.value : this.options,
        status: status ?? this.status,
        answerData: answerData.present ? answerData.value : this.answerData,
        entityType: entityType.present ? entityType.value : this.entityType,
        entityLabel: entityLabel.present ? entityLabel.value : this.entityLabel,
        evidenceFactIds: evidenceFactIds.present
            ? evidenceFactIds.value
            : this.evidenceFactIds,
        reason: reason.present ? reason.value : this.reason,
        impact: impact.present ? impact.value : this.impact,
        confidence: confidence.present ? confidence.value : this.confidence,
        proposedMemory:
            proposedMemory.present ? proposedMemory.value : this.proposedMemory,
        resolutionTarget: resolutionTarget.present
            ? resolutionTarget.value
            : this.resolutionTarget,
        sourceAgent: sourceAgent.present ? sourceAgent.value : this.sourceAgent,
        dedupeKey: dedupeKey.present ? dedupeKey.value : this.dedupeKey,
        factId: factId.present ? factId.value : this.factId,
        error: error.present ? error.value : this.error,
        createdAt: createdAt.present ? createdAt.value : this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
        answeredAt: answeredAt.present ? answeredAt.value : this.answeredAt,
        expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
      );
  ClarificationRequest copyWithCompanion(ClarificationRequestsCompanion data) {
    return ClarificationRequest(
      id: data.id.present ? data.id.value : this.id,
      question: data.question.present ? data.question.value : this.question,
      responseType: data.responseType.present
          ? data.responseType.value
          : this.responseType,
      options: data.options.present ? data.options.value : this.options,
      status: data.status.present ? data.status.value : this.status,
      answerData:
          data.answerData.present ? data.answerData.value : this.answerData,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityLabel:
          data.entityLabel.present ? data.entityLabel.value : this.entityLabel,
      evidenceFactIds: data.evidenceFactIds.present
          ? data.evidenceFactIds.value
          : this.evidenceFactIds,
      reason: data.reason.present ? data.reason.value : this.reason,
      impact: data.impact.present ? data.impact.value : this.impact,
      confidence:
          data.confidence.present ? data.confidence.value : this.confidence,
      proposedMemory: data.proposedMemory.present
          ? data.proposedMemory.value
          : this.proposedMemory,
      resolutionTarget: data.resolutionTarget.present
          ? data.resolutionTarget.value
          : this.resolutionTarget,
      sourceAgent:
          data.sourceAgent.present ? data.sourceAgent.value : this.sourceAgent,
      dedupeKey: data.dedupeKey.present ? data.dedupeKey.value : this.dedupeKey,
      factId: data.factId.present ? data.factId.value : this.factId,
      error: data.error.present ? data.error.value : this.error,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      answeredAt:
          data.answeredAt.present ? data.answeredAt.value : this.answeredAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClarificationRequest(')
          ..write('id: $id, ')
          ..write('question: $question, ')
          ..write('responseType: $responseType, ')
          ..write('options: $options, ')
          ..write('status: $status, ')
          ..write('answerData: $answerData, ')
          ..write('entityType: $entityType, ')
          ..write('entityLabel: $entityLabel, ')
          ..write('evidenceFactIds: $evidenceFactIds, ')
          ..write('reason: $reason, ')
          ..write('impact: $impact, ')
          ..write('confidence: $confidence, ')
          ..write('proposedMemory: $proposedMemory, ')
          ..write('resolutionTarget: $resolutionTarget, ')
          ..write('sourceAgent: $sourceAgent, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('factId: $factId, ')
          ..write('error: $error, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        question,
        responseType,
        options,
        status,
        answerData,
        entityType,
        entityLabel,
        evidenceFactIds,
        reason,
        impact,
        confidence,
        proposedMemory,
        resolutionTarget,
        sourceAgent,
        dedupeKey,
        factId,
        error,
        createdAt,
        updatedAt,
        answeredAt,
        expiresAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClarificationRequest &&
          other.id == this.id &&
          other.question == this.question &&
          other.responseType == this.responseType &&
          other.options == this.options &&
          other.status == this.status &&
          other.answerData == this.answerData &&
          other.entityType == this.entityType &&
          other.entityLabel == this.entityLabel &&
          other.evidenceFactIds == this.evidenceFactIds &&
          other.reason == this.reason &&
          other.impact == this.impact &&
          other.confidence == this.confidence &&
          other.proposedMemory == this.proposedMemory &&
          other.resolutionTarget == this.resolutionTarget &&
          other.sourceAgent == this.sourceAgent &&
          other.dedupeKey == this.dedupeKey &&
          other.factId == this.factId &&
          other.error == this.error &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.answeredAt == this.answeredAt &&
          other.expiresAt == this.expiresAt);
}

class ClarificationRequestsCompanion
    extends UpdateCompanion<ClarificationRequest> {
  final Value<String> id;
  final Value<String> question;
  final Value<String> responseType;
  final Value<String?> options;
  final Value<String> status;
  final Value<String?> answerData;
  final Value<String?> entityType;
  final Value<String?> entityLabel;
  final Value<String?> evidenceFactIds;
  final Value<String?> reason;
  final Value<String?> impact;
  final Value<double?> confidence;
  final Value<String?> proposedMemory;
  final Value<String?> resolutionTarget;
  final Value<String?> sourceAgent;
  final Value<String?> dedupeKey;
  final Value<String?> factId;
  final Value<String?> error;
  final Value<int?> createdAt;
  final Value<int?> updatedAt;
  final Value<int?> answeredAt;
  final Value<int?> expiresAt;
  final Value<int> rowid;
  const ClarificationRequestsCompanion({
    this.id = const Value.absent(),
    this.question = const Value.absent(),
    this.responseType = const Value.absent(),
    this.options = const Value.absent(),
    this.status = const Value.absent(),
    this.answerData = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityLabel = const Value.absent(),
    this.evidenceFactIds = const Value.absent(),
    this.reason = const Value.absent(),
    this.impact = const Value.absent(),
    this.confidence = const Value.absent(),
    this.proposedMemory = const Value.absent(),
    this.resolutionTarget = const Value.absent(),
    this.sourceAgent = const Value.absent(),
    this.dedupeKey = const Value.absent(),
    this.factId = const Value.absent(),
    this.error = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClarificationRequestsCompanion.insert({
    required String id,
    required String question,
    required String responseType,
    this.options = const Value.absent(),
    required String status,
    this.answerData = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityLabel = const Value.absent(),
    this.evidenceFactIds = const Value.absent(),
    this.reason = const Value.absent(),
    this.impact = const Value.absent(),
    this.confidence = const Value.absent(),
    this.proposedMemory = const Value.absent(),
    this.resolutionTarget = const Value.absent(),
    this.sourceAgent = const Value.absent(),
    this.dedupeKey = const Value.absent(),
    this.factId = const Value.absent(),
    this.error = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        question = Value(question),
        responseType = Value(responseType),
        status = Value(status);
  static Insertable<ClarificationRequest> custom({
    Expression<String>? id,
    Expression<String>? question,
    Expression<String>? responseType,
    Expression<String>? options,
    Expression<String>? status,
    Expression<String>? answerData,
    Expression<String>? entityType,
    Expression<String>? entityLabel,
    Expression<String>? evidenceFactIds,
    Expression<String>? reason,
    Expression<String>? impact,
    Expression<double>? confidence,
    Expression<String>? proposedMemory,
    Expression<String>? resolutionTarget,
    Expression<String>? sourceAgent,
    Expression<String>? dedupeKey,
    Expression<String>? factId,
    Expression<String>? error,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? answeredAt,
    Expression<int>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (question != null) 'question': question,
      if (responseType != null) 'response_type': responseType,
      if (options != null) 'options': options,
      if (status != null) 'status': status,
      if (answerData != null) 'answer_data': answerData,
      if (entityType != null) 'entity_type': entityType,
      if (entityLabel != null) 'entity_label': entityLabel,
      if (evidenceFactIds != null) 'evidence_fact_ids': evidenceFactIds,
      if (reason != null) 'reason': reason,
      if (impact != null) 'impact': impact,
      if (confidence != null) 'confidence': confidence,
      if (proposedMemory != null) 'proposed_memory': proposedMemory,
      if (resolutionTarget != null) 'resolution_target': resolutionTarget,
      if (sourceAgent != null) 'source_agent': sourceAgent,
      if (dedupeKey != null) 'dedupe_key': dedupeKey,
      if (factId != null) 'fact_id': factId,
      if (error != null) 'error': error,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClarificationRequestsCompanion copyWith(
      {Value<String>? id,
      Value<String>? question,
      Value<String>? responseType,
      Value<String?>? options,
      Value<String>? status,
      Value<String?>? answerData,
      Value<String?>? entityType,
      Value<String?>? entityLabel,
      Value<String?>? evidenceFactIds,
      Value<String?>? reason,
      Value<String?>? impact,
      Value<double?>? confidence,
      Value<String?>? proposedMemory,
      Value<String?>? resolutionTarget,
      Value<String?>? sourceAgent,
      Value<String?>? dedupeKey,
      Value<String?>? factId,
      Value<String?>? error,
      Value<int?>? createdAt,
      Value<int?>? updatedAt,
      Value<int?>? answeredAt,
      Value<int?>? expiresAt,
      Value<int>? rowid}) {
    return ClarificationRequestsCompanion(
      id: id ?? this.id,
      question: question ?? this.question,
      responseType: responseType ?? this.responseType,
      options: options ?? this.options,
      status: status ?? this.status,
      answerData: answerData ?? this.answerData,
      entityType: entityType ?? this.entityType,
      entityLabel: entityLabel ?? this.entityLabel,
      evidenceFactIds: evidenceFactIds ?? this.evidenceFactIds,
      reason: reason ?? this.reason,
      impact: impact ?? this.impact,
      confidence: confidence ?? this.confidence,
      proposedMemory: proposedMemory ?? this.proposedMemory,
      resolutionTarget: resolutionTarget ?? this.resolutionTarget,
      sourceAgent: sourceAgent ?? this.sourceAgent,
      dedupeKey: dedupeKey ?? this.dedupeKey,
      factId: factId ?? this.factId,
      error: error ?? this.error,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      answeredAt: answeredAt ?? this.answeredAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (question.present) {
      map['question'] = Variable<String>(question.value);
    }
    if (responseType.present) {
      map['response_type'] = Variable<String>(responseType.value);
    }
    if (options.present) {
      map['options'] = Variable<String>(options.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (answerData.present) {
      map['answer_data'] = Variable<String>(answerData.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityLabel.present) {
      map['entity_label'] = Variable<String>(entityLabel.value);
    }
    if (evidenceFactIds.present) {
      map['evidence_fact_ids'] = Variable<String>(evidenceFactIds.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (impact.present) {
      map['impact'] = Variable<String>(impact.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (proposedMemory.present) {
      map['proposed_memory'] = Variable<String>(proposedMemory.value);
    }
    if (resolutionTarget.present) {
      map['resolution_target'] = Variable<String>(resolutionTarget.value);
    }
    if (sourceAgent.present) {
      map['source_agent'] = Variable<String>(sourceAgent.value);
    }
    if (dedupeKey.present) {
      map['dedupe_key'] = Variable<String>(dedupeKey.value);
    }
    if (factId.present) {
      map['fact_id'] = Variable<String>(factId.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<int>(answeredAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClarificationRequestsCompanion(')
          ..write('id: $id, ')
          ..write('question: $question, ')
          ..write('responseType: $responseType, ')
          ..write('options: $options, ')
          ..write('status: $status, ')
          ..write('answerData: $answerData, ')
          ..write('entityType: $entityType, ')
          ..write('entityLabel: $entityLabel, ')
          ..write('evidenceFactIds: $evidenceFactIds, ')
          ..write('reason: $reason, ')
          ..write('impact: $impact, ')
          ..write('confidence: $confidence, ')
          ..write('proposedMemory: $proposedMemory, ')
          ..write('resolutionTarget: $resolutionTarget, ')
          ..write('sourceAgent: $sourceAgent, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('factId: $factId, ')
          ..write('error: $error, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonaChatMessagesTable extends PersonaChatMessages
    with TableInfo<$PersonaChatMessagesTable, PersonaChatMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonaChatMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _characterIdMeta =
      const VerificationMeta('characterId');
  @override
  late final GeneratedColumn<String> characterId = GeneratedColumn<String>(
      'character_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isFromCharacterMeta =
      const VerificationMeta('isFromCharacter');
  @override
  late final GeneratedColumn<bool> isFromCharacter = GeneratedColumn<bool>(
      'is_from_character', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_from_character" IN (0, 1))'));
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _factIdMeta = const VerificationMeta('factId');
  @override
  late final GeneratedColumn<String> factId = GeneratedColumn<String>(
      'fact_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
      'is_read', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_read" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _messageTypeMeta =
      const VerificationMeta('messageType');
  @override
  late final GeneratedColumn<String> messageType = GeneratedColumn<String>(
      'message_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('chat'));
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
      'origin', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('conversation'));
  static const VerificationMeta _contactEpisodeIdMeta =
      const VerificationMeta('contactEpisodeId');
  @override
  late final GeneratedColumn<String> contactEpisodeId = GeneratedColumn<String>(
      'contact_episode_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        characterId,
        isFromCharacter,
        content,
        factId,
        isRead,
        timestamp,
        messageType,
        origin,
        contactEpisodeId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'persona_chat_messages';
  @override
  VerificationContext validateIntegrity(Insertable<PersonaChatMessage> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('character_id')) {
      context.handle(
          _characterIdMeta,
          characterId.isAcceptableOrUnknown(
              data['character_id']!, _characterIdMeta));
    } else if (isInserting) {
      context.missing(_characterIdMeta);
    }
    if (data.containsKey('is_from_character')) {
      context.handle(
          _isFromCharacterMeta,
          isFromCharacter.isAcceptableOrUnknown(
              data['is_from_character']!, _isFromCharacterMeta));
    } else if (isInserting) {
      context.missing(_isFromCharacterMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('fact_id')) {
      context.handle(_factIdMeta,
          factId.isAcceptableOrUnknown(data['fact_id']!, _factIdMeta));
    }
    if (data.containsKey('is_read')) {
      context.handle(_isReadMeta,
          isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('message_type')) {
      context.handle(
          _messageTypeMeta,
          messageType.isAcceptableOrUnknown(
              data['message_type']!, _messageTypeMeta));
    }
    if (data.containsKey('origin')) {
      context.handle(_originMeta,
          origin.isAcceptableOrUnknown(data['origin']!, _originMeta));
    }
    if (data.containsKey('contact_episode_id')) {
      context.handle(
          _contactEpisodeIdMeta,
          contactEpisodeId.isAcceptableOrUnknown(
              data['contact_episode_id']!, _contactEpisodeIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonaChatMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonaChatMessage(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      characterId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}character_id'])!,
      isFromCharacter: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_from_character'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      factId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fact_id']),
      isRead: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_read'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      messageType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message_type'])!,
      origin: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}origin'])!,
      contactEpisodeId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}contact_episode_id']),
    );
  }

  @override
  $PersonaChatMessagesTable createAlias(String alias) {
    return $PersonaChatMessagesTable(attachedDatabase, alias);
  }
}

class PersonaChatMessage extends DataClass
    implements Insertable<PersonaChatMessage> {
  final int id;
  final String characterId;
  final bool isFromCharacter;
  final String content;
  final String? factId;
  final bool isRead;
  final DateTime timestamp;

  /// Message type: 'chat' (default) or 'action' (narrative/action description).
  final String messageType;

  /// Delivery provenance. This describes how the message was produced; it is
  /// not relationship or character state.
  final String origin;

  /// Groups bubbles produced by one character speaking episode. A stable value
  /// also makes persistent task retries idempotent.
  final String? contactEpisodeId;
  const PersonaChatMessage(
      {required this.id,
      required this.characterId,
      required this.isFromCharacter,
      required this.content,
      this.factId,
      required this.isRead,
      required this.timestamp,
      required this.messageType,
      required this.origin,
      this.contactEpisodeId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['character_id'] = Variable<String>(characterId);
    map['is_from_character'] = Variable<bool>(isFromCharacter);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || factId != null) {
      map['fact_id'] = Variable<String>(factId);
    }
    map['is_read'] = Variable<bool>(isRead);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['message_type'] = Variable<String>(messageType);
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || contactEpisodeId != null) {
      map['contact_episode_id'] = Variable<String>(contactEpisodeId);
    }
    return map;
  }

  PersonaChatMessagesCompanion toCompanion(bool nullToAbsent) {
    return PersonaChatMessagesCompanion(
      id: Value(id),
      characterId: Value(characterId),
      isFromCharacter: Value(isFromCharacter),
      content: Value(content),
      factId:
          factId == null && nullToAbsent ? const Value.absent() : Value(factId),
      isRead: Value(isRead),
      timestamp: Value(timestamp),
      messageType: Value(messageType),
      origin: Value(origin),
      contactEpisodeId: contactEpisodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(contactEpisodeId),
    );
  }

  factory PersonaChatMessage.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonaChatMessage(
      id: serializer.fromJson<int>(json['id']),
      characterId: serializer.fromJson<String>(json['characterId']),
      isFromCharacter: serializer.fromJson<bool>(json['isFromCharacter']),
      content: serializer.fromJson<String>(json['content']),
      factId: serializer.fromJson<String?>(json['factId']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      messageType: serializer.fromJson<String>(json['messageType']),
      origin: serializer.fromJson<String>(json['origin']),
      contactEpisodeId: serializer.fromJson<String?>(json['contactEpisodeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'characterId': serializer.toJson<String>(characterId),
      'isFromCharacter': serializer.toJson<bool>(isFromCharacter),
      'content': serializer.toJson<String>(content),
      'factId': serializer.toJson<String?>(factId),
      'isRead': serializer.toJson<bool>(isRead),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'messageType': serializer.toJson<String>(messageType),
      'origin': serializer.toJson<String>(origin),
      'contactEpisodeId': serializer.toJson<String?>(contactEpisodeId),
    };
  }

  PersonaChatMessage copyWith(
          {int? id,
          String? characterId,
          bool? isFromCharacter,
          String? content,
          Value<String?> factId = const Value.absent(),
          bool? isRead,
          DateTime? timestamp,
          String? messageType,
          String? origin,
          Value<String?> contactEpisodeId = const Value.absent()}) =>
      PersonaChatMessage(
        id: id ?? this.id,
        characterId: characterId ?? this.characterId,
        isFromCharacter: isFromCharacter ?? this.isFromCharacter,
        content: content ?? this.content,
        factId: factId.present ? factId.value : this.factId,
        isRead: isRead ?? this.isRead,
        timestamp: timestamp ?? this.timestamp,
        messageType: messageType ?? this.messageType,
        origin: origin ?? this.origin,
        contactEpisodeId: contactEpisodeId.present
            ? contactEpisodeId.value
            : this.contactEpisodeId,
      );
  PersonaChatMessage copyWithCompanion(PersonaChatMessagesCompanion data) {
    return PersonaChatMessage(
      id: data.id.present ? data.id.value : this.id,
      characterId:
          data.characterId.present ? data.characterId.value : this.characterId,
      isFromCharacter: data.isFromCharacter.present
          ? data.isFromCharacter.value
          : this.isFromCharacter,
      content: data.content.present ? data.content.value : this.content,
      factId: data.factId.present ? data.factId.value : this.factId,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      messageType:
          data.messageType.present ? data.messageType.value : this.messageType,
      origin: data.origin.present ? data.origin.value : this.origin,
      contactEpisodeId: data.contactEpisodeId.present
          ? data.contactEpisodeId.value
          : this.contactEpisodeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonaChatMessage(')
          ..write('id: $id, ')
          ..write('characterId: $characterId, ')
          ..write('isFromCharacter: $isFromCharacter, ')
          ..write('content: $content, ')
          ..write('factId: $factId, ')
          ..write('isRead: $isRead, ')
          ..write('timestamp: $timestamp, ')
          ..write('messageType: $messageType, ')
          ..write('origin: $origin, ')
          ..write('contactEpisodeId: $contactEpisodeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, characterId, isFromCharacter, content,
      factId, isRead, timestamp, messageType, origin, contactEpisodeId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonaChatMessage &&
          other.id == this.id &&
          other.characterId == this.characterId &&
          other.isFromCharacter == this.isFromCharacter &&
          other.content == this.content &&
          other.factId == this.factId &&
          other.isRead == this.isRead &&
          other.timestamp == this.timestamp &&
          other.messageType == this.messageType &&
          other.origin == this.origin &&
          other.contactEpisodeId == this.contactEpisodeId);
}

class PersonaChatMessagesCompanion extends UpdateCompanion<PersonaChatMessage> {
  final Value<int> id;
  final Value<String> characterId;
  final Value<bool> isFromCharacter;
  final Value<String> content;
  final Value<String?> factId;
  final Value<bool> isRead;
  final Value<DateTime> timestamp;
  final Value<String> messageType;
  final Value<String> origin;
  final Value<String?> contactEpisodeId;
  const PersonaChatMessagesCompanion({
    this.id = const Value.absent(),
    this.characterId = const Value.absent(),
    this.isFromCharacter = const Value.absent(),
    this.content = const Value.absent(),
    this.factId = const Value.absent(),
    this.isRead = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.messageType = const Value.absent(),
    this.origin = const Value.absent(),
    this.contactEpisodeId = const Value.absent(),
  });
  PersonaChatMessagesCompanion.insert({
    this.id = const Value.absent(),
    required String characterId,
    required bool isFromCharacter,
    required String content,
    this.factId = const Value.absent(),
    this.isRead = const Value.absent(),
    required DateTime timestamp,
    this.messageType = const Value.absent(),
    this.origin = const Value.absent(),
    this.contactEpisodeId = const Value.absent(),
  })  : characterId = Value(characterId),
        isFromCharacter = Value(isFromCharacter),
        content = Value(content),
        timestamp = Value(timestamp);
  static Insertable<PersonaChatMessage> custom({
    Expression<int>? id,
    Expression<String>? characterId,
    Expression<bool>? isFromCharacter,
    Expression<String>? content,
    Expression<String>? factId,
    Expression<bool>? isRead,
    Expression<DateTime>? timestamp,
    Expression<String>? messageType,
    Expression<String>? origin,
    Expression<String>? contactEpisodeId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (characterId != null) 'character_id': characterId,
      if (isFromCharacter != null) 'is_from_character': isFromCharacter,
      if (content != null) 'content': content,
      if (factId != null) 'fact_id': factId,
      if (isRead != null) 'is_read': isRead,
      if (timestamp != null) 'timestamp': timestamp,
      if (messageType != null) 'message_type': messageType,
      if (origin != null) 'origin': origin,
      if (contactEpisodeId != null) 'contact_episode_id': contactEpisodeId,
    });
  }

  PersonaChatMessagesCompanion copyWith(
      {Value<int>? id,
      Value<String>? characterId,
      Value<bool>? isFromCharacter,
      Value<String>? content,
      Value<String?>? factId,
      Value<bool>? isRead,
      Value<DateTime>? timestamp,
      Value<String>? messageType,
      Value<String>? origin,
      Value<String?>? contactEpisodeId}) {
    return PersonaChatMessagesCompanion(
      id: id ?? this.id,
      characterId: characterId ?? this.characterId,
      isFromCharacter: isFromCharacter ?? this.isFromCharacter,
      content: content ?? this.content,
      factId: factId ?? this.factId,
      isRead: isRead ?? this.isRead,
      timestamp: timestamp ?? this.timestamp,
      messageType: messageType ?? this.messageType,
      origin: origin ?? this.origin,
      contactEpisodeId: contactEpisodeId ?? this.contactEpisodeId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (characterId.present) {
      map['character_id'] = Variable<String>(characterId.value);
    }
    if (isFromCharacter.present) {
      map['is_from_character'] = Variable<bool>(isFromCharacter.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (factId.present) {
      map['fact_id'] = Variable<String>(factId.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (messageType.present) {
      map['message_type'] = Variable<String>(messageType.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (contactEpisodeId.present) {
      map['contact_episode_id'] = Variable<String>(contactEpisodeId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonaChatMessagesCompanion(')
          ..write('id: $id, ')
          ..write('characterId: $characterId, ')
          ..write('isFromCharacter: $isFromCharacter, ')
          ..write('content: $content, ')
          ..write('factId: $factId, ')
          ..write('isRead: $isRead, ')
          ..write('timestamp: $timestamp, ')
          ..write('messageType: $messageType, ')
          ..write('origin: $origin, ')
          ..write('contactEpisodeId: $contactEpisodeId')
          ..write(')'))
        .toString();
  }
}

class $PersonaChatReplyCursorsTable extends PersonaChatReplyCursors
    with TableInfo<$PersonaChatReplyCursorsTable, PersonaChatReplyCursor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonaChatReplyCursorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _characterIdMeta =
      const VerificationMeta('characterId');
  @override
  late final GeneratedColumn<String> characterId = GeneratedColumn<String>(
      'character_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _consumedThroughMessageIdMeta =
      const VerificationMeta('consumedThroughMessageId');
  @override
  late final GeneratedColumn<int> consumedThroughMessageId =
      GeneratedColumn<int>('consumed_through_message_id', aliasedName, false,
          type: DriftSqlType.int,
          requiredDuringInsert: false,
          defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [characterId, consumedThroughMessageId, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'persona_chat_reply_cursors';
  @override
  VerificationContext validateIntegrity(
      Insertable<PersonaChatReplyCursor> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('character_id')) {
      context.handle(
          _characterIdMeta,
          characterId.isAcceptableOrUnknown(
              data['character_id']!, _characterIdMeta));
    } else if (isInserting) {
      context.missing(_characterIdMeta);
    }
    if (data.containsKey('consumed_through_message_id')) {
      context.handle(
          _consumedThroughMessageIdMeta,
          consumedThroughMessageId.isAcceptableOrUnknown(
              data['consumed_through_message_id']!,
              _consumedThroughMessageIdMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {characterId};
  @override
  PersonaChatReplyCursor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonaChatReplyCursor(
      characterId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}character_id'])!,
      consumedThroughMessageId: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}consumed_through_message_id'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $PersonaChatReplyCursorsTable createAlias(String alias) {
    return $PersonaChatReplyCursorsTable(attachedDatabase, alias);
  }
}

class PersonaChatReplyCursor extends DataClass
    implements Insertable<PersonaChatReplyCursor> {
  final String characterId;
  final int consumedThroughMessageId;
  final int updatedAt;
  const PersonaChatReplyCursor(
      {required this.characterId,
      required this.consumedThroughMessageId,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['character_id'] = Variable<String>(characterId);
    map['consumed_through_message_id'] =
        Variable<int>(consumedThroughMessageId);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  PersonaChatReplyCursorsCompanion toCompanion(bool nullToAbsent) {
    return PersonaChatReplyCursorsCompanion(
      characterId: Value(characterId),
      consumedThroughMessageId: Value(consumedThroughMessageId),
      updatedAt: Value(updatedAt),
    );
  }

  factory PersonaChatReplyCursor.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonaChatReplyCursor(
      characterId: serializer.fromJson<String>(json['characterId']),
      consumedThroughMessageId:
          serializer.fromJson<int>(json['consumedThroughMessageId']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'characterId': serializer.toJson<String>(characterId),
      'consumedThroughMessageId':
          serializer.toJson<int>(consumedThroughMessageId),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  PersonaChatReplyCursor copyWith(
          {String? characterId,
          int? consumedThroughMessageId,
          int? updatedAt}) =>
      PersonaChatReplyCursor(
        characterId: characterId ?? this.characterId,
        consumedThroughMessageId:
            consumedThroughMessageId ?? this.consumedThroughMessageId,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  PersonaChatReplyCursor copyWithCompanion(
      PersonaChatReplyCursorsCompanion data) {
    return PersonaChatReplyCursor(
      characterId:
          data.characterId.present ? data.characterId.value : this.characterId,
      consumedThroughMessageId: data.consumedThroughMessageId.present
          ? data.consumedThroughMessageId.value
          : this.consumedThroughMessageId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonaChatReplyCursor(')
          ..write('characterId: $characterId, ')
          ..write('consumedThroughMessageId: $consumedThroughMessageId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(characterId, consumedThroughMessageId, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonaChatReplyCursor &&
          other.characterId == this.characterId &&
          other.consumedThroughMessageId == this.consumedThroughMessageId &&
          other.updatedAt == this.updatedAt);
}

class PersonaChatReplyCursorsCompanion
    extends UpdateCompanion<PersonaChatReplyCursor> {
  final Value<String> characterId;
  final Value<int> consumedThroughMessageId;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const PersonaChatReplyCursorsCompanion({
    this.characterId = const Value.absent(),
    this.consumedThroughMessageId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonaChatReplyCursorsCompanion.insert({
    required String characterId,
    this.consumedThroughMessageId = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : characterId = Value(characterId),
        updatedAt = Value(updatedAt);
  static Insertable<PersonaChatReplyCursor> custom({
    Expression<String>? characterId,
    Expression<int>? consumedThroughMessageId,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (characterId != null) 'character_id': characterId,
      if (consumedThroughMessageId != null)
        'consumed_through_message_id': consumedThroughMessageId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonaChatReplyCursorsCompanion copyWith(
      {Value<String>? characterId,
      Value<int>? consumedThroughMessageId,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return PersonaChatReplyCursorsCompanion(
      characterId: characterId ?? this.characterId,
      consumedThroughMessageId:
          consumedThroughMessageId ?? this.consumedThroughMessageId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (characterId.present) {
      map['character_id'] = Variable<String>(characterId.value);
    }
    if (consumedThroughMessageId.present) {
      map['consumed_through_message_id'] =
          Variable<int>(consumedThroughMessageId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonaChatReplyCursorsCompanion(')
          ..write('characterId: $characterId, ')
          ..write('consumedThroughMessageId: $consumedThroughMessageId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserNotificationsTable extends UserNotifications
    with TableInfo<$UserNotificationsTable, UserNotification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserNotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notificationTypeMeta =
      const VerificationMeta('notificationType');
  @override
  late final GeneratedColumn<String> notificationType = GeneratedColumn<String>(
      'notification_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subjectKeyMeta =
      const VerificationMeta('subjectKey');
  @override
  late final GeneratedColumn<String> subjectKey = GeneratedColumn<String>(
      'subject_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, userId, notificationType, subjectKey, payload, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_notifications';
  @override
  VerificationContext validateIntegrity(Insertable<UserNotification> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('notification_type')) {
      context.handle(
          _notificationTypeMeta,
          notificationType.isAcceptableOrUnknown(
              data['notification_type']!, _notificationTypeMeta));
    } else if (isInserting) {
      context.missing(_notificationTypeMeta);
    }
    if (data.containsKey('subject_key')) {
      context.handle(
          _subjectKeyMeta,
          subjectKey.isAcceptableOrUnknown(
              data['subject_key']!, _subjectKeyMeta));
    } else if (isInserting) {
      context.missing(_subjectKeyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserNotification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserNotification(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      notificationType: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}notification_type'])!,
      subjectKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subject_key'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UserNotificationsTable createAlias(String alias) {
    return $UserNotificationsTable(attachedDatabase, alias);
  }
}

class UserNotification extends DataClass
    implements Insertable<UserNotification> {
  /// UUID v4 string.
  final String id;
  final String userId;

  /// Open string namespace. First value: 'card_detail_update'.
  final String notificationType;

  /// Type-specific aggregation key. For card_detail_update: factId.
  final String subjectKey;

  /// Opaque JSON blob defined by the producer. Null allowed.
  final String? payload;

  /// Seconds since epoch.
  final int createdAt;

  /// Seconds since epoch.
  final int updatedAt;
  const UserNotification(
      {required this.id,
      required this.userId,
      required this.notificationType,
      required this.subjectKey,
      this.payload,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['notification_type'] = Variable<String>(notificationType);
    map['subject_key'] = Variable<String>(subjectKey);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  UserNotificationsCompanion toCompanion(bool nullToAbsent) {
    return UserNotificationsCompanion(
      id: Value(id),
      userId: Value(userId),
      notificationType: Value(notificationType),
      subjectKey: Value(subjectKey),
      payload: payload == null && nullToAbsent
          ? const Value.absent()
          : Value(payload),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserNotification.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserNotification(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      notificationType: serializer.fromJson<String>(json['notificationType']),
      subjectKey: serializer.fromJson<String>(json['subjectKey']),
      payload: serializer.fromJson<String?>(json['payload']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'notificationType': serializer.toJson<String>(notificationType),
      'subjectKey': serializer.toJson<String>(subjectKey),
      'payload': serializer.toJson<String?>(payload),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  UserNotification copyWith(
          {String? id,
          String? userId,
          String? notificationType,
          String? subjectKey,
          Value<String?> payload = const Value.absent(),
          int? createdAt,
          int? updatedAt}) =>
      UserNotification(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        notificationType: notificationType ?? this.notificationType,
        subjectKey: subjectKey ?? this.subjectKey,
        payload: payload.present ? payload.value : this.payload,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UserNotification copyWithCompanion(UserNotificationsCompanion data) {
    return UserNotification(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      notificationType: data.notificationType.present
          ? data.notificationType.value
          : this.notificationType,
      subjectKey:
          data.subjectKey.present ? data.subjectKey.value : this.subjectKey,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserNotification(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('notificationType: $notificationType, ')
          ..write('subjectKey: $subjectKey, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, userId, notificationType, subjectKey, payload, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserNotification &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.notificationType == this.notificationType &&
          other.subjectKey == this.subjectKey &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserNotificationsCompanion extends UpdateCompanion<UserNotification> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> notificationType;
  final Value<String> subjectKey;
  final Value<String?> payload;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const UserNotificationsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.notificationType = const Value.absent(),
    this.subjectKey = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserNotificationsCompanion.insert({
    required String id,
    required String userId,
    required String notificationType,
    required String subjectKey,
    this.payload = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        notificationType = Value(notificationType),
        subjectKey = Value(subjectKey),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<UserNotification> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? notificationType,
    Expression<String>? subjectKey,
    Expression<String>? payload,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (notificationType != null) 'notification_type': notificationType,
      if (subjectKey != null) 'subject_key': subjectKey,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserNotificationsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? notificationType,
      Value<String>? subjectKey,
      Value<String?>? payload,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return UserNotificationsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      notificationType: notificationType ?? this.notificationType,
      subjectKey: subjectKey ?? this.subjectKey,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (notificationType.present) {
      map['notification_type'] = Variable<String>(notificationType.value);
    }
    if (subjectKey.present) {
      map['subject_key'] = Variable<String>(subjectKey.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserNotificationsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('notificationType: $notificationType, ')
          ..write('subjectKey: $subjectKey, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TodoItemsTable extends TodoItems
    with TableInfo<$TodoItemsTable, TodoItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodoItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startDateKeyMeta =
      const VerificationMeta('startDateKey');
  @override
  late final GeneratedColumn<String> startDateKey = GeneratedColumn<String>(
      'start_date_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _longTermMeta =
      const VerificationMeta('longTerm');
  @override
  late final GeneratedColumn<bool> longTerm = GeneratedColumn<bool>(
      'long_term', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("long_term" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<int> dueAt = GeneratedColumn<int>(
      'due_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _reminderModeMeta =
      const VerificationMeta('reminderMode');
  @override
  late final GeneratedColumn<String> reminderMode = GeneratedColumn<String>(
      'reminder_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _reminderHourMeta =
      const VerificationMeta('reminderHour');
  @override
  late final GeneratedColumn<int> reminderHour = GeneratedColumn<int>(
      'reminder_hour', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _reminderMinuteMeta =
      const VerificationMeta('reminderMinute');
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
      'reminder_minute', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _reminderWeekdaysMeta =
      const VerificationMeta('reminderWeekdays');
  @override
  late final GeneratedColumn<String> reminderWeekdays = GeneratedColumn<String>(
      'reminder_weekdays', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reminderIntervalMinutesMeta =
      const VerificationMeta('reminderIntervalMinutes');
  @override
  late final GeneratedColumn<int> reminderIntervalMinutes =
      GeneratedColumn<int>('reminder_interval_minutes', aliasedName, true,
          type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _activeWindowStartMeta =
      const VerificationMeta('activeWindowStart');
  @override
  late final GeneratedColumn<int> activeWindowStart = GeneratedColumn<int>(
      'active_window_start', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _activeWindowEndMeta =
      const VerificationMeta('activeWindowEnd');
  @override
  late final GeneratedColumn<int> activeWindowEnd = GeneratedColumn<int>(
      'active_window_end', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _snoozedUntilMeta =
      const VerificationMeta('snoozedUntil');
  @override
  late final GeneratedColumn<int> snoozedUntil = GeneratedColumn<int>(
      'snoozed_until', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _archivedMeta =
      const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
      'archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        description,
        note,
        kind,
        startDateKey,
        longTerm,
        dueAt,
        reminderMode,
        reminderHour,
        reminderMinute,
        reminderWeekdays,
        reminderIntervalMinutes,
        activeWindowStart,
        activeWindowEnd,
        snoozedUntil,
        archived,
        sortOrder,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'todo_items';
  @override
  VerificationContext validateIntegrity(Insertable<TodoItemRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('start_date_key')) {
      context.handle(
          _startDateKeyMeta,
          startDateKey.isAcceptableOrUnknown(
              data['start_date_key']!, _startDateKeyMeta));
    }
    if (data.containsKey('long_term')) {
      context.handle(_longTermMeta,
          longTerm.isAcceptableOrUnknown(data['long_term']!, _longTermMeta));
    }
    if (data.containsKey('due_at')) {
      context.handle(
          _dueAtMeta, dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta));
    }
    if (data.containsKey('reminder_mode')) {
      context.handle(
          _reminderModeMeta,
          reminderMode.isAcceptableOrUnknown(
              data['reminder_mode']!, _reminderModeMeta));
    }
    if (data.containsKey('reminder_hour')) {
      context.handle(
          _reminderHourMeta,
          reminderHour.isAcceptableOrUnknown(
              data['reminder_hour']!, _reminderHourMeta));
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
          _reminderMinuteMeta,
          reminderMinute.isAcceptableOrUnknown(
              data['reminder_minute']!, _reminderMinuteMeta));
    }
    if (data.containsKey('reminder_weekdays')) {
      context.handle(
          _reminderWeekdaysMeta,
          reminderWeekdays.isAcceptableOrUnknown(
              data['reminder_weekdays']!, _reminderWeekdaysMeta));
    }
    if (data.containsKey('reminder_interval_minutes')) {
      context.handle(
          _reminderIntervalMinutesMeta,
          reminderIntervalMinutes.isAcceptableOrUnknown(
              data['reminder_interval_minutes']!,
              _reminderIntervalMinutesMeta));
    }
    if (data.containsKey('active_window_start')) {
      context.handle(
          _activeWindowStartMeta,
          activeWindowStart.isAcceptableOrUnknown(
              data['active_window_start']!, _activeWindowStartMeta));
    }
    if (data.containsKey('active_window_end')) {
      context.handle(
          _activeWindowEndMeta,
          activeWindowEnd.isAcceptableOrUnknown(
              data['active_window_end']!, _activeWindowEndMeta));
    }
    if (data.containsKey('snoozed_until')) {
      context.handle(
          _snoozedUntilMeta,
          snoozedUntil.isAcceptableOrUnknown(
              data['snoozed_until']!, _snoozedUntilMeta));
    }
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta,
          archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TodoItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TodoItemRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      startDateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date_key']),
      longTerm: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}long_term'])!,
      dueAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}due_at']),
      reminderMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reminder_mode'])!,
      reminderHour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_hour']),
      reminderMinute: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_minute']),
      reminderWeekdays: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}reminder_weekdays']),
      reminderIntervalMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}reminder_interval_minutes']),
      activeWindowStart: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}active_window_start']),
      activeWindowEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}active_window_end']),
      snoozedUntil: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}snoozed_until']),
      archived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $TodoItemsTable createAlias(String alias) {
    return $TodoItemsTable(attachedDatabase, alias);
  }
}

class TodoItemRow extends DataClass implements Insertable<TodoItemRow> {
  final int id;
  final String title;
  final String? description;
  final String? note;
  final String kind;
  final String? startDateKey;
  final bool longTerm;
  final int? dueAt;
  final String reminderMode;
  final int? reminderHour;
  final int? reminderMinute;
  final String? reminderWeekdays;
  final int? reminderIntervalMinutes;
  final int? activeWindowStart;
  final int? activeWindowEnd;
  final int? snoozedUntil;
  final bool archived;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  const TodoItemRow(
      {required this.id,
      required this.title,
      this.description,
      this.note,
      required this.kind,
      this.startDateKey,
      required this.longTerm,
      this.dueAt,
      required this.reminderMode,
      this.reminderHour,
      this.reminderMinute,
      this.reminderWeekdays,
      this.reminderIntervalMinutes,
      this.activeWindowStart,
      this.activeWindowEnd,
      this.snoozedUntil,
      required this.archived,
      required this.sortOrder,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || startDateKey != null) {
      map['start_date_key'] = Variable<String>(startDateKey);
    }
    map['long_term'] = Variable<bool>(longTerm);
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<int>(dueAt);
    }
    map['reminder_mode'] = Variable<String>(reminderMode);
    if (!nullToAbsent || reminderHour != null) {
      map['reminder_hour'] = Variable<int>(reminderHour);
    }
    if (!nullToAbsent || reminderMinute != null) {
      map['reminder_minute'] = Variable<int>(reminderMinute);
    }
    if (!nullToAbsent || reminderWeekdays != null) {
      map['reminder_weekdays'] = Variable<String>(reminderWeekdays);
    }
    if (!nullToAbsent || reminderIntervalMinutes != null) {
      map['reminder_interval_minutes'] = Variable<int>(reminderIntervalMinutes);
    }
    if (!nullToAbsent || activeWindowStart != null) {
      map['active_window_start'] = Variable<int>(activeWindowStart);
    }
    if (!nullToAbsent || activeWindowEnd != null) {
      map['active_window_end'] = Variable<int>(activeWindowEnd);
    }
    if (!nullToAbsent || snoozedUntil != null) {
      map['snoozed_until'] = Variable<int>(snoozedUntil);
    }
    map['archived'] = Variable<bool>(archived);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  TodoItemsCompanion toCompanion(bool nullToAbsent) {
    return TodoItemsCompanion(
      id: Value(id),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      kind: Value(kind),
      startDateKey: startDateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(startDateKey),
      longTerm: Value(longTerm),
      dueAt:
          dueAt == null && nullToAbsent ? const Value.absent() : Value(dueAt),
      reminderMode: Value(reminderMode),
      reminderHour: reminderHour == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderHour),
      reminderMinute: reminderMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinute),
      reminderWeekdays: reminderWeekdays == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderWeekdays),
      reminderIntervalMinutes: reminderIntervalMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderIntervalMinutes),
      activeWindowStart: activeWindowStart == null && nullToAbsent
          ? const Value.absent()
          : Value(activeWindowStart),
      activeWindowEnd: activeWindowEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(activeWindowEnd),
      snoozedUntil: snoozedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozedUntil),
      archived: Value(archived),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TodoItemRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TodoItemRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      note: serializer.fromJson<String?>(json['note']),
      kind: serializer.fromJson<String>(json['kind']),
      startDateKey: serializer.fromJson<String?>(json['startDateKey']),
      longTerm: serializer.fromJson<bool>(json['longTerm']),
      dueAt: serializer.fromJson<int?>(json['dueAt']),
      reminderMode: serializer.fromJson<String>(json['reminderMode']),
      reminderHour: serializer.fromJson<int?>(json['reminderHour']),
      reminderMinute: serializer.fromJson<int?>(json['reminderMinute']),
      reminderWeekdays: serializer.fromJson<String?>(json['reminderWeekdays']),
      reminderIntervalMinutes:
          serializer.fromJson<int?>(json['reminderIntervalMinutes']),
      activeWindowStart: serializer.fromJson<int?>(json['activeWindowStart']),
      activeWindowEnd: serializer.fromJson<int?>(json['activeWindowEnd']),
      snoozedUntil: serializer.fromJson<int?>(json['snoozedUntil']),
      archived: serializer.fromJson<bool>(json['archived']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'note': serializer.toJson<String?>(note),
      'kind': serializer.toJson<String>(kind),
      'startDateKey': serializer.toJson<String?>(startDateKey),
      'longTerm': serializer.toJson<bool>(longTerm),
      'dueAt': serializer.toJson<int?>(dueAt),
      'reminderMode': serializer.toJson<String>(reminderMode),
      'reminderHour': serializer.toJson<int?>(reminderHour),
      'reminderMinute': serializer.toJson<int?>(reminderMinute),
      'reminderWeekdays': serializer.toJson<String?>(reminderWeekdays),
      'reminderIntervalMinutes':
          serializer.toJson<int?>(reminderIntervalMinutes),
      'activeWindowStart': serializer.toJson<int?>(activeWindowStart),
      'activeWindowEnd': serializer.toJson<int?>(activeWindowEnd),
      'snoozedUntil': serializer.toJson<int?>(snoozedUntil),
      'archived': serializer.toJson<bool>(archived),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  TodoItemRow copyWith(
          {int? id,
          String? title,
          Value<String?> description = const Value.absent(),
          Value<String?> note = const Value.absent(),
          String? kind,
          Value<String?> startDateKey = const Value.absent(),
          bool? longTerm,
          Value<int?> dueAt = const Value.absent(),
          String? reminderMode,
          Value<int?> reminderHour = const Value.absent(),
          Value<int?> reminderMinute = const Value.absent(),
          Value<String?> reminderWeekdays = const Value.absent(),
          Value<int?> reminderIntervalMinutes = const Value.absent(),
          Value<int?> activeWindowStart = const Value.absent(),
          Value<int?> activeWindowEnd = const Value.absent(),
          Value<int?> snoozedUntil = const Value.absent(),
          bool? archived,
          int? sortOrder,
          int? createdAt,
          int? updatedAt}) =>
      TodoItemRow(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description.present ? description.value : this.description,
        note: note.present ? note.value : this.note,
        kind: kind ?? this.kind,
        startDateKey:
            startDateKey.present ? startDateKey.value : this.startDateKey,
        longTerm: longTerm ?? this.longTerm,
        dueAt: dueAt.present ? dueAt.value : this.dueAt,
        reminderMode: reminderMode ?? this.reminderMode,
        reminderHour:
            reminderHour.present ? reminderHour.value : this.reminderHour,
        reminderMinute:
            reminderMinute.present ? reminderMinute.value : this.reminderMinute,
        reminderWeekdays: reminderWeekdays.present
            ? reminderWeekdays.value
            : this.reminderWeekdays,
        reminderIntervalMinutes: reminderIntervalMinutes.present
            ? reminderIntervalMinutes.value
            : this.reminderIntervalMinutes,
        activeWindowStart: activeWindowStart.present
            ? activeWindowStart.value
            : this.activeWindowStart,
        activeWindowEnd: activeWindowEnd.present
            ? activeWindowEnd.value
            : this.activeWindowEnd,
        snoozedUntil:
            snoozedUntil.present ? snoozedUntil.value : this.snoozedUntil,
        archived: archived ?? this.archived,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  TodoItemRow copyWithCompanion(TodoItemsCompanion data) {
    return TodoItemRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description:
          data.description.present ? data.description.value : this.description,
      note: data.note.present ? data.note.value : this.note,
      kind: data.kind.present ? data.kind.value : this.kind,
      startDateKey: data.startDateKey.present
          ? data.startDateKey.value
          : this.startDateKey,
      longTerm: data.longTerm.present ? data.longTerm.value : this.longTerm,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      reminderMode: data.reminderMode.present
          ? data.reminderMode.value
          : this.reminderMode,
      reminderHour: data.reminderHour.present
          ? data.reminderHour.value
          : this.reminderHour,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
      reminderWeekdays: data.reminderWeekdays.present
          ? data.reminderWeekdays.value
          : this.reminderWeekdays,
      reminderIntervalMinutes: data.reminderIntervalMinutes.present
          ? data.reminderIntervalMinutes.value
          : this.reminderIntervalMinutes,
      activeWindowStart: data.activeWindowStart.present
          ? data.activeWindowStart.value
          : this.activeWindowStart,
      activeWindowEnd: data.activeWindowEnd.present
          ? data.activeWindowEnd.value
          : this.activeWindowEnd,
      snoozedUntil: data.snoozedUntil.present
          ? data.snoozedUntil.value
          : this.snoozedUntil,
      archived: data.archived.present ? data.archived.value : this.archived,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TodoItemRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('note: $note, ')
          ..write('kind: $kind, ')
          ..write('startDateKey: $startDateKey, ')
          ..write('longTerm: $longTerm, ')
          ..write('dueAt: $dueAt, ')
          ..write('reminderMode: $reminderMode, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('reminderWeekdays: $reminderWeekdays, ')
          ..write('reminderIntervalMinutes: $reminderIntervalMinutes, ')
          ..write('activeWindowStart: $activeWindowStart, ')
          ..write('activeWindowEnd: $activeWindowEnd, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('archived: $archived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      title,
      description,
      note,
      kind,
      startDateKey,
      longTerm,
      dueAt,
      reminderMode,
      reminderHour,
      reminderMinute,
      reminderWeekdays,
      reminderIntervalMinutes,
      activeWindowStart,
      activeWindowEnd,
      snoozedUntil,
      archived,
      sortOrder,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TodoItemRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.note == this.note &&
          other.kind == this.kind &&
          other.startDateKey == this.startDateKey &&
          other.longTerm == this.longTerm &&
          other.dueAt == this.dueAt &&
          other.reminderMode == this.reminderMode &&
          other.reminderHour == this.reminderHour &&
          other.reminderMinute == this.reminderMinute &&
          other.reminderWeekdays == this.reminderWeekdays &&
          other.reminderIntervalMinutes == this.reminderIntervalMinutes &&
          other.activeWindowStart == this.activeWindowStart &&
          other.activeWindowEnd == this.activeWindowEnd &&
          other.snoozedUntil == this.snoozedUntil &&
          other.archived == this.archived &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TodoItemsCompanion extends UpdateCompanion<TodoItemRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> note;
  final Value<String> kind;
  final Value<String?> startDateKey;
  final Value<bool> longTerm;
  final Value<int?> dueAt;
  final Value<String> reminderMode;
  final Value<int?> reminderHour;
  final Value<int?> reminderMinute;
  final Value<String?> reminderWeekdays;
  final Value<int?> reminderIntervalMinutes;
  final Value<int?> activeWindowStart;
  final Value<int?> activeWindowEnd;
  final Value<int?> snoozedUntil;
  final Value<bool> archived;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const TodoItemsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.note = const Value.absent(),
    this.kind = const Value.absent(),
    this.startDateKey = const Value.absent(),
    this.longTerm = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.reminderMode = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.reminderWeekdays = const Value.absent(),
    this.reminderIntervalMinutes = const Value.absent(),
    this.activeWindowStart = const Value.absent(),
    this.activeWindowEnd = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.archived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TodoItemsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.note = const Value.absent(),
    required String kind,
    this.startDateKey = const Value.absent(),
    this.longTerm = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.reminderMode = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.reminderWeekdays = const Value.absent(),
    this.reminderIntervalMinutes = const Value.absent(),
    this.activeWindowStart = const Value.absent(),
    this.activeWindowEnd = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.archived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  })  : title = Value(title),
        kind = Value(kind),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<TodoItemRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? note,
    Expression<String>? kind,
    Expression<String>? startDateKey,
    Expression<bool>? longTerm,
    Expression<int>? dueAt,
    Expression<String>? reminderMode,
    Expression<int>? reminderHour,
    Expression<int>? reminderMinute,
    Expression<String>? reminderWeekdays,
    Expression<int>? reminderIntervalMinutes,
    Expression<int>? activeWindowStart,
    Expression<int>? activeWindowEnd,
    Expression<int>? snoozedUntil,
    Expression<bool>? archived,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (note != null) 'note': note,
      if (kind != null) 'kind': kind,
      if (startDateKey != null) 'start_date_key': startDateKey,
      if (longTerm != null) 'long_term': longTerm,
      if (dueAt != null) 'due_at': dueAt,
      if (reminderMode != null) 'reminder_mode': reminderMode,
      if (reminderHour != null) 'reminder_hour': reminderHour,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (reminderWeekdays != null) 'reminder_weekdays': reminderWeekdays,
      if (reminderIntervalMinutes != null)
        'reminder_interval_minutes': reminderIntervalMinutes,
      if (activeWindowStart != null) 'active_window_start': activeWindowStart,
      if (activeWindowEnd != null) 'active_window_end': activeWindowEnd,
      if (snoozedUntil != null) 'snoozed_until': snoozedUntil,
      if (archived != null) 'archived': archived,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TodoItemsCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<String?>? description,
      Value<String?>? note,
      Value<String>? kind,
      Value<String?>? startDateKey,
      Value<bool>? longTerm,
      Value<int?>? dueAt,
      Value<String>? reminderMode,
      Value<int?>? reminderHour,
      Value<int?>? reminderMinute,
      Value<String?>? reminderWeekdays,
      Value<int?>? reminderIntervalMinutes,
      Value<int?>? activeWindowStart,
      Value<int?>? activeWindowEnd,
      Value<int?>? snoozedUntil,
      Value<bool>? archived,
      Value<int>? sortOrder,
      Value<int>? createdAt,
      Value<int>? updatedAt}) {
    return TodoItemsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      note: note ?? this.note,
      kind: kind ?? this.kind,
      startDateKey: startDateKey ?? this.startDateKey,
      longTerm: longTerm ?? this.longTerm,
      dueAt: dueAt ?? this.dueAt,
      reminderMode: reminderMode ?? this.reminderMode,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderWeekdays: reminderWeekdays ?? this.reminderWeekdays,
      reminderIntervalMinutes:
          reminderIntervalMinutes ?? this.reminderIntervalMinutes,
      activeWindowStart: activeWindowStart ?? this.activeWindowStart,
      activeWindowEnd: activeWindowEnd ?? this.activeWindowEnd,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      archived: archived ?? this.archived,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (startDateKey.present) {
      map['start_date_key'] = Variable<String>(startDateKey.value);
    }
    if (longTerm.present) {
      map['long_term'] = Variable<bool>(longTerm.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<int>(dueAt.value);
    }
    if (reminderMode.present) {
      map['reminder_mode'] = Variable<String>(reminderMode.value);
    }
    if (reminderHour.present) {
      map['reminder_hour'] = Variable<int>(reminderHour.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (reminderWeekdays.present) {
      map['reminder_weekdays'] = Variable<String>(reminderWeekdays.value);
    }
    if (reminderIntervalMinutes.present) {
      map['reminder_interval_minutes'] =
          Variable<int>(reminderIntervalMinutes.value);
    }
    if (activeWindowStart.present) {
      map['active_window_start'] = Variable<int>(activeWindowStart.value);
    }
    if (activeWindowEnd.present) {
      map['active_window_end'] = Variable<int>(activeWindowEnd.value);
    }
    if (snoozedUntil.present) {
      map['snoozed_until'] = Variable<int>(snoozedUntil.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodoItemsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('note: $note, ')
          ..write('kind: $kind, ')
          ..write('startDateKey: $startDateKey, ')
          ..write('longTerm: $longTerm, ')
          ..write('dueAt: $dueAt, ')
          ..write('reminderMode: $reminderMode, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('reminderWeekdays: $reminderWeekdays, ')
          ..write('reminderIntervalMinutes: $reminderIntervalMinutes, ')
          ..write('activeWindowStart: $activeWindowStart, ')
          ..write('activeWindowEnd: $activeWindowEnd, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('archived: $archived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TodoCompletionsTable extends TodoCompletions
    with TableInfo<$TodoCompletionsTable, TodoCompletionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodoCompletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
      'item_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _periodKeyMeta =
      const VerificationMeta('periodKey');
  @override
  late final GeneratedColumn<String> periodKey = GeneratedColumn<String>(
      'period_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _logicalDateMeta =
      const VerificationMeta('logicalDate');
  @override
  late final GeneratedColumn<String> logicalDate = GeneratedColumn<String>(
      'logical_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
      'completed_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, itemId, periodKey, logicalDate, completedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'todo_completions';
  @override
  VerificationContext validateIntegrity(Insertable<TodoCompletionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_id')) {
      context.handle(_itemIdMeta,
          itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta));
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('period_key')) {
      context.handle(_periodKeyMeta,
          periodKey.isAcceptableOrUnknown(data['period_key']!, _periodKeyMeta));
    } else if (isInserting) {
      context.missing(_periodKeyMeta);
    }
    if (data.containsKey('logical_date')) {
      context.handle(
          _logicalDateMeta,
          logicalDate.isAcceptableOrUnknown(
              data['logical_date']!, _logicalDateMeta));
    } else if (isInserting) {
      context.missing(_logicalDateMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {itemId, periodKey},
      ];
  @override
  TodoCompletionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TodoCompletionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      itemId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}item_id'])!,
      periodKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}period_key'])!,
      logicalDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}logical_date'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}completed_at'])!,
    );
  }

  @override
  $TodoCompletionsTable createAlias(String alias) {
    return $TodoCompletionsTable(attachedDatabase, alias);
  }
}

class TodoCompletionRow extends DataClass
    implements Insertable<TodoCompletionRow> {
  final int id;
  final int itemId;
  final String periodKey;
  final String logicalDate;
  final int completedAt;
  const TodoCompletionRow(
      {required this.id,
      required this.itemId,
      required this.periodKey,
      required this.logicalDate,
      required this.completedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_id'] = Variable<int>(itemId);
    map['period_key'] = Variable<String>(periodKey);
    map['logical_date'] = Variable<String>(logicalDate);
    map['completed_at'] = Variable<int>(completedAt);
    return map;
  }

  TodoCompletionsCompanion toCompanion(bool nullToAbsent) {
    return TodoCompletionsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      periodKey: Value(periodKey),
      logicalDate: Value(logicalDate),
      completedAt: Value(completedAt),
    );
  }

  factory TodoCompletionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TodoCompletionRow(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<int>(json['itemId']),
      periodKey: serializer.fromJson<String>(json['periodKey']),
      logicalDate: serializer.fromJson<String>(json['logicalDate']),
      completedAt: serializer.fromJson<int>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<int>(itemId),
      'periodKey': serializer.toJson<String>(periodKey),
      'logicalDate': serializer.toJson<String>(logicalDate),
      'completedAt': serializer.toJson<int>(completedAt),
    };
  }

  TodoCompletionRow copyWith(
          {int? id,
          int? itemId,
          String? periodKey,
          String? logicalDate,
          int? completedAt}) =>
      TodoCompletionRow(
        id: id ?? this.id,
        itemId: itemId ?? this.itemId,
        periodKey: periodKey ?? this.periodKey,
        logicalDate: logicalDate ?? this.logicalDate,
        completedAt: completedAt ?? this.completedAt,
      );
  TodoCompletionRow copyWithCompanion(TodoCompletionsCompanion data) {
    return TodoCompletionRow(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      periodKey: data.periodKey.present ? data.periodKey.value : this.periodKey,
      logicalDate:
          data.logicalDate.present ? data.logicalDate.value : this.logicalDate,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TodoCompletionRow(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('periodKey: $periodKey, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, itemId, periodKey, logicalDate, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TodoCompletionRow &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.periodKey == this.periodKey &&
          other.logicalDate == this.logicalDate &&
          other.completedAt == this.completedAt);
}

class TodoCompletionsCompanion extends UpdateCompanion<TodoCompletionRow> {
  final Value<int> id;
  final Value<int> itemId;
  final Value<String> periodKey;
  final Value<String> logicalDate;
  final Value<int> completedAt;
  const TodoCompletionsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.periodKey = const Value.absent(),
    this.logicalDate = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  TodoCompletionsCompanion.insert({
    this.id = const Value.absent(),
    required int itemId,
    required String periodKey,
    required String logicalDate,
    required int completedAt,
  })  : itemId = Value(itemId),
        periodKey = Value(periodKey),
        logicalDate = Value(logicalDate),
        completedAt = Value(completedAt);
  static Insertable<TodoCompletionRow> custom({
    Expression<int>? id,
    Expression<int>? itemId,
    Expression<String>? periodKey,
    Expression<String>? logicalDate,
    Expression<int>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (periodKey != null) 'period_key': periodKey,
      if (logicalDate != null) 'logical_date': logicalDate,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  TodoCompletionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? itemId,
      Value<String>? periodKey,
      Value<String>? logicalDate,
      Value<int>? completedAt}) {
    return TodoCompletionsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      periodKey: periodKey ?? this.periodKey,
      logicalDate: logicalDate ?? this.logicalDate,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (periodKey.present) {
      map['period_key'] = Variable<String>(periodKey.value);
    }
    if (logicalDate.present) {
      map['logical_date'] = Variable<String>(logicalDate.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodoCompletionsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('periodKey: $periodKey, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class $TodoGoalsTable extends TodoGoals
    with TableInfo<$TodoGoalsTable, TodoGoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodoGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _targetDateKeyMeta =
      const VerificationMeta('targetDateKey');
  @override
  late final GeneratedColumn<String> targetDateKey = GeneratedColumn<String>(
      'target_date_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('active'));
  static const VerificationMeta _reminderModeMeta =
      const VerificationMeta('reminderMode');
  @override
  late final GeneratedColumn<String> reminderMode = GeneratedColumn<String>(
      'reminder_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _reminderHourMeta =
      const VerificationMeta('reminderHour');
  @override
  late final GeneratedColumn<int> reminderHour = GeneratedColumn<int>(
      'reminder_hour', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _reminderMinuteMeta =
      const VerificationMeta('reminderMinute');
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
      'reminder_minute', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _reminderWeekdaysMeta =
      const VerificationMeta('reminderWeekdays');
  @override
  late final GeneratedColumn<String> reminderWeekdays = GeneratedColumn<String>(
      'reminder_weekdays', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reminderIntervalMinutesMeta =
      const VerificationMeta('reminderIntervalMinutes');
  @override
  late final GeneratedColumn<int> reminderIntervalMinutes =
      GeneratedColumn<int>('reminder_interval_minutes', aliasedName, true,
          type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _activeWindowStartMeta =
      const VerificationMeta('activeWindowStart');
  @override
  late final GeneratedColumn<int> activeWindowStart = GeneratedColumn<int>(
      'active_window_start', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _activeWindowEndMeta =
      const VerificationMeta('activeWindowEnd');
  @override
  late final GeneratedColumn<int> activeWindowEnd = GeneratedColumn<int>(
      'active_window_end', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _snoozedUntilMeta =
      const VerificationMeta('snoozedUntil');
  @override
  late final GeneratedColumn<int> snoozedUntil = GeneratedColumn<int>(
      'snoozed_until', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _manualProgressMeta =
      const VerificationMeta('manualProgress');
  @override
  late final GeneratedColumn<int> manualProgress = GeneratedColumn<int>(
      'manual_progress', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _milestonesJsonMeta =
      const VerificationMeta('milestonesJson');
  @override
  late final GeneratedColumn<String> milestonesJson = GeneratedColumn<String>(
      'milestones_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        description,
        targetDateKey,
        status,
        reminderMode,
        reminderHour,
        reminderMinute,
        reminderWeekdays,
        reminderIntervalMinutes,
        activeWindowStart,
        activeWindowEnd,
        snoozedUntil,
        sortOrder,
        createdAt,
        updatedAt,
        manualProgress,
        milestonesJson
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'todo_goals';
  @override
  VerificationContext validateIntegrity(Insertable<TodoGoalRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('target_date_key')) {
      context.handle(
          _targetDateKeyMeta,
          targetDateKey.isAcceptableOrUnknown(
              data['target_date_key']!, _targetDateKeyMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('reminder_mode')) {
      context.handle(
          _reminderModeMeta,
          reminderMode.isAcceptableOrUnknown(
              data['reminder_mode']!, _reminderModeMeta));
    }
    if (data.containsKey('reminder_hour')) {
      context.handle(
          _reminderHourMeta,
          reminderHour.isAcceptableOrUnknown(
              data['reminder_hour']!, _reminderHourMeta));
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
          _reminderMinuteMeta,
          reminderMinute.isAcceptableOrUnknown(
              data['reminder_minute']!, _reminderMinuteMeta));
    }
    if (data.containsKey('reminder_weekdays')) {
      context.handle(
          _reminderWeekdaysMeta,
          reminderWeekdays.isAcceptableOrUnknown(
              data['reminder_weekdays']!, _reminderWeekdaysMeta));
    }
    if (data.containsKey('reminder_interval_minutes')) {
      context.handle(
          _reminderIntervalMinutesMeta,
          reminderIntervalMinutes.isAcceptableOrUnknown(
              data['reminder_interval_minutes']!,
              _reminderIntervalMinutesMeta));
    }
    if (data.containsKey('active_window_start')) {
      context.handle(
          _activeWindowStartMeta,
          activeWindowStart.isAcceptableOrUnknown(
              data['active_window_start']!, _activeWindowStartMeta));
    }
    if (data.containsKey('active_window_end')) {
      context.handle(
          _activeWindowEndMeta,
          activeWindowEnd.isAcceptableOrUnknown(
              data['active_window_end']!, _activeWindowEndMeta));
    }
    if (data.containsKey('snoozed_until')) {
      context.handle(
          _snoozedUntilMeta,
          snoozedUntil.isAcceptableOrUnknown(
              data['snoozed_until']!, _snoozedUntilMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('manual_progress')) {
      context.handle(
          _manualProgressMeta,
          manualProgress.isAcceptableOrUnknown(
              data['manual_progress']!, _manualProgressMeta));
    }
    if (data.containsKey('milestones_json')) {
      context.handle(
          _milestonesJsonMeta,
          milestonesJson.isAcceptableOrUnknown(
              data['milestones_json']!, _milestonesJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TodoGoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TodoGoalRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      targetDateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}target_date_key']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      reminderMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reminder_mode'])!,
      reminderHour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_hour']),
      reminderMinute: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_minute']),
      reminderWeekdays: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}reminder_weekdays']),
      reminderIntervalMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}reminder_interval_minutes']),
      activeWindowStart: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}active_window_start']),
      activeWindowEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}active_window_end']),
      snoozedUntil: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}snoozed_until']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      manualProgress: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}manual_progress']),
      milestonesJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}milestones_json']),
    );
  }

  @override
  $TodoGoalsTable createAlias(String alias) {
    return $TodoGoalsTable(attachedDatabase, alias);
  }
}

class TodoGoalRow extends DataClass implements Insertable<TodoGoalRow> {
  final int id;
  final String title;
  final String? description;
  final String? targetDateKey;
  final String status;
  final String reminderMode;
  final int? reminderHour;
  final int? reminderMinute;
  final String? reminderWeekdays;
  final int? reminderIntervalMinutes;
  final int? activeWindowStart;
  final int? activeWindowEnd;
  final int? snoozedUntil;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;

  /// User-set progress percentage (0-100). Null keeps the elapsed-time estimate.
  final int? manualProgress;

  /// JSON array of milestone objects: [{id, title, done}].
  final String? milestonesJson;
  const TodoGoalRow(
      {required this.id,
      required this.title,
      this.description,
      this.targetDateKey,
      required this.status,
      required this.reminderMode,
      this.reminderHour,
      this.reminderMinute,
      this.reminderWeekdays,
      this.reminderIntervalMinutes,
      this.activeWindowStart,
      this.activeWindowEnd,
      this.snoozedUntil,
      required this.sortOrder,
      required this.createdAt,
      required this.updatedAt,
      this.manualProgress,
      this.milestonesJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || targetDateKey != null) {
      map['target_date_key'] = Variable<String>(targetDateKey);
    }
    map['status'] = Variable<String>(status);
    map['reminder_mode'] = Variable<String>(reminderMode);
    if (!nullToAbsent || reminderHour != null) {
      map['reminder_hour'] = Variable<int>(reminderHour);
    }
    if (!nullToAbsent || reminderMinute != null) {
      map['reminder_minute'] = Variable<int>(reminderMinute);
    }
    if (!nullToAbsent || reminderWeekdays != null) {
      map['reminder_weekdays'] = Variable<String>(reminderWeekdays);
    }
    if (!nullToAbsent || reminderIntervalMinutes != null) {
      map['reminder_interval_minutes'] = Variable<int>(reminderIntervalMinutes);
    }
    if (!nullToAbsent || activeWindowStart != null) {
      map['active_window_start'] = Variable<int>(activeWindowStart);
    }
    if (!nullToAbsent || activeWindowEnd != null) {
      map['active_window_end'] = Variable<int>(activeWindowEnd);
    }
    if (!nullToAbsent || snoozedUntil != null) {
      map['snoozed_until'] = Variable<int>(snoozedUntil);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || manualProgress != null) {
      map['manual_progress'] = Variable<int>(manualProgress);
    }
    if (!nullToAbsent || milestonesJson != null) {
      map['milestones_json'] = Variable<String>(milestonesJson);
    }
    return map;
  }

  TodoGoalsCompanion toCompanion(bool nullToAbsent) {
    return TodoGoalsCompanion(
      id: Value(id),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      targetDateKey: targetDateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDateKey),
      status: Value(status),
      reminderMode: Value(reminderMode),
      reminderHour: reminderHour == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderHour),
      reminderMinute: reminderMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinute),
      reminderWeekdays: reminderWeekdays == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderWeekdays),
      reminderIntervalMinutes: reminderIntervalMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderIntervalMinutes),
      activeWindowStart: activeWindowStart == null && nullToAbsent
          ? const Value.absent()
          : Value(activeWindowStart),
      activeWindowEnd: activeWindowEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(activeWindowEnd),
      snoozedUntil: snoozedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozedUntil),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      manualProgress: manualProgress == null && nullToAbsent
          ? const Value.absent()
          : Value(manualProgress),
      milestonesJson: milestonesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(milestonesJson),
    );
  }

  factory TodoGoalRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TodoGoalRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      targetDateKey: serializer.fromJson<String?>(json['targetDateKey']),
      status: serializer.fromJson<String>(json['status']),
      reminderMode: serializer.fromJson<String>(json['reminderMode']),
      reminderHour: serializer.fromJson<int?>(json['reminderHour']),
      reminderMinute: serializer.fromJson<int?>(json['reminderMinute']),
      reminderWeekdays: serializer.fromJson<String?>(json['reminderWeekdays']),
      reminderIntervalMinutes:
          serializer.fromJson<int?>(json['reminderIntervalMinutes']),
      activeWindowStart: serializer.fromJson<int?>(json['activeWindowStart']),
      activeWindowEnd: serializer.fromJson<int?>(json['activeWindowEnd']),
      snoozedUntil: serializer.fromJson<int?>(json['snoozedUntil']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      manualProgress: serializer.fromJson<int?>(json['manualProgress']),
      milestonesJson: serializer.fromJson<String?>(json['milestonesJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'targetDateKey': serializer.toJson<String?>(targetDateKey),
      'status': serializer.toJson<String>(status),
      'reminderMode': serializer.toJson<String>(reminderMode),
      'reminderHour': serializer.toJson<int?>(reminderHour),
      'reminderMinute': serializer.toJson<int?>(reminderMinute),
      'reminderWeekdays': serializer.toJson<String?>(reminderWeekdays),
      'reminderIntervalMinutes':
          serializer.toJson<int?>(reminderIntervalMinutes),
      'activeWindowStart': serializer.toJson<int?>(activeWindowStart),
      'activeWindowEnd': serializer.toJson<int?>(activeWindowEnd),
      'snoozedUntil': serializer.toJson<int?>(snoozedUntil),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'manualProgress': serializer.toJson<int?>(manualProgress),
      'milestonesJson': serializer.toJson<String?>(milestonesJson),
    };
  }

  TodoGoalRow copyWith(
          {int? id,
          String? title,
          Value<String?> description = const Value.absent(),
          Value<String?> targetDateKey = const Value.absent(),
          String? status,
          String? reminderMode,
          Value<int?> reminderHour = const Value.absent(),
          Value<int?> reminderMinute = const Value.absent(),
          Value<String?> reminderWeekdays = const Value.absent(),
          Value<int?> reminderIntervalMinutes = const Value.absent(),
          Value<int?> activeWindowStart = const Value.absent(),
          Value<int?> activeWindowEnd = const Value.absent(),
          Value<int?> snoozedUntil = const Value.absent(),
          int? sortOrder,
          int? createdAt,
          int? updatedAt,
          Value<int?> manualProgress = const Value.absent(),
          Value<String?> milestonesJson = const Value.absent()}) =>
      TodoGoalRow(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description.present ? description.value : this.description,
        targetDateKey:
            targetDateKey.present ? targetDateKey.value : this.targetDateKey,
        status: status ?? this.status,
        reminderMode: reminderMode ?? this.reminderMode,
        reminderHour:
            reminderHour.present ? reminderHour.value : this.reminderHour,
        reminderMinute:
            reminderMinute.present ? reminderMinute.value : this.reminderMinute,
        reminderWeekdays: reminderWeekdays.present
            ? reminderWeekdays.value
            : this.reminderWeekdays,
        reminderIntervalMinutes: reminderIntervalMinutes.present
            ? reminderIntervalMinutes.value
            : this.reminderIntervalMinutes,
        activeWindowStart: activeWindowStart.present
            ? activeWindowStart.value
            : this.activeWindowStart,
        activeWindowEnd: activeWindowEnd.present
            ? activeWindowEnd.value
            : this.activeWindowEnd,
        snoozedUntil:
            snoozedUntil.present ? snoozedUntil.value : this.snoozedUntil,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        manualProgress:
            manualProgress.present ? manualProgress.value : this.manualProgress,
        milestonesJson:
            milestonesJson.present ? milestonesJson.value : this.milestonesJson,
      );
  TodoGoalRow copyWithCompanion(TodoGoalsCompanion data) {
    return TodoGoalRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description:
          data.description.present ? data.description.value : this.description,
      targetDateKey: data.targetDateKey.present
          ? data.targetDateKey.value
          : this.targetDateKey,
      status: data.status.present ? data.status.value : this.status,
      reminderMode: data.reminderMode.present
          ? data.reminderMode.value
          : this.reminderMode,
      reminderHour: data.reminderHour.present
          ? data.reminderHour.value
          : this.reminderHour,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
      reminderWeekdays: data.reminderWeekdays.present
          ? data.reminderWeekdays.value
          : this.reminderWeekdays,
      reminderIntervalMinutes: data.reminderIntervalMinutes.present
          ? data.reminderIntervalMinutes.value
          : this.reminderIntervalMinutes,
      activeWindowStart: data.activeWindowStart.present
          ? data.activeWindowStart.value
          : this.activeWindowStart,
      activeWindowEnd: data.activeWindowEnd.present
          ? data.activeWindowEnd.value
          : this.activeWindowEnd,
      snoozedUntil: data.snoozedUntil.present
          ? data.snoozedUntil.value
          : this.snoozedUntil,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      manualProgress: data.manualProgress.present
          ? data.manualProgress.value
          : this.manualProgress,
      milestonesJson: data.milestonesJson.present
          ? data.milestonesJson.value
          : this.milestonesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TodoGoalRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('targetDateKey: $targetDateKey, ')
          ..write('status: $status, ')
          ..write('reminderMode: $reminderMode, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('reminderWeekdays: $reminderWeekdays, ')
          ..write('reminderIntervalMinutes: $reminderIntervalMinutes, ')
          ..write('activeWindowStart: $activeWindowStart, ')
          ..write('activeWindowEnd: $activeWindowEnd, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('manualProgress: $manualProgress, ')
          ..write('milestonesJson: $milestonesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      title,
      description,
      targetDateKey,
      status,
      reminderMode,
      reminderHour,
      reminderMinute,
      reminderWeekdays,
      reminderIntervalMinutes,
      activeWindowStart,
      activeWindowEnd,
      snoozedUntil,
      sortOrder,
      createdAt,
      updatedAt,
      manualProgress,
      milestonesJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TodoGoalRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.targetDateKey == this.targetDateKey &&
          other.status == this.status &&
          other.reminderMode == this.reminderMode &&
          other.reminderHour == this.reminderHour &&
          other.reminderMinute == this.reminderMinute &&
          other.reminderWeekdays == this.reminderWeekdays &&
          other.reminderIntervalMinutes == this.reminderIntervalMinutes &&
          other.activeWindowStart == this.activeWindowStart &&
          other.activeWindowEnd == this.activeWindowEnd &&
          other.snoozedUntil == this.snoozedUntil &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.manualProgress == this.manualProgress &&
          other.milestonesJson == this.milestonesJson);
}

class TodoGoalsCompanion extends UpdateCompanion<TodoGoalRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> targetDateKey;
  final Value<String> status;
  final Value<String> reminderMode;
  final Value<int?> reminderHour;
  final Value<int?> reminderMinute;
  final Value<String?> reminderWeekdays;
  final Value<int?> reminderIntervalMinutes;
  final Value<int?> activeWindowStart;
  final Value<int?> activeWindowEnd;
  final Value<int?> snoozedUntil;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> manualProgress;
  final Value<String?> milestonesJson;
  const TodoGoalsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.targetDateKey = const Value.absent(),
    this.status = const Value.absent(),
    this.reminderMode = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.reminderWeekdays = const Value.absent(),
    this.reminderIntervalMinutes = const Value.absent(),
    this.activeWindowStart = const Value.absent(),
    this.activeWindowEnd = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.manualProgress = const Value.absent(),
    this.milestonesJson = const Value.absent(),
  });
  TodoGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.targetDateKey = const Value.absent(),
    this.status = const Value.absent(),
    this.reminderMode = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.reminderWeekdays = const Value.absent(),
    this.reminderIntervalMinutes = const Value.absent(),
    this.activeWindowStart = const Value.absent(),
    this.activeWindowEnd = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.manualProgress = const Value.absent(),
    this.milestonesJson = const Value.absent(),
  })  : title = Value(title),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<TodoGoalRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? targetDateKey,
    Expression<String>? status,
    Expression<String>? reminderMode,
    Expression<int>? reminderHour,
    Expression<int>? reminderMinute,
    Expression<String>? reminderWeekdays,
    Expression<int>? reminderIntervalMinutes,
    Expression<int>? activeWindowStart,
    Expression<int>? activeWindowEnd,
    Expression<int>? snoozedUntil,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? manualProgress,
    Expression<String>? milestonesJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (targetDateKey != null) 'target_date_key': targetDateKey,
      if (status != null) 'status': status,
      if (reminderMode != null) 'reminder_mode': reminderMode,
      if (reminderHour != null) 'reminder_hour': reminderHour,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (reminderWeekdays != null) 'reminder_weekdays': reminderWeekdays,
      if (reminderIntervalMinutes != null)
        'reminder_interval_minutes': reminderIntervalMinutes,
      if (activeWindowStart != null) 'active_window_start': activeWindowStart,
      if (activeWindowEnd != null) 'active_window_end': activeWindowEnd,
      if (snoozedUntil != null) 'snoozed_until': snoozedUntil,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (manualProgress != null) 'manual_progress': manualProgress,
      if (milestonesJson != null) 'milestones_json': milestonesJson,
    });
  }

  TodoGoalsCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<String?>? description,
      Value<String?>? targetDateKey,
      Value<String>? status,
      Value<String>? reminderMode,
      Value<int?>? reminderHour,
      Value<int?>? reminderMinute,
      Value<String?>? reminderWeekdays,
      Value<int?>? reminderIntervalMinutes,
      Value<int?>? activeWindowStart,
      Value<int?>? activeWindowEnd,
      Value<int?>? snoozedUntil,
      Value<int>? sortOrder,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int?>? manualProgress,
      Value<String?>? milestonesJson}) {
    return TodoGoalsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetDateKey: targetDateKey ?? this.targetDateKey,
      status: status ?? this.status,
      reminderMode: reminderMode ?? this.reminderMode,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderWeekdays: reminderWeekdays ?? this.reminderWeekdays,
      reminderIntervalMinutes:
          reminderIntervalMinutes ?? this.reminderIntervalMinutes,
      activeWindowStart: activeWindowStart ?? this.activeWindowStart,
      activeWindowEnd: activeWindowEnd ?? this.activeWindowEnd,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      manualProgress: manualProgress ?? this.manualProgress,
      milestonesJson: milestonesJson ?? this.milestonesJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (targetDateKey.present) {
      map['target_date_key'] = Variable<String>(targetDateKey.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (reminderMode.present) {
      map['reminder_mode'] = Variable<String>(reminderMode.value);
    }
    if (reminderHour.present) {
      map['reminder_hour'] = Variable<int>(reminderHour.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (reminderWeekdays.present) {
      map['reminder_weekdays'] = Variable<String>(reminderWeekdays.value);
    }
    if (reminderIntervalMinutes.present) {
      map['reminder_interval_minutes'] =
          Variable<int>(reminderIntervalMinutes.value);
    }
    if (activeWindowStart.present) {
      map['active_window_start'] = Variable<int>(activeWindowStart.value);
    }
    if (activeWindowEnd.present) {
      map['active_window_end'] = Variable<int>(activeWindowEnd.value);
    }
    if (snoozedUntil.present) {
      map['snoozed_until'] = Variable<int>(snoozedUntil.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (manualProgress.present) {
      map['manual_progress'] = Variable<int>(manualProgress.value);
    }
    if (milestonesJson.present) {
      map['milestones_json'] = Variable<String>(milestonesJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodoGoalsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('targetDateKey: $targetDateKey, ')
          ..write('status: $status, ')
          ..write('reminderMode: $reminderMode, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('reminderWeekdays: $reminderWeekdays, ')
          ..write('reminderIntervalMinutes: $reminderIntervalMinutes, ')
          ..write('activeWindowStart: $activeWindowStart, ')
          ..write('activeWindowEnd: $activeWindowEnd, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('manualProgress: $manualProgress, ')
          ..write('milestonesJson: $milestonesJson')
          ..write(')'))
        .toString();
  }
}

class $GoalCardsTable extends GoalCards
    with TableInfo<$GoalCardsTable, GoalCardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
      'goal_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
      'card_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [goalId, cardId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_cards';
  @override
  VerificationContext validateIntegrity(Insertable<GoalCardRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta,
          goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(_cardIdMeta,
          cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta));
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {goalId, cardId};
  @override
  GoalCardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalCardRow(
      goalId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}goal_id'])!,
      cardId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $GoalCardsTable createAlias(String alias) {
    return $GoalCardsTable(attachedDatabase, alias);
  }
}

class GoalCardRow extends DataClass implements Insertable<GoalCardRow> {
  final int goalId;
  final String cardId;
  final int createdAt;
  const GoalCardRow(
      {required this.goalId, required this.cardId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['goal_id'] = Variable<int>(goalId);
    map['card_id'] = Variable<String>(cardId);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  GoalCardsCompanion toCompanion(bool nullToAbsent) {
    return GoalCardsCompanion(
      goalId: Value(goalId),
      cardId: Value(cardId),
      createdAt: Value(createdAt),
    );
  }

  factory GoalCardRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalCardRow(
      goalId: serializer.fromJson<int>(json['goalId']),
      cardId: serializer.fromJson<String>(json['cardId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'goalId': serializer.toJson<int>(goalId),
      'cardId': serializer.toJson<String>(cardId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  GoalCardRow copyWith({int? goalId, String? cardId, int? createdAt}) =>
      GoalCardRow(
        goalId: goalId ?? this.goalId,
        cardId: cardId ?? this.cardId,
        createdAt: createdAt ?? this.createdAt,
      );
  GoalCardRow copyWithCompanion(GoalCardsCompanion data) {
    return GoalCardRow(
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalCardRow(')
          ..write('goalId: $goalId, ')
          ..write('cardId: $cardId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(goalId, cardId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalCardRow &&
          other.goalId == this.goalId &&
          other.cardId == this.cardId &&
          other.createdAt == this.createdAt);
}

class GoalCardsCompanion extends UpdateCompanion<GoalCardRow> {
  final Value<int> goalId;
  final Value<String> cardId;
  final Value<int> createdAt;
  final Value<int> rowid;
  const GoalCardsCompanion({
    this.goalId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalCardsCompanion.insert({
    required int goalId,
    required String cardId,
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : goalId = Value(goalId),
        cardId = Value(cardId),
        createdAt = Value(createdAt);
  static Insertable<GoalCardRow> custom({
    Expression<int>? goalId,
    Expression<String>? cardId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (goalId != null) 'goal_id': goalId,
      if (cardId != null) 'card_id': cardId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalCardsCompanion copyWith(
      {Value<int>? goalId,
      Value<String>? cardId,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return GoalCardsCompanion(
      goalId: goalId ?? this.goalId,
      cardId: cardId ?? this.cardId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalCardsCompanion(')
          ..write('goalId: $goalId, ')
          ..write('cardId: $cardId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $KvStoreTable kvStore = $KvStoreTable(this);
  late final $AgentActivityMessagesTable agentActivityMessages =
      $AgentActivityMessagesTable(this);
  late final $CardCacheTable cardCache = $CardCacheTable(this);
  late final $SystemActionsTable systemActions = $SystemActionsTable(this);
  late final $ClarificationRequestsTable clarificationRequests =
      $ClarificationRequestsTable(this);
  late final $PersonaChatMessagesTable personaChatMessages =
      $PersonaChatMessagesTable(this);
  late final $PersonaChatReplyCursorsTable personaChatReplyCursors =
      $PersonaChatReplyCursorsTable(this);
  late final $UserNotificationsTable userNotifications =
      $UserNotificationsTable(this);
  late final $TodoItemsTable todoItems = $TodoItemsTable(this);
  late final $TodoCompletionsTable todoCompletions =
      $TodoCompletionsTable(this);
  late final $TodoGoalsTable todoGoals = $TodoGoalsTable(this);
  late final $GoalCardsTable goalCards = $GoalCardsTable(this);
  late final CardDao cardDao = CardDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        tasks,
        kvStore,
        agentActivityMessages,
        cardCache,
        systemActions,
        clarificationRequests,
        personaChatMessages,
        personaChatReplyCursors,
        userNotifications,
        todoItems,
        todoCompletions,
        todoGoals,
        goalCards
      ];
}

typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  required String type,
  Value<String?> payload,
  Value<String?> runId,
  required String status,
  Value<int> priority,
  Value<int?> createdAt,
  Value<int?> scheduledAt,
  Value<int?> completedAt,
  Value<int?> updatedAt,
  Value<int> retryCount,
  Value<int> maxRetries,
  Value<String?> error,
  Value<String?> result,
  Value<String?> bizId,
  Value<String?> dependencies,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<String> type,
  Value<String?> payload,
  Value<String?> runId,
  Value<String> status,
  Value<int> priority,
  Value<int?> createdAt,
  Value<int?> scheduledAt,
  Value<int?> completedAt,
  Value<int?> updatedAt,
  Value<int> retryCount,
  Value<int> maxRetries,
  Value<String?> error,
  Value<String?> result,
  Value<String?> bizId,
  Value<String?> dependencies,
  Value<int> rowid,
});

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get runId => $composableBuilder(
      column: $table.runId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get scheduledAt => $composableBuilder(
      column: $table.scheduledAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get error => $composableBuilder(
      column: $table.error, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get result => $composableBuilder(
      column: $table.result, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bizId => $composableBuilder(
      column: $table.bizId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dependencies => $composableBuilder(
      column: $table.dependencies, builder: (column) => ColumnFilters(column));
}

class $$TasksTableOrderingComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get runId => $composableBuilder(
      column: $table.runId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get scheduledAt => $composableBuilder(
      column: $table.scheduledAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get error => $composableBuilder(
      column: $table.error, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get result => $composableBuilder(
      column: $table.result, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bizId => $composableBuilder(
      column: $table.bizId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dependencies => $composableBuilder(
      column: $table.dependencies,
      builder: (column) => ColumnOrderings(column));
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get runId =>
      $composableBuilder(column: $table.runId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get scheduledAt => $composableBuilder(
      column: $table.scheduledAt, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<String> get bizId =>
      $composableBuilder(column: $table.bizId, builder: (column) => column);

  GeneratedColumn<String> get dependencies => $composableBuilder(
      column: $table.dependencies, builder: (column) => column);
}

class $$TasksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TasksTable,
    Task,
    $$TasksTableFilterComposer,
    $$TasksTableOrderingComposer,
    $$TasksTableAnnotationComposer,
    $$TasksTableCreateCompanionBuilder,
    $$TasksTableUpdateCompanionBuilder,
    (Task, BaseReferences<_$AppDatabase, $TasksTable, Task>),
    Task,
    PrefetchHooks Function()> {
  $$TasksTableTableManager(_$AppDatabase db, $TasksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> payload = const Value.absent(),
            Value<String?> runId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> priority = const Value.absent(),
            Value<int?> createdAt = const Value.absent(),
            Value<int?> scheduledAt = const Value.absent(),
            Value<int?> completedAt = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<int> maxRetries = const Value.absent(),
            Value<String?> error = const Value.absent(),
            Value<String?> result = const Value.absent(),
            Value<String?> bizId = const Value.absent(),
            Value<String?> dependencies = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TasksCompanion(
            id: id,
            type: type,
            payload: payload,
            runId: runId,
            status: status,
            priority: priority,
            createdAt: createdAt,
            scheduledAt: scheduledAt,
            completedAt: completedAt,
            updatedAt: updatedAt,
            retryCount: retryCount,
            maxRetries: maxRetries,
            error: error,
            result: result,
            bizId: bizId,
            dependencies: dependencies,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String type,
            Value<String?> payload = const Value.absent(),
            Value<String?> runId = const Value.absent(),
            required String status,
            Value<int> priority = const Value.absent(),
            Value<int?> createdAt = const Value.absent(),
            Value<int?> scheduledAt = const Value.absent(),
            Value<int?> completedAt = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<int> maxRetries = const Value.absent(),
            Value<String?> error = const Value.absent(),
            Value<String?> result = const Value.absent(),
            Value<String?> bizId = const Value.absent(),
            Value<String?> dependencies = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TasksCompanion.insert(
            id: id,
            type: type,
            payload: payload,
            runId: runId,
            status: status,
            priority: priority,
            createdAt: createdAt,
            scheduledAt: scheduledAt,
            completedAt: completedAt,
            updatedAt: updatedAt,
            retryCount: retryCount,
            maxRetries: maxRetries,
            error: error,
            result: result,
            bizId: bizId,
            dependencies: dependencies,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TasksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TasksTable,
    Task,
    $$TasksTableFilterComposer,
    $$TasksTableOrderingComposer,
    $$TasksTableAnnotationComposer,
    $$TasksTableCreateCompanionBuilder,
    $$TasksTableUpdateCompanionBuilder,
    (Task, BaseReferences<_$AppDatabase, $TasksTable, Task>),
    Task,
    PrefetchHooks Function()>;
typedef $$KvStoreTableCreateCompanionBuilder = KvStoreCompanion Function({
  required String key,
  Value<String?> value,
  Value<String?> bucket,
  Value<int?> updatedAt,
  Value<int> rowid,
});
typedef $$KvStoreTableUpdateCompanionBuilder = KvStoreCompanion Function({
  Value<String> key,
  Value<String?> value,
  Value<String?> bucket,
  Value<int?> updatedAt,
  Value<int> rowid,
});

class $$KvStoreTableFilterComposer
    extends Composer<_$AppDatabase, $KvStoreTable> {
  $$KvStoreTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bucket => $composableBuilder(
      column: $table.bucket, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$KvStoreTableOrderingComposer
    extends Composer<_$AppDatabase, $KvStoreTable> {
  $$KvStoreTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bucket => $composableBuilder(
      column: $table.bucket, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$KvStoreTableAnnotationComposer
    extends Composer<_$AppDatabase, $KvStoreTable> {
  $$KvStoreTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get bucket =>
      $composableBuilder(column: $table.bucket, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$KvStoreTableTableManager extends RootTableManager<
    _$AppDatabase,
    $KvStoreTable,
    KvStoreData,
    $$KvStoreTableFilterComposer,
    $$KvStoreTableOrderingComposer,
    $$KvStoreTableAnnotationComposer,
    $$KvStoreTableCreateCompanionBuilder,
    $$KvStoreTableUpdateCompanionBuilder,
    (KvStoreData, BaseReferences<_$AppDatabase, $KvStoreTable, KvStoreData>),
    KvStoreData,
    PrefetchHooks Function()> {
  $$KvStoreTableTableManager(_$AppDatabase db, $KvStoreTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KvStoreTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KvStoreTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KvStoreTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String?> value = const Value.absent(),
            Value<String?> bucket = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              KvStoreCompanion(
            key: key,
            value: value,
            bucket: bucket,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            Value<String?> value = const Value.absent(),
            Value<String?> bucket = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              KvStoreCompanion.insert(
            key: key,
            value: value,
            bucket: bucket,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$KvStoreTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $KvStoreTable,
    KvStoreData,
    $$KvStoreTableFilterComposer,
    $$KvStoreTableOrderingComposer,
    $$KvStoreTableAnnotationComposer,
    $$KvStoreTableCreateCompanionBuilder,
    $$KvStoreTableUpdateCompanionBuilder,
    (KvStoreData, BaseReferences<_$AppDatabase, $KvStoreTable, KvStoreData>),
    KvStoreData,
    PrefetchHooks Function()>;
typedef $$AgentActivityMessagesTableCreateCompanionBuilder
    = AgentActivityMessagesCompanion Function({
  Value<int> id,
  required String type,
  required String title,
  Value<String?> content,
  Value<String?> icon,
  Value<String> agentName,
  Value<String?> agentId,
  Value<String?> scene,
  Value<String?> sceneId,
  Value<String?> userId,
  required DateTime timestamp,
});
typedef $$AgentActivityMessagesTableUpdateCompanionBuilder
    = AgentActivityMessagesCompanion Function({
  Value<int> id,
  Value<String> type,
  Value<String> title,
  Value<String?> content,
  Value<String?> icon,
  Value<String> agentName,
  Value<String?> agentId,
  Value<String?> scene,
  Value<String?> sceneId,
  Value<String?> userId,
  Value<DateTime> timestamp,
});

class $$AgentActivityMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $AgentActivityMessagesTable> {
  $$AgentActivityMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get agentName => $composableBuilder(
      column: $table.agentName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get agentId => $composableBuilder(
      column: $table.agentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scene => $composableBuilder(
      column: $table.scene, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sceneId => $composableBuilder(
      column: $table.sceneId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));
}

class $$AgentActivityMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $AgentActivityMessagesTable> {
  $$AgentActivityMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get agentName => $composableBuilder(
      column: $table.agentName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get agentId => $composableBuilder(
      column: $table.agentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scene => $composableBuilder(
      column: $table.scene, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sceneId => $composableBuilder(
      column: $table.sceneId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));
}

class $$AgentActivityMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AgentActivityMessagesTable> {
  $$AgentActivityMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get agentName =>
      $composableBuilder(column: $table.agentName, builder: (column) => column);

  GeneratedColumn<String> get agentId =>
      $composableBuilder(column: $table.agentId, builder: (column) => column);

  GeneratedColumn<String> get scene =>
      $composableBuilder(column: $table.scene, builder: (column) => column);

  GeneratedColumn<String> get sceneId =>
      $composableBuilder(column: $table.sceneId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);
}

class $$AgentActivityMessagesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AgentActivityMessagesTable,
    AgentActivityMessage,
    $$AgentActivityMessagesTableFilterComposer,
    $$AgentActivityMessagesTableOrderingComposer,
    $$AgentActivityMessagesTableAnnotationComposer,
    $$AgentActivityMessagesTableCreateCompanionBuilder,
    $$AgentActivityMessagesTableUpdateCompanionBuilder,
    (
      AgentActivityMessage,
      BaseReferences<_$AppDatabase, $AgentActivityMessagesTable,
          AgentActivityMessage>
    ),
    AgentActivityMessage,
    PrefetchHooks Function()> {
  $$AgentActivityMessagesTableTableManager(
      _$AppDatabase db, $AgentActivityMessagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AgentActivityMessagesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$AgentActivityMessagesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AgentActivityMessagesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> content = const Value.absent(),
            Value<String?> icon = const Value.absent(),
            Value<String> agentName = const Value.absent(),
            Value<String?> agentId = const Value.absent(),
            Value<String?> scene = const Value.absent(),
            Value<String?> sceneId = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
          }) =>
              AgentActivityMessagesCompanion(
            id: id,
            type: type,
            title: title,
            content: content,
            icon: icon,
            agentName: agentName,
            agentId: agentId,
            scene: scene,
            sceneId: sceneId,
            userId: userId,
            timestamp: timestamp,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String type,
            required String title,
            Value<String?> content = const Value.absent(),
            Value<String?> icon = const Value.absent(),
            Value<String> agentName = const Value.absent(),
            Value<String?> agentId = const Value.absent(),
            Value<String?> scene = const Value.absent(),
            Value<String?> sceneId = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            required DateTime timestamp,
          }) =>
              AgentActivityMessagesCompanion.insert(
            id: id,
            type: type,
            title: title,
            content: content,
            icon: icon,
            agentName: agentName,
            agentId: agentId,
            scene: scene,
            sceneId: sceneId,
            userId: userId,
            timestamp: timestamp,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AgentActivityMessagesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $AgentActivityMessagesTable,
        AgentActivityMessage,
        $$AgentActivityMessagesTableFilterComposer,
        $$AgentActivityMessagesTableOrderingComposer,
        $$AgentActivityMessagesTableAnnotationComposer,
        $$AgentActivityMessagesTableCreateCompanionBuilder,
        $$AgentActivityMessagesTableUpdateCompanionBuilder,
        (
          AgentActivityMessage,
          BaseReferences<_$AppDatabase, $AgentActivityMessagesTable,
              AgentActivityMessage>
        ),
        AgentActivityMessage,
        PrefetchHooks Function()>;
typedef $$CardCacheTableCreateCompanionBuilder = CardCacheCompanion Function({
  required String factId,
  required String cardPath,
  required int timestamp,
  required String tags,
  Value<int> rowid,
});
typedef $$CardCacheTableUpdateCompanionBuilder = CardCacheCompanion Function({
  Value<String> factId,
  Value<String> cardPath,
  Value<int> timestamp,
  Value<String> tags,
  Value<int> rowid,
});

class $$CardCacheTableFilterComposer
    extends Composer<_$AppDatabase, $CardCacheTable> {
  $$CardCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get factId => $composableBuilder(
      column: $table.factId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardPath => $composableBuilder(
      column: $table.cardPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnFilters(column));
}

class $$CardCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $CardCacheTable> {
  $$CardCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get factId => $composableBuilder(
      column: $table.factId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardPath => $composableBuilder(
      column: $table.cardPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnOrderings(column));
}

class $$CardCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardCacheTable> {
  $$CardCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get factId =>
      $composableBuilder(column: $table.factId, builder: (column) => column);

  GeneratedColumn<String> get cardPath =>
      $composableBuilder(column: $table.cardPath, builder: (column) => column);

  GeneratedColumn<int> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);
}

class $$CardCacheTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CardCacheTable,
    CardCacheData,
    $$CardCacheTableFilterComposer,
    $$CardCacheTableOrderingComposer,
    $$CardCacheTableAnnotationComposer,
    $$CardCacheTableCreateCompanionBuilder,
    $$CardCacheTableUpdateCompanionBuilder,
    (
      CardCacheData,
      BaseReferences<_$AppDatabase, $CardCacheTable, CardCacheData>
    ),
    CardCacheData,
    PrefetchHooks Function()> {
  $$CardCacheTableTableManager(_$AppDatabase db, $CardCacheTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> factId = const Value.absent(),
            Value<String> cardPath = const Value.absent(),
            Value<int> timestamp = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CardCacheCompanion(
            factId: factId,
            cardPath: cardPath,
            timestamp: timestamp,
            tags: tags,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String factId,
            required String cardPath,
            required int timestamp,
            required String tags,
            Value<int> rowid = const Value.absent(),
          }) =>
              CardCacheCompanion.insert(
            factId: factId,
            cardPath: cardPath,
            timestamp: timestamp,
            tags: tags,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CardCacheTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CardCacheTable,
    CardCacheData,
    $$CardCacheTableFilterComposer,
    $$CardCacheTableOrderingComposer,
    $$CardCacheTableAnnotationComposer,
    $$CardCacheTableCreateCompanionBuilder,
    $$CardCacheTableUpdateCompanionBuilder,
    (
      CardCacheData,
      BaseReferences<_$AppDatabase, $CardCacheTable, CardCacheData>
    ),
    CardCacheData,
    PrefetchHooks Function()>;
typedef $$SystemActionsTableCreateCompanionBuilder = SystemActionsCompanion
    Function({
  required String id,
  required String actionType,
  Value<String?> actionData,
  required String status,
  Value<String?> factId,
  Value<int?> createdAt,
  Value<int?> updatedAt,
  Value<int> rowid,
});
typedef $$SystemActionsTableUpdateCompanionBuilder = SystemActionsCompanion
    Function({
  Value<String> id,
  Value<String> actionType,
  Value<String?> actionData,
  Value<String> status,
  Value<String?> factId,
  Value<int?> createdAt,
  Value<int?> updatedAt,
  Value<int> rowid,
});

class $$SystemActionsTableFilterComposer
    extends Composer<_$AppDatabase, $SystemActionsTable> {
  $$SystemActionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actionData => $composableBuilder(
      column: $table.actionData, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get factId => $composableBuilder(
      column: $table.factId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SystemActionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SystemActionsTable> {
  $$SystemActionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actionData => $composableBuilder(
      column: $table.actionData, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get factId => $composableBuilder(
      column: $table.factId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SystemActionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SystemActionsTable> {
  $$SystemActionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => column);

  GeneratedColumn<String> get actionData => $composableBuilder(
      column: $table.actionData, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get factId =>
      $composableBuilder(column: $table.factId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SystemActionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SystemActionsTable,
    SystemAction,
    $$SystemActionsTableFilterComposer,
    $$SystemActionsTableOrderingComposer,
    $$SystemActionsTableAnnotationComposer,
    $$SystemActionsTableCreateCompanionBuilder,
    $$SystemActionsTableUpdateCompanionBuilder,
    (
      SystemAction,
      BaseReferences<_$AppDatabase, $SystemActionsTable, SystemAction>
    ),
    SystemAction,
    PrefetchHooks Function()> {
  $$SystemActionsTableTableManager(_$AppDatabase db, $SystemActionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SystemActionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SystemActionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SystemActionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> actionType = const Value.absent(),
            Value<String?> actionData = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> factId = const Value.absent(),
            Value<int?> createdAt = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SystemActionsCompanion(
            id: id,
            actionType: actionType,
            actionData: actionData,
            status: status,
            factId: factId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String actionType,
            Value<String?> actionData = const Value.absent(),
            required String status,
            Value<String?> factId = const Value.absent(),
            Value<int?> createdAt = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SystemActionsCompanion.insert(
            id: id,
            actionType: actionType,
            actionData: actionData,
            status: status,
            factId: factId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SystemActionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SystemActionsTable,
    SystemAction,
    $$SystemActionsTableFilterComposer,
    $$SystemActionsTableOrderingComposer,
    $$SystemActionsTableAnnotationComposer,
    $$SystemActionsTableCreateCompanionBuilder,
    $$SystemActionsTableUpdateCompanionBuilder,
    (
      SystemAction,
      BaseReferences<_$AppDatabase, $SystemActionsTable, SystemAction>
    ),
    SystemAction,
    PrefetchHooks Function()>;
typedef $$ClarificationRequestsTableCreateCompanionBuilder
    = ClarificationRequestsCompanion Function({
  required String id,
  required String question,
  required String responseType,
  Value<String?> options,
  required String status,
  Value<String?> answerData,
  Value<String?> entityType,
  Value<String?> entityLabel,
  Value<String?> evidenceFactIds,
  Value<String?> reason,
  Value<String?> impact,
  Value<double?> confidence,
  Value<String?> proposedMemory,
  Value<String?> resolutionTarget,
  Value<String?> sourceAgent,
  Value<String?> dedupeKey,
  Value<String?> factId,
  Value<String?> error,
  Value<int?> createdAt,
  Value<int?> updatedAt,
  Value<int?> answeredAt,
  Value<int?> expiresAt,
  Value<int> rowid,
});
typedef $$ClarificationRequestsTableUpdateCompanionBuilder
    = ClarificationRequestsCompanion Function({
  Value<String> id,
  Value<String> question,
  Value<String> responseType,
  Value<String?> options,
  Value<String> status,
  Value<String?> answerData,
  Value<String?> entityType,
  Value<String?> entityLabel,
  Value<String?> evidenceFactIds,
  Value<String?> reason,
  Value<String?> impact,
  Value<double?> confidence,
  Value<String?> proposedMemory,
  Value<String?> resolutionTarget,
  Value<String?> sourceAgent,
  Value<String?> dedupeKey,
  Value<String?> factId,
  Value<String?> error,
  Value<int?> createdAt,
  Value<int?> updatedAt,
  Value<int?> answeredAt,
  Value<int?> expiresAt,
  Value<int> rowid,
});

class $$ClarificationRequestsTableFilterComposer
    extends Composer<_$AppDatabase, $ClarificationRequestsTable> {
  $$ClarificationRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get question => $composableBuilder(
      column: $table.question, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get responseType => $composableBuilder(
      column: $table.responseType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get options => $composableBuilder(
      column: $table.options, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get answerData => $composableBuilder(
      column: $table.answerData, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityLabel => $composableBuilder(
      column: $table.entityLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get evidenceFactIds => $composableBuilder(
      column: $table.evidenceFactIds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get impact => $composableBuilder(
      column: $table.impact, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get proposedMemory => $composableBuilder(
      column: $table.proposedMemory,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get resolutionTarget => $composableBuilder(
      column: $table.resolutionTarget,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceAgent => $composableBuilder(
      column: $table.sourceAgent, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dedupeKey => $composableBuilder(
      column: $table.dedupeKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get factId => $composableBuilder(
      column: $table.factId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get error => $composableBuilder(
      column: $table.error, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get answeredAt => $composableBuilder(
      column: $table.answeredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnFilters(column));
}

class $$ClarificationRequestsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClarificationRequestsTable> {
  $$ClarificationRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get question => $composableBuilder(
      column: $table.question, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get responseType => $composableBuilder(
      column: $table.responseType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get options => $composableBuilder(
      column: $table.options, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get answerData => $composableBuilder(
      column: $table.answerData, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityLabel => $composableBuilder(
      column: $table.entityLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get evidenceFactIds => $composableBuilder(
      column: $table.evidenceFactIds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get impact => $composableBuilder(
      column: $table.impact, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get proposedMemory => $composableBuilder(
      column: $table.proposedMemory,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get resolutionTarget => $composableBuilder(
      column: $table.resolutionTarget,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceAgent => $composableBuilder(
      column: $table.sourceAgent, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dedupeKey => $composableBuilder(
      column: $table.dedupeKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get factId => $composableBuilder(
      column: $table.factId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get error => $composableBuilder(
      column: $table.error, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get answeredAt => $composableBuilder(
      column: $table.answeredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnOrderings(column));
}

class $$ClarificationRequestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClarificationRequestsTable> {
  $$ClarificationRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get question =>
      $composableBuilder(column: $table.question, builder: (column) => column);

  GeneratedColumn<String> get responseType => $composableBuilder(
      column: $table.responseType, builder: (column) => column);

  GeneratedColumn<String> get options =>
      $composableBuilder(column: $table.options, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get answerData => $composableBuilder(
      column: $table.answerData, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityLabel => $composableBuilder(
      column: $table.entityLabel, builder: (column) => column);

  GeneratedColumn<String> get evidenceFactIds => $composableBuilder(
      column: $table.evidenceFactIds, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get impact =>
      $composableBuilder(column: $table.impact, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => column);

  GeneratedColumn<String> get proposedMemory => $composableBuilder(
      column: $table.proposedMemory, builder: (column) => column);

  GeneratedColumn<String> get resolutionTarget => $composableBuilder(
      column: $table.resolutionTarget, builder: (column) => column);

  GeneratedColumn<String> get sourceAgent => $composableBuilder(
      column: $table.sourceAgent, builder: (column) => column);

  GeneratedColumn<String> get dedupeKey =>
      $composableBuilder(column: $table.dedupeKey, builder: (column) => column);

  GeneratedColumn<String> get factId =>
      $composableBuilder(column: $table.factId, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get answeredAt => $composableBuilder(
      column: $table.answeredAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$ClarificationRequestsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ClarificationRequestsTable,
    ClarificationRequest,
    $$ClarificationRequestsTableFilterComposer,
    $$ClarificationRequestsTableOrderingComposer,
    $$ClarificationRequestsTableAnnotationComposer,
    $$ClarificationRequestsTableCreateCompanionBuilder,
    $$ClarificationRequestsTableUpdateCompanionBuilder,
    (
      ClarificationRequest,
      BaseReferences<_$AppDatabase, $ClarificationRequestsTable,
          ClarificationRequest>
    ),
    ClarificationRequest,
    PrefetchHooks Function()> {
  $$ClarificationRequestsTableTableManager(
      _$AppDatabase db, $ClarificationRequestsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClarificationRequestsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$ClarificationRequestsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClarificationRequestsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> question = const Value.absent(),
            Value<String> responseType = const Value.absent(),
            Value<String?> options = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> answerData = const Value.absent(),
            Value<String?> entityType = const Value.absent(),
            Value<String?> entityLabel = const Value.absent(),
            Value<String?> evidenceFactIds = const Value.absent(),
            Value<String?> reason = const Value.absent(),
            Value<String?> impact = const Value.absent(),
            Value<double?> confidence = const Value.absent(),
            Value<String?> proposedMemory = const Value.absent(),
            Value<String?> resolutionTarget = const Value.absent(),
            Value<String?> sourceAgent = const Value.absent(),
            Value<String?> dedupeKey = const Value.absent(),
            Value<String?> factId = const Value.absent(),
            Value<String?> error = const Value.absent(),
            Value<int?> createdAt = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<int?> answeredAt = const Value.absent(),
            Value<int?> expiresAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClarificationRequestsCompanion(
            id: id,
            question: question,
            responseType: responseType,
            options: options,
            status: status,
            answerData: answerData,
            entityType: entityType,
            entityLabel: entityLabel,
            evidenceFactIds: evidenceFactIds,
            reason: reason,
            impact: impact,
            confidence: confidence,
            proposedMemory: proposedMemory,
            resolutionTarget: resolutionTarget,
            sourceAgent: sourceAgent,
            dedupeKey: dedupeKey,
            factId: factId,
            error: error,
            createdAt: createdAt,
            updatedAt: updatedAt,
            answeredAt: answeredAt,
            expiresAt: expiresAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String question,
            required String responseType,
            Value<String?> options = const Value.absent(),
            required String status,
            Value<String?> answerData = const Value.absent(),
            Value<String?> entityType = const Value.absent(),
            Value<String?> entityLabel = const Value.absent(),
            Value<String?> evidenceFactIds = const Value.absent(),
            Value<String?> reason = const Value.absent(),
            Value<String?> impact = const Value.absent(),
            Value<double?> confidence = const Value.absent(),
            Value<String?> proposedMemory = const Value.absent(),
            Value<String?> resolutionTarget = const Value.absent(),
            Value<String?> sourceAgent = const Value.absent(),
            Value<String?> dedupeKey = const Value.absent(),
            Value<String?> factId = const Value.absent(),
            Value<String?> error = const Value.absent(),
            Value<int?> createdAt = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<int?> answeredAt = const Value.absent(),
            Value<int?> expiresAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClarificationRequestsCompanion.insert(
            id: id,
            question: question,
            responseType: responseType,
            options: options,
            status: status,
            answerData: answerData,
            entityType: entityType,
            entityLabel: entityLabel,
            evidenceFactIds: evidenceFactIds,
            reason: reason,
            impact: impact,
            confidence: confidence,
            proposedMemory: proposedMemory,
            resolutionTarget: resolutionTarget,
            sourceAgent: sourceAgent,
            dedupeKey: dedupeKey,
            factId: factId,
            error: error,
            createdAt: createdAt,
            updatedAt: updatedAt,
            answeredAt: answeredAt,
            expiresAt: expiresAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ClarificationRequestsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $ClarificationRequestsTable,
        ClarificationRequest,
        $$ClarificationRequestsTableFilterComposer,
        $$ClarificationRequestsTableOrderingComposer,
        $$ClarificationRequestsTableAnnotationComposer,
        $$ClarificationRequestsTableCreateCompanionBuilder,
        $$ClarificationRequestsTableUpdateCompanionBuilder,
        (
          ClarificationRequest,
          BaseReferences<_$AppDatabase, $ClarificationRequestsTable,
              ClarificationRequest>
        ),
        ClarificationRequest,
        PrefetchHooks Function()>;
typedef $$PersonaChatMessagesTableCreateCompanionBuilder
    = PersonaChatMessagesCompanion Function({
  Value<int> id,
  required String characterId,
  required bool isFromCharacter,
  required String content,
  Value<String?> factId,
  Value<bool> isRead,
  required DateTime timestamp,
  Value<String> messageType,
  Value<String> origin,
  Value<String?> contactEpisodeId,
});
typedef $$PersonaChatMessagesTableUpdateCompanionBuilder
    = PersonaChatMessagesCompanion Function({
  Value<int> id,
  Value<String> characterId,
  Value<bool> isFromCharacter,
  Value<String> content,
  Value<String?> factId,
  Value<bool> isRead,
  Value<DateTime> timestamp,
  Value<String> messageType,
  Value<String> origin,
  Value<String?> contactEpisodeId,
});

class $$PersonaChatMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $PersonaChatMessagesTable> {
  $$PersonaChatMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get characterId => $composableBuilder(
      column: $table.characterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFromCharacter => $composableBuilder(
      column: $table.isFromCharacter,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get factId => $composableBuilder(
      column: $table.factId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isRead => $composableBuilder(
      column: $table.isRead, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get messageType => $composableBuilder(
      column: $table.messageType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get origin => $composableBuilder(
      column: $table.origin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contactEpisodeId => $composableBuilder(
      column: $table.contactEpisodeId,
      builder: (column) => ColumnFilters(column));
}

class $$PersonaChatMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonaChatMessagesTable> {
  $$PersonaChatMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get characterId => $composableBuilder(
      column: $table.characterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFromCharacter => $composableBuilder(
      column: $table.isFromCharacter,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get factId => $composableBuilder(
      column: $table.factId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isRead => $composableBuilder(
      column: $table.isRead, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get messageType => $composableBuilder(
      column: $table.messageType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get origin => $composableBuilder(
      column: $table.origin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contactEpisodeId => $composableBuilder(
      column: $table.contactEpisodeId,
      builder: (column) => ColumnOrderings(column));
}

class $$PersonaChatMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonaChatMessagesTable> {
  $$PersonaChatMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get characterId => $composableBuilder(
      column: $table.characterId, builder: (column) => column);

  GeneratedColumn<bool> get isFromCharacter => $composableBuilder(
      column: $table.isFromCharacter, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get factId =>
      $composableBuilder(column: $table.factId, builder: (column) => column);

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get messageType => $composableBuilder(
      column: $table.messageType, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get contactEpisodeId => $composableBuilder(
      column: $table.contactEpisodeId, builder: (column) => column);
}

class $$PersonaChatMessagesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PersonaChatMessagesTable,
    PersonaChatMessage,
    $$PersonaChatMessagesTableFilterComposer,
    $$PersonaChatMessagesTableOrderingComposer,
    $$PersonaChatMessagesTableAnnotationComposer,
    $$PersonaChatMessagesTableCreateCompanionBuilder,
    $$PersonaChatMessagesTableUpdateCompanionBuilder,
    (
      PersonaChatMessage,
      BaseReferences<_$AppDatabase, $PersonaChatMessagesTable,
          PersonaChatMessage>
    ),
    PersonaChatMessage,
    PrefetchHooks Function()> {
  $$PersonaChatMessagesTableTableManager(
      _$AppDatabase db, $PersonaChatMessagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonaChatMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonaChatMessagesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonaChatMessagesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> characterId = const Value.absent(),
            Value<bool> isFromCharacter = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String?> factId = const Value.absent(),
            Value<bool> isRead = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<String> messageType = const Value.absent(),
            Value<String> origin = const Value.absent(),
            Value<String?> contactEpisodeId = const Value.absent(),
          }) =>
              PersonaChatMessagesCompanion(
            id: id,
            characterId: characterId,
            isFromCharacter: isFromCharacter,
            content: content,
            factId: factId,
            isRead: isRead,
            timestamp: timestamp,
            messageType: messageType,
            origin: origin,
            contactEpisodeId: contactEpisodeId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String characterId,
            required bool isFromCharacter,
            required String content,
            Value<String?> factId = const Value.absent(),
            Value<bool> isRead = const Value.absent(),
            required DateTime timestamp,
            Value<String> messageType = const Value.absent(),
            Value<String> origin = const Value.absent(),
            Value<String?> contactEpisodeId = const Value.absent(),
          }) =>
              PersonaChatMessagesCompanion.insert(
            id: id,
            characterId: characterId,
            isFromCharacter: isFromCharacter,
            content: content,
            factId: factId,
            isRead: isRead,
            timestamp: timestamp,
            messageType: messageType,
            origin: origin,
            contactEpisodeId: contactEpisodeId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PersonaChatMessagesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PersonaChatMessagesTable,
    PersonaChatMessage,
    $$PersonaChatMessagesTableFilterComposer,
    $$PersonaChatMessagesTableOrderingComposer,
    $$PersonaChatMessagesTableAnnotationComposer,
    $$PersonaChatMessagesTableCreateCompanionBuilder,
    $$PersonaChatMessagesTableUpdateCompanionBuilder,
    (
      PersonaChatMessage,
      BaseReferences<_$AppDatabase, $PersonaChatMessagesTable,
          PersonaChatMessage>
    ),
    PersonaChatMessage,
    PrefetchHooks Function()>;
typedef $$PersonaChatReplyCursorsTableCreateCompanionBuilder
    = PersonaChatReplyCursorsCompanion Function({
  required String characterId,
  Value<int> consumedThroughMessageId,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$PersonaChatReplyCursorsTableUpdateCompanionBuilder
    = PersonaChatReplyCursorsCompanion Function({
  Value<String> characterId,
  Value<int> consumedThroughMessageId,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$PersonaChatReplyCursorsTableFilterComposer
    extends Composer<_$AppDatabase, $PersonaChatReplyCursorsTable> {
  $$PersonaChatReplyCursorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get characterId => $composableBuilder(
      column: $table.characterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get consumedThroughMessageId => $composableBuilder(
      column: $table.consumedThroughMessageId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$PersonaChatReplyCursorsTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonaChatReplyCursorsTable> {
  $$PersonaChatReplyCursorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get characterId => $composableBuilder(
      column: $table.characterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get consumedThroughMessageId => $composableBuilder(
      column: $table.consumedThroughMessageId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$PersonaChatReplyCursorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonaChatReplyCursorsTable> {
  $$PersonaChatReplyCursorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get characterId => $composableBuilder(
      column: $table.characterId, builder: (column) => column);

  GeneratedColumn<int> get consumedThroughMessageId => $composableBuilder(
      column: $table.consumedThroughMessageId, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PersonaChatReplyCursorsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PersonaChatReplyCursorsTable,
    PersonaChatReplyCursor,
    $$PersonaChatReplyCursorsTableFilterComposer,
    $$PersonaChatReplyCursorsTableOrderingComposer,
    $$PersonaChatReplyCursorsTableAnnotationComposer,
    $$PersonaChatReplyCursorsTableCreateCompanionBuilder,
    $$PersonaChatReplyCursorsTableUpdateCompanionBuilder,
    (
      PersonaChatReplyCursor,
      BaseReferences<_$AppDatabase, $PersonaChatReplyCursorsTable,
          PersonaChatReplyCursor>
    ),
    PersonaChatReplyCursor,
    PrefetchHooks Function()> {
  $$PersonaChatReplyCursorsTableTableManager(
      _$AppDatabase db, $PersonaChatReplyCursorsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonaChatReplyCursorsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonaChatReplyCursorsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonaChatReplyCursorsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> characterId = const Value.absent(),
            Value<int> consumedThroughMessageId = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PersonaChatReplyCursorsCompanion(
            characterId: characterId,
            consumedThroughMessageId: consumedThroughMessageId,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String characterId,
            Value<int> consumedThroughMessageId = const Value.absent(),
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              PersonaChatReplyCursorsCompanion.insert(
            characterId: characterId,
            consumedThroughMessageId: consumedThroughMessageId,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PersonaChatReplyCursorsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $PersonaChatReplyCursorsTable,
        PersonaChatReplyCursor,
        $$PersonaChatReplyCursorsTableFilterComposer,
        $$PersonaChatReplyCursorsTableOrderingComposer,
        $$PersonaChatReplyCursorsTableAnnotationComposer,
        $$PersonaChatReplyCursorsTableCreateCompanionBuilder,
        $$PersonaChatReplyCursorsTableUpdateCompanionBuilder,
        (
          PersonaChatReplyCursor,
          BaseReferences<_$AppDatabase, $PersonaChatReplyCursorsTable,
              PersonaChatReplyCursor>
        ),
        PersonaChatReplyCursor,
        PrefetchHooks Function()>;
typedef $$UserNotificationsTableCreateCompanionBuilder
    = UserNotificationsCompanion Function({
  required String id,
  required String userId,
  required String notificationType,
  required String subjectKey,
  Value<String?> payload,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$UserNotificationsTableUpdateCompanionBuilder
    = UserNotificationsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> notificationType,
  Value<String> subjectKey,
  Value<String?> payload,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$UserNotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $UserNotificationsTable> {
  $$UserNotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notificationType => $composableBuilder(
      column: $table.notificationType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subjectKey => $composableBuilder(
      column: $table.subjectKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$UserNotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserNotificationsTable> {
  $$UserNotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notificationType => $composableBuilder(
      column: $table.notificationType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subjectKey => $composableBuilder(
      column: $table.subjectKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UserNotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserNotificationsTable> {
  $$UserNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get notificationType => $composableBuilder(
      column: $table.notificationType, builder: (column) => column);

  GeneratedColumn<String> get subjectKey => $composableBuilder(
      column: $table.subjectKey, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserNotificationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserNotificationsTable,
    UserNotification,
    $$UserNotificationsTableFilterComposer,
    $$UserNotificationsTableOrderingComposer,
    $$UserNotificationsTableAnnotationComposer,
    $$UserNotificationsTableCreateCompanionBuilder,
    $$UserNotificationsTableUpdateCompanionBuilder,
    (
      UserNotification,
      BaseReferences<_$AppDatabase, $UserNotificationsTable, UserNotification>
    ),
    UserNotification,
    PrefetchHooks Function()> {
  $$UserNotificationsTableTableManager(
      _$AppDatabase db, $UserNotificationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserNotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserNotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserNotificationsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> notificationType = const Value.absent(),
            Value<String> subjectKey = const Value.absent(),
            Value<String?> payload = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserNotificationsCompanion(
            id: id,
            userId: userId,
            notificationType: notificationType,
            subjectKey: subjectKey,
            payload: payload,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String notificationType,
            required String subjectKey,
            Value<String?> payload = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              UserNotificationsCompanion.insert(
            id: id,
            userId: userId,
            notificationType: notificationType,
            subjectKey: subjectKey,
            payload: payload,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserNotificationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserNotificationsTable,
    UserNotification,
    $$UserNotificationsTableFilterComposer,
    $$UserNotificationsTableOrderingComposer,
    $$UserNotificationsTableAnnotationComposer,
    $$UserNotificationsTableCreateCompanionBuilder,
    $$UserNotificationsTableUpdateCompanionBuilder,
    (
      UserNotification,
      BaseReferences<_$AppDatabase, $UserNotificationsTable, UserNotification>
    ),
    UserNotification,
    PrefetchHooks Function()>;
typedef $$TodoItemsTableCreateCompanionBuilder = TodoItemsCompanion Function({
  Value<int> id,
  required String title,
  Value<String?> description,
  Value<String?> note,
  required String kind,
  Value<String?> startDateKey,
  Value<bool> longTerm,
  Value<int?> dueAt,
  Value<String> reminderMode,
  Value<int?> reminderHour,
  Value<int?> reminderMinute,
  Value<String?> reminderWeekdays,
  Value<int?> reminderIntervalMinutes,
  Value<int?> activeWindowStart,
  Value<int?> activeWindowEnd,
  Value<int?> snoozedUntil,
  Value<bool> archived,
  Value<int> sortOrder,
  required int createdAt,
  required int updatedAt,
});
typedef $$TodoItemsTableUpdateCompanionBuilder = TodoItemsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String?> description,
  Value<String?> note,
  Value<String> kind,
  Value<String?> startDateKey,
  Value<bool> longTerm,
  Value<int?> dueAt,
  Value<String> reminderMode,
  Value<int?> reminderHour,
  Value<int?> reminderMinute,
  Value<String?> reminderWeekdays,
  Value<int?> reminderIntervalMinutes,
  Value<int?> activeWindowStart,
  Value<int?> activeWindowEnd,
  Value<int?> snoozedUntil,
  Value<bool> archived,
  Value<int> sortOrder,
  Value<int> createdAt,
  Value<int> updatedAt,
});

class $$TodoItemsTableFilterComposer
    extends Composer<_$AppDatabase, $TodoItemsTable> {
  $$TodoItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDateKey => $composableBuilder(
      column: $table.startDateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get longTerm => $composableBuilder(
      column: $table.longTerm, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dueAt => $composableBuilder(
      column: $table.dueAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderMode => $composableBuilder(
      column: $table.reminderMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderHour => $composableBuilder(
      column: $table.reminderHour, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderMinute => $composableBuilder(
      column: $table.reminderMinute,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderWeekdays => $composableBuilder(
      column: $table.reminderWeekdays,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderIntervalMinutes => $composableBuilder(
      column: $table.reminderIntervalMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get activeWindowStart => $composableBuilder(
      column: $table.activeWindowStart,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get activeWindowEnd => $composableBuilder(
      column: $table.activeWindowEnd,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get snoozedUntil => $composableBuilder(
      column: $table.snoozedUntil, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get archived => $composableBuilder(
      column: $table.archived, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$TodoItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $TodoItemsTable> {
  $$TodoItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDateKey => $composableBuilder(
      column: $table.startDateKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get longTerm => $composableBuilder(
      column: $table.longTerm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dueAt => $composableBuilder(
      column: $table.dueAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderMode => $composableBuilder(
      column: $table.reminderMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderHour => $composableBuilder(
      column: $table.reminderHour,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
      column: $table.reminderMinute,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderWeekdays => $composableBuilder(
      column: $table.reminderWeekdays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderIntervalMinutes => $composableBuilder(
      column: $table.reminderIntervalMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get activeWindowStart => $composableBuilder(
      column: $table.activeWindowStart,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get activeWindowEnd => $composableBuilder(
      column: $table.activeWindowEnd,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get snoozedUntil => $composableBuilder(
      column: $table.snoozedUntil,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived => $composableBuilder(
      column: $table.archived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$TodoItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TodoItemsTable> {
  $$TodoItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get startDateKey => $composableBuilder(
      column: $table.startDateKey, builder: (column) => column);

  GeneratedColumn<bool> get longTerm =>
      $composableBuilder(column: $table.longTerm, builder: (column) => column);

  GeneratedColumn<int> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<String> get reminderMode => $composableBuilder(
      column: $table.reminderMode, builder: (column) => column);

  GeneratedColumn<int> get reminderHour => $composableBuilder(
      column: $table.reminderHour, builder: (column) => column);

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
      column: $table.reminderMinute, builder: (column) => column);

  GeneratedColumn<String> get reminderWeekdays => $composableBuilder(
      column: $table.reminderWeekdays, builder: (column) => column);

  GeneratedColumn<int> get reminderIntervalMinutes => $composableBuilder(
      column: $table.reminderIntervalMinutes, builder: (column) => column);

  GeneratedColumn<int> get activeWindowStart => $composableBuilder(
      column: $table.activeWindowStart, builder: (column) => column);

  GeneratedColumn<int> get activeWindowEnd => $composableBuilder(
      column: $table.activeWindowEnd, builder: (column) => column);

  GeneratedColumn<int> get snoozedUntil => $composableBuilder(
      column: $table.snoozedUntil, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TodoItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TodoItemsTable,
    TodoItemRow,
    $$TodoItemsTableFilterComposer,
    $$TodoItemsTableOrderingComposer,
    $$TodoItemsTableAnnotationComposer,
    $$TodoItemsTableCreateCompanionBuilder,
    $$TodoItemsTableUpdateCompanionBuilder,
    (TodoItemRow, BaseReferences<_$AppDatabase, $TodoItemsTable, TodoItemRow>),
    TodoItemRow,
    PrefetchHooks Function()> {
  $$TodoItemsTableTableManager(_$AppDatabase db, $TodoItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodoItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodoItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodoItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String?> startDateKey = const Value.absent(),
            Value<bool> longTerm = const Value.absent(),
            Value<int?> dueAt = const Value.absent(),
            Value<String> reminderMode = const Value.absent(),
            Value<int?> reminderHour = const Value.absent(),
            Value<int?> reminderMinute = const Value.absent(),
            Value<String?> reminderWeekdays = const Value.absent(),
            Value<int?> reminderIntervalMinutes = const Value.absent(),
            Value<int?> activeWindowStart = const Value.absent(),
            Value<int?> activeWindowEnd = const Value.absent(),
            Value<int?> snoozedUntil = const Value.absent(),
            Value<bool> archived = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
          }) =>
              TodoItemsCompanion(
            id: id,
            title: title,
            description: description,
            note: note,
            kind: kind,
            startDateKey: startDateKey,
            longTerm: longTerm,
            dueAt: dueAt,
            reminderMode: reminderMode,
            reminderHour: reminderHour,
            reminderMinute: reminderMinute,
            reminderWeekdays: reminderWeekdays,
            reminderIntervalMinutes: reminderIntervalMinutes,
            activeWindowStart: activeWindowStart,
            activeWindowEnd: activeWindowEnd,
            snoozedUntil: snoozedUntil,
            archived: archived,
            sortOrder: sortOrder,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            Value<String?> description = const Value.absent(),
            Value<String?> note = const Value.absent(),
            required String kind,
            Value<String?> startDateKey = const Value.absent(),
            Value<bool> longTerm = const Value.absent(),
            Value<int?> dueAt = const Value.absent(),
            Value<String> reminderMode = const Value.absent(),
            Value<int?> reminderHour = const Value.absent(),
            Value<int?> reminderMinute = const Value.absent(),
            Value<String?> reminderWeekdays = const Value.absent(),
            Value<int?> reminderIntervalMinutes = const Value.absent(),
            Value<int?> activeWindowStart = const Value.absent(),
            Value<int?> activeWindowEnd = const Value.absent(),
            Value<int?> snoozedUntil = const Value.absent(),
            Value<bool> archived = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            required int createdAt,
            required int updatedAt,
          }) =>
              TodoItemsCompanion.insert(
            id: id,
            title: title,
            description: description,
            note: note,
            kind: kind,
            startDateKey: startDateKey,
            longTerm: longTerm,
            dueAt: dueAt,
            reminderMode: reminderMode,
            reminderHour: reminderHour,
            reminderMinute: reminderMinute,
            reminderWeekdays: reminderWeekdays,
            reminderIntervalMinutes: reminderIntervalMinutes,
            activeWindowStart: activeWindowStart,
            activeWindowEnd: activeWindowEnd,
            snoozedUntil: snoozedUntil,
            archived: archived,
            sortOrder: sortOrder,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TodoItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TodoItemsTable,
    TodoItemRow,
    $$TodoItemsTableFilterComposer,
    $$TodoItemsTableOrderingComposer,
    $$TodoItemsTableAnnotationComposer,
    $$TodoItemsTableCreateCompanionBuilder,
    $$TodoItemsTableUpdateCompanionBuilder,
    (TodoItemRow, BaseReferences<_$AppDatabase, $TodoItemsTable, TodoItemRow>),
    TodoItemRow,
    PrefetchHooks Function()>;
typedef $$TodoCompletionsTableCreateCompanionBuilder = TodoCompletionsCompanion
    Function({
  Value<int> id,
  required int itemId,
  required String periodKey,
  required String logicalDate,
  required int completedAt,
});
typedef $$TodoCompletionsTableUpdateCompanionBuilder = TodoCompletionsCompanion
    Function({
  Value<int> id,
  Value<int> itemId,
  Value<String> periodKey,
  Value<String> logicalDate,
  Value<int> completedAt,
});

class $$TodoCompletionsTableFilterComposer
    extends Composer<_$AppDatabase, $TodoCompletionsTable> {
  $$TodoCompletionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get periodKey => $composableBuilder(
      column: $table.periodKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDate => $composableBuilder(
      column: $table.logicalDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));
}

class $$TodoCompletionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TodoCompletionsTable> {
  $$TodoCompletionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get periodKey => $composableBuilder(
      column: $table.periodKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDate => $composableBuilder(
      column: $table.logicalDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));
}

class $$TodoCompletionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TodoCompletionsTable> {
  $$TodoCompletionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get periodKey =>
      $composableBuilder(column: $table.periodKey, builder: (column) => column);

  GeneratedColumn<String> get logicalDate => $composableBuilder(
      column: $table.logicalDate, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);
}

class $$TodoCompletionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TodoCompletionsTable,
    TodoCompletionRow,
    $$TodoCompletionsTableFilterComposer,
    $$TodoCompletionsTableOrderingComposer,
    $$TodoCompletionsTableAnnotationComposer,
    $$TodoCompletionsTableCreateCompanionBuilder,
    $$TodoCompletionsTableUpdateCompanionBuilder,
    (
      TodoCompletionRow,
      BaseReferences<_$AppDatabase, $TodoCompletionsTable, TodoCompletionRow>
    ),
    TodoCompletionRow,
    PrefetchHooks Function()> {
  $$TodoCompletionsTableTableManager(
      _$AppDatabase db, $TodoCompletionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodoCompletionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodoCompletionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodoCompletionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> itemId = const Value.absent(),
            Value<String> periodKey = const Value.absent(),
            Value<String> logicalDate = const Value.absent(),
            Value<int> completedAt = const Value.absent(),
          }) =>
              TodoCompletionsCompanion(
            id: id,
            itemId: itemId,
            periodKey: periodKey,
            logicalDate: logicalDate,
            completedAt: completedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int itemId,
            required String periodKey,
            required String logicalDate,
            required int completedAt,
          }) =>
              TodoCompletionsCompanion.insert(
            id: id,
            itemId: itemId,
            periodKey: periodKey,
            logicalDate: logicalDate,
            completedAt: completedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TodoCompletionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TodoCompletionsTable,
    TodoCompletionRow,
    $$TodoCompletionsTableFilterComposer,
    $$TodoCompletionsTableOrderingComposer,
    $$TodoCompletionsTableAnnotationComposer,
    $$TodoCompletionsTableCreateCompanionBuilder,
    $$TodoCompletionsTableUpdateCompanionBuilder,
    (
      TodoCompletionRow,
      BaseReferences<_$AppDatabase, $TodoCompletionsTable, TodoCompletionRow>
    ),
    TodoCompletionRow,
    PrefetchHooks Function()>;
typedef $$TodoGoalsTableCreateCompanionBuilder = TodoGoalsCompanion Function({
  Value<int> id,
  required String title,
  Value<String?> description,
  Value<String?> targetDateKey,
  Value<String> status,
  Value<String> reminderMode,
  Value<int?> reminderHour,
  Value<int?> reminderMinute,
  Value<String?> reminderWeekdays,
  Value<int?> reminderIntervalMinutes,
  Value<int?> activeWindowStart,
  Value<int?> activeWindowEnd,
  Value<int?> snoozedUntil,
  Value<int> sortOrder,
  required int createdAt,
  required int updatedAt,
  Value<int?> manualProgress,
  Value<String?> milestonesJson,
});
typedef $$TodoGoalsTableUpdateCompanionBuilder = TodoGoalsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String?> description,
  Value<String?> targetDateKey,
  Value<String> status,
  Value<String> reminderMode,
  Value<int?> reminderHour,
  Value<int?> reminderMinute,
  Value<String?> reminderWeekdays,
  Value<int?> reminderIntervalMinutes,
  Value<int?> activeWindowStart,
  Value<int?> activeWindowEnd,
  Value<int?> snoozedUntil,
  Value<int> sortOrder,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> manualProgress,
  Value<String?> milestonesJson,
});

class $$TodoGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $TodoGoalsTable> {
  $$TodoGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetDateKey => $composableBuilder(
      column: $table.targetDateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderMode => $composableBuilder(
      column: $table.reminderMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderHour => $composableBuilder(
      column: $table.reminderHour, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderMinute => $composableBuilder(
      column: $table.reminderMinute,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderWeekdays => $composableBuilder(
      column: $table.reminderWeekdays,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderIntervalMinutes => $composableBuilder(
      column: $table.reminderIntervalMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get activeWindowStart => $composableBuilder(
      column: $table.activeWindowStart,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get activeWindowEnd => $composableBuilder(
      column: $table.activeWindowEnd,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get snoozedUntil => $composableBuilder(
      column: $table.snoozedUntil, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get manualProgress => $composableBuilder(
      column: $table.manualProgress,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get milestonesJson => $composableBuilder(
      column: $table.milestonesJson,
      builder: (column) => ColumnFilters(column));
}

class $$TodoGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $TodoGoalsTable> {
  $$TodoGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetDateKey => $composableBuilder(
      column: $table.targetDateKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderMode => $composableBuilder(
      column: $table.reminderMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderHour => $composableBuilder(
      column: $table.reminderHour,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
      column: $table.reminderMinute,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderWeekdays => $composableBuilder(
      column: $table.reminderWeekdays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderIntervalMinutes => $composableBuilder(
      column: $table.reminderIntervalMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get activeWindowStart => $composableBuilder(
      column: $table.activeWindowStart,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get activeWindowEnd => $composableBuilder(
      column: $table.activeWindowEnd,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get snoozedUntil => $composableBuilder(
      column: $table.snoozedUntil,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get manualProgress => $composableBuilder(
      column: $table.manualProgress,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get milestonesJson => $composableBuilder(
      column: $table.milestonesJson,
      builder: (column) => ColumnOrderings(column));
}

class $$TodoGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TodoGoalsTable> {
  $$TodoGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get targetDateKey => $composableBuilder(
      column: $table.targetDateKey, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get reminderMode => $composableBuilder(
      column: $table.reminderMode, builder: (column) => column);

  GeneratedColumn<int> get reminderHour => $composableBuilder(
      column: $table.reminderHour, builder: (column) => column);

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
      column: $table.reminderMinute, builder: (column) => column);

  GeneratedColumn<String> get reminderWeekdays => $composableBuilder(
      column: $table.reminderWeekdays, builder: (column) => column);

  GeneratedColumn<int> get reminderIntervalMinutes => $composableBuilder(
      column: $table.reminderIntervalMinutes, builder: (column) => column);

  GeneratedColumn<int> get activeWindowStart => $composableBuilder(
      column: $table.activeWindowStart, builder: (column) => column);

  GeneratedColumn<int> get activeWindowEnd => $composableBuilder(
      column: $table.activeWindowEnd, builder: (column) => column);

  GeneratedColumn<int> get snoozedUntil => $composableBuilder(
      column: $table.snoozedUntil, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get manualProgress => $composableBuilder(
      column: $table.manualProgress, builder: (column) => column);

  GeneratedColumn<String> get milestonesJson => $composableBuilder(
      column: $table.milestonesJson, builder: (column) => column);
}

class $$TodoGoalsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TodoGoalsTable,
    TodoGoalRow,
    $$TodoGoalsTableFilterComposer,
    $$TodoGoalsTableOrderingComposer,
    $$TodoGoalsTableAnnotationComposer,
    $$TodoGoalsTableCreateCompanionBuilder,
    $$TodoGoalsTableUpdateCompanionBuilder,
    (TodoGoalRow, BaseReferences<_$AppDatabase, $TodoGoalsTable, TodoGoalRow>),
    TodoGoalRow,
    PrefetchHooks Function()> {
  $$TodoGoalsTableTableManager(_$AppDatabase db, $TodoGoalsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodoGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodoGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodoGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String?> targetDateKey = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> reminderMode = const Value.absent(),
            Value<int?> reminderHour = const Value.absent(),
            Value<int?> reminderMinute = const Value.absent(),
            Value<String?> reminderWeekdays = const Value.absent(),
            Value<int?> reminderIntervalMinutes = const Value.absent(),
            Value<int?> activeWindowStart = const Value.absent(),
            Value<int?> activeWindowEnd = const Value.absent(),
            Value<int?> snoozedUntil = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int?> manualProgress = const Value.absent(),
            Value<String?> milestonesJson = const Value.absent(),
          }) =>
              TodoGoalsCompanion(
            id: id,
            title: title,
            description: description,
            targetDateKey: targetDateKey,
            status: status,
            reminderMode: reminderMode,
            reminderHour: reminderHour,
            reminderMinute: reminderMinute,
            reminderWeekdays: reminderWeekdays,
            reminderIntervalMinutes: reminderIntervalMinutes,
            activeWindowStart: activeWindowStart,
            activeWindowEnd: activeWindowEnd,
            snoozedUntil: snoozedUntil,
            sortOrder: sortOrder,
            createdAt: createdAt,
            updatedAt: updatedAt,
            manualProgress: manualProgress,
            milestonesJson: milestonesJson,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            Value<String?> description = const Value.absent(),
            Value<String?> targetDateKey = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> reminderMode = const Value.absent(),
            Value<int?> reminderHour = const Value.absent(),
            Value<int?> reminderMinute = const Value.absent(),
            Value<String?> reminderWeekdays = const Value.absent(),
            Value<int?> reminderIntervalMinutes = const Value.absent(),
            Value<int?> activeWindowStart = const Value.absent(),
            Value<int?> activeWindowEnd = const Value.absent(),
            Value<int?> snoozedUntil = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int?> manualProgress = const Value.absent(),
            Value<String?> milestonesJson = const Value.absent(),
          }) =>
              TodoGoalsCompanion.insert(
            id: id,
            title: title,
            description: description,
            targetDateKey: targetDateKey,
            status: status,
            reminderMode: reminderMode,
            reminderHour: reminderHour,
            reminderMinute: reminderMinute,
            reminderWeekdays: reminderWeekdays,
            reminderIntervalMinutes: reminderIntervalMinutes,
            activeWindowStart: activeWindowStart,
            activeWindowEnd: activeWindowEnd,
            snoozedUntil: snoozedUntil,
            sortOrder: sortOrder,
            createdAt: createdAt,
            updatedAt: updatedAt,
            manualProgress: manualProgress,
            milestonesJson: milestonesJson,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TodoGoalsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TodoGoalsTable,
    TodoGoalRow,
    $$TodoGoalsTableFilterComposer,
    $$TodoGoalsTableOrderingComposer,
    $$TodoGoalsTableAnnotationComposer,
    $$TodoGoalsTableCreateCompanionBuilder,
    $$TodoGoalsTableUpdateCompanionBuilder,
    (TodoGoalRow, BaseReferences<_$AppDatabase, $TodoGoalsTable, TodoGoalRow>),
    TodoGoalRow,
    PrefetchHooks Function()>;
typedef $$GoalCardsTableCreateCompanionBuilder = GoalCardsCompanion Function({
  required int goalId,
  required String cardId,
  required int createdAt,
  Value<int> rowid,
});
typedef $$GoalCardsTableUpdateCompanionBuilder = GoalCardsCompanion Function({
  Value<int> goalId,
  Value<String> cardId,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$GoalCardsTableFilterComposer
    extends Composer<_$AppDatabase, $GoalCardsTable> {
  $$GoalCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get goalId => $composableBuilder(
      column: $table.goalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardId => $composableBuilder(
      column: $table.cardId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$GoalCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalCardsTable> {
  $$GoalCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get goalId => $composableBuilder(
      column: $table.goalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardId => $composableBuilder(
      column: $table.cardId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$GoalCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalCardsTable> {
  $$GoalCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get goalId =>
      $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$GoalCardsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GoalCardsTable,
    GoalCardRow,
    $$GoalCardsTableFilterComposer,
    $$GoalCardsTableOrderingComposer,
    $$GoalCardsTableAnnotationComposer,
    $$GoalCardsTableCreateCompanionBuilder,
    $$GoalCardsTableUpdateCompanionBuilder,
    (GoalCardRow, BaseReferences<_$AppDatabase, $GoalCardsTable, GoalCardRow>),
    GoalCardRow,
    PrefetchHooks Function()> {
  $$GoalCardsTableTableManager(_$AppDatabase db, $GoalCardsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> goalId = const Value.absent(),
            Value<String> cardId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalCardsCompanion(
            goalId: goalId,
            cardId: cardId,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int goalId,
            required String cardId,
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalCardsCompanion.insert(
            goalId: goalId,
            cardId: cardId,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GoalCardsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GoalCardsTable,
    GoalCardRow,
    $$GoalCardsTableFilterComposer,
    $$GoalCardsTableOrderingComposer,
    $$GoalCardsTableAnnotationComposer,
    $$GoalCardsTableCreateCompanionBuilder,
    $$GoalCardsTableUpdateCompanionBuilder,
    (GoalCardRow, BaseReferences<_$AppDatabase, $GoalCardsTable, GoalCardRow>),
    GoalCardRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$KvStoreTableTableManager get kvStore =>
      $$KvStoreTableTableManager(_db, _db.kvStore);
  $$AgentActivityMessagesTableTableManager get agentActivityMessages =>
      $$AgentActivityMessagesTableTableManager(_db, _db.agentActivityMessages);
  $$CardCacheTableTableManager get cardCache =>
      $$CardCacheTableTableManager(_db, _db.cardCache);
  $$SystemActionsTableTableManager get systemActions =>
      $$SystemActionsTableTableManager(_db, _db.systemActions);
  $$ClarificationRequestsTableTableManager get clarificationRequests =>
      $$ClarificationRequestsTableTableManager(_db, _db.clarificationRequests);
  $$PersonaChatMessagesTableTableManager get personaChatMessages =>
      $$PersonaChatMessagesTableTableManager(_db, _db.personaChatMessages);
  $$PersonaChatReplyCursorsTableTableManager get personaChatReplyCursors =>
      $$PersonaChatReplyCursorsTableTableManager(
          _db, _db.personaChatReplyCursors);
  $$UserNotificationsTableTableManager get userNotifications =>
      $$UserNotificationsTableTableManager(_db, _db.userNotifications);
  $$TodoItemsTableTableManager get todoItems =>
      $$TodoItemsTableTableManager(_db, _db.todoItems);
  $$TodoCompletionsTableTableManager get todoCompletions =>
      $$TodoCompletionsTableTableManager(_db, _db.todoCompletions);
  $$TodoGoalsTableTableManager get todoGoals =>
      $$TodoGoalsTableTableManager(_db, _db.todoGoals);
  $$GoalCardsTableTableManager get goalCards =>
      $$GoalCardsTableTableManager(_db, _db.goalCards);
}
