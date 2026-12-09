// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $HistoryItemsTable extends HistoryItems
    with TableInfo<$HistoryItemsTable, HistoryItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _rawValueMeta = const VerificationMeta(
    'rawValue',
  );
  @override
  late final GeneratedColumn<String> rawValue = GeneratedColumn<String>(
    'raw_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatNameMeta = const VerificationMeta(
    'formatName',
  );
  @override
  late final GeneratedColumn<String> formatName = GeneratedColumn<String>(
    'format_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  @override
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'content_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    rawValue,
    formatName,
    contentType,
    title,
    subtitle,
    source,
    isFavorite,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoryItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('raw_value')) {
      context.handle(
        _rawValueMeta,
        rawValue.isAcceptableOrUnknown(data['raw_value']!, _rawValueMeta),
      );
    } else if (isInserting) {
      context.missing(_rawValueMeta);
    }
    if (data.containsKey('format_name')) {
      context.handle(
        _formatNameMeta,
        formatName.isAcceptableOrUnknown(data['format_name']!, _formatNameMeta),
      );
    } else if (isInserting) {
      context.missing(_formatNameMeta);
    }
    if (data.containsKey('content_type')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['content_type']!,
          _contentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentTypeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoryItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      rawValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_value'],
      )!,
      formatName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format_name'],
      )!,
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $HistoryItemsTable createAlias(String alias) {
    return $HistoryItemsTable(attachedDatabase, alias);
  }
}

class HistoryItem extends DataClass implements Insertable<HistoryItem> {
  final int id;
  final String rawValue;
  final String formatName;
  final String contentType;
  final String title;
  final String? subtitle;

  /// Either 'scanned' or 'created'.
  final String source;
  final bool isFavorite;
  final DateTime createdAt;
  const HistoryItem({
    required this.id,
    required this.rawValue,
    required this.formatName,
    required this.contentType,
    required this.title,
    this.subtitle,
    required this.source,
    required this.isFavorite,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['raw_value'] = Variable<String>(rawValue);
    map['format_name'] = Variable<String>(formatName);
    map['content_type'] = Variable<String>(contentType);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || subtitle != null) {
      map['subtitle'] = Variable<String>(subtitle);
    }
    map['source'] = Variable<String>(source);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HistoryItemsCompanion toCompanion(bool nullToAbsent) {
    return HistoryItemsCompanion(
      id: Value(id),
      rawValue: Value(rawValue),
      formatName: Value(formatName),
      contentType: Value(contentType),
      title: Value(title),
      subtitle: subtitle == null && nullToAbsent
          ? const Value.absent()
          : Value(subtitle),
      source: Value(source),
      isFavorite: Value(isFavorite),
      createdAt: Value(createdAt),
    );
  }

  factory HistoryItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryItem(
      id: serializer.fromJson<int>(json['id']),
      rawValue: serializer.fromJson<String>(json['rawValue']),
      formatName: serializer.fromJson<String>(json['formatName']),
      contentType: serializer.fromJson<String>(json['contentType']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String?>(json['subtitle']),
      source: serializer.fromJson<String>(json['source']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'rawValue': serializer.toJson<String>(rawValue),
      'formatName': serializer.toJson<String>(formatName),
      'contentType': serializer.toJson<String>(contentType),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String?>(subtitle),
      'source': serializer.toJson<String>(source),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HistoryItem copyWith({
    int? id,
    String? rawValue,
    String? formatName,
    String? contentType,
    String? title,
    Value<String?> subtitle = const Value.absent(),
    String? source,
    bool? isFavorite,
    DateTime? createdAt,
  }) => HistoryItem(
    id: id ?? this.id,
    rawValue: rawValue ?? this.rawValue,
    formatName: formatName ?? this.formatName,
    contentType: contentType ?? this.contentType,
    title: title ?? this.title,
    subtitle: subtitle.present ? subtitle.value : this.subtitle,
    source: source ?? this.source,
    isFavorite: isFavorite ?? this.isFavorite,
    createdAt: createdAt ?? this.createdAt,
  );
  HistoryItem copyWithCompanion(HistoryItemsCompanion data) {
    return HistoryItem(
      id: data.id.present ? data.id.value : this.id,
      rawValue: data.rawValue.present ? data.rawValue.value : this.rawValue,
      formatName: data.formatName.present
          ? data.formatName.value
          : this.formatName,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      source: data.source.present ? data.source.value : this.source,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryItem(')
          ..write('id: $id, ')
          ..write('rawValue: $rawValue, ')
          ..write('formatName: $formatName, ')
          ..write('contentType: $contentType, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('source: $source, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    rawValue,
    formatName,
    contentType,
    title,
    subtitle,
    source,
    isFavorite,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryItem &&
          other.id == this.id &&
          other.rawValue == this.rawValue &&
          other.formatName == this.formatName &&
          other.contentType == this.contentType &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.source == this.source &&
          other.isFavorite == this.isFavorite &&
          other.createdAt == this.createdAt);
}

class HistoryItemsCompanion extends UpdateCompanion<HistoryItem> {
  final Value<int> id;
  final Value<String> rawValue;
  final Value<String> formatName;
  final Value<String> contentType;
  final Value<String> title;
  final Value<String?> subtitle;
  final Value<String> source;
  final Value<bool> isFavorite;
  final Value<DateTime> createdAt;
  const HistoryItemsCompanion({
    this.id = const Value.absent(),
    this.rawValue = const Value.absent(),
    this.formatName = const Value.absent(),
    this.contentType = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.source = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  HistoryItemsCompanion.insert({
    this.id = const Value.absent(),
    required String rawValue,
    required String formatName,
    required String contentType,
    required String title,
    this.subtitle = const Value.absent(),
    required String source,
    this.isFavorite = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : rawValue = Value(rawValue),
       formatName = Value(formatName),
       contentType = Value(contentType),
       title = Value(title),
       source = Value(source);
  static Insertable<HistoryItem> custom({
    Expression<int>? id,
    Expression<String>? rawValue,
    Expression<String>? formatName,
    Expression<String>? contentType,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? source,
    Expression<bool>? isFavorite,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rawValue != null) 'raw_value': rawValue,
      if (formatName != null) 'format_name': formatName,
      if (contentType != null) 'content_type': contentType,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (source != null) 'source': source,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  HistoryItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? rawValue,
    Value<String>? formatName,
    Value<String>? contentType,
    Value<String>? title,
    Value<String?>? subtitle,
    Value<String>? source,
    Value<bool>? isFavorite,
    Value<DateTime>? createdAt,
  }) {
    return HistoryItemsCompanion(
      id: id ?? this.id,
      rawValue: rawValue ?? this.rawValue,
      formatName: formatName ?? this.formatName,
      contentType: contentType ?? this.contentType,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      source: source ?? this.source,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (rawValue.present) {
      map['raw_value'] = Variable<String>(rawValue.value);
    }
    if (formatName.present) {
      map['format_name'] = Variable<String>(formatName.value);
    }
    if (contentType.present) {
      map['content_type'] = Variable<String>(contentType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryItemsCompanion(')
          ..write('id: $id, ')
          ..write('rawValue: $rawValue, ')
          ..write('formatName: $formatName, ')
          ..write('contentType: $contentType, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('source: $source, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _vibrateOnScanMeta = const VerificationMeta(
    'vibrateOnScan',
  );
  @override
  late final GeneratedColumn<bool> vibrateOnScan = GeneratedColumn<bool>(
    'vibrate_on_scan',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vibrate_on_scan" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _beepOnScanMeta = const VerificationMeta(
    'beepOnScan',
  );
  @override
  late final GeneratedColumn<bool> beepOnScan = GeneratedColumn<bool>(
    'beep_on_scan',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("beep_on_scan" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _autoCopyMeta = const VerificationMeta(
    'autoCopy',
  );
  @override
  late final GeneratedColumn<bool> autoCopy = GeneratedColumn<bool>(
    'auto_copy',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_copy" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _autoOpenLinksMeta = const VerificationMeta(
    'autoOpenLinks',
  );
  @override
  late final GeneratedColumn<bool> autoOpenLinks = GeneratedColumn<bool>(
    'auto_open_links',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_open_links" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _saveHistoryMeta = const VerificationMeta(
    'saveHistory',
  );
  @override
  late final GeneratedColumn<bool> saveHistory = GeneratedColumn<bool>(
    'save_history',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("save_history" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vibrateOnScan,
    beepOnScan,
    autoCopy,
    autoOpenLinks,
    saveHistory,
    themeMode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vibrate_on_scan')) {
      context.handle(
        _vibrateOnScanMeta,
        vibrateOnScan.isAcceptableOrUnknown(
          data['vibrate_on_scan']!,
          _vibrateOnScanMeta,
        ),
      );
    }
    if (data.containsKey('beep_on_scan')) {
      context.handle(
        _beepOnScanMeta,
        beepOnScan.isAcceptableOrUnknown(
          data['beep_on_scan']!,
          _beepOnScanMeta,
        ),
      );
    }
    if (data.containsKey('auto_copy')) {
      context.handle(
        _autoCopyMeta,
        autoCopy.isAcceptableOrUnknown(data['auto_copy']!, _autoCopyMeta),
      );
    }
    if (data.containsKey('auto_open_links')) {
      context.handle(
        _autoOpenLinksMeta,
        autoOpenLinks.isAcceptableOrUnknown(
          data['auto_open_links']!,
          _autoOpenLinksMeta,
        ),
      );
    }
    if (data.containsKey('save_history')) {
      context.handle(
        _saveHistoryMeta,
        saveHistory.isAcceptableOrUnknown(
          data['save_history']!,
          _saveHistoryMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vibrateOnScan: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vibrate_on_scan'],
      )!,
      beepOnScan: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}beep_on_scan'],
      )!,
      autoCopy: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_copy'],
      )!,
      autoOpenLinks: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_open_links'],
      )!,
      saveHistory: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}save_history'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsTableData extends DataClass
    implements Insertable<AppSettingsTableData> {
  final int id;
  final bool vibrateOnScan;
  final bool beepOnScan;
  final bool autoCopy;
  final bool autoOpenLinks;
  final bool saveHistory;

  /// 'system', 'light', or 'dark'.
  final String themeMode;
  const AppSettingsTableData({
    required this.id,
    required this.vibrateOnScan,
    required this.beepOnScan,
    required this.autoCopy,
    required this.autoOpenLinks,
    required this.saveHistory,
    required this.themeMode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vibrate_on_scan'] = Variable<bool>(vibrateOnScan);
    map['beep_on_scan'] = Variable<bool>(beepOnScan);
    map['auto_copy'] = Variable<bool>(autoCopy);
    map['auto_open_links'] = Variable<bool>(autoOpenLinks);
    map['save_history'] = Variable<bool>(saveHistory);
    map['theme_mode'] = Variable<String>(themeMode);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(id),
      vibrateOnScan: Value(vibrateOnScan),
      beepOnScan: Value(beepOnScan),
      autoCopy: Value(autoCopy),
      autoOpenLinks: Value(autoOpenLinks),
      saveHistory: Value(saveHistory),
      themeMode: Value(themeMode),
    );
  }

  factory AppSettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsTableData(
      id: serializer.fromJson<int>(json['id']),
      vibrateOnScan: serializer.fromJson<bool>(json['vibrateOnScan']),
      beepOnScan: serializer.fromJson<bool>(json['beepOnScan']),
      autoCopy: serializer.fromJson<bool>(json['autoCopy']),
      autoOpenLinks: serializer.fromJson<bool>(json['autoOpenLinks']),
      saveHistory: serializer.fromJson<bool>(json['saveHistory']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vibrateOnScan': serializer.toJson<bool>(vibrateOnScan),
      'beepOnScan': serializer.toJson<bool>(beepOnScan),
      'autoCopy': serializer.toJson<bool>(autoCopy),
      'autoOpenLinks': serializer.toJson<bool>(autoOpenLinks),
      'saveHistory': serializer.toJson<bool>(saveHistory),
      'themeMode': serializer.toJson<String>(themeMode),
    };
  }

  AppSettingsTableData copyWith({
    int? id,
    bool? vibrateOnScan,
    bool? beepOnScan,
    bool? autoCopy,
    bool? autoOpenLinks,
    bool? saveHistory,
    String? themeMode,
  }) => AppSettingsTableData(
    id: id ?? this.id,
    vibrateOnScan: vibrateOnScan ?? this.vibrateOnScan,
    beepOnScan: beepOnScan ?? this.beepOnScan,
    autoCopy: autoCopy ?? this.autoCopy,
    autoOpenLinks: autoOpenLinks ?? this.autoOpenLinks,
    saveHistory: saveHistory ?? this.saveHistory,
    themeMode: themeMode ?? this.themeMode,
  );
  AppSettingsTableData copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsTableData(
      id: data.id.present ? data.id.value : this.id,
      vibrateOnScan: data.vibrateOnScan.present
          ? data.vibrateOnScan.value
          : this.vibrateOnScan,
      beepOnScan: data.beepOnScan.present
          ? data.beepOnScan.value
          : this.beepOnScan,
      autoCopy: data.autoCopy.present ? data.autoCopy.value : this.autoCopy,
      autoOpenLinks: data.autoOpenLinks.present
          ? data.autoOpenLinks.value
          : this.autoOpenLinks,
      saveHistory: data.saveHistory.present
          ? data.saveHistory.value
          : this.saveHistory,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableData(')
          ..write('id: $id, ')
          ..write('vibrateOnScan: $vibrateOnScan, ')
          ..write('beepOnScan: $beepOnScan, ')
          ..write('autoCopy: $autoCopy, ')
          ..write('autoOpenLinks: $autoOpenLinks, ')
          ..write('saveHistory: $saveHistory, ')
          ..write('themeMode: $themeMode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vibrateOnScan,
    beepOnScan,
    autoCopy,
    autoOpenLinks,
    saveHistory,
    themeMode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsTableData &&
          other.id == this.id &&
          other.vibrateOnScan == this.vibrateOnScan &&
          other.beepOnScan == this.beepOnScan &&
          other.autoCopy == this.autoCopy &&
          other.autoOpenLinks == this.autoOpenLinks &&
          other.saveHistory == this.saveHistory &&
          other.themeMode == this.themeMode);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsTableData> {
  final Value<int> id;
  final Value<bool> vibrateOnScan;
  final Value<bool> beepOnScan;
  final Value<bool> autoCopy;
  final Value<bool> autoOpenLinks;
  final Value<bool> saveHistory;
  final Value<String> themeMode;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.vibrateOnScan = const Value.absent(),
    this.beepOnScan = const Value.absent(),
    this.autoCopy = const Value.absent(),
    this.autoOpenLinks = const Value.absent(),
    this.saveHistory = const Value.absent(),
    this.themeMode = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.vibrateOnScan = const Value.absent(),
    this.beepOnScan = const Value.absent(),
    this.autoCopy = const Value.absent(),
    this.autoOpenLinks = const Value.absent(),
    this.saveHistory = const Value.absent(),
    this.themeMode = const Value.absent(),
  });
  static Insertable<AppSettingsTableData> custom({
    Expression<int>? id,
    Expression<bool>? vibrateOnScan,
    Expression<bool>? beepOnScan,
    Expression<bool>? autoCopy,
    Expression<bool>? autoOpenLinks,
    Expression<bool>? saveHistory,
    Expression<String>? themeMode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vibrateOnScan != null) 'vibrate_on_scan': vibrateOnScan,
      if (beepOnScan != null) 'beep_on_scan': beepOnScan,
      if (autoCopy != null) 'auto_copy': autoCopy,
      if (autoOpenLinks != null) 'auto_open_links': autoOpenLinks,
      if (saveHistory != null) 'save_history': saveHistory,
      if (themeMode != null) 'theme_mode': themeMode,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<bool>? vibrateOnScan,
    Value<bool>? beepOnScan,
    Value<bool>? autoCopy,
    Value<bool>? autoOpenLinks,
    Value<bool>? saveHistory,
    Value<String>? themeMode,
  }) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      vibrateOnScan: vibrateOnScan ?? this.vibrateOnScan,
      beepOnScan: beepOnScan ?? this.beepOnScan,
      autoCopy: autoCopy ?? this.autoCopy,
      autoOpenLinks: autoOpenLinks ?? this.autoOpenLinks,
      saveHistory: saveHistory ?? this.saveHistory,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vibrateOnScan.present) {
      map['vibrate_on_scan'] = Variable<bool>(vibrateOnScan.value);
    }
    if (beepOnScan.present) {
      map['beep_on_scan'] = Variable<bool>(beepOnScan.value);
    }
    if (autoCopy.present) {
      map['auto_copy'] = Variable<bool>(autoCopy.value);
    }
    if (autoOpenLinks.present) {
      map['auto_open_links'] = Variable<bool>(autoOpenLinks.value);
    }
    if (saveHistory.present) {
      map['save_history'] = Variable<bool>(saveHistory.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('vibrateOnScan: $vibrateOnScan, ')
          ..write('beepOnScan: $beepOnScan, ')
          ..write('autoCopy: $autoCopy, ')
          ..write('autoOpenLinks: $autoOpenLinks, ')
          ..write('saveHistory: $saveHistory, ')
          ..write('themeMode: $themeMode')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HistoryItemsTable historyItems = $HistoryItemsTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    historyItems,
    appSettingsTable,
  ];
}

typedef $$HistoryItemsTableCreateCompanionBuilder =
    HistoryItemsCompanion Function({
      Value<int> id,
      required String rawValue,
      required String formatName,
      required String contentType,
      required String title,
      Value<String?> subtitle,
      required String source,
      Value<bool> isFavorite,
      Value<DateTime> createdAt,
    });
typedef $$HistoryItemsTableUpdateCompanionBuilder =
    HistoryItemsCompanion Function({
      Value<int> id,
      Value<String> rawValue,
      Value<String> formatName,
      Value<String> contentType,
      Value<String> title,
      Value<String?> subtitle,
      Value<String> source,
      Value<bool> isFavorite,
      Value<DateTime> createdAt,
    });

class $$HistoryItemsTableFilterComposer
    extends Composer<_$AppDatabase, $HistoryItemsTable> {
  $$HistoryItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawValue => $composableBuilder(
    column: $table.rawValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formatName => $composableBuilder(
    column: $table.formatName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HistoryItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoryItemsTable> {
  $$HistoryItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawValue => $composableBuilder(
    column: $table.rawValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formatName => $composableBuilder(
    column: $table.formatName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoryItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoryItemsTable> {
  $$HistoryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rawValue =>
      $composableBuilder(column: $table.rawValue, builder: (column) => column);

  GeneratedColumn<String> get formatName => $composableBuilder(
    column: $table.formatName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HistoryItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoryItemsTable,
          HistoryItem,
          $$HistoryItemsTableFilterComposer,
          $$HistoryItemsTableOrderingComposer,
          $$HistoryItemsTableAnnotationComposer,
          $$HistoryItemsTableCreateCompanionBuilder,
          $$HistoryItemsTableUpdateCompanionBuilder,
          (
            HistoryItem,
            BaseReferences<_$AppDatabase, $HistoryItemsTable, HistoryItem>,
          ),
          HistoryItem,
          PrefetchHooks Function()
        > {
  $$HistoryItemsTableTableManager(_$AppDatabase db, $HistoryItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoryItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> rawValue = const Value.absent(),
                Value<String> formatName = const Value.absent(),
                Value<String> contentType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> subtitle = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => HistoryItemsCompanion(
                id: id,
                rawValue: rawValue,
                formatName: formatName,
                contentType: contentType,
                title: title,
                subtitle: subtitle,
                source: source,
                isFavorite: isFavorite,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String rawValue,
                required String formatName,
                required String contentType,
                required String title,
                Value<String?> subtitle = const Value.absent(),
                required String source,
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => HistoryItemsCompanion.insert(
                id: id,
                rawValue: rawValue,
                formatName: formatName,
                contentType: contentType,
                title: title,
                subtitle: subtitle,
                source: source,
                isFavorite: isFavorite,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistoryItemsTable, HistoryItem>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HistoryItemsTable,
                    HistoryItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoryItemsTable,
      HistoryItem,
      $$HistoryItemsTableFilterComposer,
      $$HistoryItemsTableOrderingComposer,
      $$HistoryItemsTableAnnotationComposer,
      $$HistoryItemsTableCreateCompanionBuilder,
      $$HistoryItemsTableUpdateCompanionBuilder,
      (
        HistoryItem,
        BaseReferences<_$AppDatabase, $HistoryItemsTable, HistoryItem>,
      ),
      HistoryItem,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<bool> vibrateOnScan,
      Value<bool> beepOnScan,
      Value<bool> autoCopy,
      Value<bool> autoOpenLinks,
      Value<bool> saveHistory,
      Value<String> themeMode,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<bool> vibrateOnScan,
      Value<bool> beepOnScan,
      Value<bool> autoCopy,
      Value<bool> autoOpenLinks,
      Value<bool> saveHistory,
      Value<String> themeMode,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vibrateOnScan => $composableBuilder(
    column: $table.vibrateOnScan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get beepOnScan => $composableBuilder(
    column: $table.beepOnScan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoCopy => $composableBuilder(
    column: $table.autoCopy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoOpenLinks => $composableBuilder(
    column: $table.autoOpenLinks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get saveHistory => $composableBuilder(
    column: $table.saveHistory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vibrateOnScan => $composableBuilder(
    column: $table.vibrateOnScan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get beepOnScan => $composableBuilder(
    column: $table.beepOnScan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoCopy => $composableBuilder(
    column: $table.autoCopy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoOpenLinks => $composableBuilder(
    column: $table.autoOpenLinks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get saveHistory => $composableBuilder(
    column: $table.saveHistory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get vibrateOnScan => $composableBuilder(
    column: $table.vibrateOnScan,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get beepOnScan => $composableBuilder(
    column: $table.beepOnScan,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoCopy =>
      $composableBuilder(column: $table.autoCopy, builder: (column) => column);

  GeneratedColumn<bool> get autoOpenLinks => $composableBuilder(
    column: $table.autoOpenLinks,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get saveHistory => $composableBuilder(
    column: $table.saveHistory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingsTableData
            >,
          ),
          AppSettingsTableData,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> vibrateOnScan = const Value.absent(),
                Value<bool> beepOnScan = const Value.absent(),
                Value<bool> autoCopy = const Value.absent(),
                Value<bool> autoOpenLinks = const Value.absent(),
                Value<bool> saveHistory = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
              }) => AppSettingsTableCompanion(
                id: id,
                vibrateOnScan: vibrateOnScan,
                beepOnScan: beepOnScan,
                autoCopy: autoCopy,
                autoOpenLinks: autoOpenLinks,
                saveHistory: saveHistory,
                themeMode: themeMode,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> vibrateOnScan = const Value.absent(),
                Value<bool> beepOnScan = const Value.absent(),
                Value<bool> autoCopy = const Value.absent(),
                Value<bool> autoOpenLinks = const Value.absent(),
                Value<bool> saveHistory = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                id: id,
                vibrateOnScan: vibrateOnScan,
                beepOnScan: beepOnScan,
                autoCopy: autoCopy,
                autoOpenLinks: autoOpenLinks,
                saveHistory: saveHistory,
                themeMode: themeMode,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingsTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTableTable,
                    AppSettingsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingsTableData,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingsTableData,
        BaseReferences<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData
        >,
      ),
      AppSettingsTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HistoryItemsTableTableManager get historyItems =>
      $$HistoryItemsTableTableManager(_db, _db.historyItems);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
}
