// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class ThisDevice extends Table with TableInfo<ThisDevice, ThisDeviceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ThisDevice(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _onlyRowMeta = const VerificationMeta(
    'onlyRow',
  );
  late final GeneratedColumn<int> onlyRow = GeneratedColumn<int>(
    'only_row',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (only_row = 1)',
  );
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> device =
      GeneratedColumn<Uint8List>(
        'device',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(ThisDevice.$converterdevice);
  static const VerificationMeta _seriesMeta = const VerificationMeta('series');
  late final GeneratedColumn<String> series = GeneratedColumn<String>(
    'series',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _serverMeta = const VerificationMeta('server');
  late final GeneratedColumn<String> server = GeneratedColumn<String>(
    'server',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _clockCorrectionMsMeta = const VerificationMeta(
    'clockCorrectionMs',
  );
  late final GeneratedColumn<int> clockCorrectionMs = GeneratedColumn<int>(
    'clock_correction_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _clockCorrectedBootMsMeta =
      const VerificationMeta('clockCorrectedBootMs');
  late final GeneratedColumn<int> clockCorrectedBootMs = GeneratedColumn<int>(
    'clock_corrected_boot_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _signOutAfterMinutesMeta =
      const VerificationMeta('signOutAfterMinutes');
  late final GeneratedColumn<int> signOutAfterMinutes = GeneratedColumn<int>(
    'sign_out_after_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 5',
    defaultValue: const CustomExpression('5'),
  );
  static const VerificationMeta _removedMeta = const VerificationMeta(
    'removed',
  );
  late final GeneratedColumn<int> removed = GeneratedColumn<int>(
    'removed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    onlyRow,
    device,
    series,
    server,
    clockCorrectionMs,
    clockCorrectedBootMs,
    signOutAfterMinutes,
    removed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'this_device';
  @override
  VerificationContext validateIntegrity(
    Insertable<ThisDeviceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('only_row')) {
      context.handle(
        _onlyRowMeta,
        onlyRow.isAcceptableOrUnknown(data['only_row']!, _onlyRowMeta),
      );
    }
    if (data.containsKey('series')) {
      context.handle(
        _seriesMeta,
        series.isAcceptableOrUnknown(data['series']!, _seriesMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesMeta);
    }
    if (data.containsKey('server')) {
      context.handle(
        _serverMeta,
        server.isAcceptableOrUnknown(data['server']!, _serverMeta),
      );
    }
    if (data.containsKey('clock_correction_ms')) {
      context.handle(
        _clockCorrectionMsMeta,
        clockCorrectionMs.isAcceptableOrUnknown(
          data['clock_correction_ms']!,
          _clockCorrectionMsMeta,
        ),
      );
    }
    if (data.containsKey('clock_corrected_boot_ms')) {
      context.handle(
        _clockCorrectedBootMsMeta,
        clockCorrectedBootMs.isAcceptableOrUnknown(
          data['clock_corrected_boot_ms']!,
          _clockCorrectedBootMsMeta,
        ),
      );
    }
    if (data.containsKey('sign_out_after_minutes')) {
      context.handle(
        _signOutAfterMinutesMeta,
        signOutAfterMinutes.isAcceptableOrUnknown(
          data['sign_out_after_minutes']!,
          _signOutAfterMinutesMeta,
        ),
      );
    }
    if (data.containsKey('removed')) {
      context.handle(
        _removedMeta,
        removed.isAcceptableOrUnknown(data['removed']!, _removedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {onlyRow};
  @override
  ThisDeviceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ThisDeviceRow(
      onlyRow: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}only_row'],
      )!,
      device: ThisDevice.$converterdevice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}device'],
        )!,
      ),
      series: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series'],
      )!,
      server: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server'],
      ),
      clockCorrectionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clock_correction_ms'],
      )!,
      clockCorrectedBootMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clock_corrected_boot_ms'],
      ),
      signOutAfterMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sign_out_after_minutes'],
      )!,
      removed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}removed'],
      )!,
    );
  }

  @override
  ThisDevice createAlias(String alias) {
    return ThisDevice(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterdevice =
      const RecordIdConverter();
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class ThisDeviceRow extends DataClass implements Insertable<ThisDeviceRow> {
  final int onlyRow;
  final RecordId device;
  final String series;

  /// Null in local mode.
  final String? server;

  /// What the person who set the right time added to the device's clock.
  final int clockCorrectionMs;

  /// When this device was turned on, by its own clock at that moment. Null without a correction.
  final int? clockCorrectedBootMs;
  final int signOutAfterMinutes;

  /// The shop removed this device: the screen stays locked while it hands over what it still holds.
  final int removed;
  const ThisDeviceRow({
    required this.onlyRow,
    required this.device,
    required this.series,
    this.server,
    required this.clockCorrectionMs,
    this.clockCorrectedBootMs,
    required this.signOutAfterMinutes,
    required this.removed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['only_row'] = Variable<int>(onlyRow);
    {
      map['device'] = Variable<Uint8List>(
        ThisDevice.$converterdevice.toSql(device),
      );
    }
    map['series'] = Variable<String>(series);
    if (!nullToAbsent || server != null) {
      map['server'] = Variable<String>(server);
    }
    map['clock_correction_ms'] = Variable<int>(clockCorrectionMs);
    if (!nullToAbsent || clockCorrectedBootMs != null) {
      map['clock_corrected_boot_ms'] = Variable<int>(clockCorrectedBootMs);
    }
    map['sign_out_after_minutes'] = Variable<int>(signOutAfterMinutes);
    map['removed'] = Variable<int>(removed);
    return map;
  }

  ThisDeviceCompanion toCompanion(bool nullToAbsent) {
    return ThisDeviceCompanion(
      onlyRow: Value(onlyRow),
      device: Value(device),
      series: Value(series),
      server: server == null && nullToAbsent
          ? const Value.absent()
          : Value(server),
      clockCorrectionMs: Value(clockCorrectionMs),
      clockCorrectedBootMs: clockCorrectedBootMs == null && nullToAbsent
          ? const Value.absent()
          : Value(clockCorrectedBootMs),
      signOutAfterMinutes: Value(signOutAfterMinutes),
      removed: Value(removed),
    );
  }

  factory ThisDeviceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ThisDeviceRow(
      onlyRow: serializer.fromJson<int>(json['only_row']),
      device: serializer.fromJson<RecordId>(json['device']),
      series: serializer.fromJson<String>(json['series']),
      server: serializer.fromJson<String?>(json['server']),
      clockCorrectionMs: serializer.fromJson<int>(json['clock_correction_ms']),
      clockCorrectedBootMs: serializer.fromJson<int?>(
        json['clock_corrected_boot_ms'],
      ),
      signOutAfterMinutes: serializer.fromJson<int>(
        json['sign_out_after_minutes'],
      ),
      removed: serializer.fromJson<int>(json['removed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'only_row': serializer.toJson<int>(onlyRow),
      'device': serializer.toJson<RecordId>(device),
      'series': serializer.toJson<String>(series),
      'server': serializer.toJson<String?>(server),
      'clock_correction_ms': serializer.toJson<int>(clockCorrectionMs),
      'clock_corrected_boot_ms': serializer.toJson<int?>(clockCorrectedBootMs),
      'sign_out_after_minutes': serializer.toJson<int>(signOutAfterMinutes),
      'removed': serializer.toJson<int>(removed),
    };
  }

  ThisDeviceRow copyWith({
    int? onlyRow,
    RecordId? device,
    String? series,
    Value<String?> server = const Value.absent(),
    int? clockCorrectionMs,
    Value<int?> clockCorrectedBootMs = const Value.absent(),
    int? signOutAfterMinutes,
    int? removed,
  }) => ThisDeviceRow(
    onlyRow: onlyRow ?? this.onlyRow,
    device: device ?? this.device,
    series: series ?? this.series,
    server: server.present ? server.value : this.server,
    clockCorrectionMs: clockCorrectionMs ?? this.clockCorrectionMs,
    clockCorrectedBootMs: clockCorrectedBootMs.present
        ? clockCorrectedBootMs.value
        : this.clockCorrectedBootMs,
    signOutAfterMinutes: signOutAfterMinutes ?? this.signOutAfterMinutes,
    removed: removed ?? this.removed,
  );
  ThisDeviceRow copyWithCompanion(ThisDeviceCompanion data) {
    return ThisDeviceRow(
      onlyRow: data.onlyRow.present ? data.onlyRow.value : this.onlyRow,
      device: data.device.present ? data.device.value : this.device,
      series: data.series.present ? data.series.value : this.series,
      server: data.server.present ? data.server.value : this.server,
      clockCorrectionMs: data.clockCorrectionMs.present
          ? data.clockCorrectionMs.value
          : this.clockCorrectionMs,
      clockCorrectedBootMs: data.clockCorrectedBootMs.present
          ? data.clockCorrectedBootMs.value
          : this.clockCorrectedBootMs,
      signOutAfterMinutes: data.signOutAfterMinutes.present
          ? data.signOutAfterMinutes.value
          : this.signOutAfterMinutes,
      removed: data.removed.present ? data.removed.value : this.removed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ThisDeviceRow(')
          ..write('onlyRow: $onlyRow, ')
          ..write('device: $device, ')
          ..write('series: $series, ')
          ..write('server: $server, ')
          ..write('clockCorrectionMs: $clockCorrectionMs, ')
          ..write('clockCorrectedBootMs: $clockCorrectedBootMs, ')
          ..write('signOutAfterMinutes: $signOutAfterMinutes, ')
          ..write('removed: $removed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    onlyRow,
    device,
    series,
    server,
    clockCorrectionMs,
    clockCorrectedBootMs,
    signOutAfterMinutes,
    removed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ThisDeviceRow &&
          other.onlyRow == this.onlyRow &&
          other.device == this.device &&
          other.series == this.series &&
          other.server == this.server &&
          other.clockCorrectionMs == this.clockCorrectionMs &&
          other.clockCorrectedBootMs == this.clockCorrectedBootMs &&
          other.signOutAfterMinutes == this.signOutAfterMinutes &&
          other.removed == this.removed);
}

class ThisDeviceCompanion extends UpdateCompanion<ThisDeviceRow> {
  final Value<int> onlyRow;
  final Value<RecordId> device;
  final Value<String> series;
  final Value<String?> server;
  final Value<int> clockCorrectionMs;
  final Value<int?> clockCorrectedBootMs;
  final Value<int> signOutAfterMinutes;
  final Value<int> removed;
  const ThisDeviceCompanion({
    this.onlyRow = const Value.absent(),
    this.device = const Value.absent(),
    this.series = const Value.absent(),
    this.server = const Value.absent(),
    this.clockCorrectionMs = const Value.absent(),
    this.clockCorrectedBootMs = const Value.absent(),
    this.signOutAfterMinutes = const Value.absent(),
    this.removed = const Value.absent(),
  });
  ThisDeviceCompanion.insert({
    this.onlyRow = const Value.absent(),
    required RecordId device,
    required String series,
    this.server = const Value.absent(),
    this.clockCorrectionMs = const Value.absent(),
    this.clockCorrectedBootMs = const Value.absent(),
    this.signOutAfterMinutes = const Value.absent(),
    this.removed = const Value.absent(),
  }) : device = Value(device),
       series = Value(series);
  static Insertable<ThisDeviceRow> custom({
    Expression<int>? onlyRow,
    Expression<Uint8List>? device,
    Expression<String>? series,
    Expression<String>? server,
    Expression<int>? clockCorrectionMs,
    Expression<int>? clockCorrectedBootMs,
    Expression<int>? signOutAfterMinutes,
    Expression<int>? removed,
  }) {
    return RawValuesInsertable({
      if (onlyRow != null) 'only_row': onlyRow,
      if (device != null) 'device': device,
      if (series != null) 'series': series,
      if (server != null) 'server': server,
      if (clockCorrectionMs != null) 'clock_correction_ms': clockCorrectionMs,
      if (clockCorrectedBootMs != null)
        'clock_corrected_boot_ms': clockCorrectedBootMs,
      if (signOutAfterMinutes != null)
        'sign_out_after_minutes': signOutAfterMinutes,
      if (removed != null) 'removed': removed,
    });
  }

  ThisDeviceCompanion copyWith({
    Value<int>? onlyRow,
    Value<RecordId>? device,
    Value<String>? series,
    Value<String?>? server,
    Value<int>? clockCorrectionMs,
    Value<int?>? clockCorrectedBootMs,
    Value<int>? signOutAfterMinutes,
    Value<int>? removed,
  }) {
    return ThisDeviceCompanion(
      onlyRow: onlyRow ?? this.onlyRow,
      device: device ?? this.device,
      series: series ?? this.series,
      server: server ?? this.server,
      clockCorrectionMs: clockCorrectionMs ?? this.clockCorrectionMs,
      clockCorrectedBootMs: clockCorrectedBootMs ?? this.clockCorrectedBootMs,
      signOutAfterMinutes: signOutAfterMinutes ?? this.signOutAfterMinutes,
      removed: removed ?? this.removed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (onlyRow.present) {
      map['only_row'] = Variable<int>(onlyRow.value);
    }
    if (device.present) {
      map['device'] = Variable<Uint8List>(
        ThisDevice.$converterdevice.toSql(device.value),
      );
    }
    if (series.present) {
      map['series'] = Variable<String>(series.value);
    }
    if (server.present) {
      map['server'] = Variable<String>(server.value);
    }
    if (clockCorrectionMs.present) {
      map['clock_correction_ms'] = Variable<int>(clockCorrectionMs.value);
    }
    if (clockCorrectedBootMs.present) {
      map['clock_corrected_boot_ms'] = Variable<int>(
        clockCorrectedBootMs.value,
      );
    }
    if (signOutAfterMinutes.present) {
      map['sign_out_after_minutes'] = Variable<int>(signOutAfterMinutes.value);
    }
    if (removed.present) {
      map['removed'] = Variable<int>(removed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ThisDeviceCompanion(')
          ..write('onlyRow: $onlyRow, ')
          ..write('device: $device, ')
          ..write('series: $series, ')
          ..write('server: $server, ')
          ..write('clockCorrectionMs: $clockCorrectionMs, ')
          ..write('clockCorrectedBootMs: $clockCorrectedBootMs, ')
          ..write('signOutAfterMinutes: $signOutAfterMinutes, ')
          ..write('removed: $removed')
          ..write(')'))
        .toString();
  }
}

class Peers extends Table with TableInfo<Peers, PeerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Peers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _readToMeta = const VerificationMeta('readTo');
  late final GeneratedColumn<int> readTo = GeneratedColumn<int>(
    'read_to',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _lastCompleteAtMeta = const VerificationMeta(
    'lastCompleteAt',
  );
  late final GeneratedColumn<int> lastCompleteAt = GeneratedColumn<int>(
    'last_complete_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [name, readTo, lastCompleteAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'peers';
  @override
  VerificationContext validateIntegrity(
    Insertable<PeerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('read_to')) {
      context.handle(
        _readToMeta,
        readTo.isAcceptableOrUnknown(data['read_to']!, _readToMeta),
      );
    }
    if (data.containsKey('last_complete_at')) {
      context.handle(
        _lastCompleteAtMeta,
        lastCompleteAt.isAcceptableOrUnknown(
          data['last_complete_at']!,
          _lastCompleteAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  PeerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeerRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      readTo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_to'],
      )!,
      lastCompleteAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_complete_at'],
      ),
    );
  }

  @override
  Peers createAlias(String alias) {
    return Peers(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class PeerRow extends DataClass implements Insertable<PeerRow> {
  final String name;
  final int readTo;
  final int? lastCompleteAt;
  const PeerRow({
    required this.name,
    required this.readTo,
    this.lastCompleteAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['read_to'] = Variable<int>(readTo);
    if (!nullToAbsent || lastCompleteAt != null) {
      map['last_complete_at'] = Variable<int>(lastCompleteAt);
    }
    return map;
  }

  PeersCompanion toCompanion(bool nullToAbsent) {
    return PeersCompanion(
      name: Value(name),
      readTo: Value(readTo),
      lastCompleteAt: lastCompleteAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCompleteAt),
    );
  }

  factory PeerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeerRow(
      name: serializer.fromJson<String>(json['name']),
      readTo: serializer.fromJson<int>(json['read_to']),
      lastCompleteAt: serializer.fromJson<int?>(json['last_complete_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'read_to': serializer.toJson<int>(readTo),
      'last_complete_at': serializer.toJson<int?>(lastCompleteAt),
    };
  }

  PeerRow copyWith({
    String? name,
    int? readTo,
    Value<int?> lastCompleteAt = const Value.absent(),
  }) => PeerRow(
    name: name ?? this.name,
    readTo: readTo ?? this.readTo,
    lastCompleteAt: lastCompleteAt.present
        ? lastCompleteAt.value
        : this.lastCompleteAt,
  );
  PeerRow copyWithCompanion(PeersCompanion data) {
    return PeerRow(
      name: data.name.present ? data.name.value : this.name,
      readTo: data.readTo.present ? data.readTo.value : this.readTo,
      lastCompleteAt: data.lastCompleteAt.present
          ? data.lastCompleteAt.value
          : this.lastCompleteAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeerRow(')
          ..write('name: $name, ')
          ..write('readTo: $readTo, ')
          ..write('lastCompleteAt: $lastCompleteAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, readTo, lastCompleteAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeerRow &&
          other.name == this.name &&
          other.readTo == this.readTo &&
          other.lastCompleteAt == this.lastCompleteAt);
}

class PeersCompanion extends UpdateCompanion<PeerRow> {
  final Value<String> name;
  final Value<int> readTo;
  final Value<int?> lastCompleteAt;
  final Value<int> rowid;
  const PeersCompanion({
    this.name = const Value.absent(),
    this.readTo = const Value.absent(),
    this.lastCompleteAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeersCompanion.insert({
    required String name,
    this.readTo = const Value.absent(),
    this.lastCompleteAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<PeerRow> custom({
    Expression<String>? name,
    Expression<int>? readTo,
    Expression<int>? lastCompleteAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (readTo != null) 'read_to': readTo,
      if (lastCompleteAt != null) 'last_complete_at': lastCompleteAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeersCompanion copyWith({
    Value<String>? name,
    Value<int>? readTo,
    Value<int?>? lastCompleteAt,
    Value<int>? rowid,
  }) {
    return PeersCompanion(
      name: name ?? this.name,
      readTo: readTo ?? this.readTo,
      lastCompleteAt: lastCompleteAt ?? this.lastCompleteAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (readTo.present) {
      map['read_to'] = Variable<int>(readTo.value);
    }
    if (lastCompleteAt.present) {
      map['last_complete_at'] = Variable<int>(lastCompleteAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeersCompanion(')
          ..write('name: $name, ')
          ..write('readTo: $readTo, ')
          ..write('lastCompleteAt: $lastCompleteAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SignInAttempts extends Table
    with TableInfo<SignInAttempts, SignInAttemptsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SignInAttempts(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> employee =
      GeneratedColumn<Uint8List>(
        'employee',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<RecordId>(SignInAttempts.$converteremployee);
  static const VerificationMeta _pinCheckMeta = const VerificationMeta(
    'pinCheck',
  );
  late final GeneratedColumn<String> pinCheck = GeneratedColumn<String>(
    'pin_check',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _failuresMeta = const VerificationMeta(
    'failures',
  );
  late final GeneratedColumn<int> failures = GeneratedColumn<int>(
    'failures',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _waitUntilMeta = const VerificationMeta(
    'waitUntil',
  );
  late final GeneratedColumn<int> waitUntil = GeneratedColumn<int>(
    'wait_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    employee,
    pinCheck,
    failures,
    waitUntil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sign_in_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignInAttemptsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pin_check')) {
      context.handle(
        _pinCheckMeta,
        pinCheck.isAcceptableOrUnknown(data['pin_check']!, _pinCheckMeta),
      );
    } else if (isInserting) {
      context.missing(_pinCheckMeta);
    }
    if (data.containsKey('failures')) {
      context.handle(
        _failuresMeta,
        failures.isAcceptableOrUnknown(data['failures']!, _failuresMeta),
      );
    } else if (isInserting) {
      context.missing(_failuresMeta);
    }
    if (data.containsKey('wait_until')) {
      context.handle(
        _waitUntilMeta,
        waitUntil.isAcceptableOrUnknown(data['wait_until']!, _waitUntilMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {employee};
  @override
  SignInAttemptsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignInAttemptsRow(
      employee: SignInAttempts.$converteremployee.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}employee'],
        )!,
      ),
      pinCheck: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_check'],
      )!,
      failures: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failures'],
      )!,
      waitUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wait_until'],
      ),
    );
  }

  @override
  SignInAttempts createAlias(String alias) {
    return SignInAttempts(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converteremployee =
      const RecordIdConverter();
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class SignInAttemptsRow extends DataClass
    implements Insertable<SignInAttemptsRow> {
  final RecordId employee;

  /// The check value the attempts were made against: a new PIN starts from zero on every device.
  final String pinCheck;
  final int failures;
  final int? waitUntil;
  const SignInAttemptsRow({
    required this.employee,
    required this.pinCheck,
    required this.failures,
    this.waitUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['employee'] = Variable<Uint8List>(
        SignInAttempts.$converteremployee.toSql(employee),
      );
    }
    map['pin_check'] = Variable<String>(pinCheck);
    map['failures'] = Variable<int>(failures);
    if (!nullToAbsent || waitUntil != null) {
      map['wait_until'] = Variable<int>(waitUntil);
    }
    return map;
  }

  SignInAttemptsCompanion toCompanion(bool nullToAbsent) {
    return SignInAttemptsCompanion(
      employee: Value(employee),
      pinCheck: Value(pinCheck),
      failures: Value(failures),
      waitUntil: waitUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(waitUntil),
    );
  }

  factory SignInAttemptsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignInAttemptsRow(
      employee: serializer.fromJson<RecordId>(json['employee']),
      pinCheck: serializer.fromJson<String>(json['pin_check']),
      failures: serializer.fromJson<int>(json['failures']),
      waitUntil: serializer.fromJson<int?>(json['wait_until']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'employee': serializer.toJson<RecordId>(employee),
      'pin_check': serializer.toJson<String>(pinCheck),
      'failures': serializer.toJson<int>(failures),
      'wait_until': serializer.toJson<int?>(waitUntil),
    };
  }

  SignInAttemptsRow copyWith({
    RecordId? employee,
    String? pinCheck,
    int? failures,
    Value<int?> waitUntil = const Value.absent(),
  }) => SignInAttemptsRow(
    employee: employee ?? this.employee,
    pinCheck: pinCheck ?? this.pinCheck,
    failures: failures ?? this.failures,
    waitUntil: waitUntil.present ? waitUntil.value : this.waitUntil,
  );
  SignInAttemptsRow copyWithCompanion(SignInAttemptsCompanion data) {
    return SignInAttemptsRow(
      employee: data.employee.present ? data.employee.value : this.employee,
      pinCheck: data.pinCheck.present ? data.pinCheck.value : this.pinCheck,
      failures: data.failures.present ? data.failures.value : this.failures,
      waitUntil: data.waitUntil.present ? data.waitUntil.value : this.waitUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignInAttemptsRow(')
          ..write('employee: $employee, ')
          ..write('pinCheck: $pinCheck, ')
          ..write('failures: $failures, ')
          ..write('waitUntil: $waitUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(employee, pinCheck, failures, waitUntil);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignInAttemptsRow &&
          other.employee == this.employee &&
          other.pinCheck == this.pinCheck &&
          other.failures == this.failures &&
          other.waitUntil == this.waitUntil);
}

class SignInAttemptsCompanion extends UpdateCompanion<SignInAttemptsRow> {
  final Value<RecordId> employee;
  final Value<String> pinCheck;
  final Value<int> failures;
  final Value<int?> waitUntil;
  final Value<int> rowid;
  const SignInAttemptsCompanion({
    this.employee = const Value.absent(),
    this.pinCheck = const Value.absent(),
    this.failures = const Value.absent(),
    this.waitUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignInAttemptsCompanion.insert({
    required RecordId employee,
    required String pinCheck,
    required int failures,
    this.waitUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : employee = Value(employee),
       pinCheck = Value(pinCheck),
       failures = Value(failures);
  static Insertable<SignInAttemptsRow> custom({
    Expression<Uint8List>? employee,
    Expression<String>? pinCheck,
    Expression<int>? failures,
    Expression<int>? waitUntil,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (employee != null) 'employee': employee,
      if (pinCheck != null) 'pin_check': pinCheck,
      if (failures != null) 'failures': failures,
      if (waitUntil != null) 'wait_until': waitUntil,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignInAttemptsCompanion copyWith({
    Value<RecordId>? employee,
    Value<String>? pinCheck,
    Value<int>? failures,
    Value<int?>? waitUntil,
    Value<int>? rowid,
  }) {
    return SignInAttemptsCompanion(
      employee: employee ?? this.employee,
      pinCheck: pinCheck ?? this.pinCheck,
      failures: failures ?? this.failures,
      waitUntil: waitUntil ?? this.waitUntil,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (employee.present) {
      map['employee'] = Variable<Uint8List>(
        SignInAttempts.$converteremployee.toSql(employee.value),
      );
    }
    if (pinCheck.present) {
      map['pin_check'] = Variable<String>(pinCheck.value);
    }
    if (failures.present) {
      map['failures'] = Variable<int>(failures.value);
    }
    if (waitUntil.present) {
      map['wait_until'] = Variable<int>(waitUntil.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignInAttemptsCompanion(')
          ..write('employee: $employee, ')
          ..write('pinCheck: $pinCheck, ')
          ..write('failures: $failures, ')
          ..write('waitUntil: $waitUntil, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Drafts extends Table with TableInfo<Drafts, DraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Drafts(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> employee =
      GeneratedColumn<Uint8List>(
        'employee',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(Drafts.$converteremployee);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [employee, kind, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {employee, kind};
  @override
  DraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRow(
      employee: Drafts.$converteremployee.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}employee'],
        )!,
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  Drafts createAlias(String alias) {
    return Drafts(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converteremployee =
      const RecordIdConverter();
  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY (employee, kind)'];
  @override
  bool get dontWriteConstraints => true;
}

class DraftRow extends DataClass implements Insertable<DraftRow> {
  final RecordId employee;
  final String kind;
  final String content;
  const DraftRow({
    required this.employee,
    required this.kind,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['employee'] = Variable<Uint8List>(
        Drafts.$converteremployee.toSql(employee),
      );
    }
    map['kind'] = Variable<String>(kind);
    map['content'] = Variable<String>(content);
    return map;
  }

  DraftsCompanion toCompanion(bool nullToAbsent) {
    return DraftsCompanion(
      employee: Value(employee),
      kind: Value(kind),
      content: Value(content),
    );
  }

  factory DraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRow(
      employee: serializer.fromJson<RecordId>(json['employee']),
      kind: serializer.fromJson<String>(json['kind']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'employee': serializer.toJson<RecordId>(employee),
      'kind': serializer.toJson<String>(kind),
      'content': serializer.toJson<String>(content),
    };
  }

  DraftRow copyWith({RecordId? employee, String? kind, String? content}) =>
      DraftRow(
        employee: employee ?? this.employee,
        kind: kind ?? this.kind,
        content: content ?? this.content,
      );
  DraftRow copyWithCompanion(DraftsCompanion data) {
    return DraftRow(
      employee: data.employee.present ? data.employee.value : this.employee,
      kind: data.kind.present ? data.kind.value : this.kind,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRow(')
          ..write('employee: $employee, ')
          ..write('kind: $kind, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(employee, kind, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRow &&
          other.employee == this.employee &&
          other.kind == this.kind &&
          other.content == this.content);
}

class DraftsCompanion extends UpdateCompanion<DraftRow> {
  final Value<RecordId> employee;
  final Value<String> kind;
  final Value<String> content;
  final Value<int> rowid;
  const DraftsCompanion({
    this.employee = const Value.absent(),
    this.kind = const Value.absent(),
    this.content = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftsCompanion.insert({
    required RecordId employee,
    required String kind,
    required String content,
    this.rowid = const Value.absent(),
  }) : employee = Value(employee),
       kind = Value(kind),
       content = Value(content);
  static Insertable<DraftRow> custom({
    Expression<Uint8List>? employee,
    Expression<String>? kind,
    Expression<String>? content,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (employee != null) 'employee': employee,
      if (kind != null) 'kind': kind,
      if (content != null) 'content': content,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftsCompanion copyWith({
    Value<RecordId>? employee,
    Value<String>? kind,
    Value<String>? content,
    Value<int>? rowid,
  }) {
    return DraftsCompanion(
      employee: employee ?? this.employee,
      kind: kind ?? this.kind,
      content: content ?? this.content,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (employee.present) {
      map['employee'] = Variable<Uint8List>(
        Drafts.$converteremployee.toSql(employee.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftsCompanion(')
          ..write('employee: $employee, ')
          ..write('kind: $kind, ')
          ..write('content: $content, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Operations extends Table with TableInfo<Operations, OperationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Operations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _arrivalMeta = const VerificationMeta(
    'arrival',
  );
  late final GeneratedColumn<int> arrival = GeneratedColumn<int>(
    'arrival',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> device =
      GeneratedColumn<Uint8List>(
        'device',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(Operations.$converterdevice);
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (number > 0)',
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  late final GeneratedColumn<int> format = GeneratedColumn<int>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _madeMeta = const VerificationMeta('made');
  late final GeneratedColumn<int> made = GeneratedColumn<int>(
    'made',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  late final GeneratedColumn<int> madeAt = GeneratedColumn<int>(
    'made_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    arrival,
    device,
    number,
    format,
    made,
    madeAt,
    body,
    fingerprint,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<OperationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('arrival')) {
      context.handle(
        _arrivalMeta,
        arrival.isAcceptableOrUnknown(data['arrival']!, _arrivalMeta),
      );
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('made')) {
      context.handle(
        _madeMeta,
        made.isAcceptableOrUnknown(data['made']!, _madeMeta),
      );
    } else if (isInserting) {
      context.missing(_madeMeta);
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    } else if (isInserting) {
      context.missing(_madeAtMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {arrival};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {device, number},
  ];
  @override
  OperationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OperationRow(
      arrival: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}arrival'],
      )!,
      device: Operations.$converterdevice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}device'],
        )!,
      ),
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}format'],
      )!,
      made: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made'],
      )!,
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made_at'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
    );
  }

  @override
  Operations createAlias(String alias) {
    return Operations(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterdevice =
      const RecordIdConverter();
  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const ['UNIQUE (device, number)'];
  @override
  bool get dontWriteConstraints => true;
}

class OperationRow extends DataClass implements Insertable<OperationRow> {
  final int arrival;
  final RecordId device;
  final int number;
  final int format;
  final int made;
  final int madeAt;
  final String body;
  final String fingerprint;
  const OperationRow({
    required this.arrival,
    required this.device,
    required this.number,
    required this.format,
    required this.made,
    required this.madeAt,
    required this.body,
    required this.fingerprint,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['arrival'] = Variable<int>(arrival);
    {
      map['device'] = Variable<Uint8List>(
        Operations.$converterdevice.toSql(device),
      );
    }
    map['number'] = Variable<int>(number);
    map['format'] = Variable<int>(format);
    map['made'] = Variable<int>(made);
    map['made_at'] = Variable<int>(madeAt);
    map['body'] = Variable<String>(body);
    map['fingerprint'] = Variable<String>(fingerprint);
    return map;
  }

  OperationsCompanion toCompanion(bool nullToAbsent) {
    return OperationsCompanion(
      arrival: Value(arrival),
      device: Value(device),
      number: Value(number),
      format: Value(format),
      made: Value(made),
      madeAt: Value(madeAt),
      body: Value(body),
      fingerprint: Value(fingerprint),
    );
  }

  factory OperationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OperationRow(
      arrival: serializer.fromJson<int>(json['arrival']),
      device: serializer.fromJson<RecordId>(json['device']),
      number: serializer.fromJson<int>(json['number']),
      format: serializer.fromJson<int>(json['format']),
      made: serializer.fromJson<int>(json['made']),
      madeAt: serializer.fromJson<int>(json['made_at']),
      body: serializer.fromJson<String>(json['body']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'arrival': serializer.toJson<int>(arrival),
      'device': serializer.toJson<RecordId>(device),
      'number': serializer.toJson<int>(number),
      'format': serializer.toJson<int>(format),
      'made': serializer.toJson<int>(made),
      'made_at': serializer.toJson<int>(madeAt),
      'body': serializer.toJson<String>(body),
      'fingerprint': serializer.toJson<String>(fingerprint),
    };
  }

  OperationRow copyWith({
    int? arrival,
    RecordId? device,
    int? number,
    int? format,
    int? made,
    int? madeAt,
    String? body,
    String? fingerprint,
  }) => OperationRow(
    arrival: arrival ?? this.arrival,
    device: device ?? this.device,
    number: number ?? this.number,
    format: format ?? this.format,
    made: made ?? this.made,
    madeAt: madeAt ?? this.madeAt,
    body: body ?? this.body,
    fingerprint: fingerprint ?? this.fingerprint,
  );
  OperationRow copyWithCompanion(OperationsCompanion data) {
    return OperationRow(
      arrival: data.arrival.present ? data.arrival.value : this.arrival,
      device: data.device.present ? data.device.value : this.device,
      number: data.number.present ? data.number.value : this.number,
      format: data.format.present ? data.format.value : this.format,
      made: data.made.present ? data.made.value : this.made,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
      body: data.body.present ? data.body.value : this.body,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OperationRow(')
          ..write('arrival: $arrival, ')
          ..write('device: $device, ')
          ..write('number: $number, ')
          ..write('format: $format, ')
          ..write('made: $made, ')
          ..write('madeAt: $madeAt, ')
          ..write('body: $body, ')
          ..write('fingerprint: $fingerprint')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    arrival,
    device,
    number,
    format,
    made,
    madeAt,
    body,
    fingerprint,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OperationRow &&
          other.arrival == this.arrival &&
          other.device == this.device &&
          other.number == this.number &&
          other.format == this.format &&
          other.made == this.made &&
          other.madeAt == this.madeAt &&
          other.body == this.body &&
          other.fingerprint == this.fingerprint);
}

class OperationsCompanion extends UpdateCompanion<OperationRow> {
  final Value<int> arrival;
  final Value<RecordId> device;
  final Value<int> number;
  final Value<int> format;
  final Value<int> made;
  final Value<int> madeAt;
  final Value<String> body;
  final Value<String> fingerprint;
  const OperationsCompanion({
    this.arrival = const Value.absent(),
    this.device = const Value.absent(),
    this.number = const Value.absent(),
    this.format = const Value.absent(),
    this.made = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.body = const Value.absent(),
    this.fingerprint = const Value.absent(),
  });
  OperationsCompanion.insert({
    this.arrival = const Value.absent(),
    required RecordId device,
    required int number,
    required int format,
    required int made,
    required int madeAt,
    required String body,
    required String fingerprint,
  }) : device = Value(device),
       number = Value(number),
       format = Value(format),
       made = Value(made),
       madeAt = Value(madeAt),
       body = Value(body),
       fingerprint = Value(fingerprint);
  static Insertable<OperationRow> custom({
    Expression<int>? arrival,
    Expression<Uint8List>? device,
    Expression<int>? number,
    Expression<int>? format,
    Expression<int>? made,
    Expression<int>? madeAt,
    Expression<String>? body,
    Expression<String>? fingerprint,
  }) {
    return RawValuesInsertable({
      if (arrival != null) 'arrival': arrival,
      if (device != null) 'device': device,
      if (number != null) 'number': number,
      if (format != null) 'format': format,
      if (made != null) 'made': made,
      if (madeAt != null) 'made_at': madeAt,
      if (body != null) 'body': body,
      if (fingerprint != null) 'fingerprint': fingerprint,
    });
  }

  OperationsCompanion copyWith({
    Value<int>? arrival,
    Value<RecordId>? device,
    Value<int>? number,
    Value<int>? format,
    Value<int>? made,
    Value<int>? madeAt,
    Value<String>? body,
    Value<String>? fingerprint,
  }) {
    return OperationsCompanion(
      arrival: arrival ?? this.arrival,
      device: device ?? this.device,
      number: number ?? this.number,
      format: format ?? this.format,
      made: made ?? this.made,
      madeAt: madeAt ?? this.madeAt,
      body: body ?? this.body,
      fingerprint: fingerprint ?? this.fingerprint,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (arrival.present) {
      map['arrival'] = Variable<int>(arrival.value);
    }
    if (device.present) {
      map['device'] = Variable<Uint8List>(
        Operations.$converterdevice.toSql(device.value),
      );
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (format.present) {
      map['format'] = Variable<int>(format.value);
    }
    if (made.present) {
      map['made'] = Variable<int>(made.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<int>(madeAt.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OperationsCompanion(')
          ..write('arrival: $arrival, ')
          ..write('device: $device, ')
          ..write('number: $number, ')
          ..write('format: $format, ')
          ..write('made: $made, ')
          ..write('madeAt: $madeAt, ')
          ..write('body: $body, ')
          ..write('fingerprint: $fingerprint')
          ..write(')'))
        .toString();
  }
}

class Receipts extends Table with TableInfo<Receipts, ReceiptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Receipts(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> device =
      GeneratedColumn<Uint8List>(
        'device',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(Receipts.$converterdevice);
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _receivedMeta = const VerificationMeta(
    'received',
  );
  late final GeneratedColumn<int> received = GeneratedColumn<int>(
    'received',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _afterRemovalMeta = const VerificationMeta(
    'afterRemoval',
  );
  late final GeneratedColumn<int> afterRemoval = GeneratedColumn<int>(
    'after_removal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    device,
    number,
    received,
    afterRemoval,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('received')) {
      context.handle(
        _receivedMeta,
        received.isAcceptableOrUnknown(data['received']!, _receivedMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedMeta);
    }
    if (data.containsKey('after_removal')) {
      context.handle(
        _afterRemovalMeta,
        afterRemoval.isAcceptableOrUnknown(
          data['after_removal']!,
          _afterRemovalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {device, number};
  @override
  ReceiptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptRow(
      device: Receipts.$converterdevice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}device'],
        )!,
      ),
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      received: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received'],
      )!,
      afterRemoval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}after_removal'],
      )!,
    );
  }

  @override
  Receipts createAlias(String alias) {
    return Receipts(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterdevice =
      const RecordIdConverter();
  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY (device, number)'];
  @override
  bool get dontWriteConstraints => true;
}

class ReceiptRow extends DataClass implements Insertable<ReceiptRow> {
  final RecordId device;
  final int number;
  final int received;
  final int afterRemoval;
  const ReceiptRow({
    required this.device,
    required this.number,
    required this.received,
    required this.afterRemoval,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['device'] = Variable<Uint8List>(
        Receipts.$converterdevice.toSql(device),
      );
    }
    map['number'] = Variable<int>(number);
    map['received'] = Variable<int>(received);
    map['after_removal'] = Variable<int>(afterRemoval);
    return map;
  }

  ReceiptsCompanion toCompanion(bool nullToAbsent) {
    return ReceiptsCompanion(
      device: Value(device),
      number: Value(number),
      received: Value(received),
      afterRemoval: Value(afterRemoval),
    );
  }

  factory ReceiptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptRow(
      device: serializer.fromJson<RecordId>(json['device']),
      number: serializer.fromJson<int>(json['number']),
      received: serializer.fromJson<int>(json['received']),
      afterRemoval: serializer.fromJson<int>(json['after_removal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'device': serializer.toJson<RecordId>(device),
      'number': serializer.toJson<int>(number),
      'received': serializer.toJson<int>(received),
      'after_removal': serializer.toJson<int>(afterRemoval),
    };
  }

  ReceiptRow copyWith({
    RecordId? device,
    int? number,
    int? received,
    int? afterRemoval,
  }) => ReceiptRow(
    device: device ?? this.device,
    number: number ?? this.number,
    received: received ?? this.received,
    afterRemoval: afterRemoval ?? this.afterRemoval,
  );
  ReceiptRow copyWithCompanion(ReceiptsCompanion data) {
    return ReceiptRow(
      device: data.device.present ? data.device.value : this.device,
      number: data.number.present ? data.number.value : this.number,
      received: data.received.present ? data.received.value : this.received,
      afterRemoval: data.afterRemoval.present
          ? data.afterRemoval.value
          : this.afterRemoval,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptRow(')
          ..write('device: $device, ')
          ..write('number: $number, ')
          ..write('received: $received, ')
          ..write('afterRemoval: $afterRemoval')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(device, number, received, afterRemoval);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptRow &&
          other.device == this.device &&
          other.number == this.number &&
          other.received == this.received &&
          other.afterRemoval == this.afterRemoval);
}

class ReceiptsCompanion extends UpdateCompanion<ReceiptRow> {
  final Value<RecordId> device;
  final Value<int> number;
  final Value<int> received;
  final Value<int> afterRemoval;
  final Value<int> rowid;
  const ReceiptsCompanion({
    this.device = const Value.absent(),
    this.number = const Value.absent(),
    this.received = const Value.absent(),
    this.afterRemoval = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceiptsCompanion.insert({
    required RecordId device,
    required int number,
    required int received,
    this.afterRemoval = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : device = Value(device),
       number = Value(number),
       received = Value(received);
  static Insertable<ReceiptRow> custom({
    Expression<Uint8List>? device,
    Expression<int>? number,
    Expression<int>? received,
    Expression<int>? afterRemoval,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (device != null) 'device': device,
      if (number != null) 'number': number,
      if (received != null) 'received': received,
      if (afterRemoval != null) 'after_removal': afterRemoval,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceiptsCompanion copyWith({
    Value<RecordId>? device,
    Value<int>? number,
    Value<int>? received,
    Value<int>? afterRemoval,
    Value<int>? rowid,
  }) {
    return ReceiptsCompanion(
      device: device ?? this.device,
      number: number ?? this.number,
      received: received ?? this.received,
      afterRemoval: afterRemoval ?? this.afterRemoval,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (device.present) {
      map['device'] = Variable<Uint8List>(
        Receipts.$converterdevice.toSql(device.value),
      );
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (received.present) {
      map['received'] = Variable<int>(received.value);
    }
    if (afterRemoval.present) {
      map['after_removal'] = Variable<int>(afterRemoval.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptsCompanion(')
          ..write('device: $device, ')
          ..write('number: $number, ')
          ..write('received: $received, ')
          ..write('afterRemoval: $afterRemoval, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class FieldChanges extends Table with TableInfo<FieldChanges, FieldChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  FieldChanges(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> id =
      GeneratedColumn<Uint8List>(
        'id',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<RecordId>(FieldChanges.$converterid);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> device =
      GeneratedColumn<Uint8List>(
        'device',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(FieldChanges.$converterdevice);
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _targetTableMeta = const VerificationMeta(
    'targetTable',
  );
  late final GeneratedColumn<String> targetTable = GeneratedColumn<String>(
    'target_table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> record =
      GeneratedColumn<Uint8List>(
        'record',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(FieldChanges.$converterrecord);
  static const VerificationMeta _fieldMeta = const VerificationMeta('field');
  late final GeneratedColumn<String> field = GeneratedColumn<String>(
    'field',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  late final GeneratedColumnWithTypeConverter<RecordId?, Uint8List> replaces =
      GeneratedColumn<Uint8List>(
        'replaces',
        aliasedName,
        true,
        type: DriftSqlType.blob,
        requiredDuringInsert: false,
        $customConstraints: '',
      ).withConverter<RecordId?>(FieldChanges.$converterreplacesn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    device,
    number,
    targetTable,
    record,
    field,
    value,
    replaces,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'field_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<FieldChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('target_table')) {
      context.handle(
        _targetTableMeta,
        targetTable.isAcceptableOrUnknown(
          data['target_table']!,
          _targetTableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetTableMeta);
    }
    if (data.containsKey('field')) {
      context.handle(
        _fieldMeta,
        field.isAcceptableOrUnknown(data['field']!, _fieldMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FieldChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FieldChangeRow(
      id: FieldChanges.$converterid.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}id'],
        )!,
      ),
      device: FieldChanges.$converterdevice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}device'],
        )!,
      ),
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      targetTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_table'],
      )!,
      record: FieldChanges.$converterrecord.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}record'],
        )!,
      ),
      field: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
      replaces: FieldChanges.$converterreplacesn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}replaces'],
        ),
      ),
    );
  }

  @override
  FieldChanges createAlias(String alias) {
    return FieldChanges(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterid =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterdevice =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterrecord =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterreplaces =
      const RecordIdConverter();
  static TypeConverter<RecordId?, Uint8List?> $converterreplacesn =
      NullAwareTypeConverter.wrap($converterreplaces);
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class FieldChangeRow extends DataClass implements Insertable<FieldChangeRow> {
  final RecordId id;
  final RecordId device;
  final int number;
  final String targetTable;
  final RecordId record;
  final String field;
  final String? value;
  final RecordId? replaces;
  const FieldChangeRow({
    required this.id,
    required this.device,
    required this.number,
    required this.targetTable,
    required this.record,
    required this.field,
    this.value,
    this.replaces,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['id'] = Variable<Uint8List>(FieldChanges.$converterid.toSql(id));
    }
    {
      map['device'] = Variable<Uint8List>(
        FieldChanges.$converterdevice.toSql(device),
      );
    }
    map['number'] = Variable<int>(number);
    map['target_table'] = Variable<String>(targetTable);
    {
      map['record'] = Variable<Uint8List>(
        FieldChanges.$converterrecord.toSql(record),
      );
    }
    map['field'] = Variable<String>(field);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    if (!nullToAbsent || replaces != null) {
      map['replaces'] = Variable<Uint8List>(
        FieldChanges.$converterreplacesn.toSql(replaces),
      );
    }
    return map;
  }

  FieldChangesCompanion toCompanion(bool nullToAbsent) {
    return FieldChangesCompanion(
      id: Value(id),
      device: Value(device),
      number: Value(number),
      targetTable: Value(targetTable),
      record: Value(record),
      field: Value(field),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
      replaces: replaces == null && nullToAbsent
          ? const Value.absent()
          : Value(replaces),
    );
  }

  factory FieldChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FieldChangeRow(
      id: serializer.fromJson<RecordId>(json['id']),
      device: serializer.fromJson<RecordId>(json['device']),
      number: serializer.fromJson<int>(json['number']),
      targetTable: serializer.fromJson<String>(json['target_table']),
      record: serializer.fromJson<RecordId>(json['record']),
      field: serializer.fromJson<String>(json['field']),
      value: serializer.fromJson<String?>(json['value']),
      replaces: serializer.fromJson<RecordId?>(json['replaces']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<RecordId>(id),
      'device': serializer.toJson<RecordId>(device),
      'number': serializer.toJson<int>(number),
      'target_table': serializer.toJson<String>(targetTable),
      'record': serializer.toJson<RecordId>(record),
      'field': serializer.toJson<String>(field),
      'value': serializer.toJson<String?>(value),
      'replaces': serializer.toJson<RecordId?>(replaces),
    };
  }

  FieldChangeRow copyWith({
    RecordId? id,
    RecordId? device,
    int? number,
    String? targetTable,
    RecordId? record,
    String? field,
    Value<String?> value = const Value.absent(),
    Value<RecordId?> replaces = const Value.absent(),
  }) => FieldChangeRow(
    id: id ?? this.id,
    device: device ?? this.device,
    number: number ?? this.number,
    targetTable: targetTable ?? this.targetTable,
    record: record ?? this.record,
    field: field ?? this.field,
    value: value.present ? value.value : this.value,
    replaces: replaces.present ? replaces.value : this.replaces,
  );
  FieldChangeRow copyWithCompanion(FieldChangesCompanion data) {
    return FieldChangeRow(
      id: data.id.present ? data.id.value : this.id,
      device: data.device.present ? data.device.value : this.device,
      number: data.number.present ? data.number.value : this.number,
      targetTable: data.targetTable.present
          ? data.targetTable.value
          : this.targetTable,
      record: data.record.present ? data.record.value : this.record,
      field: data.field.present ? data.field.value : this.field,
      value: data.value.present ? data.value.value : this.value,
      replaces: data.replaces.present ? data.replaces.value : this.replaces,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FieldChangeRow(')
          ..write('id: $id, ')
          ..write('device: $device, ')
          ..write('number: $number, ')
          ..write('targetTable: $targetTable, ')
          ..write('record: $record, ')
          ..write('field: $field, ')
          ..write('value: $value, ')
          ..write('replaces: $replaces')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    device,
    number,
    targetTable,
    record,
    field,
    value,
    replaces,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FieldChangeRow &&
          other.id == this.id &&
          other.device == this.device &&
          other.number == this.number &&
          other.targetTable == this.targetTable &&
          other.record == this.record &&
          other.field == this.field &&
          other.value == this.value &&
          other.replaces == this.replaces);
}

class FieldChangesCompanion extends UpdateCompanion<FieldChangeRow> {
  final Value<RecordId> id;
  final Value<RecordId> device;
  final Value<int> number;
  final Value<String> targetTable;
  final Value<RecordId> record;
  final Value<String> field;
  final Value<String?> value;
  final Value<RecordId?> replaces;
  final Value<int> rowid;
  const FieldChangesCompanion({
    this.id = const Value.absent(),
    this.device = const Value.absent(),
    this.number = const Value.absent(),
    this.targetTable = const Value.absent(),
    this.record = const Value.absent(),
    this.field = const Value.absent(),
    this.value = const Value.absent(),
    this.replaces = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FieldChangesCompanion.insert({
    required RecordId id,
    required RecordId device,
    required int number,
    required String targetTable,
    required RecordId record,
    required String field,
    this.value = const Value.absent(),
    this.replaces = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       device = Value(device),
       number = Value(number),
       targetTable = Value(targetTable),
       record = Value(record),
       field = Value(field);
  static Insertable<FieldChangeRow> custom({
    Expression<Uint8List>? id,
    Expression<Uint8List>? device,
    Expression<int>? number,
    Expression<String>? targetTable,
    Expression<Uint8List>? record,
    Expression<String>? field,
    Expression<String>? value,
    Expression<Uint8List>? replaces,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (device != null) 'device': device,
      if (number != null) 'number': number,
      if (targetTable != null) 'target_table': targetTable,
      if (record != null) 'record': record,
      if (field != null) 'field': field,
      if (value != null) 'value': value,
      if (replaces != null) 'replaces': replaces,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FieldChangesCompanion copyWith({
    Value<RecordId>? id,
    Value<RecordId>? device,
    Value<int>? number,
    Value<String>? targetTable,
    Value<RecordId>? record,
    Value<String>? field,
    Value<String?>? value,
    Value<RecordId?>? replaces,
    Value<int>? rowid,
  }) {
    return FieldChangesCompanion(
      id: id ?? this.id,
      device: device ?? this.device,
      number: number ?? this.number,
      targetTable: targetTable ?? this.targetTable,
      record: record ?? this.record,
      field: field ?? this.field,
      value: value ?? this.value,
      replaces: replaces ?? this.replaces,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<Uint8List>(
        FieldChanges.$converterid.toSql(id.value),
      );
    }
    if (device.present) {
      map['device'] = Variable<Uint8List>(
        FieldChanges.$converterdevice.toSql(device.value),
      );
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (targetTable.present) {
      map['target_table'] = Variable<String>(targetTable.value);
    }
    if (record.present) {
      map['record'] = Variable<Uint8List>(
        FieldChanges.$converterrecord.toSql(record.value),
      );
    }
    if (field.present) {
      map['field'] = Variable<String>(field.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (replaces.present) {
      map['replaces'] = Variable<Uint8List>(
        FieldChanges.$converterreplacesn.toSql(replaces.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FieldChangesCompanion(')
          ..write('id: $id, ')
          ..write('device: $device, ')
          ..write('number: $number, ')
          ..write('targetTable: $targetTable, ')
          ..write('record: $record, ')
          ..write('field: $field, ')
          ..write('value: $value, ')
          ..write('replaces: $replaces, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Shops extends Table with TableInfo<Shops, ShopRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Shops(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> id =
      GeneratedColumn<Uint8List>(
        'id',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<RecordId>(Shops.$converterid);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _devicesMeta = const VerificationMeta(
    'devices',
  );
  late final GeneratedColumn<int> devices = GeneratedColumn<int>(
    'devices',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _usedMeta = const VerificationMeta('used');
  late final GeneratedColumn<int> used = GeneratedColumn<int>(
    'used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _repairMeta = const VerificationMeta('repair');
  late final GeneratedColumn<int> repair = GeneratedColumn<int>(
    'repair',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _softwareMeta = const VerificationMeta(
    'software',
  );
  late final GeneratedColumn<int> software = GeneratedColumn<int>(
    'software',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _topupMeta = const VerificationMeta('topup');
  late final GeneratedColumn<int> topup = GeneratedColumn<int>(
    'topup',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _rateInUseMeta = const VerificationMeta(
    'rateInUse',
  );
  late final GeneratedColumn<String> rateInUse = GeneratedColumn<String>(
    'rate_in_use',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'market\'',
    defaultValue: const CustomExpression('\'market\''),
  );
  static const VerificationMeta _cashRoundingMeta = const VerificationMeta(
    'cashRounding',
  );
  late final GeneratedColumn<String> cashRounding = GeneratedColumn<String>(
    'cash_rounding',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'nearest:10\'',
    defaultValue: const CustomExpression('\'nearest:10\''),
  );
  static const VerificationMeta _showOldPoundsMeta = const VerificationMeta(
    'showOldPounds',
  );
  late final GeneratedColumn<int> showOldPounds = GeneratedColumn<int>(
    'show_old_pounds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    timeZone,
    devices,
    used,
    repair,
    software,
    topup,
    rateInUse,
    cashRounding,
    showOldPounds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shops';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShopRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('devices')) {
      context.handle(
        _devicesMeta,
        devices.isAcceptableOrUnknown(data['devices']!, _devicesMeta),
      );
    }
    if (data.containsKey('used')) {
      context.handle(
        _usedMeta,
        used.isAcceptableOrUnknown(data['used']!, _usedMeta),
      );
    }
    if (data.containsKey('repair')) {
      context.handle(
        _repairMeta,
        repair.isAcceptableOrUnknown(data['repair']!, _repairMeta),
      );
    }
    if (data.containsKey('software')) {
      context.handle(
        _softwareMeta,
        software.isAcceptableOrUnknown(data['software']!, _softwareMeta),
      );
    }
    if (data.containsKey('topup')) {
      context.handle(
        _topupMeta,
        topup.isAcceptableOrUnknown(data['topup']!, _topupMeta),
      );
    }
    if (data.containsKey('rate_in_use')) {
      context.handle(
        _rateInUseMeta,
        rateInUse.isAcceptableOrUnknown(data['rate_in_use']!, _rateInUseMeta),
      );
    }
    if (data.containsKey('cash_rounding')) {
      context.handle(
        _cashRoundingMeta,
        cashRounding.isAcceptableOrUnknown(
          data['cash_rounding']!,
          _cashRoundingMeta,
        ),
      );
    }
    if (data.containsKey('show_old_pounds')) {
      context.handle(
        _showOldPoundsMeta,
        showOldPounds.isAcceptableOrUnknown(
          data['show_old_pounds']!,
          _showOldPoundsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShopRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShopRow(
      id: Shops.$converterid.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}id'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      devices: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}devices'],
      )!,
      used: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used'],
      )!,
      repair: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repair'],
      )!,
      software: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}software'],
      )!,
      topup: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}topup'],
      )!,
      rateInUse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rate_in_use'],
      )!,
      cashRounding: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cash_rounding'],
      )!,
      showOldPounds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}show_old_pounds'],
      )!,
    );
  }

  @override
  Shops createAlias(String alias) {
    return Shops(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterid =
      const RecordIdConverter();
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class ShopRow extends DataClass implements Insertable<ShopRow> {
  final RecordId id;
  final String name;
  final String timeZone;

  /// The feature switches of release 1 (decision 0015), named by their keys. A shop has everything until told otherwise.
  final int devices;
  final int used;
  final int repair;
  final int software;
  final int topup;

  /// How the shop handles its currencies (S-002). Each keeps its first value until the owner changes it.
  final String rateInUse;

  /// Direction and step in one value, so that a change made on two devices never ends as half of each.
  final String cashRounding;
  final int showOldPounds;
  const ShopRow({
    required this.id,
    required this.name,
    required this.timeZone,
    required this.devices,
    required this.used,
    required this.repair,
    required this.software,
    required this.topup,
    required this.rateInUse,
    required this.cashRounding,
    required this.showOldPounds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['id'] = Variable<Uint8List>(Shops.$converterid.toSql(id));
    }
    map['name'] = Variable<String>(name);
    map['time_zone'] = Variable<String>(timeZone);
    map['devices'] = Variable<int>(devices);
    map['used'] = Variable<int>(used);
    map['repair'] = Variable<int>(repair);
    map['software'] = Variable<int>(software);
    map['topup'] = Variable<int>(topup);
    map['rate_in_use'] = Variable<String>(rateInUse);
    map['cash_rounding'] = Variable<String>(cashRounding);
    map['show_old_pounds'] = Variable<int>(showOldPounds);
    return map;
  }

  ShopsCompanion toCompanion(bool nullToAbsent) {
    return ShopsCompanion(
      id: Value(id),
      name: Value(name),
      timeZone: Value(timeZone),
      devices: Value(devices),
      used: Value(used),
      repair: Value(repair),
      software: Value(software),
      topup: Value(topup),
      rateInUse: Value(rateInUse),
      cashRounding: Value(cashRounding),
      showOldPounds: Value(showOldPounds),
    );
  }

  factory ShopRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShopRow(
      id: serializer.fromJson<RecordId>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      timeZone: serializer.fromJson<String>(json['time_zone']),
      devices: serializer.fromJson<int>(json['devices']),
      used: serializer.fromJson<int>(json['used']),
      repair: serializer.fromJson<int>(json['repair']),
      software: serializer.fromJson<int>(json['software']),
      topup: serializer.fromJson<int>(json['topup']),
      rateInUse: serializer.fromJson<String>(json['rate_in_use']),
      cashRounding: serializer.fromJson<String>(json['cash_rounding']),
      showOldPounds: serializer.fromJson<int>(json['show_old_pounds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<RecordId>(id),
      'name': serializer.toJson<String>(name),
      'time_zone': serializer.toJson<String>(timeZone),
      'devices': serializer.toJson<int>(devices),
      'used': serializer.toJson<int>(used),
      'repair': serializer.toJson<int>(repair),
      'software': serializer.toJson<int>(software),
      'topup': serializer.toJson<int>(topup),
      'rate_in_use': serializer.toJson<String>(rateInUse),
      'cash_rounding': serializer.toJson<String>(cashRounding),
      'show_old_pounds': serializer.toJson<int>(showOldPounds),
    };
  }

  ShopRow copyWith({
    RecordId? id,
    String? name,
    String? timeZone,
    int? devices,
    int? used,
    int? repair,
    int? software,
    int? topup,
    String? rateInUse,
    String? cashRounding,
    int? showOldPounds,
  }) => ShopRow(
    id: id ?? this.id,
    name: name ?? this.name,
    timeZone: timeZone ?? this.timeZone,
    devices: devices ?? this.devices,
    used: used ?? this.used,
    repair: repair ?? this.repair,
    software: software ?? this.software,
    topup: topup ?? this.topup,
    rateInUse: rateInUse ?? this.rateInUse,
    cashRounding: cashRounding ?? this.cashRounding,
    showOldPounds: showOldPounds ?? this.showOldPounds,
  );
  ShopRow copyWithCompanion(ShopsCompanion data) {
    return ShopRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      devices: data.devices.present ? data.devices.value : this.devices,
      used: data.used.present ? data.used.value : this.used,
      repair: data.repair.present ? data.repair.value : this.repair,
      software: data.software.present ? data.software.value : this.software,
      topup: data.topup.present ? data.topup.value : this.topup,
      rateInUse: data.rateInUse.present ? data.rateInUse.value : this.rateInUse,
      cashRounding: data.cashRounding.present
          ? data.cashRounding.value
          : this.cashRounding,
      showOldPounds: data.showOldPounds.present
          ? data.showOldPounds.value
          : this.showOldPounds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShopRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('timeZone: $timeZone, ')
          ..write('devices: $devices, ')
          ..write('used: $used, ')
          ..write('repair: $repair, ')
          ..write('software: $software, ')
          ..write('topup: $topup, ')
          ..write('rateInUse: $rateInUse, ')
          ..write('cashRounding: $cashRounding, ')
          ..write('showOldPounds: $showOldPounds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    timeZone,
    devices,
    used,
    repair,
    software,
    topup,
    rateInUse,
    cashRounding,
    showOldPounds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShopRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.timeZone == this.timeZone &&
          other.devices == this.devices &&
          other.used == this.used &&
          other.repair == this.repair &&
          other.software == this.software &&
          other.topup == this.topup &&
          other.rateInUse == this.rateInUse &&
          other.cashRounding == this.cashRounding &&
          other.showOldPounds == this.showOldPounds);
}

class ShopsCompanion extends UpdateCompanion<ShopRow> {
  final Value<RecordId> id;
  final Value<String> name;
  final Value<String> timeZone;
  final Value<int> devices;
  final Value<int> used;
  final Value<int> repair;
  final Value<int> software;
  final Value<int> topup;
  final Value<String> rateInUse;
  final Value<String> cashRounding;
  final Value<int> showOldPounds;
  final Value<int> rowid;
  const ShopsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.devices = const Value.absent(),
    this.used = const Value.absent(),
    this.repair = const Value.absent(),
    this.software = const Value.absent(),
    this.topup = const Value.absent(),
    this.rateInUse = const Value.absent(),
    this.cashRounding = const Value.absent(),
    this.showOldPounds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShopsCompanion.insert({
    required RecordId id,
    required String name,
    required String timeZone,
    this.devices = const Value.absent(),
    this.used = const Value.absent(),
    this.repair = const Value.absent(),
    this.software = const Value.absent(),
    this.topup = const Value.absent(),
    this.rateInUse = const Value.absent(),
    this.cashRounding = const Value.absent(),
    this.showOldPounds = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       timeZone = Value(timeZone);
  static Insertable<ShopRow> custom({
    Expression<Uint8List>? id,
    Expression<String>? name,
    Expression<String>? timeZone,
    Expression<int>? devices,
    Expression<int>? used,
    Expression<int>? repair,
    Expression<int>? software,
    Expression<int>? topup,
    Expression<String>? rateInUse,
    Expression<String>? cashRounding,
    Expression<int>? showOldPounds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (timeZone != null) 'time_zone': timeZone,
      if (devices != null) 'devices': devices,
      if (used != null) 'used': used,
      if (repair != null) 'repair': repair,
      if (software != null) 'software': software,
      if (topup != null) 'topup': topup,
      if (rateInUse != null) 'rate_in_use': rateInUse,
      if (cashRounding != null) 'cash_rounding': cashRounding,
      if (showOldPounds != null) 'show_old_pounds': showOldPounds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShopsCompanion copyWith({
    Value<RecordId>? id,
    Value<String>? name,
    Value<String>? timeZone,
    Value<int>? devices,
    Value<int>? used,
    Value<int>? repair,
    Value<int>? software,
    Value<int>? topup,
    Value<String>? rateInUse,
    Value<String>? cashRounding,
    Value<int>? showOldPounds,
    Value<int>? rowid,
  }) {
    return ShopsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      timeZone: timeZone ?? this.timeZone,
      devices: devices ?? this.devices,
      used: used ?? this.used,
      repair: repair ?? this.repair,
      software: software ?? this.software,
      topup: topup ?? this.topup,
      rateInUse: rateInUse ?? this.rateInUse,
      cashRounding: cashRounding ?? this.cashRounding,
      showOldPounds: showOldPounds ?? this.showOldPounds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<Uint8List>(Shops.$converterid.toSql(id.value));
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (devices.present) {
      map['devices'] = Variable<int>(devices.value);
    }
    if (used.present) {
      map['used'] = Variable<int>(used.value);
    }
    if (repair.present) {
      map['repair'] = Variable<int>(repair.value);
    }
    if (software.present) {
      map['software'] = Variable<int>(software.value);
    }
    if (topup.present) {
      map['topup'] = Variable<int>(topup.value);
    }
    if (rateInUse.present) {
      map['rate_in_use'] = Variable<String>(rateInUse.value);
    }
    if (cashRounding.present) {
      map['cash_rounding'] = Variable<String>(cashRounding.value);
    }
    if (showOldPounds.present) {
      map['show_old_pounds'] = Variable<int>(showOldPounds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShopsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('timeZone: $timeZone, ')
          ..write('devices: $devices, ')
          ..write('used: $used, ')
          ..write('repair: $repair, ')
          ..write('software: $software, ')
          ..write('topup: $topup, ')
          ..write('rateInUse: $rateInUse, ')
          ..write('cashRounding: $cashRounding, ')
          ..write('showOldPounds: $showOldPounds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Branches extends Table with TableInfo<Branches, BranchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Branches(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> id =
      GeneratedColumn<Uint8List>(
        'id',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<RecordId>(Branches.$converterid);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _customerSeesMeta = const VerificationMeta(
    'customerSees',
  );
  late final GeneratedColumn<String> customerSees = GeneratedColumn<String>(
    'customer_sees',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'syp\'',
    defaultValue: const CustomExpression('\'syp\''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, customerSees];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'branches';
  @override
  VerificationContext validateIntegrity(
    Insertable<BranchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('customer_sees')) {
      context.handle(
        _customerSeesMeta,
        customerSees.isAcceptableOrUnknown(
          data['customer_sees']!,
          _customerSeesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BranchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BranchRow(
      id: Branches.$converterid.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}id'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      customerSees: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_sees'],
      )!,
    );
  }

  @override
  Branches createAlias(String alias) {
    return Branches(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterid =
      const RecordIdConverter();
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class BranchRow extends DataClass implements Insertable<BranchRow> {
  final RecordId id;
  final String name;
  final String customerSees;
  const BranchRow({
    required this.id,
    required this.name,
    required this.customerSees,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['id'] = Variable<Uint8List>(Branches.$converterid.toSql(id));
    }
    map['name'] = Variable<String>(name);
    map['customer_sees'] = Variable<String>(customerSees);
    return map;
  }

  BranchesCompanion toCompanion(bool nullToAbsent) {
    return BranchesCompanion(
      id: Value(id),
      name: Value(name),
      customerSees: Value(customerSees),
    );
  }

  factory BranchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BranchRow(
      id: serializer.fromJson<RecordId>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      customerSees: serializer.fromJson<String>(json['customer_sees']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<RecordId>(id),
      'name': serializer.toJson<String>(name),
      'customer_sees': serializer.toJson<String>(customerSees),
    };
  }

  BranchRow copyWith({RecordId? id, String? name, String? customerSees}) =>
      BranchRow(
        id: id ?? this.id,
        name: name ?? this.name,
        customerSees: customerSees ?? this.customerSees,
      );
  BranchRow copyWithCompanion(BranchesCompanion data) {
    return BranchRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      customerSees: data.customerSees.present
          ? data.customerSees.value
          : this.customerSees,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BranchRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('customerSees: $customerSees')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, customerSees);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BranchRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.customerSees == this.customerSees);
}

class BranchesCompanion extends UpdateCompanion<BranchRow> {
  final Value<RecordId> id;
  final Value<String> name;
  final Value<String> customerSees;
  final Value<int> rowid;
  const BranchesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.customerSees = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BranchesCompanion.insert({
    required RecordId id,
    required String name,
    this.customerSees = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<BranchRow> custom({
    Expression<Uint8List>? id,
    Expression<String>? name,
    Expression<String>? customerSees,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (customerSees != null) 'customer_sees': customerSees,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BranchesCompanion copyWith({
    Value<RecordId>? id,
    Value<String>? name,
    Value<String>? customerSees,
    Value<int>? rowid,
  }) {
    return BranchesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      customerSees: customerSees ?? this.customerSees,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<Uint8List>(Branches.$converterid.toSql(id.value));
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (customerSees.present) {
      map['customer_sees'] = Variable<String>(customerSees.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BranchesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('customerSees: $customerSees, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Employees extends Table with TableInfo<Employees, EmployeeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Employees(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> id =
      GeneratedColumn<Uint8List>(
        'id',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<RecordId>(Employees.$converterid);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> branch =
      GeneratedColumn<Uint8List>(
        'branch',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(Employees.$converterbranch);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isOwnerMeta = const VerificationMeta(
    'isOwner',
  );
  late final GeneratedColumn<int> isOwner = GeneratedColumn<int>(
    'is_owner',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pinCheckMeta = const VerificationMeta(
    'pinCheck',
  );
  late final GeneratedColumn<String> pinCheck = GeneratedColumn<String>(
    'pin_check',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pinStoppedMeta = const VerificationMeta(
    'pinStopped',
  );
  late final GeneratedColumn<int> pinStopped = GeneratedColumn<int>(
    'pin_stopped',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'seller\'',
    defaultValue: const CustomExpression('\'seller\''),
  );
  static const VerificationMeta _isSuspendedMeta = const VerificationMeta(
    'isSuspended',
  );
  late final GeneratedColumn<int> isSuspended = GeneratedColumn<int>(
    'is_suspended',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _pinIsTemporaryMeta = const VerificationMeta(
    'pinIsTemporary',
  );
  late final GeneratedColumn<int> pinIsTemporary = GeneratedColumn<int>(
    'pin_is_temporary',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _seeCostMeta = const VerificationMeta(
    'seeCost',
  );
  late final GeneratedColumn<int> seeCost = GeneratedColumn<int>(
    'see_cost',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _sellBelowPriceMeta = const VerificationMeta(
    'sellBelowPrice',
  );
  late final GeneratedColumn<int> sellBelowPrice = GeneratedColumn<int>(
    'sell_below_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _discountAboveLimitMeta =
      const VerificationMeta('discountAboveLimit');
  late final GeneratedColumn<int> discountAboveLimit = GeneratedColumn<int>(
    'discount_above_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _changeInvoiceMeta = const VerificationMeta(
    'changeInvoice',
  );
  late final GeneratedColumn<int> changeInvoice = GeneratedColumn<int>(
    'change_invoice',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _refundMeta = const VerificationMeta('refund');
  late final GeneratedColumn<int> refund = GeneratedColumn<int>(
    'refund',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _adjustQuantityMeta = const VerificationMeta(
    'adjustQuantity',
  );
  late final GeneratedColumn<int> adjustQuantity = GeneratedColumn<int>(
    'adjust_quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _useCashBoxMeta = const VerificationMeta(
    'useCashBox',
  );
  late final GeneratedColumn<int> useCashBox = GeneratedColumn<int>(
    'use_cash_box',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _seeOthersSalesMeta = const VerificationMeta(
    'seeOthersSales',
  );
  late final GeneratedColumn<int> seeOthersSales = GeneratedColumn<int>(
    'see_others_sales',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _seeDebtsMeta = const VerificationMeta(
    'seeDebts',
  );
  late final GeneratedColumn<int> seeDebts = GeneratedColumn<int>(
    'see_debts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _changeExchangeRateMeta =
      const VerificationMeta('changeExchangeRate');
  late final GeneratedColumn<int> changeExchangeRate = GeneratedColumn<int>(
    'change_exchange_rate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _seePasscodesMeta = const VerificationMeta(
    'seePasscodes',
  );
  late final GeneratedColumn<int> seePasscodes = GeneratedColumn<int>(
    'see_passcodes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _exportDataMeta = const VerificationMeta(
    'exportData',
  );
  late final GeneratedColumn<int> exportData = GeneratedColumn<int>(
    'export_data',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    branch,
    name,
    isOwner,
    pinCheck,
    pinStopped,
    role,
    isSuspended,
    pinIsTemporary,
    seeCost,
    sellBelowPrice,
    discountAboveLimit,
    changeInvoice,
    refund,
    adjustQuantity,
    useCashBox,
    seeOthersSales,
    seeDebts,
    changeExchangeRate,
    seePasscodes,
    exportData,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'employees';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmployeeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_owner')) {
      context.handle(
        _isOwnerMeta,
        isOwner.isAcceptableOrUnknown(data['is_owner']!, _isOwnerMeta),
      );
    } else if (isInserting) {
      context.missing(_isOwnerMeta);
    }
    if (data.containsKey('pin_check')) {
      context.handle(
        _pinCheckMeta,
        pinCheck.isAcceptableOrUnknown(data['pin_check']!, _pinCheckMeta),
      );
    } else if (isInserting) {
      context.missing(_pinCheckMeta);
    }
    if (data.containsKey('pin_stopped')) {
      context.handle(
        _pinStoppedMeta,
        pinStopped.isAcceptableOrUnknown(data['pin_stopped']!, _pinStoppedMeta),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('is_suspended')) {
      context.handle(
        _isSuspendedMeta,
        isSuspended.isAcceptableOrUnknown(
          data['is_suspended']!,
          _isSuspendedMeta,
        ),
      );
    }
    if (data.containsKey('pin_is_temporary')) {
      context.handle(
        _pinIsTemporaryMeta,
        pinIsTemporary.isAcceptableOrUnknown(
          data['pin_is_temporary']!,
          _pinIsTemporaryMeta,
        ),
      );
    }
    if (data.containsKey('see_cost')) {
      context.handle(
        _seeCostMeta,
        seeCost.isAcceptableOrUnknown(data['see_cost']!, _seeCostMeta),
      );
    }
    if (data.containsKey('sell_below_price')) {
      context.handle(
        _sellBelowPriceMeta,
        sellBelowPrice.isAcceptableOrUnknown(
          data['sell_below_price']!,
          _sellBelowPriceMeta,
        ),
      );
    }
    if (data.containsKey('discount_above_limit')) {
      context.handle(
        _discountAboveLimitMeta,
        discountAboveLimit.isAcceptableOrUnknown(
          data['discount_above_limit']!,
          _discountAboveLimitMeta,
        ),
      );
    }
    if (data.containsKey('change_invoice')) {
      context.handle(
        _changeInvoiceMeta,
        changeInvoice.isAcceptableOrUnknown(
          data['change_invoice']!,
          _changeInvoiceMeta,
        ),
      );
    }
    if (data.containsKey('refund')) {
      context.handle(
        _refundMeta,
        refund.isAcceptableOrUnknown(data['refund']!, _refundMeta),
      );
    }
    if (data.containsKey('adjust_quantity')) {
      context.handle(
        _adjustQuantityMeta,
        adjustQuantity.isAcceptableOrUnknown(
          data['adjust_quantity']!,
          _adjustQuantityMeta,
        ),
      );
    }
    if (data.containsKey('use_cash_box')) {
      context.handle(
        _useCashBoxMeta,
        useCashBox.isAcceptableOrUnknown(
          data['use_cash_box']!,
          _useCashBoxMeta,
        ),
      );
    }
    if (data.containsKey('see_others_sales')) {
      context.handle(
        _seeOthersSalesMeta,
        seeOthersSales.isAcceptableOrUnknown(
          data['see_others_sales']!,
          _seeOthersSalesMeta,
        ),
      );
    }
    if (data.containsKey('see_debts')) {
      context.handle(
        _seeDebtsMeta,
        seeDebts.isAcceptableOrUnknown(data['see_debts']!, _seeDebtsMeta),
      );
    }
    if (data.containsKey('change_exchange_rate')) {
      context.handle(
        _changeExchangeRateMeta,
        changeExchangeRate.isAcceptableOrUnknown(
          data['change_exchange_rate']!,
          _changeExchangeRateMeta,
        ),
      );
    }
    if (data.containsKey('see_passcodes')) {
      context.handle(
        _seePasscodesMeta,
        seePasscodes.isAcceptableOrUnknown(
          data['see_passcodes']!,
          _seePasscodesMeta,
        ),
      );
    }
    if (data.containsKey('export_data')) {
      context.handle(
        _exportDataMeta,
        exportData.isAcceptableOrUnknown(data['export_data']!, _exportDataMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EmployeeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmployeeRow(
      id: Employees.$converterid.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}id'],
        )!,
      ),
      branch: Employees.$converterbranch.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}branch'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isOwner: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_owner'],
      )!,
      pinCheck: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_check'],
      )!,
      pinStopped: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pin_stopped'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      isSuspended: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_suspended'],
      )!,
      pinIsTemporary: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pin_is_temporary'],
      )!,
      seeCost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}see_cost'],
      )!,
      sellBelowPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sell_below_price'],
      )!,
      discountAboveLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discount_above_limit'],
      )!,
      changeInvoice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}change_invoice'],
      )!,
      refund: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refund'],
      )!,
      adjustQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}adjust_quantity'],
      )!,
      useCashBox: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}use_cash_box'],
      )!,
      seeOthersSales: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}see_others_sales'],
      )!,
      seeDebts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}see_debts'],
      )!,
      changeExchangeRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}change_exchange_rate'],
      )!,
      seePasscodes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}see_passcodes'],
      )!,
      exportData: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}export_data'],
      )!,
    );
  }

  @override
  Employees createAlias(String alias) {
    return Employees(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterid =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterbranch =
      const RecordIdConverter();
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class EmployeeRow extends DataClass implements Insertable<EmployeeRow> {
  final RecordId id;
  final RecordId branch;
  final String name;
  final int isOwner;
  final String pinCheck;
  final int pinStopped;

  /// What follows came with format 2. An operation of format 1 leaves it out, so the defaults are what that person is
  /// now: a seller with the usual permissions. Where is_owner is 1, that alone counts and the role says nothing.
  final String role;
  final int isSuspended;

  /// Changes only together with pin_check.
  final int pinIsTemporary;
  final int seeCost;
  final int sellBelowPrice;
  final int discountAboveLimit;
  final int changeInvoice;
  final int refund;
  final int adjustQuantity;
  final int useCashBox;
  final int seeOthersSales;
  final int seeDebts;
  final int changeExchangeRate;
  final int seePasscodes;
  final int exportData;
  const EmployeeRow({
    required this.id,
    required this.branch,
    required this.name,
    required this.isOwner,
    required this.pinCheck,
    required this.pinStopped,
    required this.role,
    required this.isSuspended,
    required this.pinIsTemporary,
    required this.seeCost,
    required this.sellBelowPrice,
    required this.discountAboveLimit,
    required this.changeInvoice,
    required this.refund,
    required this.adjustQuantity,
    required this.useCashBox,
    required this.seeOthersSales,
    required this.seeDebts,
    required this.changeExchangeRate,
    required this.seePasscodes,
    required this.exportData,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['id'] = Variable<Uint8List>(Employees.$converterid.toSql(id));
    }
    {
      map['branch'] = Variable<Uint8List>(
        Employees.$converterbranch.toSql(branch),
      );
    }
    map['name'] = Variable<String>(name);
    map['is_owner'] = Variable<int>(isOwner);
    map['pin_check'] = Variable<String>(pinCheck);
    map['pin_stopped'] = Variable<int>(pinStopped);
    map['role'] = Variable<String>(role);
    map['is_suspended'] = Variable<int>(isSuspended);
    map['pin_is_temporary'] = Variable<int>(pinIsTemporary);
    map['see_cost'] = Variable<int>(seeCost);
    map['sell_below_price'] = Variable<int>(sellBelowPrice);
    map['discount_above_limit'] = Variable<int>(discountAboveLimit);
    map['change_invoice'] = Variable<int>(changeInvoice);
    map['refund'] = Variable<int>(refund);
    map['adjust_quantity'] = Variable<int>(adjustQuantity);
    map['use_cash_box'] = Variable<int>(useCashBox);
    map['see_others_sales'] = Variable<int>(seeOthersSales);
    map['see_debts'] = Variable<int>(seeDebts);
    map['change_exchange_rate'] = Variable<int>(changeExchangeRate);
    map['see_passcodes'] = Variable<int>(seePasscodes);
    map['export_data'] = Variable<int>(exportData);
    return map;
  }

  EmployeesCompanion toCompanion(bool nullToAbsent) {
    return EmployeesCompanion(
      id: Value(id),
      branch: Value(branch),
      name: Value(name),
      isOwner: Value(isOwner),
      pinCheck: Value(pinCheck),
      pinStopped: Value(pinStopped),
      role: Value(role),
      isSuspended: Value(isSuspended),
      pinIsTemporary: Value(pinIsTemporary),
      seeCost: Value(seeCost),
      sellBelowPrice: Value(sellBelowPrice),
      discountAboveLimit: Value(discountAboveLimit),
      changeInvoice: Value(changeInvoice),
      refund: Value(refund),
      adjustQuantity: Value(adjustQuantity),
      useCashBox: Value(useCashBox),
      seeOthersSales: Value(seeOthersSales),
      seeDebts: Value(seeDebts),
      changeExchangeRate: Value(changeExchangeRate),
      seePasscodes: Value(seePasscodes),
      exportData: Value(exportData),
    );
  }

  factory EmployeeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmployeeRow(
      id: serializer.fromJson<RecordId>(json['id']),
      branch: serializer.fromJson<RecordId>(json['branch']),
      name: serializer.fromJson<String>(json['name']),
      isOwner: serializer.fromJson<int>(json['is_owner']),
      pinCheck: serializer.fromJson<String>(json['pin_check']),
      pinStopped: serializer.fromJson<int>(json['pin_stopped']),
      role: serializer.fromJson<String>(json['role']),
      isSuspended: serializer.fromJson<int>(json['is_suspended']),
      pinIsTemporary: serializer.fromJson<int>(json['pin_is_temporary']),
      seeCost: serializer.fromJson<int>(json['see_cost']),
      sellBelowPrice: serializer.fromJson<int>(json['sell_below_price']),
      discountAboveLimit: serializer.fromJson<int>(
        json['discount_above_limit'],
      ),
      changeInvoice: serializer.fromJson<int>(json['change_invoice']),
      refund: serializer.fromJson<int>(json['refund']),
      adjustQuantity: serializer.fromJson<int>(json['adjust_quantity']),
      useCashBox: serializer.fromJson<int>(json['use_cash_box']),
      seeOthersSales: serializer.fromJson<int>(json['see_others_sales']),
      seeDebts: serializer.fromJson<int>(json['see_debts']),
      changeExchangeRate: serializer.fromJson<int>(
        json['change_exchange_rate'],
      ),
      seePasscodes: serializer.fromJson<int>(json['see_passcodes']),
      exportData: serializer.fromJson<int>(json['export_data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<RecordId>(id),
      'branch': serializer.toJson<RecordId>(branch),
      'name': serializer.toJson<String>(name),
      'is_owner': serializer.toJson<int>(isOwner),
      'pin_check': serializer.toJson<String>(pinCheck),
      'pin_stopped': serializer.toJson<int>(pinStopped),
      'role': serializer.toJson<String>(role),
      'is_suspended': serializer.toJson<int>(isSuspended),
      'pin_is_temporary': serializer.toJson<int>(pinIsTemporary),
      'see_cost': serializer.toJson<int>(seeCost),
      'sell_below_price': serializer.toJson<int>(sellBelowPrice),
      'discount_above_limit': serializer.toJson<int>(discountAboveLimit),
      'change_invoice': serializer.toJson<int>(changeInvoice),
      'refund': serializer.toJson<int>(refund),
      'adjust_quantity': serializer.toJson<int>(adjustQuantity),
      'use_cash_box': serializer.toJson<int>(useCashBox),
      'see_others_sales': serializer.toJson<int>(seeOthersSales),
      'see_debts': serializer.toJson<int>(seeDebts),
      'change_exchange_rate': serializer.toJson<int>(changeExchangeRate),
      'see_passcodes': serializer.toJson<int>(seePasscodes),
      'export_data': serializer.toJson<int>(exportData),
    };
  }

  EmployeeRow copyWith({
    RecordId? id,
    RecordId? branch,
    String? name,
    int? isOwner,
    String? pinCheck,
    int? pinStopped,
    String? role,
    int? isSuspended,
    int? pinIsTemporary,
    int? seeCost,
    int? sellBelowPrice,
    int? discountAboveLimit,
    int? changeInvoice,
    int? refund,
    int? adjustQuantity,
    int? useCashBox,
    int? seeOthersSales,
    int? seeDebts,
    int? changeExchangeRate,
    int? seePasscodes,
    int? exportData,
  }) => EmployeeRow(
    id: id ?? this.id,
    branch: branch ?? this.branch,
    name: name ?? this.name,
    isOwner: isOwner ?? this.isOwner,
    pinCheck: pinCheck ?? this.pinCheck,
    pinStopped: pinStopped ?? this.pinStopped,
    role: role ?? this.role,
    isSuspended: isSuspended ?? this.isSuspended,
    pinIsTemporary: pinIsTemporary ?? this.pinIsTemporary,
    seeCost: seeCost ?? this.seeCost,
    sellBelowPrice: sellBelowPrice ?? this.sellBelowPrice,
    discountAboveLimit: discountAboveLimit ?? this.discountAboveLimit,
    changeInvoice: changeInvoice ?? this.changeInvoice,
    refund: refund ?? this.refund,
    adjustQuantity: adjustQuantity ?? this.adjustQuantity,
    useCashBox: useCashBox ?? this.useCashBox,
    seeOthersSales: seeOthersSales ?? this.seeOthersSales,
    seeDebts: seeDebts ?? this.seeDebts,
    changeExchangeRate: changeExchangeRate ?? this.changeExchangeRate,
    seePasscodes: seePasscodes ?? this.seePasscodes,
    exportData: exportData ?? this.exportData,
  );
  EmployeeRow copyWithCompanion(EmployeesCompanion data) {
    return EmployeeRow(
      id: data.id.present ? data.id.value : this.id,
      branch: data.branch.present ? data.branch.value : this.branch,
      name: data.name.present ? data.name.value : this.name,
      isOwner: data.isOwner.present ? data.isOwner.value : this.isOwner,
      pinCheck: data.pinCheck.present ? data.pinCheck.value : this.pinCheck,
      pinStopped: data.pinStopped.present
          ? data.pinStopped.value
          : this.pinStopped,
      role: data.role.present ? data.role.value : this.role,
      isSuspended: data.isSuspended.present
          ? data.isSuspended.value
          : this.isSuspended,
      pinIsTemporary: data.pinIsTemporary.present
          ? data.pinIsTemporary.value
          : this.pinIsTemporary,
      seeCost: data.seeCost.present ? data.seeCost.value : this.seeCost,
      sellBelowPrice: data.sellBelowPrice.present
          ? data.sellBelowPrice.value
          : this.sellBelowPrice,
      discountAboveLimit: data.discountAboveLimit.present
          ? data.discountAboveLimit.value
          : this.discountAboveLimit,
      changeInvoice: data.changeInvoice.present
          ? data.changeInvoice.value
          : this.changeInvoice,
      refund: data.refund.present ? data.refund.value : this.refund,
      adjustQuantity: data.adjustQuantity.present
          ? data.adjustQuantity.value
          : this.adjustQuantity,
      useCashBox: data.useCashBox.present
          ? data.useCashBox.value
          : this.useCashBox,
      seeOthersSales: data.seeOthersSales.present
          ? data.seeOthersSales.value
          : this.seeOthersSales,
      seeDebts: data.seeDebts.present ? data.seeDebts.value : this.seeDebts,
      changeExchangeRate: data.changeExchangeRate.present
          ? data.changeExchangeRate.value
          : this.changeExchangeRate,
      seePasscodes: data.seePasscodes.present
          ? data.seePasscodes.value
          : this.seePasscodes,
      exportData: data.exportData.present
          ? data.exportData.value
          : this.exportData,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmployeeRow(')
          ..write('id: $id, ')
          ..write('branch: $branch, ')
          ..write('name: $name, ')
          ..write('isOwner: $isOwner, ')
          ..write('pinCheck: $pinCheck, ')
          ..write('pinStopped: $pinStopped, ')
          ..write('role: $role, ')
          ..write('isSuspended: $isSuspended, ')
          ..write('pinIsTemporary: $pinIsTemporary, ')
          ..write('seeCost: $seeCost, ')
          ..write('sellBelowPrice: $sellBelowPrice, ')
          ..write('discountAboveLimit: $discountAboveLimit, ')
          ..write('changeInvoice: $changeInvoice, ')
          ..write('refund: $refund, ')
          ..write('adjustQuantity: $adjustQuantity, ')
          ..write('useCashBox: $useCashBox, ')
          ..write('seeOthersSales: $seeOthersSales, ')
          ..write('seeDebts: $seeDebts, ')
          ..write('changeExchangeRate: $changeExchangeRate, ')
          ..write('seePasscodes: $seePasscodes, ')
          ..write('exportData: $exportData')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    branch,
    name,
    isOwner,
    pinCheck,
    pinStopped,
    role,
    isSuspended,
    pinIsTemporary,
    seeCost,
    sellBelowPrice,
    discountAboveLimit,
    changeInvoice,
    refund,
    adjustQuantity,
    useCashBox,
    seeOthersSales,
    seeDebts,
    changeExchangeRate,
    seePasscodes,
    exportData,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmployeeRow &&
          other.id == this.id &&
          other.branch == this.branch &&
          other.name == this.name &&
          other.isOwner == this.isOwner &&
          other.pinCheck == this.pinCheck &&
          other.pinStopped == this.pinStopped &&
          other.role == this.role &&
          other.isSuspended == this.isSuspended &&
          other.pinIsTemporary == this.pinIsTemporary &&
          other.seeCost == this.seeCost &&
          other.sellBelowPrice == this.sellBelowPrice &&
          other.discountAboveLimit == this.discountAboveLimit &&
          other.changeInvoice == this.changeInvoice &&
          other.refund == this.refund &&
          other.adjustQuantity == this.adjustQuantity &&
          other.useCashBox == this.useCashBox &&
          other.seeOthersSales == this.seeOthersSales &&
          other.seeDebts == this.seeDebts &&
          other.changeExchangeRate == this.changeExchangeRate &&
          other.seePasscodes == this.seePasscodes &&
          other.exportData == this.exportData);
}

class EmployeesCompanion extends UpdateCompanion<EmployeeRow> {
  final Value<RecordId> id;
  final Value<RecordId> branch;
  final Value<String> name;
  final Value<int> isOwner;
  final Value<String> pinCheck;
  final Value<int> pinStopped;
  final Value<String> role;
  final Value<int> isSuspended;
  final Value<int> pinIsTemporary;
  final Value<int> seeCost;
  final Value<int> sellBelowPrice;
  final Value<int> discountAboveLimit;
  final Value<int> changeInvoice;
  final Value<int> refund;
  final Value<int> adjustQuantity;
  final Value<int> useCashBox;
  final Value<int> seeOthersSales;
  final Value<int> seeDebts;
  final Value<int> changeExchangeRate;
  final Value<int> seePasscodes;
  final Value<int> exportData;
  final Value<int> rowid;
  const EmployeesCompanion({
    this.id = const Value.absent(),
    this.branch = const Value.absent(),
    this.name = const Value.absent(),
    this.isOwner = const Value.absent(),
    this.pinCheck = const Value.absent(),
    this.pinStopped = const Value.absent(),
    this.role = const Value.absent(),
    this.isSuspended = const Value.absent(),
    this.pinIsTemporary = const Value.absent(),
    this.seeCost = const Value.absent(),
    this.sellBelowPrice = const Value.absent(),
    this.discountAboveLimit = const Value.absent(),
    this.changeInvoice = const Value.absent(),
    this.refund = const Value.absent(),
    this.adjustQuantity = const Value.absent(),
    this.useCashBox = const Value.absent(),
    this.seeOthersSales = const Value.absent(),
    this.seeDebts = const Value.absent(),
    this.changeExchangeRate = const Value.absent(),
    this.seePasscodes = const Value.absent(),
    this.exportData = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmployeesCompanion.insert({
    required RecordId id,
    required RecordId branch,
    required String name,
    required int isOwner,
    required String pinCheck,
    this.pinStopped = const Value.absent(),
    this.role = const Value.absent(),
    this.isSuspended = const Value.absent(),
    this.pinIsTemporary = const Value.absent(),
    this.seeCost = const Value.absent(),
    this.sellBelowPrice = const Value.absent(),
    this.discountAboveLimit = const Value.absent(),
    this.changeInvoice = const Value.absent(),
    this.refund = const Value.absent(),
    this.adjustQuantity = const Value.absent(),
    this.useCashBox = const Value.absent(),
    this.seeOthersSales = const Value.absent(),
    this.seeDebts = const Value.absent(),
    this.changeExchangeRate = const Value.absent(),
    this.seePasscodes = const Value.absent(),
    this.exportData = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       branch = Value(branch),
       name = Value(name),
       isOwner = Value(isOwner),
       pinCheck = Value(pinCheck);
  static Insertable<EmployeeRow> custom({
    Expression<Uint8List>? id,
    Expression<Uint8List>? branch,
    Expression<String>? name,
    Expression<int>? isOwner,
    Expression<String>? pinCheck,
    Expression<int>? pinStopped,
    Expression<String>? role,
    Expression<int>? isSuspended,
    Expression<int>? pinIsTemporary,
    Expression<int>? seeCost,
    Expression<int>? sellBelowPrice,
    Expression<int>? discountAboveLimit,
    Expression<int>? changeInvoice,
    Expression<int>? refund,
    Expression<int>? adjustQuantity,
    Expression<int>? useCashBox,
    Expression<int>? seeOthersSales,
    Expression<int>? seeDebts,
    Expression<int>? changeExchangeRate,
    Expression<int>? seePasscodes,
    Expression<int>? exportData,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (branch != null) 'branch': branch,
      if (name != null) 'name': name,
      if (isOwner != null) 'is_owner': isOwner,
      if (pinCheck != null) 'pin_check': pinCheck,
      if (pinStopped != null) 'pin_stopped': pinStopped,
      if (role != null) 'role': role,
      if (isSuspended != null) 'is_suspended': isSuspended,
      if (pinIsTemporary != null) 'pin_is_temporary': pinIsTemporary,
      if (seeCost != null) 'see_cost': seeCost,
      if (sellBelowPrice != null) 'sell_below_price': sellBelowPrice,
      if (discountAboveLimit != null)
        'discount_above_limit': discountAboveLimit,
      if (changeInvoice != null) 'change_invoice': changeInvoice,
      if (refund != null) 'refund': refund,
      if (adjustQuantity != null) 'adjust_quantity': adjustQuantity,
      if (useCashBox != null) 'use_cash_box': useCashBox,
      if (seeOthersSales != null) 'see_others_sales': seeOthersSales,
      if (seeDebts != null) 'see_debts': seeDebts,
      if (changeExchangeRate != null)
        'change_exchange_rate': changeExchangeRate,
      if (seePasscodes != null) 'see_passcodes': seePasscodes,
      if (exportData != null) 'export_data': exportData,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmployeesCompanion copyWith({
    Value<RecordId>? id,
    Value<RecordId>? branch,
    Value<String>? name,
    Value<int>? isOwner,
    Value<String>? pinCheck,
    Value<int>? pinStopped,
    Value<String>? role,
    Value<int>? isSuspended,
    Value<int>? pinIsTemporary,
    Value<int>? seeCost,
    Value<int>? sellBelowPrice,
    Value<int>? discountAboveLimit,
    Value<int>? changeInvoice,
    Value<int>? refund,
    Value<int>? adjustQuantity,
    Value<int>? useCashBox,
    Value<int>? seeOthersSales,
    Value<int>? seeDebts,
    Value<int>? changeExchangeRate,
    Value<int>? seePasscodes,
    Value<int>? exportData,
    Value<int>? rowid,
  }) {
    return EmployeesCompanion(
      id: id ?? this.id,
      branch: branch ?? this.branch,
      name: name ?? this.name,
      isOwner: isOwner ?? this.isOwner,
      pinCheck: pinCheck ?? this.pinCheck,
      pinStopped: pinStopped ?? this.pinStopped,
      role: role ?? this.role,
      isSuspended: isSuspended ?? this.isSuspended,
      pinIsTemporary: pinIsTemporary ?? this.pinIsTemporary,
      seeCost: seeCost ?? this.seeCost,
      sellBelowPrice: sellBelowPrice ?? this.sellBelowPrice,
      discountAboveLimit: discountAboveLimit ?? this.discountAboveLimit,
      changeInvoice: changeInvoice ?? this.changeInvoice,
      refund: refund ?? this.refund,
      adjustQuantity: adjustQuantity ?? this.adjustQuantity,
      useCashBox: useCashBox ?? this.useCashBox,
      seeOthersSales: seeOthersSales ?? this.seeOthersSales,
      seeDebts: seeDebts ?? this.seeDebts,
      changeExchangeRate: changeExchangeRate ?? this.changeExchangeRate,
      seePasscodes: seePasscodes ?? this.seePasscodes,
      exportData: exportData ?? this.exportData,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<Uint8List>(Employees.$converterid.toSql(id.value));
    }
    if (branch.present) {
      map['branch'] = Variable<Uint8List>(
        Employees.$converterbranch.toSql(branch.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isOwner.present) {
      map['is_owner'] = Variable<int>(isOwner.value);
    }
    if (pinCheck.present) {
      map['pin_check'] = Variable<String>(pinCheck.value);
    }
    if (pinStopped.present) {
      map['pin_stopped'] = Variable<int>(pinStopped.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (isSuspended.present) {
      map['is_suspended'] = Variable<int>(isSuspended.value);
    }
    if (pinIsTemporary.present) {
      map['pin_is_temporary'] = Variable<int>(pinIsTemporary.value);
    }
    if (seeCost.present) {
      map['see_cost'] = Variable<int>(seeCost.value);
    }
    if (sellBelowPrice.present) {
      map['sell_below_price'] = Variable<int>(sellBelowPrice.value);
    }
    if (discountAboveLimit.present) {
      map['discount_above_limit'] = Variable<int>(discountAboveLimit.value);
    }
    if (changeInvoice.present) {
      map['change_invoice'] = Variable<int>(changeInvoice.value);
    }
    if (refund.present) {
      map['refund'] = Variable<int>(refund.value);
    }
    if (adjustQuantity.present) {
      map['adjust_quantity'] = Variable<int>(adjustQuantity.value);
    }
    if (useCashBox.present) {
      map['use_cash_box'] = Variable<int>(useCashBox.value);
    }
    if (seeOthersSales.present) {
      map['see_others_sales'] = Variable<int>(seeOthersSales.value);
    }
    if (seeDebts.present) {
      map['see_debts'] = Variable<int>(seeDebts.value);
    }
    if (changeExchangeRate.present) {
      map['change_exchange_rate'] = Variable<int>(changeExchangeRate.value);
    }
    if (seePasscodes.present) {
      map['see_passcodes'] = Variable<int>(seePasscodes.value);
    }
    if (exportData.present) {
      map['export_data'] = Variable<int>(exportData.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmployeesCompanion(')
          ..write('id: $id, ')
          ..write('branch: $branch, ')
          ..write('name: $name, ')
          ..write('isOwner: $isOwner, ')
          ..write('pinCheck: $pinCheck, ')
          ..write('pinStopped: $pinStopped, ')
          ..write('role: $role, ')
          ..write('isSuspended: $isSuspended, ')
          ..write('pinIsTemporary: $pinIsTemporary, ')
          ..write('seeCost: $seeCost, ')
          ..write('sellBelowPrice: $sellBelowPrice, ')
          ..write('discountAboveLimit: $discountAboveLimit, ')
          ..write('changeInvoice: $changeInvoice, ')
          ..write('refund: $refund, ')
          ..write('adjustQuantity: $adjustQuantity, ')
          ..write('useCashBox: $useCashBox, ')
          ..write('seeOthersSales: $seeOthersSales, ')
          ..write('seeDebts: $seeDebts, ')
          ..write('changeExchangeRate: $changeExchangeRate, ')
          ..write('seePasscodes: $seePasscodes, ')
          ..write('exportData: $exportData, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SettledChanges extends Table
    with TableInfo<SettledChanges, SettledChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SettledChanges(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> id =
      GeneratedColumn<Uint8List>(
        'id',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<RecordId>(SettledChanges.$converterid);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> branch =
      GeneratedColumn<Uint8List>(
        'branch',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(SettledChanges.$converterbranch);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> device =
      GeneratedColumn<Uint8List>(
        'device',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(SettledChanges.$converterdevice);
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  late final GeneratedColumn<int> operation = GeneratedColumn<int>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _madeMeta = const VerificationMeta('made');
  late final GeneratedColumn<int> made = GeneratedColumn<int>(
    'made',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  late final GeneratedColumn<int> madeAt = GeneratedColumn<int>(
    'made_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> employee =
      GeneratedColumn<Uint8List>(
        'employee',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(SettledChanges.$converteremployee);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> fieldChange =
      GeneratedColumn<Uint8List>(
        'field_change',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(SettledChanges.$converterfieldChange);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    branch,
    device,
    operation,
    made,
    madeAt,
    employee,
    fieldChange,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settled_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettledChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('made')) {
      context.handle(
        _madeMeta,
        made.isAcceptableOrUnknown(data['made']!, _madeMeta),
      );
    } else if (isInserting) {
      context.missing(_madeMeta);
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    } else if (isInserting) {
      context.missing(_madeAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettledChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettledChangeRow(
      id: SettledChanges.$converterid.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}id'],
        )!,
      ),
      branch: SettledChanges.$converterbranch.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}branch'],
        )!,
      ),
      device: SettledChanges.$converterdevice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}device'],
        )!,
      ),
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}operation'],
      )!,
      made: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made'],
      )!,
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made_at'],
      )!,
      employee: SettledChanges.$converteremployee.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}employee'],
        )!,
      ),
      fieldChange: SettledChanges.$converterfieldChange.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}field_change'],
        )!,
      ),
    );
  }

  @override
  SettledChanges createAlias(String alias) {
    return SettledChanges(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterid =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterbranch =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterdevice =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converteremployee =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterfieldChange =
      const RecordIdConverter();
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class SettledChangeRow extends DataClass
    implements Insertable<SettledChangeRow> {
  final RecordId id;
  final RecordId branch;
  final RecordId device;
  final int operation;
  final int made;
  final int madeAt;
  final RecordId employee;
  final RecordId fieldChange;
  const SettledChangeRow({
    required this.id,
    required this.branch,
    required this.device,
    required this.operation,
    required this.made,
    required this.madeAt,
    required this.employee,
    required this.fieldChange,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['id'] = Variable<Uint8List>(SettledChanges.$converterid.toSql(id));
    }
    {
      map['branch'] = Variable<Uint8List>(
        SettledChanges.$converterbranch.toSql(branch),
      );
    }
    {
      map['device'] = Variable<Uint8List>(
        SettledChanges.$converterdevice.toSql(device),
      );
    }
    map['operation'] = Variable<int>(operation);
    map['made'] = Variable<int>(made);
    map['made_at'] = Variable<int>(madeAt);
    {
      map['employee'] = Variable<Uint8List>(
        SettledChanges.$converteremployee.toSql(employee),
      );
    }
    {
      map['field_change'] = Variable<Uint8List>(
        SettledChanges.$converterfieldChange.toSql(fieldChange),
      );
    }
    return map;
  }

  SettledChangesCompanion toCompanion(bool nullToAbsent) {
    return SettledChangesCompanion(
      id: Value(id),
      branch: Value(branch),
      device: Value(device),
      operation: Value(operation),
      made: Value(made),
      madeAt: Value(madeAt),
      employee: Value(employee),
      fieldChange: Value(fieldChange),
    );
  }

  factory SettledChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettledChangeRow(
      id: serializer.fromJson<RecordId>(json['id']),
      branch: serializer.fromJson<RecordId>(json['branch']),
      device: serializer.fromJson<RecordId>(json['device']),
      operation: serializer.fromJson<int>(json['operation']),
      made: serializer.fromJson<int>(json['made']),
      madeAt: serializer.fromJson<int>(json['made_at']),
      employee: serializer.fromJson<RecordId>(json['employee']),
      fieldChange: serializer.fromJson<RecordId>(json['field_change']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<RecordId>(id),
      'branch': serializer.toJson<RecordId>(branch),
      'device': serializer.toJson<RecordId>(device),
      'operation': serializer.toJson<int>(operation),
      'made': serializer.toJson<int>(made),
      'made_at': serializer.toJson<int>(madeAt),
      'employee': serializer.toJson<RecordId>(employee),
      'field_change': serializer.toJson<RecordId>(fieldChange),
    };
  }

  SettledChangeRow copyWith({
    RecordId? id,
    RecordId? branch,
    RecordId? device,
    int? operation,
    int? made,
    int? madeAt,
    RecordId? employee,
    RecordId? fieldChange,
  }) => SettledChangeRow(
    id: id ?? this.id,
    branch: branch ?? this.branch,
    device: device ?? this.device,
    operation: operation ?? this.operation,
    made: made ?? this.made,
    madeAt: madeAt ?? this.madeAt,
    employee: employee ?? this.employee,
    fieldChange: fieldChange ?? this.fieldChange,
  );
  SettledChangeRow copyWithCompanion(SettledChangesCompanion data) {
    return SettledChangeRow(
      id: data.id.present ? data.id.value : this.id,
      branch: data.branch.present ? data.branch.value : this.branch,
      device: data.device.present ? data.device.value : this.device,
      operation: data.operation.present ? data.operation.value : this.operation,
      made: data.made.present ? data.made.value : this.made,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
      employee: data.employee.present ? data.employee.value : this.employee,
      fieldChange: data.fieldChange.present
          ? data.fieldChange.value
          : this.fieldChange,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettledChangeRow(')
          ..write('id: $id, ')
          ..write('branch: $branch, ')
          ..write('device: $device, ')
          ..write('operation: $operation, ')
          ..write('made: $made, ')
          ..write('madeAt: $madeAt, ')
          ..write('employee: $employee, ')
          ..write('fieldChange: $fieldChange')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    branch,
    device,
    operation,
    made,
    madeAt,
    employee,
    fieldChange,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettledChangeRow &&
          other.id == this.id &&
          other.branch == this.branch &&
          other.device == this.device &&
          other.operation == this.operation &&
          other.made == this.made &&
          other.madeAt == this.madeAt &&
          other.employee == this.employee &&
          other.fieldChange == this.fieldChange);
}

class SettledChangesCompanion extends UpdateCompanion<SettledChangeRow> {
  final Value<RecordId> id;
  final Value<RecordId> branch;
  final Value<RecordId> device;
  final Value<int> operation;
  final Value<int> made;
  final Value<int> madeAt;
  final Value<RecordId> employee;
  final Value<RecordId> fieldChange;
  final Value<int> rowid;
  const SettledChangesCompanion({
    this.id = const Value.absent(),
    this.branch = const Value.absent(),
    this.device = const Value.absent(),
    this.operation = const Value.absent(),
    this.made = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.employee = const Value.absent(),
    this.fieldChange = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettledChangesCompanion.insert({
    required RecordId id,
    required RecordId branch,
    required RecordId device,
    required int operation,
    required int made,
    required int madeAt,
    required RecordId employee,
    required RecordId fieldChange,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       branch = Value(branch),
       device = Value(device),
       operation = Value(operation),
       made = Value(made),
       madeAt = Value(madeAt),
       employee = Value(employee),
       fieldChange = Value(fieldChange);
  static Insertable<SettledChangeRow> custom({
    Expression<Uint8List>? id,
    Expression<Uint8List>? branch,
    Expression<Uint8List>? device,
    Expression<int>? operation,
    Expression<int>? made,
    Expression<int>? madeAt,
    Expression<Uint8List>? employee,
    Expression<Uint8List>? fieldChange,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (branch != null) 'branch': branch,
      if (device != null) 'device': device,
      if (operation != null) 'operation': operation,
      if (made != null) 'made': made,
      if (madeAt != null) 'made_at': madeAt,
      if (employee != null) 'employee': employee,
      if (fieldChange != null) 'field_change': fieldChange,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettledChangesCompanion copyWith({
    Value<RecordId>? id,
    Value<RecordId>? branch,
    Value<RecordId>? device,
    Value<int>? operation,
    Value<int>? made,
    Value<int>? madeAt,
    Value<RecordId>? employee,
    Value<RecordId>? fieldChange,
    Value<int>? rowid,
  }) {
    return SettledChangesCompanion(
      id: id ?? this.id,
      branch: branch ?? this.branch,
      device: device ?? this.device,
      operation: operation ?? this.operation,
      made: made ?? this.made,
      madeAt: madeAt ?? this.madeAt,
      employee: employee ?? this.employee,
      fieldChange: fieldChange ?? this.fieldChange,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<Uint8List>(
        SettledChanges.$converterid.toSql(id.value),
      );
    }
    if (branch.present) {
      map['branch'] = Variable<Uint8List>(
        SettledChanges.$converterbranch.toSql(branch.value),
      );
    }
    if (device.present) {
      map['device'] = Variable<Uint8List>(
        SettledChanges.$converterdevice.toSql(device.value),
      );
    }
    if (operation.present) {
      map['operation'] = Variable<int>(operation.value);
    }
    if (made.present) {
      map['made'] = Variable<int>(made.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<int>(madeAt.value);
    }
    if (employee.present) {
      map['employee'] = Variable<Uint8List>(
        SettledChanges.$converteremployee.toSql(employee.value),
      );
    }
    if (fieldChange.present) {
      map['field_change'] = Variable<Uint8List>(
        SettledChanges.$converterfieldChange.toSql(fieldChange.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettledChangesCompanion(')
          ..write('id: $id, ')
          ..write('branch: $branch, ')
          ..write('device: $device, ')
          ..write('operation: $operation, ')
          ..write('made: $made, ')
          ..write('madeAt: $madeAt, ')
          ..write('employee: $employee, ')
          ..write('fieldChange: $fieldChange, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ExchangeRates extends Table
    with TableInfo<ExchangeRates, ExchangeRateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ExchangeRates(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> id =
      GeneratedColumn<Uint8List>(
        'id',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<RecordId>(ExchangeRates.$converterid);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> branch =
      GeneratedColumn<Uint8List>(
        'branch',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(ExchangeRates.$converterbranch);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> device =
      GeneratedColumn<Uint8List>(
        'device',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(ExchangeRates.$converterdevice);
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  late final GeneratedColumn<int> operation = GeneratedColumn<int>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _madeMeta = const VerificationMeta('made');
  late final GeneratedColumn<int> made = GeneratedColumn<int>(
    'made',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  late final GeneratedColumn<int> madeAt = GeneratedColumn<int>(
    'made_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _millionthsMeta = const VerificationMeta(
    'millionths',
  );
  late final GeneratedColumn<int> millionths = GeneratedColumn<int>(
    'millionths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (millionths > 0)',
  );
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> recordedBy =
      GeneratedColumn<Uint8List>(
        'recorded_by',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(ExchangeRates.$converterrecordedBy);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    branch,
    device,
    operation,
    made,
    madeAt,
    kind,
    currency,
    millionths,
    recordedBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exchange_rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExchangeRateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('made')) {
      context.handle(
        _madeMeta,
        made.isAcceptableOrUnknown(data['made']!, _madeMeta),
      );
    } else if (isInserting) {
      context.missing(_madeMeta);
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    } else if (isInserting) {
      context.missing(_madeAtMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('millionths')) {
      context.handle(
        _millionthsMeta,
        millionths.isAcceptableOrUnknown(data['millionths']!, _millionthsMeta),
      );
    } else if (isInserting) {
      context.missing(_millionthsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExchangeRateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExchangeRateRow(
      id: ExchangeRates.$converterid.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}id'],
        )!,
      ),
      branch: ExchangeRates.$converterbranch.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}branch'],
        )!,
      ),
      device: ExchangeRates.$converterdevice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}device'],
        )!,
      ),
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}operation'],
      )!,
      made: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made'],
      )!,
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made_at'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      millionths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}millionths'],
      )!,
      recordedBy: ExchangeRates.$converterrecordedBy.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}recorded_by'],
        )!,
      ),
    );
  }

  @override
  ExchangeRates createAlias(String alias) {
    return ExchangeRates(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterid =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterbranch =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterdevice =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterrecordedBy =
      const RecordIdConverter();
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class ExchangeRateRow extends DataClass implements Insertable<ExchangeRateRow> {
  final RecordId id;
  final RecordId branch;
  final RecordId device;
  final int operation;
  final int made;
  final int madeAt;
  final String kind;
  final String currency;
  final int millionths;
  final RecordId recordedBy;
  const ExchangeRateRow({
    required this.id,
    required this.branch,
    required this.device,
    required this.operation,
    required this.made,
    required this.madeAt,
    required this.kind,
    required this.currency,
    required this.millionths,
    required this.recordedBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['id'] = Variable<Uint8List>(ExchangeRates.$converterid.toSql(id));
    }
    {
      map['branch'] = Variable<Uint8List>(
        ExchangeRates.$converterbranch.toSql(branch),
      );
    }
    {
      map['device'] = Variable<Uint8List>(
        ExchangeRates.$converterdevice.toSql(device),
      );
    }
    map['operation'] = Variable<int>(operation);
    map['made'] = Variable<int>(made);
    map['made_at'] = Variable<int>(madeAt);
    map['kind'] = Variable<String>(kind);
    map['currency'] = Variable<String>(currency);
    map['millionths'] = Variable<int>(millionths);
    {
      map['recorded_by'] = Variable<Uint8List>(
        ExchangeRates.$converterrecordedBy.toSql(recordedBy),
      );
    }
    return map;
  }

  ExchangeRatesCompanion toCompanion(bool nullToAbsent) {
    return ExchangeRatesCompanion(
      id: Value(id),
      branch: Value(branch),
      device: Value(device),
      operation: Value(operation),
      made: Value(made),
      madeAt: Value(madeAt),
      kind: Value(kind),
      currency: Value(currency),
      millionths: Value(millionths),
      recordedBy: Value(recordedBy),
    );
  }

  factory ExchangeRateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExchangeRateRow(
      id: serializer.fromJson<RecordId>(json['id']),
      branch: serializer.fromJson<RecordId>(json['branch']),
      device: serializer.fromJson<RecordId>(json['device']),
      operation: serializer.fromJson<int>(json['operation']),
      made: serializer.fromJson<int>(json['made']),
      madeAt: serializer.fromJson<int>(json['made_at']),
      kind: serializer.fromJson<String>(json['kind']),
      currency: serializer.fromJson<String>(json['currency']),
      millionths: serializer.fromJson<int>(json['millionths']),
      recordedBy: serializer.fromJson<RecordId>(json['recorded_by']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<RecordId>(id),
      'branch': serializer.toJson<RecordId>(branch),
      'device': serializer.toJson<RecordId>(device),
      'operation': serializer.toJson<int>(operation),
      'made': serializer.toJson<int>(made),
      'made_at': serializer.toJson<int>(madeAt),
      'kind': serializer.toJson<String>(kind),
      'currency': serializer.toJson<String>(currency),
      'millionths': serializer.toJson<int>(millionths),
      'recorded_by': serializer.toJson<RecordId>(recordedBy),
    };
  }

  ExchangeRateRow copyWith({
    RecordId? id,
    RecordId? branch,
    RecordId? device,
    int? operation,
    int? made,
    int? madeAt,
    String? kind,
    String? currency,
    int? millionths,
    RecordId? recordedBy,
  }) => ExchangeRateRow(
    id: id ?? this.id,
    branch: branch ?? this.branch,
    device: device ?? this.device,
    operation: operation ?? this.operation,
    made: made ?? this.made,
    madeAt: madeAt ?? this.madeAt,
    kind: kind ?? this.kind,
    currency: currency ?? this.currency,
    millionths: millionths ?? this.millionths,
    recordedBy: recordedBy ?? this.recordedBy,
  );
  ExchangeRateRow copyWithCompanion(ExchangeRatesCompanion data) {
    return ExchangeRateRow(
      id: data.id.present ? data.id.value : this.id,
      branch: data.branch.present ? data.branch.value : this.branch,
      device: data.device.present ? data.device.value : this.device,
      operation: data.operation.present ? data.operation.value : this.operation,
      made: data.made.present ? data.made.value : this.made,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      currency: data.currency.present ? data.currency.value : this.currency,
      millionths: data.millionths.present
          ? data.millionths.value
          : this.millionths,
      recordedBy: data.recordedBy.present
          ? data.recordedBy.value
          : this.recordedBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRateRow(')
          ..write('id: $id, ')
          ..write('branch: $branch, ')
          ..write('device: $device, ')
          ..write('operation: $operation, ')
          ..write('made: $made, ')
          ..write('madeAt: $madeAt, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('millionths: $millionths, ')
          ..write('recordedBy: $recordedBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    branch,
    device,
    operation,
    made,
    madeAt,
    kind,
    currency,
    millionths,
    recordedBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExchangeRateRow &&
          other.id == this.id &&
          other.branch == this.branch &&
          other.device == this.device &&
          other.operation == this.operation &&
          other.made == this.made &&
          other.madeAt == this.madeAt &&
          other.kind == this.kind &&
          other.currency == this.currency &&
          other.millionths == this.millionths &&
          other.recordedBy == this.recordedBy);
}

class ExchangeRatesCompanion extends UpdateCompanion<ExchangeRateRow> {
  final Value<RecordId> id;
  final Value<RecordId> branch;
  final Value<RecordId> device;
  final Value<int> operation;
  final Value<int> made;
  final Value<int> madeAt;
  final Value<String> kind;
  final Value<String> currency;
  final Value<int> millionths;
  final Value<RecordId> recordedBy;
  final Value<int> rowid;
  const ExchangeRatesCompanion({
    this.id = const Value.absent(),
    this.branch = const Value.absent(),
    this.device = const Value.absent(),
    this.operation = const Value.absent(),
    this.made = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.currency = const Value.absent(),
    this.millionths = const Value.absent(),
    this.recordedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExchangeRatesCompanion.insert({
    required RecordId id,
    required RecordId branch,
    required RecordId device,
    required int operation,
    required int made,
    required int madeAt,
    required String kind,
    required String currency,
    required int millionths,
    required RecordId recordedBy,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       branch = Value(branch),
       device = Value(device),
       operation = Value(operation),
       made = Value(made),
       madeAt = Value(madeAt),
       kind = Value(kind),
       currency = Value(currency),
       millionths = Value(millionths),
       recordedBy = Value(recordedBy);
  static Insertable<ExchangeRateRow> custom({
    Expression<Uint8List>? id,
    Expression<Uint8List>? branch,
    Expression<Uint8List>? device,
    Expression<int>? operation,
    Expression<int>? made,
    Expression<int>? madeAt,
    Expression<String>? kind,
    Expression<String>? currency,
    Expression<int>? millionths,
    Expression<Uint8List>? recordedBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (branch != null) 'branch': branch,
      if (device != null) 'device': device,
      if (operation != null) 'operation': operation,
      if (made != null) 'made': made,
      if (madeAt != null) 'made_at': madeAt,
      if (kind != null) 'kind': kind,
      if (currency != null) 'currency': currency,
      if (millionths != null) 'millionths': millionths,
      if (recordedBy != null) 'recorded_by': recordedBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExchangeRatesCompanion copyWith({
    Value<RecordId>? id,
    Value<RecordId>? branch,
    Value<RecordId>? device,
    Value<int>? operation,
    Value<int>? made,
    Value<int>? madeAt,
    Value<String>? kind,
    Value<String>? currency,
    Value<int>? millionths,
    Value<RecordId>? recordedBy,
    Value<int>? rowid,
  }) {
    return ExchangeRatesCompanion(
      id: id ?? this.id,
      branch: branch ?? this.branch,
      device: device ?? this.device,
      operation: operation ?? this.operation,
      made: made ?? this.made,
      madeAt: madeAt ?? this.madeAt,
      kind: kind ?? this.kind,
      currency: currency ?? this.currency,
      millionths: millionths ?? this.millionths,
      recordedBy: recordedBy ?? this.recordedBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<Uint8List>(
        ExchangeRates.$converterid.toSql(id.value),
      );
    }
    if (branch.present) {
      map['branch'] = Variable<Uint8List>(
        ExchangeRates.$converterbranch.toSql(branch.value),
      );
    }
    if (device.present) {
      map['device'] = Variable<Uint8List>(
        ExchangeRates.$converterdevice.toSql(device.value),
      );
    }
    if (operation.present) {
      map['operation'] = Variable<int>(operation.value);
    }
    if (made.present) {
      map['made'] = Variable<int>(made.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<int>(madeAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (millionths.present) {
      map['millionths'] = Variable<int>(millionths.value);
    }
    if (recordedBy.present) {
      map['recorded_by'] = Variable<Uint8List>(
        ExchangeRates.$converterrecordedBy.toSql(recordedBy.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRatesCompanion(')
          ..write('id: $id, ')
          ..write('branch: $branch, ')
          ..write('device: $device, ')
          ..write('operation: $operation, ')
          ..write('made: $made, ')
          ..write('madeAt: $madeAt, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('millionths: $millionths, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TrialEntries extends Table with TableInfo<TrialEntries, TrialEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrialEntries(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> id =
      GeneratedColumn<Uint8List>(
        'id',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<RecordId>(TrialEntries.$converterid);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> branch =
      GeneratedColumn<Uint8List>(
        'branch',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(TrialEntries.$converterbranch);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> device =
      GeneratedColumn<Uint8List>(
        'device',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(TrialEntries.$converterdevice);
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  late final GeneratedColumn<int> operation = GeneratedColumn<int>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _madeMeta = const VerificationMeta('made');
  late final GeneratedColumn<int> made = GeneratedColumn<int>(
    'made',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  late final GeneratedColumn<int> madeAt = GeneratedColumn<int>(
    'made_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _seriesMeta = const VerificationMeta('series');
  late final GeneratedColumn<String> series = GeneratedColumn<String>(
    'series',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _counterMeta = const VerificationMeta(
    'counter',
  );
  late final GeneratedColumn<int> counter = GeneratedColumn<int>(
    'counter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (counter > 0)',
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _businessDateMeta = const VerificationMeta(
    'businessDate',
  );
  late final GeneratedColumn<String> businessDate = GeneratedColumn<String>(
    'business_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> issuedBy =
      GeneratedColumn<Uint8List>(
        'issued_by',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(TrialEntries.$converterissuedBy);
  late final GeneratedColumnWithTypeConverter<RecordId?, Uint8List> reverses =
      GeneratedColumn<Uint8List>(
        'reverses',
        aliasedName,
        true,
        type: DriftSqlType.blob,
        requiredDuringInsert: false,
        $customConstraints: '',
      ).withConverter<RecordId?>(TrialEntries.$converterreversesn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    branch,
    device,
    operation,
    made,
    madeAt,
    series,
    counter,
    description,
    amount,
    currency,
    businessDate,
    issuedBy,
    reverses,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trial_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrialEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('made')) {
      context.handle(
        _madeMeta,
        made.isAcceptableOrUnknown(data['made']!, _madeMeta),
      );
    } else if (isInserting) {
      context.missing(_madeMeta);
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    } else if (isInserting) {
      context.missing(_madeAtMeta);
    }
    if (data.containsKey('series')) {
      context.handle(
        _seriesMeta,
        series.isAcceptableOrUnknown(data['series']!, _seriesMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesMeta);
    }
    if (data.containsKey('counter')) {
      context.handle(
        _counterMeta,
        counter.isAcceptableOrUnknown(data['counter']!, _counterMeta),
      );
    } else if (isInserting) {
      context.missing(_counterMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('business_date')) {
      context.handle(
        _businessDateMeta,
        businessDate.isAcceptableOrUnknown(
          data['business_date']!,
          _businessDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrialEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrialEntryRow(
      id: TrialEntries.$converterid.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}id'],
        )!,
      ),
      branch: TrialEntries.$converterbranch.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}branch'],
        )!,
      ),
      device: TrialEntries.$converterdevice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}device'],
        )!,
      ),
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}operation'],
      )!,
      made: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made'],
      )!,
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made_at'],
      )!,
      series: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series'],
      )!,
      counter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}counter'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      businessDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_date'],
      )!,
      issuedBy: TrialEntries.$converterissuedBy.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}issued_by'],
        )!,
      ),
      reverses: TrialEntries.$converterreversesn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}reverses'],
        ),
      ),
    );
  }

  @override
  TrialEntries createAlias(String alias) {
    return TrialEntries(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterid =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterbranch =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterdevice =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterissuedBy =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterreverses =
      const RecordIdConverter();
  static TypeConverter<RecordId?, Uint8List?> $converterreversesn =
      NullAwareTypeConverter.wrap($converterreverses);
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class TrialEntryRow extends DataClass implements Insertable<TrialEntryRow> {
  final RecordId id;
  final RecordId branch;
  final RecordId device;
  final int operation;
  final int made;
  final int madeAt;
  final String series;
  final int counter;
  final String description;
  final int amount;
  final String currency;
  final String businessDate;
  final RecordId issuedBy;
  final RecordId? reverses;
  const TrialEntryRow({
    required this.id,
    required this.branch,
    required this.device,
    required this.operation,
    required this.made,
    required this.madeAt,
    required this.series,
    required this.counter,
    required this.description,
    required this.amount,
    required this.currency,
    required this.businessDate,
    required this.issuedBy,
    this.reverses,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['id'] = Variable<Uint8List>(TrialEntries.$converterid.toSql(id));
    }
    {
      map['branch'] = Variable<Uint8List>(
        TrialEntries.$converterbranch.toSql(branch),
      );
    }
    {
      map['device'] = Variable<Uint8List>(
        TrialEntries.$converterdevice.toSql(device),
      );
    }
    map['operation'] = Variable<int>(operation);
    map['made'] = Variable<int>(made);
    map['made_at'] = Variable<int>(madeAt);
    map['series'] = Variable<String>(series);
    map['counter'] = Variable<int>(counter);
    map['description'] = Variable<String>(description);
    map['amount'] = Variable<int>(amount);
    map['currency'] = Variable<String>(currency);
    map['business_date'] = Variable<String>(businessDate);
    {
      map['issued_by'] = Variable<Uint8List>(
        TrialEntries.$converterissuedBy.toSql(issuedBy),
      );
    }
    if (!nullToAbsent || reverses != null) {
      map['reverses'] = Variable<Uint8List>(
        TrialEntries.$converterreversesn.toSql(reverses),
      );
    }
    return map;
  }

  TrialEntriesCompanion toCompanion(bool nullToAbsent) {
    return TrialEntriesCompanion(
      id: Value(id),
      branch: Value(branch),
      device: Value(device),
      operation: Value(operation),
      made: Value(made),
      madeAt: Value(madeAt),
      series: Value(series),
      counter: Value(counter),
      description: Value(description),
      amount: Value(amount),
      currency: Value(currency),
      businessDate: Value(businessDate),
      issuedBy: Value(issuedBy),
      reverses: reverses == null && nullToAbsent
          ? const Value.absent()
          : Value(reverses),
    );
  }

  factory TrialEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrialEntryRow(
      id: serializer.fromJson<RecordId>(json['id']),
      branch: serializer.fromJson<RecordId>(json['branch']),
      device: serializer.fromJson<RecordId>(json['device']),
      operation: serializer.fromJson<int>(json['operation']),
      made: serializer.fromJson<int>(json['made']),
      madeAt: serializer.fromJson<int>(json['made_at']),
      series: serializer.fromJson<String>(json['series']),
      counter: serializer.fromJson<int>(json['counter']),
      description: serializer.fromJson<String>(json['description']),
      amount: serializer.fromJson<int>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      businessDate: serializer.fromJson<String>(json['business_date']),
      issuedBy: serializer.fromJson<RecordId>(json['issued_by']),
      reverses: serializer.fromJson<RecordId?>(json['reverses']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<RecordId>(id),
      'branch': serializer.toJson<RecordId>(branch),
      'device': serializer.toJson<RecordId>(device),
      'operation': serializer.toJson<int>(operation),
      'made': serializer.toJson<int>(made),
      'made_at': serializer.toJson<int>(madeAt),
      'series': serializer.toJson<String>(series),
      'counter': serializer.toJson<int>(counter),
      'description': serializer.toJson<String>(description),
      'amount': serializer.toJson<int>(amount),
      'currency': serializer.toJson<String>(currency),
      'business_date': serializer.toJson<String>(businessDate),
      'issued_by': serializer.toJson<RecordId>(issuedBy),
      'reverses': serializer.toJson<RecordId?>(reverses),
    };
  }

  TrialEntryRow copyWith({
    RecordId? id,
    RecordId? branch,
    RecordId? device,
    int? operation,
    int? made,
    int? madeAt,
    String? series,
    int? counter,
    String? description,
    int? amount,
    String? currency,
    String? businessDate,
    RecordId? issuedBy,
    Value<RecordId?> reverses = const Value.absent(),
  }) => TrialEntryRow(
    id: id ?? this.id,
    branch: branch ?? this.branch,
    device: device ?? this.device,
    operation: operation ?? this.operation,
    made: made ?? this.made,
    madeAt: madeAt ?? this.madeAt,
    series: series ?? this.series,
    counter: counter ?? this.counter,
    description: description ?? this.description,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    businessDate: businessDate ?? this.businessDate,
    issuedBy: issuedBy ?? this.issuedBy,
    reverses: reverses.present ? reverses.value : this.reverses,
  );
  TrialEntryRow copyWithCompanion(TrialEntriesCompanion data) {
    return TrialEntryRow(
      id: data.id.present ? data.id.value : this.id,
      branch: data.branch.present ? data.branch.value : this.branch,
      device: data.device.present ? data.device.value : this.device,
      operation: data.operation.present ? data.operation.value : this.operation,
      made: data.made.present ? data.made.value : this.made,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
      series: data.series.present ? data.series.value : this.series,
      counter: data.counter.present ? data.counter.value : this.counter,
      description: data.description.present
          ? data.description.value
          : this.description,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      businessDate: data.businessDate.present
          ? data.businessDate.value
          : this.businessDate,
      issuedBy: data.issuedBy.present ? data.issuedBy.value : this.issuedBy,
      reverses: data.reverses.present ? data.reverses.value : this.reverses,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrialEntryRow(')
          ..write('id: $id, ')
          ..write('branch: $branch, ')
          ..write('device: $device, ')
          ..write('operation: $operation, ')
          ..write('made: $made, ')
          ..write('madeAt: $madeAt, ')
          ..write('series: $series, ')
          ..write('counter: $counter, ')
          ..write('description: $description, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('businessDate: $businessDate, ')
          ..write('issuedBy: $issuedBy, ')
          ..write('reverses: $reverses')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    branch,
    device,
    operation,
    made,
    madeAt,
    series,
    counter,
    description,
    amount,
    currency,
    businessDate,
    issuedBy,
    reverses,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrialEntryRow &&
          other.id == this.id &&
          other.branch == this.branch &&
          other.device == this.device &&
          other.operation == this.operation &&
          other.made == this.made &&
          other.madeAt == this.madeAt &&
          other.series == this.series &&
          other.counter == this.counter &&
          other.description == this.description &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.businessDate == this.businessDate &&
          other.issuedBy == this.issuedBy &&
          other.reverses == this.reverses);
}

class TrialEntriesCompanion extends UpdateCompanion<TrialEntryRow> {
  final Value<RecordId> id;
  final Value<RecordId> branch;
  final Value<RecordId> device;
  final Value<int> operation;
  final Value<int> made;
  final Value<int> madeAt;
  final Value<String> series;
  final Value<int> counter;
  final Value<String> description;
  final Value<int> amount;
  final Value<String> currency;
  final Value<String> businessDate;
  final Value<RecordId> issuedBy;
  final Value<RecordId?> reverses;
  final Value<int> rowid;
  const TrialEntriesCompanion({
    this.id = const Value.absent(),
    this.branch = const Value.absent(),
    this.device = const Value.absent(),
    this.operation = const Value.absent(),
    this.made = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.series = const Value.absent(),
    this.counter = const Value.absent(),
    this.description = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.businessDate = const Value.absent(),
    this.issuedBy = const Value.absent(),
    this.reverses = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrialEntriesCompanion.insert({
    required RecordId id,
    required RecordId branch,
    required RecordId device,
    required int operation,
    required int made,
    required int madeAt,
    required String series,
    required int counter,
    required String description,
    required int amount,
    required String currency,
    required String businessDate,
    required RecordId issuedBy,
    this.reverses = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       branch = Value(branch),
       device = Value(device),
       operation = Value(operation),
       made = Value(made),
       madeAt = Value(madeAt),
       series = Value(series),
       counter = Value(counter),
       description = Value(description),
       amount = Value(amount),
       currency = Value(currency),
       businessDate = Value(businessDate),
       issuedBy = Value(issuedBy);
  static Insertable<TrialEntryRow> custom({
    Expression<Uint8List>? id,
    Expression<Uint8List>? branch,
    Expression<Uint8List>? device,
    Expression<int>? operation,
    Expression<int>? made,
    Expression<int>? madeAt,
    Expression<String>? series,
    Expression<int>? counter,
    Expression<String>? description,
    Expression<int>? amount,
    Expression<String>? currency,
    Expression<String>? businessDate,
    Expression<Uint8List>? issuedBy,
    Expression<Uint8List>? reverses,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (branch != null) 'branch': branch,
      if (device != null) 'device': device,
      if (operation != null) 'operation': operation,
      if (made != null) 'made': made,
      if (madeAt != null) 'made_at': madeAt,
      if (series != null) 'series': series,
      if (counter != null) 'counter': counter,
      if (description != null) 'description': description,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (businessDate != null) 'business_date': businessDate,
      if (issuedBy != null) 'issued_by': issuedBy,
      if (reverses != null) 'reverses': reverses,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrialEntriesCompanion copyWith({
    Value<RecordId>? id,
    Value<RecordId>? branch,
    Value<RecordId>? device,
    Value<int>? operation,
    Value<int>? made,
    Value<int>? madeAt,
    Value<String>? series,
    Value<int>? counter,
    Value<String>? description,
    Value<int>? amount,
    Value<String>? currency,
    Value<String>? businessDate,
    Value<RecordId>? issuedBy,
    Value<RecordId?>? reverses,
    Value<int>? rowid,
  }) {
    return TrialEntriesCompanion(
      id: id ?? this.id,
      branch: branch ?? this.branch,
      device: device ?? this.device,
      operation: operation ?? this.operation,
      made: made ?? this.made,
      madeAt: madeAt ?? this.madeAt,
      series: series ?? this.series,
      counter: counter ?? this.counter,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      businessDate: businessDate ?? this.businessDate,
      issuedBy: issuedBy ?? this.issuedBy,
      reverses: reverses ?? this.reverses,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<Uint8List>(
        TrialEntries.$converterid.toSql(id.value),
      );
    }
    if (branch.present) {
      map['branch'] = Variable<Uint8List>(
        TrialEntries.$converterbranch.toSql(branch.value),
      );
    }
    if (device.present) {
      map['device'] = Variable<Uint8List>(
        TrialEntries.$converterdevice.toSql(device.value),
      );
    }
    if (operation.present) {
      map['operation'] = Variable<int>(operation.value);
    }
    if (made.present) {
      map['made'] = Variable<int>(made.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<int>(madeAt.value);
    }
    if (series.present) {
      map['series'] = Variable<String>(series.value);
    }
    if (counter.present) {
      map['counter'] = Variable<int>(counter.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (businessDate.present) {
      map['business_date'] = Variable<String>(businessDate.value);
    }
    if (issuedBy.present) {
      map['issued_by'] = Variable<Uint8List>(
        TrialEntries.$converterissuedBy.toSql(issuedBy.value),
      );
    }
    if (reverses.present) {
      map['reverses'] = Variable<Uint8List>(
        TrialEntries.$converterreversesn.toSql(reverses.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrialEntriesCompanion(')
          ..write('id: $id, ')
          ..write('branch: $branch, ')
          ..write('device: $device, ')
          ..write('operation: $operation, ')
          ..write('made: $made, ')
          ..write('madeAt: $madeAt, ')
          ..write('series: $series, ')
          ..write('counter: $counter, ')
          ..write('description: $description, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('businessDate: $businessDate, ')
          ..write('issuedBy: $issuedBy, ')
          ..write('reverses: $reverses, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AuditLog extends Table with TableInfo<AuditLog, AuditRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AuditLog(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> id =
      GeneratedColumn<Uint8List>(
        'id',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<RecordId>(AuditLog.$converterid);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> branch =
      GeneratedColumn<Uint8List>(
        'branch',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(AuditLog.$converterbranch);
  late final GeneratedColumnWithTypeConverter<RecordId, Uint8List> device =
      GeneratedColumn<Uint8List>(
        'device',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<RecordId>(AuditLog.$converterdevice);
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  late final GeneratedColumn<int> operation = GeneratedColumn<int>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _madeMeta = const VerificationMeta('made');
  late final GeneratedColumn<int> made = GeneratedColumn<int>(
    'made',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  late final GeneratedColumn<int> madeAt = GeneratedColumn<int>(
    'made_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  late final GeneratedColumnWithTypeConverter<RecordId?, Uint8List> employee =
      GeneratedColumn<Uint8List>(
        'employee',
        aliasedName,
        true,
        type: DriftSqlType.blob,
        requiredDuringInsert: false,
        $customConstraints: '',
      ).withConverter<RecordId?>(AuditLog.$converteremployeen);
  static const VerificationMeta _eventMeta = const VerificationMeta('event');
  late final GeneratedColumn<String> event = GeneratedColumn<String>(
    'event',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  late final GeneratedColumnWithTypeConverter<RecordId?, Uint8List> record =
      GeneratedColumn<Uint8List>(
        'record',
        aliasedName,
        true,
        type: DriftSqlType.blob,
        requiredDuringInsert: false,
        $customConstraints: '',
      ).withConverter<RecordId?>(AuditLog.$converterrecordn);
  static const VerificationMeta _oldValueMeta = const VerificationMeta(
    'oldValue',
  );
  late final GeneratedColumn<String> oldValue = GeneratedColumn<String>(
    'old_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _newValueMeta = const VerificationMeta(
    'newValue',
  );
  late final GeneratedColumn<String> newValue = GeneratedColumn<String>(
    'new_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    branch,
    device,
    operation,
    made,
    madeAt,
    employee,
    event,
    record,
    oldValue,
    newValue,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('made')) {
      context.handle(
        _madeMeta,
        made.isAcceptableOrUnknown(data['made']!, _madeMeta),
      );
    } else if (isInserting) {
      context.missing(_madeMeta);
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    } else if (isInserting) {
      context.missing(_madeAtMeta);
    }
    if (data.containsKey('event')) {
      context.handle(
        _eventMeta,
        event.isAcceptableOrUnknown(data['event']!, _eventMeta),
      );
    } else if (isInserting) {
      context.missing(_eventMeta);
    }
    if (data.containsKey('old_value')) {
      context.handle(
        _oldValueMeta,
        oldValue.isAcceptableOrUnknown(data['old_value']!, _oldValueMeta),
      );
    }
    if (data.containsKey('new_value')) {
      context.handle(
        _newValueMeta,
        newValue.isAcceptableOrUnknown(data['new_value']!, _newValueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditRow(
      id: AuditLog.$converterid.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}id'],
        )!,
      ),
      branch: AuditLog.$converterbranch.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}branch'],
        )!,
      ),
      device: AuditLog.$converterdevice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}device'],
        )!,
      ),
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}operation'],
      )!,
      made: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made'],
      )!,
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made_at'],
      )!,
      employee: AuditLog.$converteremployeen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}employee'],
        ),
      ),
      event: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event'],
      )!,
      record: AuditLog.$converterrecordn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.blob,
          data['${effectivePrefix}record'],
        ),
      ),
      oldValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}old_value'],
      ),
      newValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_value'],
      ),
    );
  }

  @override
  AuditLog createAlias(String alias) {
    return AuditLog(attachedDatabase, alias);
  }

  static TypeConverter<RecordId, Uint8List> $converterid =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterbranch =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converterdevice =
      const RecordIdConverter();
  static TypeConverter<RecordId, Uint8List> $converteremployee =
      const RecordIdConverter();
  static TypeConverter<RecordId?, Uint8List?> $converteremployeen =
      NullAwareTypeConverter.wrap($converteremployee);
  static TypeConverter<RecordId, Uint8List> $converterrecord =
      const RecordIdConverter();
  static TypeConverter<RecordId?, Uint8List?> $converterrecordn =
      NullAwareTypeConverter.wrap($converterrecord);
  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class AuditRow extends DataClass implements Insertable<AuditRow> {
  final RecordId id;
  final RecordId branch;
  final RecordId device;
  final int operation;
  final int made;
  final int madeAt;
  final RecordId? employee;
  final String event;
  final RecordId? record;
  final String? oldValue;
  final String? newValue;
  const AuditRow({
    required this.id,
    required this.branch,
    required this.device,
    required this.operation,
    required this.made,
    required this.madeAt,
    this.employee,
    required this.event,
    this.record,
    this.oldValue,
    this.newValue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['id'] = Variable<Uint8List>(AuditLog.$converterid.toSql(id));
    }
    {
      map['branch'] = Variable<Uint8List>(
        AuditLog.$converterbranch.toSql(branch),
      );
    }
    {
      map['device'] = Variable<Uint8List>(
        AuditLog.$converterdevice.toSql(device),
      );
    }
    map['operation'] = Variable<int>(operation);
    map['made'] = Variable<int>(made);
    map['made_at'] = Variable<int>(madeAt);
    if (!nullToAbsent || employee != null) {
      map['employee'] = Variable<Uint8List>(
        AuditLog.$converteremployeen.toSql(employee),
      );
    }
    map['event'] = Variable<String>(event);
    if (!nullToAbsent || record != null) {
      map['record'] = Variable<Uint8List>(
        AuditLog.$converterrecordn.toSql(record),
      );
    }
    if (!nullToAbsent || oldValue != null) {
      map['old_value'] = Variable<String>(oldValue);
    }
    if (!nullToAbsent || newValue != null) {
      map['new_value'] = Variable<String>(newValue);
    }
    return map;
  }

  AuditLogCompanion toCompanion(bool nullToAbsent) {
    return AuditLogCompanion(
      id: Value(id),
      branch: Value(branch),
      device: Value(device),
      operation: Value(operation),
      made: Value(made),
      madeAt: Value(madeAt),
      employee: employee == null && nullToAbsent
          ? const Value.absent()
          : Value(employee),
      event: Value(event),
      record: record == null && nullToAbsent
          ? const Value.absent()
          : Value(record),
      oldValue: oldValue == null && nullToAbsent
          ? const Value.absent()
          : Value(oldValue),
      newValue: newValue == null && nullToAbsent
          ? const Value.absent()
          : Value(newValue),
    );
  }

  factory AuditRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditRow(
      id: serializer.fromJson<RecordId>(json['id']),
      branch: serializer.fromJson<RecordId>(json['branch']),
      device: serializer.fromJson<RecordId>(json['device']),
      operation: serializer.fromJson<int>(json['operation']),
      made: serializer.fromJson<int>(json['made']),
      madeAt: serializer.fromJson<int>(json['made_at']),
      employee: serializer.fromJson<RecordId?>(json['employee']),
      event: serializer.fromJson<String>(json['event']),
      record: serializer.fromJson<RecordId?>(json['record']),
      oldValue: serializer.fromJson<String?>(json['old_value']),
      newValue: serializer.fromJson<String?>(json['new_value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<RecordId>(id),
      'branch': serializer.toJson<RecordId>(branch),
      'device': serializer.toJson<RecordId>(device),
      'operation': serializer.toJson<int>(operation),
      'made': serializer.toJson<int>(made),
      'made_at': serializer.toJson<int>(madeAt),
      'employee': serializer.toJson<RecordId?>(employee),
      'event': serializer.toJson<String>(event),
      'record': serializer.toJson<RecordId?>(record),
      'old_value': serializer.toJson<String?>(oldValue),
      'new_value': serializer.toJson<String?>(newValue),
    };
  }

  AuditRow copyWith({
    RecordId? id,
    RecordId? branch,
    RecordId? device,
    int? operation,
    int? made,
    int? madeAt,
    Value<RecordId?> employee = const Value.absent(),
    String? event,
    Value<RecordId?> record = const Value.absent(),
    Value<String?> oldValue = const Value.absent(),
    Value<String?> newValue = const Value.absent(),
  }) => AuditRow(
    id: id ?? this.id,
    branch: branch ?? this.branch,
    device: device ?? this.device,
    operation: operation ?? this.operation,
    made: made ?? this.made,
    madeAt: madeAt ?? this.madeAt,
    employee: employee.present ? employee.value : this.employee,
    event: event ?? this.event,
    record: record.present ? record.value : this.record,
    oldValue: oldValue.present ? oldValue.value : this.oldValue,
    newValue: newValue.present ? newValue.value : this.newValue,
  );
  AuditRow copyWithCompanion(AuditLogCompanion data) {
    return AuditRow(
      id: data.id.present ? data.id.value : this.id,
      branch: data.branch.present ? data.branch.value : this.branch,
      device: data.device.present ? data.device.value : this.device,
      operation: data.operation.present ? data.operation.value : this.operation,
      made: data.made.present ? data.made.value : this.made,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
      employee: data.employee.present ? data.employee.value : this.employee,
      event: data.event.present ? data.event.value : this.event,
      record: data.record.present ? data.record.value : this.record,
      oldValue: data.oldValue.present ? data.oldValue.value : this.oldValue,
      newValue: data.newValue.present ? data.newValue.value : this.newValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditRow(')
          ..write('id: $id, ')
          ..write('branch: $branch, ')
          ..write('device: $device, ')
          ..write('operation: $operation, ')
          ..write('made: $made, ')
          ..write('madeAt: $madeAt, ')
          ..write('employee: $employee, ')
          ..write('event: $event, ')
          ..write('record: $record, ')
          ..write('oldValue: $oldValue, ')
          ..write('newValue: $newValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    branch,
    device,
    operation,
    made,
    madeAt,
    employee,
    event,
    record,
    oldValue,
    newValue,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditRow &&
          other.id == this.id &&
          other.branch == this.branch &&
          other.device == this.device &&
          other.operation == this.operation &&
          other.made == this.made &&
          other.madeAt == this.madeAt &&
          other.employee == this.employee &&
          other.event == this.event &&
          other.record == this.record &&
          other.oldValue == this.oldValue &&
          other.newValue == this.newValue);
}

class AuditLogCompanion extends UpdateCompanion<AuditRow> {
  final Value<RecordId> id;
  final Value<RecordId> branch;
  final Value<RecordId> device;
  final Value<int> operation;
  final Value<int> made;
  final Value<int> madeAt;
  final Value<RecordId?> employee;
  final Value<String> event;
  final Value<RecordId?> record;
  final Value<String?> oldValue;
  final Value<String?> newValue;
  final Value<int> rowid;
  const AuditLogCompanion({
    this.id = const Value.absent(),
    this.branch = const Value.absent(),
    this.device = const Value.absent(),
    this.operation = const Value.absent(),
    this.made = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.employee = const Value.absent(),
    this.event = const Value.absent(),
    this.record = const Value.absent(),
    this.oldValue = const Value.absent(),
    this.newValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuditLogCompanion.insert({
    required RecordId id,
    required RecordId branch,
    required RecordId device,
    required int operation,
    required int made,
    required int madeAt,
    this.employee = const Value.absent(),
    required String event,
    this.record = const Value.absent(),
    this.oldValue = const Value.absent(),
    this.newValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       branch = Value(branch),
       device = Value(device),
       operation = Value(operation),
       made = Value(made),
       madeAt = Value(madeAt),
       event = Value(event);
  static Insertable<AuditRow> custom({
    Expression<Uint8List>? id,
    Expression<Uint8List>? branch,
    Expression<Uint8List>? device,
    Expression<int>? operation,
    Expression<int>? made,
    Expression<int>? madeAt,
    Expression<Uint8List>? employee,
    Expression<String>? event,
    Expression<Uint8List>? record,
    Expression<String>? oldValue,
    Expression<String>? newValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (branch != null) 'branch': branch,
      if (device != null) 'device': device,
      if (operation != null) 'operation': operation,
      if (made != null) 'made': made,
      if (madeAt != null) 'made_at': madeAt,
      if (employee != null) 'employee': employee,
      if (event != null) 'event': event,
      if (record != null) 'record': record,
      if (oldValue != null) 'old_value': oldValue,
      if (newValue != null) 'new_value': newValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuditLogCompanion copyWith({
    Value<RecordId>? id,
    Value<RecordId>? branch,
    Value<RecordId>? device,
    Value<int>? operation,
    Value<int>? made,
    Value<int>? madeAt,
    Value<RecordId?>? employee,
    Value<String>? event,
    Value<RecordId?>? record,
    Value<String?>? oldValue,
    Value<String?>? newValue,
    Value<int>? rowid,
  }) {
    return AuditLogCompanion(
      id: id ?? this.id,
      branch: branch ?? this.branch,
      device: device ?? this.device,
      operation: operation ?? this.operation,
      made: made ?? this.made,
      madeAt: madeAt ?? this.madeAt,
      employee: employee ?? this.employee,
      event: event ?? this.event,
      record: record ?? this.record,
      oldValue: oldValue ?? this.oldValue,
      newValue: newValue ?? this.newValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<Uint8List>(AuditLog.$converterid.toSql(id.value));
    }
    if (branch.present) {
      map['branch'] = Variable<Uint8List>(
        AuditLog.$converterbranch.toSql(branch.value),
      );
    }
    if (device.present) {
      map['device'] = Variable<Uint8List>(
        AuditLog.$converterdevice.toSql(device.value),
      );
    }
    if (operation.present) {
      map['operation'] = Variable<int>(operation.value);
    }
    if (made.present) {
      map['made'] = Variable<int>(made.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<int>(madeAt.value);
    }
    if (employee.present) {
      map['employee'] = Variable<Uint8List>(
        AuditLog.$converteremployeen.toSql(employee.value),
      );
    }
    if (event.present) {
      map['event'] = Variable<String>(event.value);
    }
    if (record.present) {
      map['record'] = Variable<Uint8List>(
        AuditLog.$converterrecordn.toSql(record.value),
      );
    }
    if (oldValue.present) {
      map['old_value'] = Variable<String>(oldValue.value);
    }
    if (newValue.present) {
      map['new_value'] = Variable<String>(newValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogCompanion(')
          ..write('id: $id, ')
          ..write('branch: $branch, ')
          ..write('device: $device, ')
          ..write('operation: $operation, ')
          ..write('made: $made, ')
          ..write('madeAt: $madeAt, ')
          ..write('employee: $employee, ')
          ..write('event: $event, ')
          ..write('record: $record, ')
          ..write('oldValue: $oldValue, ')
          ..write('newValue: $newValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ShopDatabase extends GeneratedDatabase {
  _$ShopDatabase(QueryExecutor e) : super(e);
  $ShopDatabaseManager get managers => $ShopDatabaseManager(this);
  late final ThisDevice thisDevice = ThisDevice(this);
  late final Peers peers = Peers(this);
  late final SignInAttempts signInAttempts = SignInAttempts(this);
  late final Drafts drafts = Drafts(this);
  late final Operations operations = Operations(this);
  late final Receipts receipts = Receipts(this);
  late final FieldChanges fieldChanges = FieldChanges(this);
  late final Index fieldChangesByField = Index(
    'field_changes_by_field',
    'CREATE INDEX field_changes_by_field ON field_changes (target_table, record, field)',
  );
  late final Index fieldChangesByOperation = Index(
    'field_changes_by_operation',
    'CREATE INDEX field_changes_by_operation ON field_changes (device, number)',
  );
  late final Index fieldChangesByReplaced = Index(
    'field_changes_by_replaced',
    'CREATE INDEX field_changes_by_replaced ON field_changes (replaces)',
  );
  late final Shops shops = Shops(this);
  late final Branches branches = Branches(this);
  late final Employees employees = Employees(this);
  late final SettledChanges settledChanges = SettledChanges(this);
  late final Index settledChangesByChange = Index(
    'settled_changes_by_change',
    'CREATE INDEX settled_changes_by_change ON settled_changes (field_change)',
  );
  late final ExchangeRates exchangeRates = ExchangeRates(this);
  late final TrialEntries trialEntries = TrialEntries(this);
  late final Index trialEntriesByNumber = Index(
    'trial_entries_by_number',
    'CREATE INDEX trial_entries_by_number ON trial_entries (series, counter)',
  );
  late final AuditLog auditLog = AuditLog(this);
  Selectable<ListEntriesResult> listEntries() {
    return customSelect(
      'SELECT e.id, e.series, e.counter, e.description, e.amount, e.currency, e.business_date, e.made_at, e.reverses, p.name AS issuer, EXISTS (SELECT 1 AS _c0 FROM trial_entries AS x WHERE x.reverses = e.id) AS is_reversed FROM trial_entries AS e LEFT JOIN receipts AS r ON r.device = e.device AND r.number = e.operation LEFT JOIN employees AS p ON p.id = e.issued_by ORDER BY min(e.made, coalesce(r.received, e.made)) DESC, e.device DESC, e.operation DESC',
      variables: [],
      readsFrom: {this.trialEntries, this.employees, this.receipts},
    ).map(
      (QueryRow row) => ListEntriesResult(
        id: TrialEntries.$converterid.fromSql(row.read<Uint8List>('id')),
        series: row.read<String>('series'),
        counter: row.read<int>('counter'),
        description: row.read<String>('description'),
        amount: row.read<int>('amount'),
        currency: row.read<String>('currency'),
        businessDate: row.read<String>('business_date'),
        madeAt: row.read<int>('made_at'),
        reverses: NullAwareTypeConverter.wrapFromSql(
          TrialEntries.$converterreverses,
          row.readNullable<Uint8List>('reverses'),
        ),
        issuer: row.readNullable<String>('issuer'),
        isReversed: row.read<bool>('is_reversed'),
      ),
    );
  }

  Selectable<ListRatesResult> listRates({required String currency}) {
    return customSelect(
      'SELECT e.id, e.kind, e.currency, e.millionths, e.made_at, r.received, p.name AS recorder FROM exchange_rates AS e LEFT JOIN receipts AS r ON r.device = e.device AND r.number = e.operation LEFT JOIN employees AS p ON p.id = e.recorded_by WHERE e.currency = ?1 ORDER BY min(e.made, coalesce(r.received, e.made)) DESC, e.device DESC, e.operation DESC, e.kind',
      variables: [Variable<String>(currency)],
      readsFrom: {this.exchangeRates, this.receipts, this.employees},
    ).map(
      (QueryRow row) => ListRatesResult(
        id: ExchangeRates.$converterid.fromSql(row.read<Uint8List>('id')),
        kind: row.read<String>('kind'),
        currency: row.read<String>('currency'),
        millionths: row.read<int>('millionths'),
        madeAt: row.read<int>('made_at'),
        received: row.readNullable<int>('received'),
        recorder: row.readNullable<String>('recorder'),
      ),
    );
  }

  Selectable<LatestRateResult> latestRate({
    required String currency,
    required String kind,
  }) {
    return customSelect(
      'SELECT e.id, e.kind, e.currency, e.millionths, e.made_at, r.received, p.name AS recorder FROM exchange_rates AS e LEFT JOIN receipts AS r ON r.device = e.device AND r.number = e.operation LEFT JOIN employees AS p ON p.id = e.recorded_by WHERE e.currency = ?1 AND e.kind = ?2 ORDER BY min(e.made, coalesce(r.received, e.made)) DESC, e.device DESC, e.operation DESC LIMIT 1',
      variables: [Variable<String>(currency), Variable<String>(kind)],
      readsFrom: {this.exchangeRates, this.receipts, this.employees},
    ).map(
      (QueryRow row) => LatestRateResult(
        id: ExchangeRates.$converterid.fromSql(row.read<Uint8List>('id')),
        kind: row.read<String>('kind'),
        currency: row.read<String>('currency'),
        millionths: row.read<int>('millionths'),
        madeAt: row.read<int>('made_at'),
        received: row.readNullable<int>('received'),
        recorder: row.readNullable<String>('recorder'),
      ),
    );
  }

  Selectable<FieldChangeRow> changesOfField({
    required String table,
    required RecordId record,
    required String field,
  }) {
    return customSelect(
      'SELECT c.* FROM field_changes AS c INNER JOIN operations AS o ON o.device = c.device AND o.number = c.number LEFT JOIN receipts AS r ON r.device = c.device AND r.number = c.number WHERE c.target_table = ?1 AND c.record = ?2 AND c.field = ?3 ORDER BY min(o.made, coalesce(r.received, o.made)) DESC, c.device DESC, c.number DESC, c.id DESC',
      variables: [
        Variable<String>(table),
        Variable<Uint8List>(FieldChanges.$converterrecord.toSql(record)),
        Variable<String>(field),
      ],
      readsFrom: {this.fieldChanges, this.operations, this.receipts},
    ).asyncMap(this.fieldChanges.mapFromRow);
  }

  Selectable<StaffChangesResult> staffChanges({required List<String> fields}) {
    var $arrayStartIndex = 1;
    final expandedfields = $expandVar($arrayStartIndex, fields.length);
    $arrayStartIndex += fields.length;
    return customSelect(
      'SELECT c.id, c.record, c.field, c.value, c.replaces, CAST(json_extract(o.body, \'\$.by\') AS TEXT) AS made_by, EXISTS (SELECT 1 AS _c0 FROM settled_changes AS s WHERE s.field_change = c.id) AS is_settled FROM field_changes AS c INNER JOIN operations AS o ON o.device = c.device AND o.number = c.number LEFT JOIN receipts AS r ON r.device = c.device AND r.number = c.number WHERE c.target_table = \'employees\' AND c.field IN ($expandedfields) ORDER BY min(o.made, coalesce(r.received, o.made)) DESC, c.device DESC, c.number DESC, c.id DESC',
      variables: [for (var $ in fields) Variable<String>($)],
      readsFrom: {
        this.fieldChanges,
        this.operations,
        this.settledChanges,
        this.receipts,
      },
    ).map(
      (QueryRow row) => StaffChangesResult(
        id: FieldChanges.$converterid.fromSql(row.read<Uint8List>('id')),
        record: FieldChanges.$converterrecord.fromSql(
          row.read<Uint8List>('record'),
        ),
        field: row.read<String>('field'),
        value: row.readNullable<String>('value'),
        replaces: NullAwareTypeConverter.wrapFromSql(
          FieldChanges.$converterreplaces,
          row.readNullable<Uint8List>('replaces'),
        ),
        madeBy: row.read<String>('made_by'),
        isSettled: row.read<bool>('is_settled'),
      ),
    );
  }

  Selectable<int?> latestStamp() {
    return customSelect(
      'SELECT max(min(o.made, coalesce(r.received, o.made))) AS latest FROM operations AS o LEFT JOIN receipts AS r ON r.device = o.device AND r.number = o.number',
      variables: [],
      readsFrom: {this.operations, this.receipts},
    ).map((QueryRow row) => row.readNullable<int>('latest'));
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    thisDevice,
    peers,
    signInAttempts,
    drafts,
    operations,
    receipts,
    fieldChanges,
    fieldChangesByField,
    fieldChangesByOperation,
    fieldChangesByReplaced,
    shops,
    branches,
    employees,
    settledChanges,
    settledChangesByChange,
    exchangeRates,
    trialEntries,
    trialEntriesByNumber,
    auditLog,
  ];
}

typedef $ThisDeviceCreateCompanionBuilder = ThisDeviceCompanion Function({
  Value<int> onlyRow,
  required RecordId device,
  required String series,
  Value<String?> server,
  Value<int> clockCorrectionMs,
  Value<int?> clockCorrectedBootMs,
  Value<int> signOutAfterMinutes,
  Value<int> removed,
});
typedef $ThisDeviceUpdateCompanionBuilder = ThisDeviceCompanion Function({
  Value<int> onlyRow,
  Value<RecordId> device,
  Value<String> series,
  Value<String?> server,
  Value<int> clockCorrectionMs,
  Value<int?> clockCorrectedBootMs,
  Value<int> signOutAfterMinutes,
  Value<int> removed,
});

class $ThisDeviceFilterComposer extends Composer<_$ShopDatabase, ThisDevice> {
  $ThisDeviceFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get onlyRow => $composableBuilder(
    column: $table.onlyRow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get device =>
      $composableBuilder(
        column: $table.device,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get series => $composableBuilder(
    column: $table.series,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get server => $composableBuilder(
    column: $table.server,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clockCorrectionMs => $composableBuilder(
    column: $table.clockCorrectionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clockCorrectedBootMs => $composableBuilder(
    column: $table.clockCorrectedBootMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get signOutAfterMinutes => $composableBuilder(
    column: $table.signOutAfterMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get removed => $composableBuilder(
    column: $table.removed,
    builder: (column) => ColumnFilters(column),
  );
}

class $ThisDeviceOrderingComposer extends Composer<_$ShopDatabase, ThisDevice> {
  $ThisDeviceOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get onlyRow => $composableBuilder(
    column: $table.onlyRow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get series => $composableBuilder(
    column: $table.series,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get server => $composableBuilder(
    column: $table.server,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clockCorrectionMs => $composableBuilder(
    column: $table.clockCorrectionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clockCorrectedBootMs => $composableBuilder(
    column: $table.clockCorrectedBootMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get signOutAfterMinutes => $composableBuilder(
    column: $table.signOutAfterMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get removed => $composableBuilder(
    column: $table.removed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ThisDeviceAnnotationComposer
    extends Composer<_$ShopDatabase, ThisDevice> {
  $ThisDeviceAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get onlyRow =>
      $composableBuilder(column: $table.onlyRow, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<String> get series =>
      $composableBuilder(column: $table.series, builder: (column) => column);

  GeneratedColumn<String> get server =>
      $composableBuilder(column: $table.server, builder: (column) => column);

  GeneratedColumn<int> get clockCorrectionMs => $composableBuilder(
    column: $table.clockCorrectionMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get clockCorrectedBootMs => $composableBuilder(
    column: $table.clockCorrectedBootMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get signOutAfterMinutes => $composableBuilder(
    column: $table.signOutAfterMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get removed =>
      $composableBuilder(column: $table.removed, builder: (column) => column);
}

class $ThisDeviceTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          ThisDevice,
          ThisDeviceRow,
          $ThisDeviceFilterComposer,
          $ThisDeviceOrderingComposer,
          $ThisDeviceAnnotationComposer,
          $ThisDeviceCreateCompanionBuilder,
          $ThisDeviceUpdateCompanionBuilder,
          (
            ThisDeviceRow,
            BaseReferences<_$ShopDatabase, ThisDevice, ThisDeviceRow>,
          ),
          ThisDeviceRow,
          PrefetchHooks Function()
        > {
  $ThisDeviceTableManager(_$ShopDatabase db, ThisDevice table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ThisDeviceFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ThisDeviceOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ThisDeviceAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> onlyRow = const Value.absent(),
                Value<RecordId> device = const Value.absent(),
                Value<String> series = const Value.absent(),
                Value<String?> server = const Value.absent(),
                Value<int> clockCorrectionMs = const Value.absent(),
                Value<int?> clockCorrectedBootMs = const Value.absent(),
                Value<int> signOutAfterMinutes = const Value.absent(),
                Value<int> removed = const Value.absent(),
              }) => ThisDeviceCompanion(
                onlyRow: onlyRow,
                device: device,
                series: series,
                server: server,
                clockCorrectionMs: clockCorrectionMs,
                clockCorrectedBootMs: clockCorrectedBootMs,
                signOutAfterMinutes: signOutAfterMinutes,
                removed: removed,
              ),
          createCompanionCallback:
              ({
                Value<int> onlyRow = const Value.absent(),
                required RecordId device,
                required String series,
                Value<String?> server = const Value.absent(),
                Value<int> clockCorrectionMs = const Value.absent(),
                Value<int?> clockCorrectedBootMs = const Value.absent(),
                Value<int> signOutAfterMinutes = const Value.absent(),
                Value<int> removed = const Value.absent(),
              }) => ThisDeviceCompanion.insert(
                onlyRow: onlyRow,
                device: device,
                series: series,
                server: server,
                clockCorrectionMs: clockCorrectionMs,
                clockCorrectedBootMs: clockCorrectedBootMs,
                signOutAfterMinutes: signOutAfterMinutes,
                removed: removed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ThisDevice, ThisDeviceRow>(table),
                  BaseReferences<_$ShopDatabase, ThisDevice, ThisDeviceRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ThisDeviceProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      ThisDevice,
      ThisDeviceRow,
      $ThisDeviceFilterComposer,
      $ThisDeviceOrderingComposer,
      $ThisDeviceAnnotationComposer,
      $ThisDeviceCreateCompanionBuilder,
      $ThisDeviceUpdateCompanionBuilder,
      (
        ThisDeviceRow,
        BaseReferences<_$ShopDatabase, ThisDevice, ThisDeviceRow>,
      ),
      ThisDeviceRow,
      PrefetchHooks Function()
    >;
typedef $PeersCreateCompanionBuilder = PeersCompanion Function({
  required String name,
  Value<int> readTo,
  Value<int?> lastCompleteAt,
  Value<int> rowid,
});
typedef $PeersUpdateCompanionBuilder = PeersCompanion Function({
  Value<String> name,
  Value<int> readTo,
  Value<int?> lastCompleteAt,
  Value<int> rowid,
});

class $PeersFilterComposer extends Composer<_$ShopDatabase, Peers> {
  $PeersFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readTo => $composableBuilder(
    column: $table.readTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCompleteAt => $composableBuilder(
    column: $table.lastCompleteAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $PeersOrderingComposer extends Composer<_$ShopDatabase, Peers> {
  $PeersOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readTo => $composableBuilder(
    column: $table.readTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCompleteAt => $composableBuilder(
    column: $table.lastCompleteAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PeersAnnotationComposer extends Composer<_$ShopDatabase, Peers> {
  $PeersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get readTo =>
      $composableBuilder(column: $table.readTo, builder: (column) => column);

  GeneratedColumn<int> get lastCompleteAt => $composableBuilder(
    column: $table.lastCompleteAt,
    builder: (column) => column,
  );
}

class $PeersTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          Peers,
          PeerRow,
          $PeersFilterComposer,
          $PeersOrderingComposer,
          $PeersAnnotationComposer,
          $PeersCreateCompanionBuilder,
          $PeersUpdateCompanionBuilder,
          (PeerRow, BaseReferences<_$ShopDatabase, Peers, PeerRow>),
          PeerRow,
          PrefetchHooks Function()
        > {
  $PeersTableManager(_$ShopDatabase db, Peers table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PeersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PeersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PeersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<int> readTo = const Value.absent(),
                Value<int?> lastCompleteAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeersCompanion(
                name: name,
                readTo: readTo,
                lastCompleteAt: lastCompleteAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                Value<int> readTo = const Value.absent(),
                Value<int?> lastCompleteAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeersCompanion.insert(
                name: name,
                readTo: readTo,
                lastCompleteAt: lastCompleteAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Peers, PeerRow>(table),
                  BaseReferences<_$ShopDatabase, Peers, PeerRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PeersProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      Peers,
      PeerRow,
      $PeersFilterComposer,
      $PeersOrderingComposer,
      $PeersAnnotationComposer,
      $PeersCreateCompanionBuilder,
      $PeersUpdateCompanionBuilder,
      (PeerRow, BaseReferences<_$ShopDatabase, Peers, PeerRow>),
      PeerRow,
      PrefetchHooks Function()
    >;
typedef $SignInAttemptsCreateCompanionBuilder =
    SignInAttemptsCompanion Function({
      required RecordId employee,
      required String pinCheck,
      required int failures,
      Value<int?> waitUntil,
      Value<int> rowid,
    });
typedef $SignInAttemptsUpdateCompanionBuilder =
    SignInAttemptsCompanion Function({
      Value<RecordId> employee,
      Value<String> pinCheck,
      Value<int> failures,
      Value<int?> waitUntil,
      Value<int> rowid,
    });

class $SignInAttemptsFilterComposer
    extends Composer<_$ShopDatabase, SignInAttempts> {
  $SignInAttemptsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get employee =>
      $composableBuilder(
        column: $table.employee,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get pinCheck => $composableBuilder(
    column: $table.pinCheck,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failures => $composableBuilder(
    column: $table.failures,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get waitUntil => $composableBuilder(
    column: $table.waitUntil,
    builder: (column) => ColumnFilters(column),
  );
}

class $SignInAttemptsOrderingComposer
    extends Composer<_$ShopDatabase, SignInAttempts> {
  $SignInAttemptsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get employee => $composableBuilder(
    column: $table.employee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinCheck => $composableBuilder(
    column: $table.pinCheck,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failures => $composableBuilder(
    column: $table.failures,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get waitUntil => $composableBuilder(
    column: $table.waitUntil,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SignInAttemptsAnnotationComposer
    extends Composer<_$ShopDatabase, SignInAttempts> {
  $SignInAttemptsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get employee =>
      $composableBuilder(column: $table.employee, builder: (column) => column);

  GeneratedColumn<String> get pinCheck =>
      $composableBuilder(column: $table.pinCheck, builder: (column) => column);

  GeneratedColumn<int> get failures =>
      $composableBuilder(column: $table.failures, builder: (column) => column);

  GeneratedColumn<int> get waitUntil =>
      $composableBuilder(column: $table.waitUntil, builder: (column) => column);
}

class $SignInAttemptsTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          SignInAttempts,
          SignInAttemptsRow,
          $SignInAttemptsFilterComposer,
          $SignInAttemptsOrderingComposer,
          $SignInAttemptsAnnotationComposer,
          $SignInAttemptsCreateCompanionBuilder,
          $SignInAttemptsUpdateCompanionBuilder,
          (
            SignInAttemptsRow,
            BaseReferences<_$ShopDatabase, SignInAttempts, SignInAttemptsRow>,
          ),
          SignInAttemptsRow,
          PrefetchHooks Function()
        > {
  $SignInAttemptsTableManager(_$ShopDatabase db, SignInAttempts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SignInAttemptsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SignInAttemptsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SignInAttemptsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> employee = const Value.absent(),
                Value<String> pinCheck = const Value.absent(),
                Value<int> failures = const Value.absent(),
                Value<int?> waitUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignInAttemptsCompanion(
                employee: employee,
                pinCheck: pinCheck,
                failures: failures,
                waitUntil: waitUntil,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId employee,
                required String pinCheck,
                required int failures,
                Value<int?> waitUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignInAttemptsCompanion.insert(
                employee: employee,
                pinCheck: pinCheck,
                failures: failures,
                waitUntil: waitUntil,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SignInAttempts, SignInAttemptsRow>(table),
                  BaseReferences<
                    _$ShopDatabase,
                    SignInAttempts,
                    SignInAttemptsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SignInAttemptsProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      SignInAttempts,
      SignInAttemptsRow,
      $SignInAttemptsFilterComposer,
      $SignInAttemptsOrderingComposer,
      $SignInAttemptsAnnotationComposer,
      $SignInAttemptsCreateCompanionBuilder,
      $SignInAttemptsUpdateCompanionBuilder,
      (
        SignInAttemptsRow,
        BaseReferences<_$ShopDatabase, SignInAttempts, SignInAttemptsRow>,
      ),
      SignInAttemptsRow,
      PrefetchHooks Function()
    >;
typedef $DraftsCreateCompanionBuilder = DraftsCompanion Function({
  required RecordId employee,
  required String kind,
  required String content,
  Value<int> rowid,
});
typedef $DraftsUpdateCompanionBuilder = DraftsCompanion Function({
  Value<RecordId> employee,
  Value<String> kind,
  Value<String> content,
  Value<int> rowid,
});

class $DraftsFilterComposer extends Composer<_$ShopDatabase, Drafts> {
  $DraftsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get employee =>
      $composableBuilder(
        column: $table.employee,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );
}

class $DraftsOrderingComposer extends Composer<_$ShopDatabase, Drafts> {
  $DraftsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get employee => $composableBuilder(
    column: $table.employee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DraftsAnnotationComposer extends Composer<_$ShopDatabase, Drafts> {
  $DraftsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get employee =>
      $composableBuilder(column: $table.employee, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);
}

class $DraftsTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          Drafts,
          DraftRow,
          $DraftsFilterComposer,
          $DraftsOrderingComposer,
          $DraftsAnnotationComposer,
          $DraftsCreateCompanionBuilder,
          $DraftsUpdateCompanionBuilder,
          (DraftRow, BaseReferences<_$ShopDatabase, Drafts, DraftRow>),
          DraftRow,
          PrefetchHooks Function()
        > {
  $DraftsTableManager(_$ShopDatabase db, Drafts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DraftsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DraftsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DraftsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> employee = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion(
                employee: employee,
                kind: kind,
                content: content,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId employee,
                required String kind,
                required String content,
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion.insert(
                employee: employee,
                kind: kind,
                content: content,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Drafts, DraftRow>(table),
                  BaseReferences<_$ShopDatabase, Drafts, DraftRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $DraftsProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      Drafts,
      DraftRow,
      $DraftsFilterComposer,
      $DraftsOrderingComposer,
      $DraftsAnnotationComposer,
      $DraftsCreateCompanionBuilder,
      $DraftsUpdateCompanionBuilder,
      (DraftRow, BaseReferences<_$ShopDatabase, Drafts, DraftRow>),
      DraftRow,
      PrefetchHooks Function()
    >;
typedef $OperationsCreateCompanionBuilder = OperationsCompanion Function({
  Value<int> arrival,
  required RecordId device,
  required int number,
  required int format,
  required int made,
  required int madeAt,
  required String body,
  required String fingerprint,
});
typedef $OperationsUpdateCompanionBuilder = OperationsCompanion Function({
  Value<int> arrival,
  Value<RecordId> device,
  Value<int> number,
  Value<int> format,
  Value<int> made,
  Value<int> madeAt,
  Value<String> body,
  Value<String> fingerprint,
});

class $OperationsFilterComposer extends Composer<_$ShopDatabase, Operations> {
  $OperationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get arrival => $composableBuilder(
    column: $table.arrival,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get device =>
      $composableBuilder(
        column: $table.device,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get made => $composableBuilder(
    column: $table.made,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );
}

class $OperationsOrderingComposer extends Composer<_$ShopDatabase, Operations> {
  $OperationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get arrival => $composableBuilder(
    column: $table.arrival,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get made => $composableBuilder(
    column: $table.made,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );
}

class $OperationsAnnotationComposer
    extends Composer<_$ShopDatabase, Operations> {
  $OperationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get arrival =>
      $composableBuilder(column: $table.arrival, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<int> get made =>
      $composableBuilder(column: $table.made, builder: (column) => column);

  GeneratedColumn<int> get madeAt =>
      $composableBuilder(column: $table.madeAt, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );
}

class $OperationsTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          Operations,
          OperationRow,
          $OperationsFilterComposer,
          $OperationsOrderingComposer,
          $OperationsAnnotationComposer,
          $OperationsCreateCompanionBuilder,
          $OperationsUpdateCompanionBuilder,
          (
            OperationRow,
            BaseReferences<_$ShopDatabase, Operations, OperationRow>,
          ),
          OperationRow,
          PrefetchHooks Function()
        > {
  $OperationsTableManager(_$ShopDatabase db, Operations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OperationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OperationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OperationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> arrival = const Value.absent(),
                Value<RecordId> device = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<int> format = const Value.absent(),
                Value<int> made = const Value.absent(),
                Value<int> madeAt = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
              }) => OperationsCompanion(
                arrival: arrival,
                device: device,
                number: number,
                format: format,
                made: made,
                madeAt: madeAt,
                body: body,
                fingerprint: fingerprint,
              ),
          createCompanionCallback:
              ({
                Value<int> arrival = const Value.absent(),
                required RecordId device,
                required int number,
                required int format,
                required int made,
                required int madeAt,
                required String body,
                required String fingerprint,
              }) => OperationsCompanion.insert(
                arrival: arrival,
                device: device,
                number: number,
                format: format,
                made: made,
                madeAt: madeAt,
                body: body,
                fingerprint: fingerprint,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Operations, OperationRow>(table),
                  BaseReferences<_$ShopDatabase, Operations, OperationRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $OperationsProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      Operations,
      OperationRow,
      $OperationsFilterComposer,
      $OperationsOrderingComposer,
      $OperationsAnnotationComposer,
      $OperationsCreateCompanionBuilder,
      $OperationsUpdateCompanionBuilder,
      (OperationRow, BaseReferences<_$ShopDatabase, Operations, OperationRow>),
      OperationRow,
      PrefetchHooks Function()
    >;
typedef $ReceiptsCreateCompanionBuilder = ReceiptsCompanion Function({
  required RecordId device,
  required int number,
  required int received,
  Value<int> afterRemoval,
  Value<int> rowid,
});
typedef $ReceiptsUpdateCompanionBuilder = ReceiptsCompanion Function({
  Value<RecordId> device,
  Value<int> number,
  Value<int> received,
  Value<int> afterRemoval,
  Value<int> rowid,
});

class $ReceiptsFilterComposer extends Composer<_$ShopDatabase, Receipts> {
  $ReceiptsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get device =>
      $composableBuilder(
        column: $table.device,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get received => $composableBuilder(
    column: $table.received,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get afterRemoval => $composableBuilder(
    column: $table.afterRemoval,
    builder: (column) => ColumnFilters(column),
  );
}

class $ReceiptsOrderingComposer extends Composer<_$ShopDatabase, Receipts> {
  $ReceiptsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get received => $composableBuilder(
    column: $table.received,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get afterRemoval => $composableBuilder(
    column: $table.afterRemoval,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ReceiptsAnnotationComposer extends Composer<_$ShopDatabase, Receipts> {
  $ReceiptsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get received =>
      $composableBuilder(column: $table.received, builder: (column) => column);

  GeneratedColumn<int> get afterRemoval => $composableBuilder(
    column: $table.afterRemoval,
    builder: (column) => column,
  );
}

class $ReceiptsTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          Receipts,
          ReceiptRow,
          $ReceiptsFilterComposer,
          $ReceiptsOrderingComposer,
          $ReceiptsAnnotationComposer,
          $ReceiptsCreateCompanionBuilder,
          $ReceiptsUpdateCompanionBuilder,
          (ReceiptRow, BaseReferences<_$ShopDatabase, Receipts, ReceiptRow>),
          ReceiptRow,
          PrefetchHooks Function()
        > {
  $ReceiptsTableManager(_$ShopDatabase db, Receipts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ReceiptsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ReceiptsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ReceiptsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> device = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<int> received = const Value.absent(),
                Value<int> afterRemoval = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptsCompanion(
                device: device,
                number: number,
                received: received,
                afterRemoval: afterRemoval,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId device,
                required int number,
                required int received,
                Value<int> afterRemoval = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptsCompanion.insert(
                device: device,
                number: number,
                received: received,
                afterRemoval: afterRemoval,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Receipts, ReceiptRow>(table),
                  BaseReferences<_$ShopDatabase, Receipts, ReceiptRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ReceiptsProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      Receipts,
      ReceiptRow,
      $ReceiptsFilterComposer,
      $ReceiptsOrderingComposer,
      $ReceiptsAnnotationComposer,
      $ReceiptsCreateCompanionBuilder,
      $ReceiptsUpdateCompanionBuilder,
      (ReceiptRow, BaseReferences<_$ShopDatabase, Receipts, ReceiptRow>),
      ReceiptRow,
      PrefetchHooks Function()
    >;
typedef $FieldChangesCreateCompanionBuilder = FieldChangesCompanion Function({
  required RecordId id,
  required RecordId device,
  required int number,
  required String targetTable,
  required RecordId record,
  required String field,
  Value<String?> value,
  Value<RecordId?> replaces,
  Value<int> rowid,
});
typedef $FieldChangesUpdateCompanionBuilder = FieldChangesCompanion Function({
  Value<RecordId> id,
  Value<RecordId> device,
  Value<int> number,
  Value<String> targetTable,
  Value<RecordId> record,
  Value<String> field,
  Value<String?> value,
  Value<RecordId?> replaces,
  Value<int> rowid,
});

class $FieldChangesFilterComposer
    extends Composer<_$ShopDatabase, FieldChanges> {
  $FieldChangesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get id =>
      $composableBuilder(
        column: $table.id,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get device =>
      $composableBuilder(
        column: $table.device,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get record =>
      $composableBuilder(
        column: $table.record,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordId?, RecordId, Uint8List> get replaces =>
      $composableBuilder(
        column: $table.replaces,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $FieldChangesOrderingComposer
    extends Composer<_$ShopDatabase, FieldChanges> {
  $FieldChangesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get replaces => $composableBuilder(
    column: $table.replaces,
    builder: (column) => ColumnOrderings(column),
  );
}

class $FieldChangesAnnotationComposer
    extends Composer<_$ShopDatabase, FieldChanges> {
  $FieldChangesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get record =>
      $composableBuilder(column: $table.record, builder: (column) => column);

  GeneratedColumn<String> get field =>
      $composableBuilder(column: $table.field, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId?, Uint8List> get replaces =>
      $composableBuilder(column: $table.replaces, builder: (column) => column);
}

class $FieldChangesTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          FieldChanges,
          FieldChangeRow,
          $FieldChangesFilterComposer,
          $FieldChangesOrderingComposer,
          $FieldChangesAnnotationComposer,
          $FieldChangesCreateCompanionBuilder,
          $FieldChangesUpdateCompanionBuilder,
          (
            FieldChangeRow,
            BaseReferences<_$ShopDatabase, FieldChanges, FieldChangeRow>,
          ),
          FieldChangeRow,
          PrefetchHooks Function()
        > {
  $FieldChangesTableManager(_$ShopDatabase db, FieldChanges table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $FieldChangesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $FieldChangesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $FieldChangesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> id = const Value.absent(),
                Value<RecordId> device = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> targetTable = const Value.absent(),
                Value<RecordId> record = const Value.absent(),
                Value<String> field = const Value.absent(),
                Value<String?> value = const Value.absent(),
                Value<RecordId?> replaces = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FieldChangesCompanion(
                id: id,
                device: device,
                number: number,
                targetTable: targetTable,
                record: record,
                field: field,
                value: value,
                replaces: replaces,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId id,
                required RecordId device,
                required int number,
                required String targetTable,
                required RecordId record,
                required String field,
                Value<String?> value = const Value.absent(),
                Value<RecordId?> replaces = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FieldChangesCompanion.insert(
                id: id,
                device: device,
                number: number,
                targetTable: targetTable,
                record: record,
                field: field,
                value: value,
                replaces: replaces,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<FieldChanges, FieldChangeRow>(table),
                  BaseReferences<_$ShopDatabase, FieldChanges, FieldChangeRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $FieldChangesProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      FieldChanges,
      FieldChangeRow,
      $FieldChangesFilterComposer,
      $FieldChangesOrderingComposer,
      $FieldChangesAnnotationComposer,
      $FieldChangesCreateCompanionBuilder,
      $FieldChangesUpdateCompanionBuilder,
      (
        FieldChangeRow,
        BaseReferences<_$ShopDatabase, FieldChanges, FieldChangeRow>,
      ),
      FieldChangeRow,
      PrefetchHooks Function()
    >;
typedef $ShopsCreateCompanionBuilder = ShopsCompanion Function({
  required RecordId id,
  required String name,
  required String timeZone,
  Value<int> devices,
  Value<int> used,
  Value<int> repair,
  Value<int> software,
  Value<int> topup,
  Value<String> rateInUse,
  Value<String> cashRounding,
  Value<int> showOldPounds,
  Value<int> rowid,
});
typedef $ShopsUpdateCompanionBuilder = ShopsCompanion Function({
  Value<RecordId> id,
  Value<String> name,
  Value<String> timeZone,
  Value<int> devices,
  Value<int> used,
  Value<int> repair,
  Value<int> software,
  Value<int> topup,
  Value<String> rateInUse,
  Value<String> cashRounding,
  Value<int> showOldPounds,
  Value<int> rowid,
});

class $ShopsFilterComposer extends Composer<_$ShopDatabase, Shops> {
  $ShopsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get id =>
      $composableBuilder(
        column: $table.id,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get devices => $composableBuilder(
    column: $table.devices,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get used => $composableBuilder(
    column: $table.used,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repair => $composableBuilder(
    column: $table.repair,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get software => $composableBuilder(
    column: $table.software,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get topup => $composableBuilder(
    column: $table.topup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rateInUse => $composableBuilder(
    column: $table.rateInUse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cashRounding => $composableBuilder(
    column: $table.cashRounding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get showOldPounds => $composableBuilder(
    column: $table.showOldPounds,
    builder: (column) => ColumnFilters(column),
  );
}

class $ShopsOrderingComposer extends Composer<_$ShopDatabase, Shops> {
  $ShopsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get devices => $composableBuilder(
    column: $table.devices,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get used => $composableBuilder(
    column: $table.used,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repair => $composableBuilder(
    column: $table.repair,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get software => $composableBuilder(
    column: $table.software,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get topup => $composableBuilder(
    column: $table.topup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rateInUse => $composableBuilder(
    column: $table.rateInUse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cashRounding => $composableBuilder(
    column: $table.cashRounding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get showOldPounds => $composableBuilder(
    column: $table.showOldPounds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ShopsAnnotationComposer extends Composer<_$ShopDatabase, Shops> {
  $ShopsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<int> get devices =>
      $composableBuilder(column: $table.devices, builder: (column) => column);

  GeneratedColumn<int> get used =>
      $composableBuilder(column: $table.used, builder: (column) => column);

  GeneratedColumn<int> get repair =>
      $composableBuilder(column: $table.repair, builder: (column) => column);

  GeneratedColumn<int> get software =>
      $composableBuilder(column: $table.software, builder: (column) => column);

  GeneratedColumn<int> get topup =>
      $composableBuilder(column: $table.topup, builder: (column) => column);

  GeneratedColumn<String> get rateInUse =>
      $composableBuilder(column: $table.rateInUse, builder: (column) => column);

  GeneratedColumn<String> get cashRounding => $composableBuilder(
    column: $table.cashRounding,
    builder: (column) => column,
  );

  GeneratedColumn<int> get showOldPounds => $composableBuilder(
    column: $table.showOldPounds,
    builder: (column) => column,
  );
}

class $ShopsTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          Shops,
          ShopRow,
          $ShopsFilterComposer,
          $ShopsOrderingComposer,
          $ShopsAnnotationComposer,
          $ShopsCreateCompanionBuilder,
          $ShopsUpdateCompanionBuilder,
          (ShopRow, BaseReferences<_$ShopDatabase, Shops, ShopRow>),
          ShopRow,
          PrefetchHooks Function()
        > {
  $ShopsTableManager(_$ShopDatabase db, Shops table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ShopsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ShopsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ShopsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<int> devices = const Value.absent(),
                Value<int> used = const Value.absent(),
                Value<int> repair = const Value.absent(),
                Value<int> software = const Value.absent(),
                Value<int> topup = const Value.absent(),
                Value<String> rateInUse = const Value.absent(),
                Value<String> cashRounding = const Value.absent(),
                Value<int> showOldPounds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopsCompanion(
                id: id,
                name: name,
                timeZone: timeZone,
                devices: devices,
                used: used,
                repair: repair,
                software: software,
                topup: topup,
                rateInUse: rateInUse,
                cashRounding: cashRounding,
                showOldPounds: showOldPounds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId id,
                required String name,
                required String timeZone,
                Value<int> devices = const Value.absent(),
                Value<int> used = const Value.absent(),
                Value<int> repair = const Value.absent(),
                Value<int> software = const Value.absent(),
                Value<int> topup = const Value.absent(),
                Value<String> rateInUse = const Value.absent(),
                Value<String> cashRounding = const Value.absent(),
                Value<int> showOldPounds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopsCompanion.insert(
                id: id,
                name: name,
                timeZone: timeZone,
                devices: devices,
                used: used,
                repair: repair,
                software: software,
                topup: topup,
                rateInUse: rateInUse,
                cashRounding: cashRounding,
                showOldPounds: showOldPounds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Shops, ShopRow>(table),
                  BaseReferences<_$ShopDatabase, Shops, ShopRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ShopsProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      Shops,
      ShopRow,
      $ShopsFilterComposer,
      $ShopsOrderingComposer,
      $ShopsAnnotationComposer,
      $ShopsCreateCompanionBuilder,
      $ShopsUpdateCompanionBuilder,
      (ShopRow, BaseReferences<_$ShopDatabase, Shops, ShopRow>),
      ShopRow,
      PrefetchHooks Function()
    >;
typedef $BranchesCreateCompanionBuilder = BranchesCompanion Function({
  required RecordId id,
  required String name,
  Value<String> customerSees,
  Value<int> rowid,
});
typedef $BranchesUpdateCompanionBuilder = BranchesCompanion Function({
  Value<RecordId> id,
  Value<String> name,
  Value<String> customerSees,
  Value<int> rowid,
});

class $BranchesFilterComposer extends Composer<_$ShopDatabase, Branches> {
  $BranchesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get id =>
      $composableBuilder(
        column: $table.id,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerSees => $composableBuilder(
    column: $table.customerSees,
    builder: (column) => ColumnFilters(column),
  );
}

class $BranchesOrderingComposer extends Composer<_$ShopDatabase, Branches> {
  $BranchesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerSees => $composableBuilder(
    column: $table.customerSees,
    builder: (column) => ColumnOrderings(column),
  );
}

class $BranchesAnnotationComposer extends Composer<_$ShopDatabase, Branches> {
  $BranchesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get customerSees => $composableBuilder(
    column: $table.customerSees,
    builder: (column) => column,
  );
}

class $BranchesTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          Branches,
          BranchRow,
          $BranchesFilterComposer,
          $BranchesOrderingComposer,
          $BranchesAnnotationComposer,
          $BranchesCreateCompanionBuilder,
          $BranchesUpdateCompanionBuilder,
          (BranchRow, BaseReferences<_$ShopDatabase, Branches, BranchRow>),
          BranchRow,
          PrefetchHooks Function()
        > {
  $BranchesTableManager(_$ShopDatabase db, Branches table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BranchesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BranchesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BranchesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> customerSees = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BranchesCompanion(
                id: id,
                name: name,
                customerSees: customerSees,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId id,
                required String name,
                Value<String> customerSees = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BranchesCompanion.insert(
                id: id,
                name: name,
                customerSees: customerSees,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Branches, BranchRow>(table),
                  BaseReferences<_$ShopDatabase, Branches, BranchRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $BranchesProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      Branches,
      BranchRow,
      $BranchesFilterComposer,
      $BranchesOrderingComposer,
      $BranchesAnnotationComposer,
      $BranchesCreateCompanionBuilder,
      $BranchesUpdateCompanionBuilder,
      (BranchRow, BaseReferences<_$ShopDatabase, Branches, BranchRow>),
      BranchRow,
      PrefetchHooks Function()
    >;
typedef $EmployeesCreateCompanionBuilder = EmployeesCompanion Function({
  required RecordId id,
  required RecordId branch,
  required String name,
  required int isOwner,
  required String pinCheck,
  Value<int> pinStopped,
  Value<String> role,
  Value<int> isSuspended,
  Value<int> pinIsTemporary,
  Value<int> seeCost,
  Value<int> sellBelowPrice,
  Value<int> discountAboveLimit,
  Value<int> changeInvoice,
  Value<int> refund,
  Value<int> adjustQuantity,
  Value<int> useCashBox,
  Value<int> seeOthersSales,
  Value<int> seeDebts,
  Value<int> changeExchangeRate,
  Value<int> seePasscodes,
  Value<int> exportData,
  Value<int> rowid,
});
typedef $EmployeesUpdateCompanionBuilder = EmployeesCompanion Function({
  Value<RecordId> id,
  Value<RecordId> branch,
  Value<String> name,
  Value<int> isOwner,
  Value<String> pinCheck,
  Value<int> pinStopped,
  Value<String> role,
  Value<int> isSuspended,
  Value<int> pinIsTemporary,
  Value<int> seeCost,
  Value<int> sellBelowPrice,
  Value<int> discountAboveLimit,
  Value<int> changeInvoice,
  Value<int> refund,
  Value<int> adjustQuantity,
  Value<int> useCashBox,
  Value<int> seeOthersSales,
  Value<int> seeDebts,
  Value<int> changeExchangeRate,
  Value<int> seePasscodes,
  Value<int> exportData,
  Value<int> rowid,
});

class $EmployeesFilterComposer extends Composer<_$ShopDatabase, Employees> {
  $EmployeesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get id =>
      $composableBuilder(
        column: $table.id,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get branch =>
      $composableBuilder(
        column: $table.branch,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isOwner => $composableBuilder(
    column: $table.isOwner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinCheck => $composableBuilder(
    column: $table.pinCheck,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pinStopped => $composableBuilder(
    column: $table.pinStopped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isSuspended => $composableBuilder(
    column: $table.isSuspended,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pinIsTemporary => $composableBuilder(
    column: $table.pinIsTemporary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seeCost => $composableBuilder(
    column: $table.seeCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellBelowPrice => $composableBuilder(
    column: $table.sellBelowPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discountAboveLimit => $composableBuilder(
    column: $table.discountAboveLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changeInvoice => $composableBuilder(
    column: $table.changeInvoice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refund => $composableBuilder(
    column: $table.refund,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get adjustQuantity => $composableBuilder(
    column: $table.adjustQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get useCashBox => $composableBuilder(
    column: $table.useCashBox,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seeOthersSales => $composableBuilder(
    column: $table.seeOthersSales,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seeDebts => $composableBuilder(
    column: $table.seeDebts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changeExchangeRate => $composableBuilder(
    column: $table.changeExchangeRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seePasscodes => $composableBuilder(
    column: $table.seePasscodes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exportData => $composableBuilder(
    column: $table.exportData,
    builder: (column) => ColumnFilters(column),
  );
}

class $EmployeesOrderingComposer extends Composer<_$ShopDatabase, Employees> {
  $EmployeesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get branch => $composableBuilder(
    column: $table.branch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isOwner => $composableBuilder(
    column: $table.isOwner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinCheck => $composableBuilder(
    column: $table.pinCheck,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pinStopped => $composableBuilder(
    column: $table.pinStopped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isSuspended => $composableBuilder(
    column: $table.isSuspended,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pinIsTemporary => $composableBuilder(
    column: $table.pinIsTemporary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seeCost => $composableBuilder(
    column: $table.seeCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellBelowPrice => $composableBuilder(
    column: $table.sellBelowPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discountAboveLimit => $composableBuilder(
    column: $table.discountAboveLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changeInvoice => $composableBuilder(
    column: $table.changeInvoice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refund => $composableBuilder(
    column: $table.refund,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get adjustQuantity => $composableBuilder(
    column: $table.adjustQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get useCashBox => $composableBuilder(
    column: $table.useCashBox,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seeOthersSales => $composableBuilder(
    column: $table.seeOthersSales,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seeDebts => $composableBuilder(
    column: $table.seeDebts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changeExchangeRate => $composableBuilder(
    column: $table.changeExchangeRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seePasscodes => $composableBuilder(
    column: $table.seePasscodes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exportData => $composableBuilder(
    column: $table.exportData,
    builder: (column) => ColumnOrderings(column),
  );
}

class $EmployeesAnnotationComposer extends Composer<_$ShopDatabase, Employees> {
  $EmployeesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get branch =>
      $composableBuilder(column: $table.branch, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get isOwner =>
      $composableBuilder(column: $table.isOwner, builder: (column) => column);

  GeneratedColumn<String> get pinCheck =>
      $composableBuilder(column: $table.pinCheck, builder: (column) => column);

  GeneratedColumn<int> get pinStopped => $composableBuilder(
    column: $table.pinStopped,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get isSuspended => $composableBuilder(
    column: $table.isSuspended,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pinIsTemporary => $composableBuilder(
    column: $table.pinIsTemporary,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seeCost =>
      $composableBuilder(column: $table.seeCost, builder: (column) => column);

  GeneratedColumn<int> get sellBelowPrice => $composableBuilder(
    column: $table.sellBelowPrice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discountAboveLimit => $composableBuilder(
    column: $table.discountAboveLimit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get changeInvoice => $composableBuilder(
    column: $table.changeInvoice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refund =>
      $composableBuilder(column: $table.refund, builder: (column) => column);

  GeneratedColumn<int> get adjustQuantity => $composableBuilder(
    column: $table.adjustQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get useCashBox => $composableBuilder(
    column: $table.useCashBox,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seeOthersSales => $composableBuilder(
    column: $table.seeOthersSales,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seeDebts =>
      $composableBuilder(column: $table.seeDebts, builder: (column) => column);

  GeneratedColumn<int> get changeExchangeRate => $composableBuilder(
    column: $table.changeExchangeRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seePasscodes => $composableBuilder(
    column: $table.seePasscodes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get exportData => $composableBuilder(
    column: $table.exportData,
    builder: (column) => column,
  );
}

class $EmployeesTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          Employees,
          EmployeeRow,
          $EmployeesFilterComposer,
          $EmployeesOrderingComposer,
          $EmployeesAnnotationComposer,
          $EmployeesCreateCompanionBuilder,
          $EmployeesUpdateCompanionBuilder,
          (EmployeeRow, BaseReferences<_$ShopDatabase, Employees, EmployeeRow>),
          EmployeeRow,
          PrefetchHooks Function()
        > {
  $EmployeesTableManager(_$ShopDatabase db, Employees table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EmployeesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EmployeesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EmployeesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> id = const Value.absent(),
                Value<RecordId> branch = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> isOwner = const Value.absent(),
                Value<String> pinCheck = const Value.absent(),
                Value<int> pinStopped = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> isSuspended = const Value.absent(),
                Value<int> pinIsTemporary = const Value.absent(),
                Value<int> seeCost = const Value.absent(),
                Value<int> sellBelowPrice = const Value.absent(),
                Value<int> discountAboveLimit = const Value.absent(),
                Value<int> changeInvoice = const Value.absent(),
                Value<int> refund = const Value.absent(),
                Value<int> adjustQuantity = const Value.absent(),
                Value<int> useCashBox = const Value.absent(),
                Value<int> seeOthersSales = const Value.absent(),
                Value<int> seeDebts = const Value.absent(),
                Value<int> changeExchangeRate = const Value.absent(),
                Value<int> seePasscodes = const Value.absent(),
                Value<int> exportData = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmployeesCompanion(
                id: id,
                branch: branch,
                name: name,
                isOwner: isOwner,
                pinCheck: pinCheck,
                pinStopped: pinStopped,
                role: role,
                isSuspended: isSuspended,
                pinIsTemporary: pinIsTemporary,
                seeCost: seeCost,
                sellBelowPrice: sellBelowPrice,
                discountAboveLimit: discountAboveLimit,
                changeInvoice: changeInvoice,
                refund: refund,
                adjustQuantity: adjustQuantity,
                useCashBox: useCashBox,
                seeOthersSales: seeOthersSales,
                seeDebts: seeDebts,
                changeExchangeRate: changeExchangeRate,
                seePasscodes: seePasscodes,
                exportData: exportData,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId id,
                required RecordId branch,
                required String name,
                required int isOwner,
                required String pinCheck,
                Value<int> pinStopped = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> isSuspended = const Value.absent(),
                Value<int> pinIsTemporary = const Value.absent(),
                Value<int> seeCost = const Value.absent(),
                Value<int> sellBelowPrice = const Value.absent(),
                Value<int> discountAboveLimit = const Value.absent(),
                Value<int> changeInvoice = const Value.absent(),
                Value<int> refund = const Value.absent(),
                Value<int> adjustQuantity = const Value.absent(),
                Value<int> useCashBox = const Value.absent(),
                Value<int> seeOthersSales = const Value.absent(),
                Value<int> seeDebts = const Value.absent(),
                Value<int> changeExchangeRate = const Value.absent(),
                Value<int> seePasscodes = const Value.absent(),
                Value<int> exportData = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmployeesCompanion.insert(
                id: id,
                branch: branch,
                name: name,
                isOwner: isOwner,
                pinCheck: pinCheck,
                pinStopped: pinStopped,
                role: role,
                isSuspended: isSuspended,
                pinIsTemporary: pinIsTemporary,
                seeCost: seeCost,
                sellBelowPrice: sellBelowPrice,
                discountAboveLimit: discountAboveLimit,
                changeInvoice: changeInvoice,
                refund: refund,
                adjustQuantity: adjustQuantity,
                useCashBox: useCashBox,
                seeOthersSales: seeOthersSales,
                seeDebts: seeDebts,
                changeExchangeRate: changeExchangeRate,
                seePasscodes: seePasscodes,
                exportData: exportData,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Employees, EmployeeRow>(table),
                  BaseReferences<_$ShopDatabase, Employees, EmployeeRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $EmployeesProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      Employees,
      EmployeeRow,
      $EmployeesFilterComposer,
      $EmployeesOrderingComposer,
      $EmployeesAnnotationComposer,
      $EmployeesCreateCompanionBuilder,
      $EmployeesUpdateCompanionBuilder,
      (EmployeeRow, BaseReferences<_$ShopDatabase, Employees, EmployeeRow>),
      EmployeeRow,
      PrefetchHooks Function()
    >;
typedef $SettledChangesCreateCompanionBuilder =
    SettledChangesCompanion Function({
      required RecordId id,
      required RecordId branch,
      required RecordId device,
      required int operation,
      required int made,
      required int madeAt,
      required RecordId employee,
      required RecordId fieldChange,
      Value<int> rowid,
    });
typedef $SettledChangesUpdateCompanionBuilder =
    SettledChangesCompanion Function({
      Value<RecordId> id,
      Value<RecordId> branch,
      Value<RecordId> device,
      Value<int> operation,
      Value<int> made,
      Value<int> madeAt,
      Value<RecordId> employee,
      Value<RecordId> fieldChange,
      Value<int> rowid,
    });

class $SettledChangesFilterComposer
    extends Composer<_$ShopDatabase, SettledChanges> {
  $SettledChangesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get id =>
      $composableBuilder(
        column: $table.id,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get branch =>
      $composableBuilder(
        column: $table.branch,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get device =>
      $composableBuilder(
        column: $table.device,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get made => $composableBuilder(
    column: $table.made,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get employee =>
      $composableBuilder(
        column: $table.employee,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List>
  get fieldChange => $composableBuilder(
    column: $table.fieldChange,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $SettledChangesOrderingComposer
    extends Composer<_$ShopDatabase, SettledChanges> {
  $SettledChangesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get branch => $composableBuilder(
    column: $table.branch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get made => $composableBuilder(
    column: $table.made,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get employee => $composableBuilder(
    column: $table.employee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get fieldChange => $composableBuilder(
    column: $table.fieldChange,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SettledChangesAnnotationComposer
    extends Composer<_$ShopDatabase, SettledChanges> {
  $SettledChangesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get branch =>
      $composableBuilder(column: $table.branch, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<int> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<int> get made =>
      $composableBuilder(column: $table.made, builder: (column) => column);

  GeneratedColumn<int> get madeAt =>
      $composableBuilder(column: $table.madeAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get employee =>
      $composableBuilder(column: $table.employee, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get fieldChange =>
      $composableBuilder(
        column: $table.fieldChange,
        builder: (column) => column,
      );
}

class $SettledChangesTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          SettledChanges,
          SettledChangeRow,
          $SettledChangesFilterComposer,
          $SettledChangesOrderingComposer,
          $SettledChangesAnnotationComposer,
          $SettledChangesCreateCompanionBuilder,
          $SettledChangesUpdateCompanionBuilder,
          (
            SettledChangeRow,
            BaseReferences<_$ShopDatabase, SettledChanges, SettledChangeRow>,
          ),
          SettledChangeRow,
          PrefetchHooks Function()
        > {
  $SettledChangesTableManager(_$ShopDatabase db, SettledChanges table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SettledChangesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SettledChangesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SettledChangesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> id = const Value.absent(),
                Value<RecordId> branch = const Value.absent(),
                Value<RecordId> device = const Value.absent(),
                Value<int> operation = const Value.absent(),
                Value<int> made = const Value.absent(),
                Value<int> madeAt = const Value.absent(),
                Value<RecordId> employee = const Value.absent(),
                Value<RecordId> fieldChange = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettledChangesCompanion(
                id: id,
                branch: branch,
                device: device,
                operation: operation,
                made: made,
                madeAt: madeAt,
                employee: employee,
                fieldChange: fieldChange,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId id,
                required RecordId branch,
                required RecordId device,
                required int operation,
                required int made,
                required int madeAt,
                required RecordId employee,
                required RecordId fieldChange,
                Value<int> rowid = const Value.absent(),
              }) => SettledChangesCompanion.insert(
                id: id,
                branch: branch,
                device: device,
                operation: operation,
                made: made,
                madeAt: madeAt,
                employee: employee,
                fieldChange: fieldChange,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SettledChanges, SettledChangeRow>(table),
                  BaseReferences<
                    _$ShopDatabase,
                    SettledChanges,
                    SettledChangeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SettledChangesProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      SettledChanges,
      SettledChangeRow,
      $SettledChangesFilterComposer,
      $SettledChangesOrderingComposer,
      $SettledChangesAnnotationComposer,
      $SettledChangesCreateCompanionBuilder,
      $SettledChangesUpdateCompanionBuilder,
      (
        SettledChangeRow,
        BaseReferences<_$ShopDatabase, SettledChanges, SettledChangeRow>,
      ),
      SettledChangeRow,
      PrefetchHooks Function()
    >;
typedef $ExchangeRatesCreateCompanionBuilder = ExchangeRatesCompanion Function({
  required RecordId id,
  required RecordId branch,
  required RecordId device,
  required int operation,
  required int made,
  required int madeAt,
  required String kind,
  required String currency,
  required int millionths,
  required RecordId recordedBy,
  Value<int> rowid,
});
typedef $ExchangeRatesUpdateCompanionBuilder = ExchangeRatesCompanion Function({
  Value<RecordId> id,
  Value<RecordId> branch,
  Value<RecordId> device,
  Value<int> operation,
  Value<int> made,
  Value<int> madeAt,
  Value<String> kind,
  Value<String> currency,
  Value<int> millionths,
  Value<RecordId> recordedBy,
  Value<int> rowid,
});

class $ExchangeRatesFilterComposer
    extends Composer<_$ShopDatabase, ExchangeRates> {
  $ExchangeRatesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get id =>
      $composableBuilder(
        column: $table.id,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get branch =>
      $composableBuilder(
        column: $table.branch,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get device =>
      $composableBuilder(
        column: $table.device,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get made => $composableBuilder(
    column: $table.made,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get millionths => $composableBuilder(
    column: $table.millionths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List>
  get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $ExchangeRatesOrderingComposer
    extends Composer<_$ShopDatabase, ExchangeRates> {
  $ExchangeRatesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get branch => $composableBuilder(
    column: $table.branch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get made => $composableBuilder(
    column: $table.made,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get millionths => $composableBuilder(
    column: $table.millionths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ExchangeRatesAnnotationComposer
    extends Composer<_$ShopDatabase, ExchangeRates> {
  $ExchangeRatesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get branch =>
      $composableBuilder(column: $table.branch, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<int> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<int> get made =>
      $composableBuilder(column: $table.made, builder: (column) => column);

  GeneratedColumn<int> get madeAt =>
      $composableBuilder(column: $table.madeAt, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get millionths => $composableBuilder(
    column: $table.millionths,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get recordedBy =>
      $composableBuilder(
        column: $table.recordedBy,
        builder: (column) => column,
      );
}

class $ExchangeRatesTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          ExchangeRates,
          ExchangeRateRow,
          $ExchangeRatesFilterComposer,
          $ExchangeRatesOrderingComposer,
          $ExchangeRatesAnnotationComposer,
          $ExchangeRatesCreateCompanionBuilder,
          $ExchangeRatesUpdateCompanionBuilder,
          (
            ExchangeRateRow,
            BaseReferences<_$ShopDatabase, ExchangeRates, ExchangeRateRow>,
          ),
          ExchangeRateRow,
          PrefetchHooks Function()
        > {
  $ExchangeRatesTableManager(_$ShopDatabase db, ExchangeRates table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ExchangeRatesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ExchangeRatesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ExchangeRatesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> id = const Value.absent(),
                Value<RecordId> branch = const Value.absent(),
                Value<RecordId> device = const Value.absent(),
                Value<int> operation = const Value.absent(),
                Value<int> made = const Value.absent(),
                Value<int> madeAt = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> millionths = const Value.absent(),
                Value<RecordId> recordedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExchangeRatesCompanion(
                id: id,
                branch: branch,
                device: device,
                operation: operation,
                made: made,
                madeAt: madeAt,
                kind: kind,
                currency: currency,
                millionths: millionths,
                recordedBy: recordedBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId id,
                required RecordId branch,
                required RecordId device,
                required int operation,
                required int made,
                required int madeAt,
                required String kind,
                required String currency,
                required int millionths,
                required RecordId recordedBy,
                Value<int> rowid = const Value.absent(),
              }) => ExchangeRatesCompanion.insert(
                id: id,
                branch: branch,
                device: device,
                operation: operation,
                made: made,
                madeAt: madeAt,
                kind: kind,
                currency: currency,
                millionths: millionths,
                recordedBy: recordedBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ExchangeRates, ExchangeRateRow>(table),
                  BaseReferences<
                    _$ShopDatabase,
                    ExchangeRates,
                    ExchangeRateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ExchangeRatesProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      ExchangeRates,
      ExchangeRateRow,
      $ExchangeRatesFilterComposer,
      $ExchangeRatesOrderingComposer,
      $ExchangeRatesAnnotationComposer,
      $ExchangeRatesCreateCompanionBuilder,
      $ExchangeRatesUpdateCompanionBuilder,
      (
        ExchangeRateRow,
        BaseReferences<_$ShopDatabase, ExchangeRates, ExchangeRateRow>,
      ),
      ExchangeRateRow,
      PrefetchHooks Function()
    >;
typedef $TrialEntriesCreateCompanionBuilder = TrialEntriesCompanion Function({
  required RecordId id,
  required RecordId branch,
  required RecordId device,
  required int operation,
  required int made,
  required int madeAt,
  required String series,
  required int counter,
  required String description,
  required int amount,
  required String currency,
  required String businessDate,
  required RecordId issuedBy,
  Value<RecordId?> reverses,
  Value<int> rowid,
});
typedef $TrialEntriesUpdateCompanionBuilder = TrialEntriesCompanion Function({
  Value<RecordId> id,
  Value<RecordId> branch,
  Value<RecordId> device,
  Value<int> operation,
  Value<int> made,
  Value<int> madeAt,
  Value<String> series,
  Value<int> counter,
  Value<String> description,
  Value<int> amount,
  Value<String> currency,
  Value<String> businessDate,
  Value<RecordId> issuedBy,
  Value<RecordId?> reverses,
  Value<int> rowid,
});

class $TrialEntriesFilterComposer
    extends Composer<_$ShopDatabase, TrialEntries> {
  $TrialEntriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get id =>
      $composableBuilder(
        column: $table.id,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get branch =>
      $composableBuilder(
        column: $table.branch,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get device =>
      $composableBuilder(
        column: $table.device,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get made => $composableBuilder(
    column: $table.made,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get series => $composableBuilder(
    column: $table.series,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get counter => $composableBuilder(
    column: $table.counter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get issuedBy =>
      $composableBuilder(
        column: $table.issuedBy,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId?, RecordId, Uint8List> get reverses =>
      $composableBuilder(
        column: $table.reverses,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $TrialEntriesOrderingComposer
    extends Composer<_$ShopDatabase, TrialEntries> {
  $TrialEntriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get branch => $composableBuilder(
    column: $table.branch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get made => $composableBuilder(
    column: $table.made,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get series => $composableBuilder(
    column: $table.series,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get counter => $composableBuilder(
    column: $table.counter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get issuedBy => $composableBuilder(
    column: $table.issuedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get reverses => $composableBuilder(
    column: $table.reverses,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrialEntriesAnnotationComposer
    extends Composer<_$ShopDatabase, TrialEntries> {
  $TrialEntriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get branch =>
      $composableBuilder(column: $table.branch, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<int> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<int> get made =>
      $composableBuilder(column: $table.made, builder: (column) => column);

  GeneratedColumn<int> get madeAt =>
      $composableBuilder(column: $table.madeAt, builder: (column) => column);

  GeneratedColumn<String> get series =>
      $composableBuilder(column: $table.series, builder: (column) => column);

  GeneratedColumn<int> get counter =>
      $composableBuilder(column: $table.counter, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get issuedBy =>
      $composableBuilder(column: $table.issuedBy, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId?, Uint8List> get reverses =>
      $composableBuilder(column: $table.reverses, builder: (column) => column);
}

class $TrialEntriesTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          TrialEntries,
          TrialEntryRow,
          $TrialEntriesFilterComposer,
          $TrialEntriesOrderingComposer,
          $TrialEntriesAnnotationComposer,
          $TrialEntriesCreateCompanionBuilder,
          $TrialEntriesUpdateCompanionBuilder,
          (
            TrialEntryRow,
            BaseReferences<_$ShopDatabase, TrialEntries, TrialEntryRow>,
          ),
          TrialEntryRow,
          PrefetchHooks Function()
        > {
  $TrialEntriesTableManager(_$ShopDatabase db, TrialEntries table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrialEntriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrialEntriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TrialEntriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> id = const Value.absent(),
                Value<RecordId> branch = const Value.absent(),
                Value<RecordId> device = const Value.absent(),
                Value<int> operation = const Value.absent(),
                Value<int> made = const Value.absent(),
                Value<int> madeAt = const Value.absent(),
                Value<String> series = const Value.absent(),
                Value<int> counter = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> businessDate = const Value.absent(),
                Value<RecordId> issuedBy = const Value.absent(),
                Value<RecordId?> reverses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrialEntriesCompanion(
                id: id,
                branch: branch,
                device: device,
                operation: operation,
                made: made,
                madeAt: madeAt,
                series: series,
                counter: counter,
                description: description,
                amount: amount,
                currency: currency,
                businessDate: businessDate,
                issuedBy: issuedBy,
                reverses: reverses,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId id,
                required RecordId branch,
                required RecordId device,
                required int operation,
                required int made,
                required int madeAt,
                required String series,
                required int counter,
                required String description,
                required int amount,
                required String currency,
                required String businessDate,
                required RecordId issuedBy,
                Value<RecordId?> reverses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrialEntriesCompanion.insert(
                id: id,
                branch: branch,
                device: device,
                operation: operation,
                made: made,
                madeAt: madeAt,
                series: series,
                counter: counter,
                description: description,
                amount: amount,
                currency: currency,
                businessDate: businessDate,
                issuedBy: issuedBy,
                reverses: reverses,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrialEntries, TrialEntryRow>(table),
                  BaseReferences<_$ShopDatabase, TrialEntries, TrialEntryRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TrialEntriesProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      TrialEntries,
      TrialEntryRow,
      $TrialEntriesFilterComposer,
      $TrialEntriesOrderingComposer,
      $TrialEntriesAnnotationComposer,
      $TrialEntriesCreateCompanionBuilder,
      $TrialEntriesUpdateCompanionBuilder,
      (
        TrialEntryRow,
        BaseReferences<_$ShopDatabase, TrialEntries, TrialEntryRow>,
      ),
      TrialEntryRow,
      PrefetchHooks Function()
    >;
typedef $AuditLogCreateCompanionBuilder = AuditLogCompanion Function({
  required RecordId id,
  required RecordId branch,
  required RecordId device,
  required int operation,
  required int made,
  required int madeAt,
  Value<RecordId?> employee,
  required String event,
  Value<RecordId?> record,
  Value<String?> oldValue,
  Value<String?> newValue,
  Value<int> rowid,
});
typedef $AuditLogUpdateCompanionBuilder = AuditLogCompanion Function({
  Value<RecordId> id,
  Value<RecordId> branch,
  Value<RecordId> device,
  Value<int> operation,
  Value<int> made,
  Value<int> madeAt,
  Value<RecordId?> employee,
  Value<String> event,
  Value<RecordId?> record,
  Value<String?> oldValue,
  Value<String?> newValue,
  Value<int> rowid,
});

class $AuditLogFilterComposer extends Composer<_$ShopDatabase, AuditLog> {
  $AuditLogFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get id =>
      $composableBuilder(
        column: $table.id,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get branch =>
      $composableBuilder(
        column: $table.branch,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecordId, RecordId, Uint8List> get device =>
      $composableBuilder(
        column: $table.device,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get made => $composableBuilder(
    column: $table.made,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordId?, RecordId, Uint8List> get employee =>
      $composableBuilder(
        column: $table.employee,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordId?, RecordId, Uint8List> get record =>
      $composableBuilder(
        column: $table.record,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get oldValue => $composableBuilder(
    column: $table.oldValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $AuditLogOrderingComposer extends Composer<_$ShopDatabase, AuditLog> {
  $AuditLogOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get branch => $composableBuilder(
    column: $table.branch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get made => $composableBuilder(
    column: $table.made,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get employee => $composableBuilder(
    column: $table.employee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oldValue => $composableBuilder(
    column: $table.oldValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AuditLogAnnotationComposer extends Composer<_$ShopDatabase, AuditLog> {
  $AuditLogAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get branch =>
      $composableBuilder(column: $table.branch, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId, Uint8List> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<int> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<int> get made =>
      $composableBuilder(column: $table.made, builder: (column) => column);

  GeneratedColumn<int> get madeAt =>
      $composableBuilder(column: $table.madeAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId?, Uint8List> get employee =>
      $composableBuilder(column: $table.employee, builder: (column) => column);

  GeneratedColumn<String> get event =>
      $composableBuilder(column: $table.event, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordId?, Uint8List> get record =>
      $composableBuilder(column: $table.record, builder: (column) => column);

  GeneratedColumn<String> get oldValue =>
      $composableBuilder(column: $table.oldValue, builder: (column) => column);

  GeneratedColumn<String> get newValue =>
      $composableBuilder(column: $table.newValue, builder: (column) => column);
}

class $AuditLogTableManager
    extends
        RootTableManager<
          _$ShopDatabase,
          AuditLog,
          AuditRow,
          $AuditLogFilterComposer,
          $AuditLogOrderingComposer,
          $AuditLogAnnotationComposer,
          $AuditLogCreateCompanionBuilder,
          $AuditLogUpdateCompanionBuilder,
          (AuditRow, BaseReferences<_$ShopDatabase, AuditLog, AuditRow>),
          AuditRow,
          PrefetchHooks Function()
        > {
  $AuditLogTableManager(_$ShopDatabase db, AuditLog table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AuditLogFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AuditLogOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AuditLogAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<RecordId> id = const Value.absent(),
                Value<RecordId> branch = const Value.absent(),
                Value<RecordId> device = const Value.absent(),
                Value<int> operation = const Value.absent(),
                Value<int> made = const Value.absent(),
                Value<int> madeAt = const Value.absent(),
                Value<RecordId?> employee = const Value.absent(),
                Value<String> event = const Value.absent(),
                Value<RecordId?> record = const Value.absent(),
                Value<String?> oldValue = const Value.absent(),
                Value<String?> newValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditLogCompanion(
                id: id,
                branch: branch,
                device: device,
                operation: operation,
                made: made,
                madeAt: madeAt,
                employee: employee,
                event: event,
                record: record,
                oldValue: oldValue,
                newValue: newValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required RecordId id,
                required RecordId branch,
                required RecordId device,
                required int operation,
                required int made,
                required int madeAt,
                Value<RecordId?> employee = const Value.absent(),
                required String event,
                Value<RecordId?> record = const Value.absent(),
                Value<String?> oldValue = const Value.absent(),
                Value<String?> newValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditLogCompanion.insert(
                id: id,
                branch: branch,
                device: device,
                operation: operation,
                made: made,
                madeAt: madeAt,
                employee: employee,
                event: event,
                record: record,
                oldValue: oldValue,
                newValue: newValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AuditLog, AuditRow>(table),
                  BaseReferences<_$ShopDatabase, AuditLog, AuditRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AuditLogProcessedTableManager =
    ProcessedTableManager<
      _$ShopDatabase,
      AuditLog,
      AuditRow,
      $AuditLogFilterComposer,
      $AuditLogOrderingComposer,
      $AuditLogAnnotationComposer,
      $AuditLogCreateCompanionBuilder,
      $AuditLogUpdateCompanionBuilder,
      (AuditRow, BaseReferences<_$ShopDatabase, AuditLog, AuditRow>),
      AuditRow,
      PrefetchHooks Function()
    >;

class $ShopDatabaseManager {
  final _$ShopDatabase _db;
  $ShopDatabaseManager(this._db);
  $ThisDeviceTableManager get thisDevice =>
      $ThisDeviceTableManager(_db, _db.thisDevice);
  $PeersTableManager get peers => $PeersTableManager(_db, _db.peers);
  $SignInAttemptsTableManager get signInAttempts =>
      $SignInAttemptsTableManager(_db, _db.signInAttempts);
  $DraftsTableManager get drafts => $DraftsTableManager(_db, _db.drafts);
  $OperationsTableManager get operations =>
      $OperationsTableManager(_db, _db.operations);
  $ReceiptsTableManager get receipts =>
      $ReceiptsTableManager(_db, _db.receipts);
  $FieldChangesTableManager get fieldChanges =>
      $FieldChangesTableManager(_db, _db.fieldChanges);
  $ShopsTableManager get shops => $ShopsTableManager(_db, _db.shops);
  $BranchesTableManager get branches =>
      $BranchesTableManager(_db, _db.branches);
  $EmployeesTableManager get employees =>
      $EmployeesTableManager(_db, _db.employees);
  $SettledChangesTableManager get settledChanges =>
      $SettledChangesTableManager(_db, _db.settledChanges);
  $ExchangeRatesTableManager get exchangeRates =>
      $ExchangeRatesTableManager(_db, _db.exchangeRates);
  $TrialEntriesTableManager get trialEntries =>
      $TrialEntriesTableManager(_db, _db.trialEntries);
  $AuditLogTableManager get auditLog =>
      $AuditLogTableManager(_db, _db.auditLog);
}

class ListEntriesResult {
  final RecordId id;
  final String series;
  final int counter;
  final String description;
  final int amount;
  final String currency;
  final String businessDate;
  final int madeAt;
  final RecordId? reverses;
  final String? issuer;
  final bool isReversed;
  ListEntriesResult({
    required this.id,
    required this.series,
    required this.counter,
    required this.description,
    required this.amount,
    required this.currency,
    required this.businessDate,
    required this.madeAt,
    this.reverses,
    this.issuer,
    required this.isReversed,
  });
}

class ListRatesResult {
  final RecordId id;
  final String kind;
  final String currency;
  final int millionths;
  final int madeAt;
  final int? received;
  final String? recorder;
  ListRatesResult({
    required this.id,
    required this.kind,
    required this.currency,
    required this.millionths,
    required this.madeAt,
    this.received,
    this.recorder,
  });
}

class LatestRateResult {
  final RecordId id;
  final String kind;
  final String currency;
  final int millionths;
  final int madeAt;
  final int? received;
  final String? recorder;
  LatestRateResult({
    required this.id,
    required this.kind,
    required this.currency,
    required this.millionths,
    required this.madeAt,
    this.received,
    this.recorder,
  });
}

class StaffChangesResult {
  final RecordId id;
  final RecordId record;
  final String field;
  final String? value;
  final RecordId? replaces;
  final String madeBy;
  final bool isSettled;
  StaffChangesResult({
    required this.id,
    required this.record,
    required this.field,
    this.value,
    this.replaces,
    required this.madeBy,
    required this.isSettled,
  });
}
