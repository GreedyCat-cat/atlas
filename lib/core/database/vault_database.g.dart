// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_database.dart';

// ignore_for_file: type=lint
class $VaultMetaTable extends VaultMeta
    with TableInfo<$VaultMetaTable, VaultMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaultMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _kdfSaltMeta = const VerificationMeta(
    'kdfSalt',
  );
  @override
  late final GeneratedColumn<String> kdfSalt = GeneratedColumn<String>(
    'kdf_salt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _biometricEnabledMeta = const VerificationMeta(
    'biometricEnabled',
  );
  @override
  late final GeneratedColumn<int> biometricEnabled = GeneratedColumn<int>(
    'biometric_enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _autoLockSecondsMeta = const VerificationMeta(
    'autoLockSeconds',
  );
  @override
  late final GeneratedColumn<int> autoLockSeconds = GeneratedColumn<int>(
    'auto_lock_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _clipboardClearSecondsMeta =
      const VerificationMeta('clipboardClearSeconds');
  @override
  late final GeneratedColumn<int> clipboardClearSeconds = GeneratedColumn<int>(
    'clipboard_clear_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _autoBackupUriMeta = const VerificationMeta(
    'autoBackupUri',
  );
  @override
  late final GeneratedColumn<String> autoBackupUri = GeneratedColumn<String>(
    'auto_backup_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCdnManifestEtagMeta =
      const VerificationMeta('lastCdnManifestEtag');
  @override
  late final GeneratedColumn<String> lastCdnManifestEtag =
      GeneratedColumn<String>(
        'last_cdn_manifest_etag',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastCdnVersionNotifiedMeta =
      const VerificationMeta('lastCdnVersionNotified');
  @override
  late final GeneratedColumn<String> lastCdnVersionNotified =
      GeneratedColumn<String>(
        'last_cdn_version_notified',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    schemaVersion,
    kdfSalt,
    biometricEnabled,
    autoLockSeconds,
    clipboardClearSeconds,
    autoBackupUri,
    lastCdnManifestEtag,
    lastCdnVersionNotified,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vault_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<VaultMetaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('kdf_salt')) {
      context.handle(
        _kdfSaltMeta,
        kdfSalt.isAcceptableOrUnknown(data['kdf_salt']!, _kdfSaltMeta),
      );
    } else if (isInserting) {
      context.missing(_kdfSaltMeta);
    }
    if (data.containsKey('biometric_enabled')) {
      context.handle(
        _biometricEnabledMeta,
        biometricEnabled.isAcceptableOrUnknown(
          data['biometric_enabled']!,
          _biometricEnabledMeta,
        ),
      );
    }
    if (data.containsKey('auto_lock_seconds')) {
      context.handle(
        _autoLockSecondsMeta,
        autoLockSeconds.isAcceptableOrUnknown(
          data['auto_lock_seconds']!,
          _autoLockSecondsMeta,
        ),
      );
    }
    if (data.containsKey('clipboard_clear_seconds')) {
      context.handle(
        _clipboardClearSecondsMeta,
        clipboardClearSeconds.isAcceptableOrUnknown(
          data['clipboard_clear_seconds']!,
          _clipboardClearSecondsMeta,
        ),
      );
    }
    if (data.containsKey('auto_backup_uri')) {
      context.handle(
        _autoBackupUriMeta,
        autoBackupUri.isAcceptableOrUnknown(
          data['auto_backup_uri']!,
          _autoBackupUriMeta,
        ),
      );
    }
    if (data.containsKey('last_cdn_manifest_etag')) {
      context.handle(
        _lastCdnManifestEtagMeta,
        lastCdnManifestEtag.isAcceptableOrUnknown(
          data['last_cdn_manifest_etag']!,
          _lastCdnManifestEtagMeta,
        ),
      );
    }
    if (data.containsKey('last_cdn_version_notified')) {
      context.handle(
        _lastCdnVersionNotifiedMeta,
        lastCdnVersionNotified.isAcceptableOrUnknown(
          data['last_cdn_version_notified']!,
          _lastCdnVersionNotifiedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VaultMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VaultMetaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      kdfSalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kdf_salt'],
      )!,
      biometricEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}biometric_enabled'],
      )!,
      autoLockSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_lock_seconds'],
      )!,
      clipboardClearSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clipboard_clear_seconds'],
      )!,
      autoBackupUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auto_backup_uri'],
      ),
      lastCdnManifestEtag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_cdn_manifest_etag'],
      ),
      lastCdnVersionNotified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_cdn_version_notified'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $VaultMetaTable createAlias(String alias) {
    return $VaultMetaTable(attachedDatabase, alias);
  }
}

class VaultMetaRow extends DataClass implements Insertable<VaultMetaRow> {
  final int id;
  final int schemaVersion;

  /// Base64 编码的 16 字节 Argon2id 盐（与库外密钥信封一致，便于诊断）。
  final String kdfSalt;
  final int biometricEnabled;
  final int autoLockSeconds;
  final int clipboardClearSeconds;
  final String? autoBackupUri;
  final String? lastCdnManifestEtag;
  final String? lastCdnVersionNotified;
  final int createdAt;
  final int updatedAt;
  const VaultMetaRow({
    required this.id,
    required this.schemaVersion,
    required this.kdfSalt,
    required this.biometricEnabled,
    required this.autoLockSeconds,
    required this.clipboardClearSeconds,
    this.autoBackupUri,
    this.lastCdnManifestEtag,
    this.lastCdnVersionNotified,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['kdf_salt'] = Variable<String>(kdfSalt);
    map['biometric_enabled'] = Variable<int>(biometricEnabled);
    map['auto_lock_seconds'] = Variable<int>(autoLockSeconds);
    map['clipboard_clear_seconds'] = Variable<int>(clipboardClearSeconds);
    if (!nullToAbsent || autoBackupUri != null) {
      map['auto_backup_uri'] = Variable<String>(autoBackupUri);
    }
    if (!nullToAbsent || lastCdnManifestEtag != null) {
      map['last_cdn_manifest_etag'] = Variable<String>(lastCdnManifestEtag);
    }
    if (!nullToAbsent || lastCdnVersionNotified != null) {
      map['last_cdn_version_notified'] = Variable<String>(
        lastCdnVersionNotified,
      );
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  VaultMetaCompanion toCompanion(bool nullToAbsent) {
    return VaultMetaCompanion(
      id: Value(id),
      schemaVersion: Value(schemaVersion),
      kdfSalt: Value(kdfSalt),
      biometricEnabled: Value(biometricEnabled),
      autoLockSeconds: Value(autoLockSeconds),
      clipboardClearSeconds: Value(clipboardClearSeconds),
      autoBackupUri: autoBackupUri == null && nullToAbsent
          ? const Value.absent()
          : Value(autoBackupUri),
      lastCdnManifestEtag: lastCdnManifestEtag == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCdnManifestEtag),
      lastCdnVersionNotified: lastCdnVersionNotified == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCdnVersionNotified),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory VaultMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VaultMetaRow(
      id: serializer.fromJson<int>(json['id']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      kdfSalt: serializer.fromJson<String>(json['kdfSalt']),
      biometricEnabled: serializer.fromJson<int>(json['biometricEnabled']),
      autoLockSeconds: serializer.fromJson<int>(json['autoLockSeconds']),
      clipboardClearSeconds: serializer.fromJson<int>(
        json['clipboardClearSeconds'],
      ),
      autoBackupUri: serializer.fromJson<String?>(json['autoBackupUri']),
      lastCdnManifestEtag: serializer.fromJson<String?>(
        json['lastCdnManifestEtag'],
      ),
      lastCdnVersionNotified: serializer.fromJson<String?>(
        json['lastCdnVersionNotified'],
      ),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'kdfSalt': serializer.toJson<String>(kdfSalt),
      'biometricEnabled': serializer.toJson<int>(biometricEnabled),
      'autoLockSeconds': serializer.toJson<int>(autoLockSeconds),
      'clipboardClearSeconds': serializer.toJson<int>(clipboardClearSeconds),
      'autoBackupUri': serializer.toJson<String?>(autoBackupUri),
      'lastCdnManifestEtag': serializer.toJson<String?>(lastCdnManifestEtag),
      'lastCdnVersionNotified': serializer.toJson<String?>(
        lastCdnVersionNotified,
      ),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  VaultMetaRow copyWith({
    int? id,
    int? schemaVersion,
    String? kdfSalt,
    int? biometricEnabled,
    int? autoLockSeconds,
    int? clipboardClearSeconds,
    Value<String?> autoBackupUri = const Value.absent(),
    Value<String?> lastCdnManifestEtag = const Value.absent(),
    Value<String?> lastCdnVersionNotified = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => VaultMetaRow(
    id: id ?? this.id,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    kdfSalt: kdfSalt ?? this.kdfSalt,
    biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
    clipboardClearSeconds: clipboardClearSeconds ?? this.clipboardClearSeconds,
    autoBackupUri: autoBackupUri.present
        ? autoBackupUri.value
        : this.autoBackupUri,
    lastCdnManifestEtag: lastCdnManifestEtag.present
        ? lastCdnManifestEtag.value
        : this.lastCdnManifestEtag,
    lastCdnVersionNotified: lastCdnVersionNotified.present
        ? lastCdnVersionNotified.value
        : this.lastCdnVersionNotified,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  VaultMetaRow copyWithCompanion(VaultMetaCompanion data) {
    return VaultMetaRow(
      id: data.id.present ? data.id.value : this.id,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      kdfSalt: data.kdfSalt.present ? data.kdfSalt.value : this.kdfSalt,
      biometricEnabled: data.biometricEnabled.present
          ? data.biometricEnabled.value
          : this.biometricEnabled,
      autoLockSeconds: data.autoLockSeconds.present
          ? data.autoLockSeconds.value
          : this.autoLockSeconds,
      clipboardClearSeconds: data.clipboardClearSeconds.present
          ? data.clipboardClearSeconds.value
          : this.clipboardClearSeconds,
      autoBackupUri: data.autoBackupUri.present
          ? data.autoBackupUri.value
          : this.autoBackupUri,
      lastCdnManifestEtag: data.lastCdnManifestEtag.present
          ? data.lastCdnManifestEtag.value
          : this.lastCdnManifestEtag,
      lastCdnVersionNotified: data.lastCdnVersionNotified.present
          ? data.lastCdnVersionNotified.value
          : this.lastCdnVersionNotified,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VaultMetaRow(')
          ..write('id: $id, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('kdfSalt: $kdfSalt, ')
          ..write('biometricEnabled: $biometricEnabled, ')
          ..write('autoLockSeconds: $autoLockSeconds, ')
          ..write('clipboardClearSeconds: $clipboardClearSeconds, ')
          ..write('autoBackupUri: $autoBackupUri, ')
          ..write('lastCdnManifestEtag: $lastCdnManifestEtag, ')
          ..write('lastCdnVersionNotified: $lastCdnVersionNotified, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    schemaVersion,
    kdfSalt,
    biometricEnabled,
    autoLockSeconds,
    clipboardClearSeconds,
    autoBackupUri,
    lastCdnManifestEtag,
    lastCdnVersionNotified,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VaultMetaRow &&
          other.id == this.id &&
          other.schemaVersion == this.schemaVersion &&
          other.kdfSalt == this.kdfSalt &&
          other.biometricEnabled == this.biometricEnabled &&
          other.autoLockSeconds == this.autoLockSeconds &&
          other.clipboardClearSeconds == this.clipboardClearSeconds &&
          other.autoBackupUri == this.autoBackupUri &&
          other.lastCdnManifestEtag == this.lastCdnManifestEtag &&
          other.lastCdnVersionNotified == this.lastCdnVersionNotified &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class VaultMetaCompanion extends UpdateCompanion<VaultMetaRow> {
  final Value<int> id;
  final Value<int> schemaVersion;
  final Value<String> kdfSalt;
  final Value<int> biometricEnabled;
  final Value<int> autoLockSeconds;
  final Value<int> clipboardClearSeconds;
  final Value<String?> autoBackupUri;
  final Value<String?> lastCdnManifestEtag;
  final Value<String?> lastCdnVersionNotified;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const VaultMetaCompanion({
    this.id = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.kdfSalt = const Value.absent(),
    this.biometricEnabled = const Value.absent(),
    this.autoLockSeconds = const Value.absent(),
    this.clipboardClearSeconds = const Value.absent(),
    this.autoBackupUri = const Value.absent(),
    this.lastCdnManifestEtag = const Value.absent(),
    this.lastCdnVersionNotified = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  VaultMetaCompanion.insert({
    this.id = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required String kdfSalt,
    this.biometricEnabled = const Value.absent(),
    this.autoLockSeconds = const Value.absent(),
    this.clipboardClearSeconds = const Value.absent(),
    this.autoBackupUri = const Value.absent(),
    this.lastCdnManifestEtag = const Value.absent(),
    this.lastCdnVersionNotified = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : kdfSalt = Value(kdfSalt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<VaultMetaRow> custom({
    Expression<int>? id,
    Expression<int>? schemaVersion,
    Expression<String>? kdfSalt,
    Expression<int>? biometricEnabled,
    Expression<int>? autoLockSeconds,
    Expression<int>? clipboardClearSeconds,
    Expression<String>? autoBackupUri,
    Expression<String>? lastCdnManifestEtag,
    Expression<String>? lastCdnVersionNotified,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (kdfSalt != null) 'kdf_salt': kdfSalt,
      if (biometricEnabled != null) 'biometric_enabled': biometricEnabled,
      if (autoLockSeconds != null) 'auto_lock_seconds': autoLockSeconds,
      if (clipboardClearSeconds != null)
        'clipboard_clear_seconds': clipboardClearSeconds,
      if (autoBackupUri != null) 'auto_backup_uri': autoBackupUri,
      if (lastCdnManifestEtag != null)
        'last_cdn_manifest_etag': lastCdnManifestEtag,
      if (lastCdnVersionNotified != null)
        'last_cdn_version_notified': lastCdnVersionNotified,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  VaultMetaCompanion copyWith({
    Value<int>? id,
    Value<int>? schemaVersion,
    Value<String>? kdfSalt,
    Value<int>? biometricEnabled,
    Value<int>? autoLockSeconds,
    Value<int>? clipboardClearSeconds,
    Value<String?>? autoBackupUri,
    Value<String?>? lastCdnManifestEtag,
    Value<String?>? lastCdnVersionNotified,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return VaultMetaCompanion(
      id: id ?? this.id,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      kdfSalt: kdfSalt ?? this.kdfSalt,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
      clipboardClearSeconds:
          clipboardClearSeconds ?? this.clipboardClearSeconds,
      autoBackupUri: autoBackupUri ?? this.autoBackupUri,
      lastCdnManifestEtag: lastCdnManifestEtag ?? this.lastCdnManifestEtag,
      lastCdnVersionNotified:
          lastCdnVersionNotified ?? this.lastCdnVersionNotified,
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
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (kdfSalt.present) {
      map['kdf_salt'] = Variable<String>(kdfSalt.value);
    }
    if (biometricEnabled.present) {
      map['biometric_enabled'] = Variable<int>(biometricEnabled.value);
    }
    if (autoLockSeconds.present) {
      map['auto_lock_seconds'] = Variable<int>(autoLockSeconds.value);
    }
    if (clipboardClearSeconds.present) {
      map['clipboard_clear_seconds'] = Variable<int>(
        clipboardClearSeconds.value,
      );
    }
    if (autoBackupUri.present) {
      map['auto_backup_uri'] = Variable<String>(autoBackupUri.value);
    }
    if (lastCdnManifestEtag.present) {
      map['last_cdn_manifest_etag'] = Variable<String>(
        lastCdnManifestEtag.value,
      );
    }
    if (lastCdnVersionNotified.present) {
      map['last_cdn_version_notified'] = Variable<String>(
        lastCdnVersionNotified.value,
      );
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
    return (StringBuffer('VaultMetaCompanion(')
          ..write('id: $id, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('kdfSalt: $kdfSalt, ')
          ..write('biometricEnabled: $biometricEnabled, ')
          ..write('autoLockSeconds: $autoLockSeconds, ')
          ..write('clipboardClearSeconds: $clipboardClearSeconds, ')
          ..write('autoBackupUri: $autoBackupUri, ')
          ..write('lastCdnManifestEtag: $lastCdnManifestEtag, ')
          ..write('lastCdnVersionNotified: $lastCdnVersionNotified, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $IdentityPassportsTable extends IdentityPassports
    with TableInfo<$IdentityPassportsTable, PassportRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IdentityPassportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passportTypeMeta = const VerificationMeta(
    'passportType',
  );
  @override
  late final GeneratedColumn<String> passportType = GeneratedColumn<String>(
    'passport_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _identifierValueMeta = const VerificationMeta(
    'identifierValue',
  );
  @override
  late final GeneratedColumn<String> identifierValue = GeneratedColumn<String>(
    'identifier_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accentColorHexMeta = const VerificationMeta(
    'accentColorHex',
  );
  @override
  late final GeneratedColumn<String> accentColorHex = GeneratedColumn<String>(
    'accent_color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _is2faProtectedMeta = const VerificationMeta(
    'is2faProtected',
  );
  @override
  late final GeneratedColumn<int> is2faProtected = GeneratedColumn<int>(
    'is_2fa_protected',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _migrationStatusMeta = const VerificationMeta(
    'migrationStatus',
  );
  @override
  late final GeneratedColumn<String> migrationStatus = GeneratedColumn<String>(
    'migration_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ACTIVE'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    passportType,
    displayName,
    identifierValue,
    accentColorHex,
    is2faProtected,
    migrationStatus,
    notes,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'identity_passports';
  @override
  VerificationContext validateIntegrity(
    Insertable<PassportRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('passport_type')) {
      context.handle(
        _passportTypeMeta,
        passportType.isAcceptableOrUnknown(
          data['passport_type']!,
          _passportTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passportTypeMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('identifier_value')) {
      context.handle(
        _identifierValueMeta,
        identifierValue.isAcceptableOrUnknown(
          data['identifier_value']!,
          _identifierValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_identifierValueMeta);
    }
    if (data.containsKey('accent_color_hex')) {
      context.handle(
        _accentColorHexMeta,
        accentColorHex.isAcceptableOrUnknown(
          data['accent_color_hex']!,
          _accentColorHexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accentColorHexMeta);
    }
    if (data.containsKey('is_2fa_protected')) {
      context.handle(
        _is2faProtectedMeta,
        is2faProtected.isAcceptableOrUnknown(
          data['is_2fa_protected']!,
          _is2faProtectedMeta,
        ),
      );
    }
    if (data.containsKey('migration_status')) {
      context.handle(
        _migrationStatusMeta,
        migrationStatus.isAcceptableOrUnknown(
          data['migration_status']!,
          _migrationStatusMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PassportRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PassportRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      passportType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}passport_type'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      identifierValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identifier_value'],
      )!,
      accentColorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent_color_hex'],
      )!,
      is2faProtected: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_2fa_protected'],
      )!,
      migrationStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}migration_status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $IdentityPassportsTable createAlias(String alias) {
    return $IdentityPassportsTable(attachedDatabase, alias);
  }
}

class PassportRow extends DataClass implements Insertable<PassportRow> {
  final String id;

  /// `PHONE` / `EMAIL` / `WECHAT` / `APPLE_ID` / `GOOGLE` / `QQ` / `OTHER`
  final String passportType;
  final String displayName;
  final String identifierValue;
  final String accentColorHex;
  final int is2faProtected;

  /// `ACTIVE` / `MIGRATING` / `ARCHIVED`
  final String migrationStatus;
  final String? notes;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  const PassportRow({
    required this.id,
    required this.passportType,
    required this.displayName,
    required this.identifierValue,
    required this.accentColorHex,
    required this.is2faProtected,
    required this.migrationStatus,
    this.notes,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['passport_type'] = Variable<String>(passportType);
    map['display_name'] = Variable<String>(displayName);
    map['identifier_value'] = Variable<String>(identifierValue);
    map['accent_color_hex'] = Variable<String>(accentColorHex);
    map['is_2fa_protected'] = Variable<int>(is2faProtected);
    map['migration_status'] = Variable<String>(migrationStatus);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  IdentityPassportsCompanion toCompanion(bool nullToAbsent) {
    return IdentityPassportsCompanion(
      id: Value(id),
      passportType: Value(passportType),
      displayName: Value(displayName),
      identifierValue: Value(identifierValue),
      accentColorHex: Value(accentColorHex),
      is2faProtected: Value(is2faProtected),
      migrationStatus: Value(migrationStatus),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PassportRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PassportRow(
      id: serializer.fromJson<String>(json['id']),
      passportType: serializer.fromJson<String>(json['passportType']),
      displayName: serializer.fromJson<String>(json['displayName']),
      identifierValue: serializer.fromJson<String>(json['identifierValue']),
      accentColorHex: serializer.fromJson<String>(json['accentColorHex']),
      is2faProtected: serializer.fromJson<int>(json['is2faProtected']),
      migrationStatus: serializer.fromJson<String>(json['migrationStatus']),
      notes: serializer.fromJson<String?>(json['notes']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'passportType': serializer.toJson<String>(passportType),
      'displayName': serializer.toJson<String>(displayName),
      'identifierValue': serializer.toJson<String>(identifierValue),
      'accentColorHex': serializer.toJson<String>(accentColorHex),
      'is2faProtected': serializer.toJson<int>(is2faProtected),
      'migrationStatus': serializer.toJson<String>(migrationStatus),
      'notes': serializer.toJson<String?>(notes),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  PassportRow copyWith({
    String? id,
    String? passportType,
    String? displayName,
    String? identifierValue,
    String? accentColorHex,
    int? is2faProtected,
    String? migrationStatus,
    Value<String?> notes = const Value.absent(),
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
  }) => PassportRow(
    id: id ?? this.id,
    passportType: passportType ?? this.passportType,
    displayName: displayName ?? this.displayName,
    identifierValue: identifierValue ?? this.identifierValue,
    accentColorHex: accentColorHex ?? this.accentColorHex,
    is2faProtected: is2faProtected ?? this.is2faProtected,
    migrationStatus: migrationStatus ?? this.migrationStatus,
    notes: notes.present ? notes.value : this.notes,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PassportRow copyWithCompanion(IdentityPassportsCompanion data) {
    return PassportRow(
      id: data.id.present ? data.id.value : this.id,
      passportType: data.passportType.present
          ? data.passportType.value
          : this.passportType,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      identifierValue: data.identifierValue.present
          ? data.identifierValue.value
          : this.identifierValue,
      accentColorHex: data.accentColorHex.present
          ? data.accentColorHex.value
          : this.accentColorHex,
      is2faProtected: data.is2faProtected.present
          ? data.is2faProtected.value
          : this.is2faProtected,
      migrationStatus: data.migrationStatus.present
          ? data.migrationStatus.value
          : this.migrationStatus,
      notes: data.notes.present ? data.notes.value : this.notes,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PassportRow(')
          ..write('id: $id, ')
          ..write('passportType: $passportType, ')
          ..write('displayName: $displayName, ')
          ..write('identifierValue: $identifierValue, ')
          ..write('accentColorHex: $accentColorHex, ')
          ..write('is2faProtected: $is2faProtected, ')
          ..write('migrationStatus: $migrationStatus, ')
          ..write('notes: $notes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    passportType,
    displayName,
    identifierValue,
    accentColorHex,
    is2faProtected,
    migrationStatus,
    notes,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PassportRow &&
          other.id == this.id &&
          other.passportType == this.passportType &&
          other.displayName == this.displayName &&
          other.identifierValue == this.identifierValue &&
          other.accentColorHex == this.accentColorHex &&
          other.is2faProtected == this.is2faProtected &&
          other.migrationStatus == this.migrationStatus &&
          other.notes == this.notes &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class IdentityPassportsCompanion extends UpdateCompanion<PassportRow> {
  final Value<String> id;
  final Value<String> passportType;
  final Value<String> displayName;
  final Value<String> identifierValue;
  final Value<String> accentColorHex;
  final Value<int> is2faProtected;
  final Value<String> migrationStatus;
  final Value<String?> notes;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const IdentityPassportsCompanion({
    this.id = const Value.absent(),
    this.passportType = const Value.absent(),
    this.displayName = const Value.absent(),
    this.identifierValue = const Value.absent(),
    this.accentColorHex = const Value.absent(),
    this.is2faProtected = const Value.absent(),
    this.migrationStatus = const Value.absent(),
    this.notes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IdentityPassportsCompanion.insert({
    required String id,
    required String passportType,
    required String displayName,
    required String identifierValue,
    required String accentColorHex,
    this.is2faProtected = const Value.absent(),
    this.migrationStatus = const Value.absent(),
    this.notes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       passportType = Value(passportType),
       displayName = Value(displayName),
       identifierValue = Value(identifierValue),
       accentColorHex = Value(accentColorHex),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PassportRow> custom({
    Expression<String>? id,
    Expression<String>? passportType,
    Expression<String>? displayName,
    Expression<String>? identifierValue,
    Expression<String>? accentColorHex,
    Expression<int>? is2faProtected,
    Expression<String>? migrationStatus,
    Expression<String>? notes,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (passportType != null) 'passport_type': passportType,
      if (displayName != null) 'display_name': displayName,
      if (identifierValue != null) 'identifier_value': identifierValue,
      if (accentColorHex != null) 'accent_color_hex': accentColorHex,
      if (is2faProtected != null) 'is_2fa_protected': is2faProtected,
      if (migrationStatus != null) 'migration_status': migrationStatus,
      if (notes != null) 'notes': notes,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IdentityPassportsCompanion copyWith({
    Value<String>? id,
    Value<String>? passportType,
    Value<String>? displayName,
    Value<String>? identifierValue,
    Value<String>? accentColorHex,
    Value<int>? is2faProtected,
    Value<String>? migrationStatus,
    Value<String?>? notes,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return IdentityPassportsCompanion(
      id: id ?? this.id,
      passportType: passportType ?? this.passportType,
      displayName: displayName ?? this.displayName,
      identifierValue: identifierValue ?? this.identifierValue,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      is2faProtected: is2faProtected ?? this.is2faProtected,
      migrationStatus: migrationStatus ?? this.migrationStatus,
      notes: notes ?? this.notes,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (passportType.present) {
      map['passport_type'] = Variable<String>(passportType.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (identifierValue.present) {
      map['identifier_value'] = Variable<String>(identifierValue.value);
    }
    if (accentColorHex.present) {
      map['accent_color_hex'] = Variable<String>(accentColorHex.value);
    }
    if (is2faProtected.present) {
      map['is_2fa_protected'] = Variable<int>(is2faProtected.value);
    }
    if (migrationStatus.present) {
      map['migration_status'] = Variable<String>(migrationStatus.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IdentityPassportsCompanion(')
          ..write('id: $id, ')
          ..write('passportType: $passportType, ')
          ..write('displayName: $displayName, ')
          ..write('identifierValue: $identifierValue, ')
          ..write('accentColorHex: $accentColorHex, ')
          ..write('is2faProtected: $is2faProtected, ')
          ..write('migrationStatus: $migrationStatus, ')
          ..write('notes: $notes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppGroupsTable extends AppGroups
    with TableInfo<$AppGroupsTable, AppGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appNameMeta = const VerificationMeta(
    'appName',
  );
  @override
  late final GeneratedColumn<String> appName = GeneratedColumn<String>(
    'app_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _websiteUrlMeta = const VerificationMeta(
    'websiteUrl',
  );
  @override
  late final GeneratedColumn<String> websiteUrl = GeneratedColumn<String>(
    'website_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconSourceTypeMeta = const VerificationMeta(
    'iconSourceType',
  );
  @override
  late final GeneratedColumn<String> iconSourceType = GeneratedColumn<String>(
    'icon_source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('MONOGRAM'),
  );
  static const VerificationMeta _iconRefMeta = const VerificationMeta(
    'iconRef',
  );
  @override
  late final GeneratedColumn<String> iconRef = GeneratedColumn<String>(
    'icon_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dominantColorHexMeta = const VerificationMeta(
    'dominantColorHex',
  );
  @override
  late final GeneratedColumn<String> dominantColorHex = GeneratedColumn<String>(
    'dominant_color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#0EA5E9'),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<int> isPinned = GeneratedColumn<int>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    appName,
    packageName,
    websiteUrl,
    iconSourceType,
    iconRef,
    dominantColorHex,
    isPinned,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppGroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('app_name')) {
      context.handle(
        _appNameMeta,
        appName.isAcceptableOrUnknown(data['app_name']!, _appNameMeta),
      );
    } else if (isInserting) {
      context.missing(_appNameMeta);
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    }
    if (data.containsKey('website_url')) {
      context.handle(
        _websiteUrlMeta,
        websiteUrl.isAcceptableOrUnknown(data['website_url']!, _websiteUrlMeta),
      );
    }
    if (data.containsKey('icon_source_type')) {
      context.handle(
        _iconSourceTypeMeta,
        iconSourceType.isAcceptableOrUnknown(
          data['icon_source_type']!,
          _iconSourceTypeMeta,
        ),
      );
    }
    if (data.containsKey('icon_ref')) {
      context.handle(
        _iconRefMeta,
        iconRef.isAcceptableOrUnknown(data['icon_ref']!, _iconRefMeta),
      );
    }
    if (data.containsKey('dominant_color_hex')) {
      context.handle(
        _dominantColorHexMeta,
        dominantColorHex.isAcceptableOrUnknown(
          data['dominant_color_hex']!,
          _dominantColorHexMeta,
        ),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppGroupRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      appName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_name'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      ),
      websiteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}website_url'],
      ),
      iconSourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_source_type'],
      )!,
      iconRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_ref'],
      ),
      dominantColorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dominant_color_hex'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_pinned'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppGroupsTable createAlias(String alias) {
    return $AppGroupsTable(attachedDatabase, alias);
  }
}

class AppGroupRow extends DataClass implements Insertable<AppGroupRow> {
  final String id;
  final String appName;
  final String? packageName;
  final String? websiteUrl;

  /// `INSTALLED_APP` / `BUILTIN_PACK` / `MONOGRAM`
  final String iconSourceType;
  final String? iconRef;
  final String dominantColorHex;
  final int isPinned;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  const AppGroupRow({
    required this.id,
    required this.appName,
    this.packageName,
    this.websiteUrl,
    required this.iconSourceType,
    this.iconRef,
    required this.dominantColorHex,
    required this.isPinned,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['app_name'] = Variable<String>(appName);
    if (!nullToAbsent || packageName != null) {
      map['package_name'] = Variable<String>(packageName);
    }
    if (!nullToAbsent || websiteUrl != null) {
      map['website_url'] = Variable<String>(websiteUrl);
    }
    map['icon_source_type'] = Variable<String>(iconSourceType);
    if (!nullToAbsent || iconRef != null) {
      map['icon_ref'] = Variable<String>(iconRef);
    }
    map['dominant_color_hex'] = Variable<String>(dominantColorHex);
    map['is_pinned'] = Variable<int>(isPinned);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppGroupsCompanion toCompanion(bool nullToAbsent) {
    return AppGroupsCompanion(
      id: Value(id),
      appName: Value(appName),
      packageName: packageName == null && nullToAbsent
          ? const Value.absent()
          : Value(packageName),
      websiteUrl: websiteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(websiteUrl),
      iconSourceType: Value(iconSourceType),
      iconRef: iconRef == null && nullToAbsent
          ? const Value.absent()
          : Value(iconRef),
      dominantColorHex: Value(dominantColorHex),
      isPinned: Value(isPinned),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppGroupRow(
      id: serializer.fromJson<String>(json['id']),
      appName: serializer.fromJson<String>(json['appName']),
      packageName: serializer.fromJson<String?>(json['packageName']),
      websiteUrl: serializer.fromJson<String?>(json['websiteUrl']),
      iconSourceType: serializer.fromJson<String>(json['iconSourceType']),
      iconRef: serializer.fromJson<String?>(json['iconRef']),
      dominantColorHex: serializer.fromJson<String>(json['dominantColorHex']),
      isPinned: serializer.fromJson<int>(json['isPinned']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'appName': serializer.toJson<String>(appName),
      'packageName': serializer.toJson<String?>(packageName),
      'websiteUrl': serializer.toJson<String?>(websiteUrl),
      'iconSourceType': serializer.toJson<String>(iconSourceType),
      'iconRef': serializer.toJson<String?>(iconRef),
      'dominantColorHex': serializer.toJson<String>(dominantColorHex),
      'isPinned': serializer.toJson<int>(isPinned),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AppGroupRow copyWith({
    String? id,
    String? appName,
    Value<String?> packageName = const Value.absent(),
    Value<String?> websiteUrl = const Value.absent(),
    String? iconSourceType,
    Value<String?> iconRef = const Value.absent(),
    String? dominantColorHex,
    int? isPinned,
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
  }) => AppGroupRow(
    id: id ?? this.id,
    appName: appName ?? this.appName,
    packageName: packageName.present ? packageName.value : this.packageName,
    websiteUrl: websiteUrl.present ? websiteUrl.value : this.websiteUrl,
    iconSourceType: iconSourceType ?? this.iconSourceType,
    iconRef: iconRef.present ? iconRef.value : this.iconRef,
    dominantColorHex: dominantColorHex ?? this.dominantColorHex,
    isPinned: isPinned ?? this.isPinned,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppGroupRow copyWithCompanion(AppGroupsCompanion data) {
    return AppGroupRow(
      id: data.id.present ? data.id.value : this.id,
      appName: data.appName.present ? data.appName.value : this.appName,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      websiteUrl: data.websiteUrl.present
          ? data.websiteUrl.value
          : this.websiteUrl,
      iconSourceType: data.iconSourceType.present
          ? data.iconSourceType.value
          : this.iconSourceType,
      iconRef: data.iconRef.present ? data.iconRef.value : this.iconRef,
      dominantColorHex: data.dominantColorHex.present
          ? data.dominantColorHex.value
          : this.dominantColorHex,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppGroupRow(')
          ..write('id: $id, ')
          ..write('appName: $appName, ')
          ..write('packageName: $packageName, ')
          ..write('websiteUrl: $websiteUrl, ')
          ..write('iconSourceType: $iconSourceType, ')
          ..write('iconRef: $iconRef, ')
          ..write('dominantColorHex: $dominantColorHex, ')
          ..write('isPinned: $isPinned, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    appName,
    packageName,
    websiteUrl,
    iconSourceType,
    iconRef,
    dominantColorHex,
    isPinned,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppGroupRow &&
          other.id == this.id &&
          other.appName == this.appName &&
          other.packageName == this.packageName &&
          other.websiteUrl == this.websiteUrl &&
          other.iconSourceType == this.iconSourceType &&
          other.iconRef == this.iconRef &&
          other.dominantColorHex == this.dominantColorHex &&
          other.isPinned == this.isPinned &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AppGroupsCompanion extends UpdateCompanion<AppGroupRow> {
  final Value<String> id;
  final Value<String> appName;
  final Value<String?> packageName;
  final Value<String?> websiteUrl;
  final Value<String> iconSourceType;
  final Value<String?> iconRef;
  final Value<String> dominantColorHex;
  final Value<int> isPinned;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppGroupsCompanion({
    this.id = const Value.absent(),
    this.appName = const Value.absent(),
    this.packageName = const Value.absent(),
    this.websiteUrl = const Value.absent(),
    this.iconSourceType = const Value.absent(),
    this.iconRef = const Value.absent(),
    this.dominantColorHex = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppGroupsCompanion.insert({
    required String id,
    required String appName,
    this.packageName = const Value.absent(),
    this.websiteUrl = const Value.absent(),
    this.iconSourceType = const Value.absent(),
    this.iconRef = const Value.absent(),
    this.dominantColorHex = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       appName = Value(appName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AppGroupRow> custom({
    Expression<String>? id,
    Expression<String>? appName,
    Expression<String>? packageName,
    Expression<String>? websiteUrl,
    Expression<String>? iconSourceType,
    Expression<String>? iconRef,
    Expression<String>? dominantColorHex,
    Expression<int>? isPinned,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (appName != null) 'app_name': appName,
      if (packageName != null) 'package_name': packageName,
      if (websiteUrl != null) 'website_url': websiteUrl,
      if (iconSourceType != null) 'icon_source_type': iconSourceType,
      if (iconRef != null) 'icon_ref': iconRef,
      if (dominantColorHex != null) 'dominant_color_hex': dominantColorHex,
      if (isPinned != null) 'is_pinned': isPinned,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppGroupsCompanion copyWith({
    Value<String>? id,
    Value<String>? appName,
    Value<String?>? packageName,
    Value<String?>? websiteUrl,
    Value<String>? iconSourceType,
    Value<String?>? iconRef,
    Value<String>? dominantColorHex,
    Value<int>? isPinned,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppGroupsCompanion(
      id: id ?? this.id,
      appName: appName ?? this.appName,
      packageName: packageName ?? this.packageName,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      iconSourceType: iconSourceType ?? this.iconSourceType,
      iconRef: iconRef ?? this.iconRef,
      dominantColorHex: dominantColorHex ?? this.dominantColorHex,
      isPinned: isPinned ?? this.isPinned,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (appName.present) {
      map['app_name'] = Variable<String>(appName.value);
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (websiteUrl.present) {
      map['website_url'] = Variable<String>(websiteUrl.value);
    }
    if (iconSourceType.present) {
      map['icon_source_type'] = Variable<String>(iconSourceType.value);
    }
    if (iconRef.present) {
      map['icon_ref'] = Variable<String>(iconRef.value);
    }
    if (dominantColorHex.present) {
      map['dominant_color_hex'] = Variable<String>(dominantColorHex.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<int>(isPinned.value);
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppGroupsCompanion(')
          ..write('id: $id, ')
          ..write('appName: $appName, ')
          ..write('packageName: $packageName, ')
          ..write('websiteUrl: $websiteUrl, ')
          ..write('iconSourceType: $iconSourceType, ')
          ..write('iconRef: $iconRef, ')
          ..write('dominantColorHex: $dominantColorHex, ')
          ..write('isPinned: $isPinned, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountEntriesTable extends AccountEntries
    with TableInfo<$AccountEntriesTable, AccountEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appGroupIdMeta = const VerificationMeta(
    'appGroupId',
  );
  @override
  late final GeneratedColumn<String> appGroupId = GeneratedColumn<String>(
    'app_group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES app_groups (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _accountAliasMeta = const VerificationMeta(
    'accountAlias',
  );
  @override
  late final GeneratedColumn<String> accountAlias = GeneratedColumn<String>(
    'account_alias',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('默认账号'),
  );
  static const VerificationMeta _authMethodMeta = const VerificationMeta(
    'authMethod',
  );
  @override
  late final GeneratedColumn<String> authMethod = GeneratedColumn<String>(
    'auth_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameOrAccountMeta = const VerificationMeta(
    'usernameOrAccount',
  );
  @override
  late final GeneratedColumn<String> usernameOrAccount =
      GeneratedColumn<String>(
        'username_or_account',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _encryptedPasswordMeta = const VerificationMeta(
    'encryptedPassword',
  );
  @override
  late final GeneratedColumn<String> encryptedPassword =
      GeneratedColumn<String>(
        'encrypted_password',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _passwordStrengthScoreMeta =
      const VerificationMeta('passwordStrengthScore');
  @override
  late final GeneratedColumn<int> passwordStrengthScore = GeneratedColumn<int>(
    'password_strength_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _passwordHashFingerprintMeta =
      const VerificationMeta('passwordHashFingerprint');
  @override
  late final GeneratedColumn<String> passwordHashFingerprint =
      GeneratedColumn<String>(
        'password_hash_fingerprint',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _totpSecretMeta = const VerificationMeta(
    'totpSecret',
  );
  @override
  late final GeneratedColumn<String> totpSecret = GeneratedColumn<String>(
    'totp_secret',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totpDigitsMeta = const VerificationMeta(
    'totpDigits',
  );
  @override
  late final GeneratedColumn<int> totpDigits = GeneratedColumn<int>(
    'totp_digits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(6),
  );
  static const VerificationMeta _totpPeriodMeta = const VerificationMeta(
    'totpPeriod',
  );
  @override
  late final GeneratedColumn<int> totpPeriod = GeneratedColumn<int>(
    'totp_period',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _securityQuestionsJsonMeta =
      const VerificationMeta('securityQuestionsJson');
  @override
  late final GeneratedColumn<String> securityQuestionsJson =
      GeneratedColumn<String>(
        'security_questions_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _expireAtMeta = const VerificationMeta(
    'expireAt',
  );
  @override
  late final GeneratedColumn<int> expireAt = GeneratedColumn<int>(
    'expire_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _passwordUpdatedAtMeta = const VerificationMeta(
    'passwordUpdatedAt',
  );
  @override
  late final GeneratedColumn<int> passwordUpdatedAt = GeneratedColumn<int>(
    'password_updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    appGroupId,
    accountAlias,
    authMethod,
    usernameOrAccount,
    encryptedPassword,
    passwordStrengthScore,
    passwordHashFingerprint,
    totpSecret,
    totpDigits,
    totpPeriod,
    securityQuestionsJson,
    expireAt,
    notes,
    passwordUpdatedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('app_group_id')) {
      context.handle(
        _appGroupIdMeta,
        appGroupId.isAcceptableOrUnknown(
          data['app_group_id']!,
          _appGroupIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_appGroupIdMeta);
    }
    if (data.containsKey('account_alias')) {
      context.handle(
        _accountAliasMeta,
        accountAlias.isAcceptableOrUnknown(
          data['account_alias']!,
          _accountAliasMeta,
        ),
      );
    }
    if (data.containsKey('auth_method')) {
      context.handle(
        _authMethodMeta,
        authMethod.isAcceptableOrUnknown(data['auth_method']!, _authMethodMeta),
      );
    } else if (isInserting) {
      context.missing(_authMethodMeta);
    }
    if (data.containsKey('username_or_account')) {
      context.handle(
        _usernameOrAccountMeta,
        usernameOrAccount.isAcceptableOrUnknown(
          data['username_or_account']!,
          _usernameOrAccountMeta,
        ),
      );
    }
    if (data.containsKey('encrypted_password')) {
      context.handle(
        _encryptedPasswordMeta,
        encryptedPassword.isAcceptableOrUnknown(
          data['encrypted_password']!,
          _encryptedPasswordMeta,
        ),
      );
    }
    if (data.containsKey('password_strength_score')) {
      context.handle(
        _passwordStrengthScoreMeta,
        passwordStrengthScore.isAcceptableOrUnknown(
          data['password_strength_score']!,
          _passwordStrengthScoreMeta,
        ),
      );
    }
    if (data.containsKey('password_hash_fingerprint')) {
      context.handle(
        _passwordHashFingerprintMeta,
        passwordHashFingerprint.isAcceptableOrUnknown(
          data['password_hash_fingerprint']!,
          _passwordHashFingerprintMeta,
        ),
      );
    }
    if (data.containsKey('totp_secret')) {
      context.handle(
        _totpSecretMeta,
        totpSecret.isAcceptableOrUnknown(data['totp_secret']!, _totpSecretMeta),
      );
    }
    if (data.containsKey('totp_digits')) {
      context.handle(
        _totpDigitsMeta,
        totpDigits.isAcceptableOrUnknown(data['totp_digits']!, _totpDigitsMeta),
      );
    }
    if (data.containsKey('totp_period')) {
      context.handle(
        _totpPeriodMeta,
        totpPeriod.isAcceptableOrUnknown(data['totp_period']!, _totpPeriodMeta),
      );
    }
    if (data.containsKey('security_questions_json')) {
      context.handle(
        _securityQuestionsJsonMeta,
        securityQuestionsJson.isAcceptableOrUnknown(
          data['security_questions_json']!,
          _securityQuestionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('expire_at')) {
      context.handle(
        _expireAtMeta,
        expireAt.isAcceptableOrUnknown(data['expire_at']!, _expireAtMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('password_updated_at')) {
      context.handle(
        _passwordUpdatedAtMeta,
        passwordUpdatedAt.isAcceptableOrUnknown(
          data['password_updated_at']!,
          _passwordUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordUpdatedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      appGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_group_id'],
      )!,
      accountAlias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_alias'],
      )!,
      authMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auth_method'],
      )!,
      usernameOrAccount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username_or_account'],
      ),
      encryptedPassword: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encrypted_password'],
      ),
      passwordStrengthScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}password_strength_score'],
      ),
      passwordHashFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash_fingerprint'],
      ),
      totpSecret: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}totp_secret'],
      ),
      totpDigits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}totp_digits'],
      )!,
      totpPeriod: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}totp_period'],
      )!,
      securityQuestionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}security_questions_json'],
      ),
      expireAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expire_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      passwordUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}password_updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AccountEntriesTable createAlias(String alias) {
    return $AccountEntriesTable(attachedDatabase, alias);
  }
}

class AccountEntryRow extends DataClass implements Insertable<AccountEntryRow> {
  final String id;
  final String appGroupId;
  final String accountAlias;

  /// `PASSWORD` / `SMS_CODE` / `OAUTH_WECHAT` / `OAUTH_APPLE` / `OAUTH_OTHER` / `PASSKEY`
  final String authMethod;
  final String? usernameOrAccount;

  /// 整库已由 SQLCipher 加密，此处不再二次加密。
  final String? encryptedPassword;
  final int? passwordStrengthScore;
  final String? passwordHashFingerprint;
  final String? totpSecret;
  final int totpDigits;
  final int totpPeriod;
  final String? securityQuestionsJson;
  final int? expireAt;
  final String? notes;
  final int passwordUpdatedAt;
  final int createdAt;
  final int updatedAt;
  const AccountEntryRow({
    required this.id,
    required this.appGroupId,
    required this.accountAlias,
    required this.authMethod,
    this.usernameOrAccount,
    this.encryptedPassword,
    this.passwordStrengthScore,
    this.passwordHashFingerprint,
    this.totpSecret,
    required this.totpDigits,
    required this.totpPeriod,
    this.securityQuestionsJson,
    this.expireAt,
    this.notes,
    required this.passwordUpdatedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['app_group_id'] = Variable<String>(appGroupId);
    map['account_alias'] = Variable<String>(accountAlias);
    map['auth_method'] = Variable<String>(authMethod);
    if (!nullToAbsent || usernameOrAccount != null) {
      map['username_or_account'] = Variable<String>(usernameOrAccount);
    }
    if (!nullToAbsent || encryptedPassword != null) {
      map['encrypted_password'] = Variable<String>(encryptedPassword);
    }
    if (!nullToAbsent || passwordStrengthScore != null) {
      map['password_strength_score'] = Variable<int>(passwordStrengthScore);
    }
    if (!nullToAbsent || passwordHashFingerprint != null) {
      map['password_hash_fingerprint'] = Variable<String>(
        passwordHashFingerprint,
      );
    }
    if (!nullToAbsent || totpSecret != null) {
      map['totp_secret'] = Variable<String>(totpSecret);
    }
    map['totp_digits'] = Variable<int>(totpDigits);
    map['totp_period'] = Variable<int>(totpPeriod);
    if (!nullToAbsent || securityQuestionsJson != null) {
      map['security_questions_json'] = Variable<String>(securityQuestionsJson);
    }
    if (!nullToAbsent || expireAt != null) {
      map['expire_at'] = Variable<int>(expireAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['password_updated_at'] = Variable<int>(passwordUpdatedAt);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AccountEntriesCompanion toCompanion(bool nullToAbsent) {
    return AccountEntriesCompanion(
      id: Value(id),
      appGroupId: Value(appGroupId),
      accountAlias: Value(accountAlias),
      authMethod: Value(authMethod),
      usernameOrAccount: usernameOrAccount == null && nullToAbsent
          ? const Value.absent()
          : Value(usernameOrAccount),
      encryptedPassword: encryptedPassword == null && nullToAbsent
          ? const Value.absent()
          : Value(encryptedPassword),
      passwordStrengthScore: passwordStrengthScore == null && nullToAbsent
          ? const Value.absent()
          : Value(passwordStrengthScore),
      passwordHashFingerprint: passwordHashFingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(passwordHashFingerprint),
      totpSecret: totpSecret == null && nullToAbsent
          ? const Value.absent()
          : Value(totpSecret),
      totpDigits: Value(totpDigits),
      totpPeriod: Value(totpPeriod),
      securityQuestionsJson: securityQuestionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(securityQuestionsJson),
      expireAt: expireAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expireAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      passwordUpdatedAt: Value(passwordUpdatedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AccountEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountEntryRow(
      id: serializer.fromJson<String>(json['id']),
      appGroupId: serializer.fromJson<String>(json['appGroupId']),
      accountAlias: serializer.fromJson<String>(json['accountAlias']),
      authMethod: serializer.fromJson<String>(json['authMethod']),
      usernameOrAccount: serializer.fromJson<String?>(
        json['usernameOrAccount'],
      ),
      encryptedPassword: serializer.fromJson<String?>(
        json['encryptedPassword'],
      ),
      passwordStrengthScore: serializer.fromJson<int?>(
        json['passwordStrengthScore'],
      ),
      passwordHashFingerprint: serializer.fromJson<String?>(
        json['passwordHashFingerprint'],
      ),
      totpSecret: serializer.fromJson<String?>(json['totpSecret']),
      totpDigits: serializer.fromJson<int>(json['totpDigits']),
      totpPeriod: serializer.fromJson<int>(json['totpPeriod']),
      securityQuestionsJson: serializer.fromJson<String?>(
        json['securityQuestionsJson'],
      ),
      expireAt: serializer.fromJson<int?>(json['expireAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      passwordUpdatedAt: serializer.fromJson<int>(json['passwordUpdatedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'appGroupId': serializer.toJson<String>(appGroupId),
      'accountAlias': serializer.toJson<String>(accountAlias),
      'authMethod': serializer.toJson<String>(authMethod),
      'usernameOrAccount': serializer.toJson<String?>(usernameOrAccount),
      'encryptedPassword': serializer.toJson<String?>(encryptedPassword),
      'passwordStrengthScore': serializer.toJson<int?>(passwordStrengthScore),
      'passwordHashFingerprint': serializer.toJson<String?>(
        passwordHashFingerprint,
      ),
      'totpSecret': serializer.toJson<String?>(totpSecret),
      'totpDigits': serializer.toJson<int>(totpDigits),
      'totpPeriod': serializer.toJson<int>(totpPeriod),
      'securityQuestionsJson': serializer.toJson<String?>(
        securityQuestionsJson,
      ),
      'expireAt': serializer.toJson<int?>(expireAt),
      'notes': serializer.toJson<String?>(notes),
      'passwordUpdatedAt': serializer.toJson<int>(passwordUpdatedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AccountEntryRow copyWith({
    String? id,
    String? appGroupId,
    String? accountAlias,
    String? authMethod,
    Value<String?> usernameOrAccount = const Value.absent(),
    Value<String?> encryptedPassword = const Value.absent(),
    Value<int?> passwordStrengthScore = const Value.absent(),
    Value<String?> passwordHashFingerprint = const Value.absent(),
    Value<String?> totpSecret = const Value.absent(),
    int? totpDigits,
    int? totpPeriod,
    Value<String?> securityQuestionsJson = const Value.absent(),
    Value<int?> expireAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    int? passwordUpdatedAt,
    int? createdAt,
    int? updatedAt,
  }) => AccountEntryRow(
    id: id ?? this.id,
    appGroupId: appGroupId ?? this.appGroupId,
    accountAlias: accountAlias ?? this.accountAlias,
    authMethod: authMethod ?? this.authMethod,
    usernameOrAccount: usernameOrAccount.present
        ? usernameOrAccount.value
        : this.usernameOrAccount,
    encryptedPassword: encryptedPassword.present
        ? encryptedPassword.value
        : this.encryptedPassword,
    passwordStrengthScore: passwordStrengthScore.present
        ? passwordStrengthScore.value
        : this.passwordStrengthScore,
    passwordHashFingerprint: passwordHashFingerprint.present
        ? passwordHashFingerprint.value
        : this.passwordHashFingerprint,
    totpSecret: totpSecret.present ? totpSecret.value : this.totpSecret,
    totpDigits: totpDigits ?? this.totpDigits,
    totpPeriod: totpPeriod ?? this.totpPeriod,
    securityQuestionsJson: securityQuestionsJson.present
        ? securityQuestionsJson.value
        : this.securityQuestionsJson,
    expireAt: expireAt.present ? expireAt.value : this.expireAt,
    notes: notes.present ? notes.value : this.notes,
    passwordUpdatedAt: passwordUpdatedAt ?? this.passwordUpdatedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AccountEntryRow copyWithCompanion(AccountEntriesCompanion data) {
    return AccountEntryRow(
      id: data.id.present ? data.id.value : this.id,
      appGroupId: data.appGroupId.present
          ? data.appGroupId.value
          : this.appGroupId,
      accountAlias: data.accountAlias.present
          ? data.accountAlias.value
          : this.accountAlias,
      authMethod: data.authMethod.present
          ? data.authMethod.value
          : this.authMethod,
      usernameOrAccount: data.usernameOrAccount.present
          ? data.usernameOrAccount.value
          : this.usernameOrAccount,
      encryptedPassword: data.encryptedPassword.present
          ? data.encryptedPassword.value
          : this.encryptedPassword,
      passwordStrengthScore: data.passwordStrengthScore.present
          ? data.passwordStrengthScore.value
          : this.passwordStrengthScore,
      passwordHashFingerprint: data.passwordHashFingerprint.present
          ? data.passwordHashFingerprint.value
          : this.passwordHashFingerprint,
      totpSecret: data.totpSecret.present
          ? data.totpSecret.value
          : this.totpSecret,
      totpDigits: data.totpDigits.present
          ? data.totpDigits.value
          : this.totpDigits,
      totpPeriod: data.totpPeriod.present
          ? data.totpPeriod.value
          : this.totpPeriod,
      securityQuestionsJson: data.securityQuestionsJson.present
          ? data.securityQuestionsJson.value
          : this.securityQuestionsJson,
      expireAt: data.expireAt.present ? data.expireAt.value : this.expireAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      passwordUpdatedAt: data.passwordUpdatedAt.present
          ? data.passwordUpdatedAt.value
          : this.passwordUpdatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountEntryRow(')
          ..write('id: $id, ')
          ..write('appGroupId: $appGroupId, ')
          ..write('accountAlias: $accountAlias, ')
          ..write('authMethod: $authMethod, ')
          ..write('usernameOrAccount: $usernameOrAccount, ')
          ..write('encryptedPassword: $encryptedPassword, ')
          ..write('passwordStrengthScore: $passwordStrengthScore, ')
          ..write('passwordHashFingerprint: $passwordHashFingerprint, ')
          ..write('totpSecret: $totpSecret, ')
          ..write('totpDigits: $totpDigits, ')
          ..write('totpPeriod: $totpPeriod, ')
          ..write('securityQuestionsJson: $securityQuestionsJson, ')
          ..write('expireAt: $expireAt, ')
          ..write('notes: $notes, ')
          ..write('passwordUpdatedAt: $passwordUpdatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    appGroupId,
    accountAlias,
    authMethod,
    usernameOrAccount,
    encryptedPassword,
    passwordStrengthScore,
    passwordHashFingerprint,
    totpSecret,
    totpDigits,
    totpPeriod,
    securityQuestionsJson,
    expireAt,
    notes,
    passwordUpdatedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountEntryRow &&
          other.id == this.id &&
          other.appGroupId == this.appGroupId &&
          other.accountAlias == this.accountAlias &&
          other.authMethod == this.authMethod &&
          other.usernameOrAccount == this.usernameOrAccount &&
          other.encryptedPassword == this.encryptedPassword &&
          other.passwordStrengthScore == this.passwordStrengthScore &&
          other.passwordHashFingerprint == this.passwordHashFingerprint &&
          other.totpSecret == this.totpSecret &&
          other.totpDigits == this.totpDigits &&
          other.totpPeriod == this.totpPeriod &&
          other.securityQuestionsJson == this.securityQuestionsJson &&
          other.expireAt == this.expireAt &&
          other.notes == this.notes &&
          other.passwordUpdatedAt == this.passwordUpdatedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AccountEntriesCompanion extends UpdateCompanion<AccountEntryRow> {
  final Value<String> id;
  final Value<String> appGroupId;
  final Value<String> accountAlias;
  final Value<String> authMethod;
  final Value<String?> usernameOrAccount;
  final Value<String?> encryptedPassword;
  final Value<int?> passwordStrengthScore;
  final Value<String?> passwordHashFingerprint;
  final Value<String?> totpSecret;
  final Value<int> totpDigits;
  final Value<int> totpPeriod;
  final Value<String?> securityQuestionsJson;
  final Value<int?> expireAt;
  final Value<String?> notes;
  final Value<int> passwordUpdatedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AccountEntriesCompanion({
    this.id = const Value.absent(),
    this.appGroupId = const Value.absent(),
    this.accountAlias = const Value.absent(),
    this.authMethod = const Value.absent(),
    this.usernameOrAccount = const Value.absent(),
    this.encryptedPassword = const Value.absent(),
    this.passwordStrengthScore = const Value.absent(),
    this.passwordHashFingerprint = const Value.absent(),
    this.totpSecret = const Value.absent(),
    this.totpDigits = const Value.absent(),
    this.totpPeriod = const Value.absent(),
    this.securityQuestionsJson = const Value.absent(),
    this.expireAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.passwordUpdatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountEntriesCompanion.insert({
    required String id,
    required String appGroupId,
    this.accountAlias = const Value.absent(),
    required String authMethod,
    this.usernameOrAccount = const Value.absent(),
    this.encryptedPassword = const Value.absent(),
    this.passwordStrengthScore = const Value.absent(),
    this.passwordHashFingerprint = const Value.absent(),
    this.totpSecret = const Value.absent(),
    this.totpDigits = const Value.absent(),
    this.totpPeriod = const Value.absent(),
    this.securityQuestionsJson = const Value.absent(),
    this.expireAt = const Value.absent(),
    this.notes = const Value.absent(),
    required int passwordUpdatedAt,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       appGroupId = Value(appGroupId),
       authMethod = Value(authMethod),
       passwordUpdatedAt = Value(passwordUpdatedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AccountEntryRow> custom({
    Expression<String>? id,
    Expression<String>? appGroupId,
    Expression<String>? accountAlias,
    Expression<String>? authMethod,
    Expression<String>? usernameOrAccount,
    Expression<String>? encryptedPassword,
    Expression<int>? passwordStrengthScore,
    Expression<String>? passwordHashFingerprint,
    Expression<String>? totpSecret,
    Expression<int>? totpDigits,
    Expression<int>? totpPeriod,
    Expression<String>? securityQuestionsJson,
    Expression<int>? expireAt,
    Expression<String>? notes,
    Expression<int>? passwordUpdatedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (appGroupId != null) 'app_group_id': appGroupId,
      if (accountAlias != null) 'account_alias': accountAlias,
      if (authMethod != null) 'auth_method': authMethod,
      if (usernameOrAccount != null) 'username_or_account': usernameOrAccount,
      if (encryptedPassword != null) 'encrypted_password': encryptedPassword,
      if (passwordStrengthScore != null)
        'password_strength_score': passwordStrengthScore,
      if (passwordHashFingerprint != null)
        'password_hash_fingerprint': passwordHashFingerprint,
      if (totpSecret != null) 'totp_secret': totpSecret,
      if (totpDigits != null) 'totp_digits': totpDigits,
      if (totpPeriod != null) 'totp_period': totpPeriod,
      if (securityQuestionsJson != null)
        'security_questions_json': securityQuestionsJson,
      if (expireAt != null) 'expire_at': expireAt,
      if (notes != null) 'notes': notes,
      if (passwordUpdatedAt != null) 'password_updated_at': passwordUpdatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? appGroupId,
    Value<String>? accountAlias,
    Value<String>? authMethod,
    Value<String?>? usernameOrAccount,
    Value<String?>? encryptedPassword,
    Value<int?>? passwordStrengthScore,
    Value<String?>? passwordHashFingerprint,
    Value<String?>? totpSecret,
    Value<int>? totpDigits,
    Value<int>? totpPeriod,
    Value<String?>? securityQuestionsJson,
    Value<int?>? expireAt,
    Value<String?>? notes,
    Value<int>? passwordUpdatedAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AccountEntriesCompanion(
      id: id ?? this.id,
      appGroupId: appGroupId ?? this.appGroupId,
      accountAlias: accountAlias ?? this.accountAlias,
      authMethod: authMethod ?? this.authMethod,
      usernameOrAccount: usernameOrAccount ?? this.usernameOrAccount,
      encryptedPassword: encryptedPassword ?? this.encryptedPassword,
      passwordStrengthScore:
          passwordStrengthScore ?? this.passwordStrengthScore,
      passwordHashFingerprint:
          passwordHashFingerprint ?? this.passwordHashFingerprint,
      totpSecret: totpSecret ?? this.totpSecret,
      totpDigits: totpDigits ?? this.totpDigits,
      totpPeriod: totpPeriod ?? this.totpPeriod,
      securityQuestionsJson:
          securityQuestionsJson ?? this.securityQuestionsJson,
      expireAt: expireAt ?? this.expireAt,
      notes: notes ?? this.notes,
      passwordUpdatedAt: passwordUpdatedAt ?? this.passwordUpdatedAt,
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
    if (appGroupId.present) {
      map['app_group_id'] = Variable<String>(appGroupId.value);
    }
    if (accountAlias.present) {
      map['account_alias'] = Variable<String>(accountAlias.value);
    }
    if (authMethod.present) {
      map['auth_method'] = Variable<String>(authMethod.value);
    }
    if (usernameOrAccount.present) {
      map['username_or_account'] = Variable<String>(usernameOrAccount.value);
    }
    if (encryptedPassword.present) {
      map['encrypted_password'] = Variable<String>(encryptedPassword.value);
    }
    if (passwordStrengthScore.present) {
      map['password_strength_score'] = Variable<int>(
        passwordStrengthScore.value,
      );
    }
    if (passwordHashFingerprint.present) {
      map['password_hash_fingerprint'] = Variable<String>(
        passwordHashFingerprint.value,
      );
    }
    if (totpSecret.present) {
      map['totp_secret'] = Variable<String>(totpSecret.value);
    }
    if (totpDigits.present) {
      map['totp_digits'] = Variable<int>(totpDigits.value);
    }
    if (totpPeriod.present) {
      map['totp_period'] = Variable<int>(totpPeriod.value);
    }
    if (securityQuestionsJson.present) {
      map['security_questions_json'] = Variable<String>(
        securityQuestionsJson.value,
      );
    }
    if (expireAt.present) {
      map['expire_at'] = Variable<int>(expireAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (passwordUpdatedAt.present) {
      map['password_updated_at'] = Variable<int>(passwordUpdatedAt.value);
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
    return (StringBuffer('AccountEntriesCompanion(')
          ..write('id: $id, ')
          ..write('appGroupId: $appGroupId, ')
          ..write('accountAlias: $accountAlias, ')
          ..write('authMethod: $authMethod, ')
          ..write('usernameOrAccount: $usernameOrAccount, ')
          ..write('encryptedPassword: $encryptedPassword, ')
          ..write('passwordStrengthScore: $passwordStrengthScore, ')
          ..write('passwordHashFingerprint: $passwordHashFingerprint, ')
          ..write('totpSecret: $totpSecret, ')
          ..write('totpDigits: $totpDigits, ')
          ..write('totpPeriod: $totpPeriod, ')
          ..write('securityQuestionsJson: $securityQuestionsJson, ')
          ..write('expireAt: $expireAt, ')
          ..write('notes: $notes, ')
          ..write('passwordUpdatedAt: $passwordUpdatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountPassportLinksTable extends AccountPassportLinks
    with TableInfo<$AccountPassportLinksTable, AccountPassportLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountPassportLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountEntryIdMeta = const VerificationMeta(
    'accountEntryId',
  );
  @override
  late final GeneratedColumn<String> accountEntryId = GeneratedColumn<String>(
    'account_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES account_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _passportIdMeta = const VerificationMeta(
    'passportId',
  );
  @override
  late final GeneratedColumn<String> passportId = GeneratedColumn<String>(
    'passport_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES identity_passports (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _relationTypeMeta = const VerificationMeta(
    'relationType',
  );
  @override
  late final GeneratedColumn<String> relationType = GeneratedColumn<String>(
    'relation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PRIMARY_LOGIN'),
  );
  static const VerificationMeta _isUnlinkedMeta = const VerificationMeta(
    'isUnlinked',
  );
  @override
  late final GeneratedColumn<int> isUnlinked = GeneratedColumn<int>(
    'is_unlinked',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unlinkedAtMeta = const VerificationMeta(
    'unlinkedAt',
  );
  @override
  late final GeneratedColumn<int> unlinkedAt = GeneratedColumn<int>(
    'unlinked_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountEntryId,
    passportId,
    relationType,
    isUnlinked,
    unlinkedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_passport_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountPassportLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_entry_id')) {
      context.handle(
        _accountEntryIdMeta,
        accountEntryId.isAcceptableOrUnknown(
          data['account_entry_id']!,
          _accountEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountEntryIdMeta);
    }
    if (data.containsKey('passport_id')) {
      context.handle(
        _passportIdMeta,
        passportId.isAcceptableOrUnknown(data['passport_id']!, _passportIdMeta),
      );
    } else if (isInserting) {
      context.missing(_passportIdMeta);
    }
    if (data.containsKey('relation_type')) {
      context.handle(
        _relationTypeMeta,
        relationType.isAcceptableOrUnknown(
          data['relation_type']!,
          _relationTypeMeta,
        ),
      );
    }
    if (data.containsKey('is_unlinked')) {
      context.handle(
        _isUnlinkedMeta,
        isUnlinked.isAcceptableOrUnknown(data['is_unlinked']!, _isUnlinkedMeta),
      );
    }
    if (data.containsKey('unlinked_at')) {
      context.handle(
        _unlinkedAtMeta,
        unlinkedAt.isAcceptableOrUnknown(data['unlinked_at']!, _unlinkedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {accountEntryId, passportId, relationType},
  ];
  @override
  AccountPassportLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountPassportLinkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_entry_id'],
      )!,
      passportId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}passport_id'],
      )!,
      relationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relation_type'],
      )!,
      isUnlinked: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_unlinked'],
      )!,
      unlinkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlinked_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AccountPassportLinksTable createAlias(String alias) {
    return $AccountPassportLinksTable(attachedDatabase, alias);
  }
}

class AccountPassportLinkRow extends DataClass
    implements Insertable<AccountPassportLinkRow> {
  final String id;
  final String accountEntryId;
  final String passportId;

  /// `PRIMARY_LOGIN` / `RECOVERY_BINDING` / `OAUTH_GRANT`
  final String relationType;
  final int isUnlinked;
  final int? unlinkedAt;
  final int createdAt;
  const AccountPassportLinkRow({
    required this.id,
    required this.accountEntryId,
    required this.passportId,
    required this.relationType,
    required this.isUnlinked,
    this.unlinkedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_entry_id'] = Variable<String>(accountEntryId);
    map['passport_id'] = Variable<String>(passportId);
    map['relation_type'] = Variable<String>(relationType);
    map['is_unlinked'] = Variable<int>(isUnlinked);
    if (!nullToAbsent || unlinkedAt != null) {
      map['unlinked_at'] = Variable<int>(unlinkedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AccountPassportLinksCompanion toCompanion(bool nullToAbsent) {
    return AccountPassportLinksCompanion(
      id: Value(id),
      accountEntryId: Value(accountEntryId),
      passportId: Value(passportId),
      relationType: Value(relationType),
      isUnlinked: Value(isUnlinked),
      unlinkedAt: unlinkedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlinkedAt),
      createdAt: Value(createdAt),
    );
  }

  factory AccountPassportLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountPassportLinkRow(
      id: serializer.fromJson<String>(json['id']),
      accountEntryId: serializer.fromJson<String>(json['accountEntryId']),
      passportId: serializer.fromJson<String>(json['passportId']),
      relationType: serializer.fromJson<String>(json['relationType']),
      isUnlinked: serializer.fromJson<int>(json['isUnlinked']),
      unlinkedAt: serializer.fromJson<int?>(json['unlinkedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountEntryId': serializer.toJson<String>(accountEntryId),
      'passportId': serializer.toJson<String>(passportId),
      'relationType': serializer.toJson<String>(relationType),
      'isUnlinked': serializer.toJson<int>(isUnlinked),
      'unlinkedAt': serializer.toJson<int?>(unlinkedAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AccountPassportLinkRow copyWith({
    String? id,
    String? accountEntryId,
    String? passportId,
    String? relationType,
    int? isUnlinked,
    Value<int?> unlinkedAt = const Value.absent(),
    int? createdAt,
  }) => AccountPassportLinkRow(
    id: id ?? this.id,
    accountEntryId: accountEntryId ?? this.accountEntryId,
    passportId: passportId ?? this.passportId,
    relationType: relationType ?? this.relationType,
    isUnlinked: isUnlinked ?? this.isUnlinked,
    unlinkedAt: unlinkedAt.present ? unlinkedAt.value : this.unlinkedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  AccountPassportLinkRow copyWithCompanion(AccountPassportLinksCompanion data) {
    return AccountPassportLinkRow(
      id: data.id.present ? data.id.value : this.id,
      accountEntryId: data.accountEntryId.present
          ? data.accountEntryId.value
          : this.accountEntryId,
      passportId: data.passportId.present
          ? data.passportId.value
          : this.passportId,
      relationType: data.relationType.present
          ? data.relationType.value
          : this.relationType,
      isUnlinked: data.isUnlinked.present
          ? data.isUnlinked.value
          : this.isUnlinked,
      unlinkedAt: data.unlinkedAt.present
          ? data.unlinkedAt.value
          : this.unlinkedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountPassportLinkRow(')
          ..write('id: $id, ')
          ..write('accountEntryId: $accountEntryId, ')
          ..write('passportId: $passportId, ')
          ..write('relationType: $relationType, ')
          ..write('isUnlinked: $isUnlinked, ')
          ..write('unlinkedAt: $unlinkedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountEntryId,
    passportId,
    relationType,
    isUnlinked,
    unlinkedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountPassportLinkRow &&
          other.id == this.id &&
          other.accountEntryId == this.accountEntryId &&
          other.passportId == this.passportId &&
          other.relationType == this.relationType &&
          other.isUnlinked == this.isUnlinked &&
          other.unlinkedAt == this.unlinkedAt &&
          other.createdAt == this.createdAt);
}

class AccountPassportLinksCompanion
    extends UpdateCompanion<AccountPassportLinkRow> {
  final Value<String> id;
  final Value<String> accountEntryId;
  final Value<String> passportId;
  final Value<String> relationType;
  final Value<int> isUnlinked;
  final Value<int?> unlinkedAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const AccountPassportLinksCompanion({
    this.id = const Value.absent(),
    this.accountEntryId = const Value.absent(),
    this.passportId = const Value.absent(),
    this.relationType = const Value.absent(),
    this.isUnlinked = const Value.absent(),
    this.unlinkedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountPassportLinksCompanion.insert({
    required String id,
    required String accountEntryId,
    required String passportId,
    this.relationType = const Value.absent(),
    this.isUnlinked = const Value.absent(),
    this.unlinkedAt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountEntryId = Value(accountEntryId),
       passportId = Value(passportId),
       createdAt = Value(createdAt);
  static Insertable<AccountPassportLinkRow> custom({
    Expression<String>? id,
    Expression<String>? accountEntryId,
    Expression<String>? passportId,
    Expression<String>? relationType,
    Expression<int>? isUnlinked,
    Expression<int>? unlinkedAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountEntryId != null) 'account_entry_id': accountEntryId,
      if (passportId != null) 'passport_id': passportId,
      if (relationType != null) 'relation_type': relationType,
      if (isUnlinked != null) 'is_unlinked': isUnlinked,
      if (unlinkedAt != null) 'unlinked_at': unlinkedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountPassportLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? accountEntryId,
    Value<String>? passportId,
    Value<String>? relationType,
    Value<int>? isUnlinked,
    Value<int?>? unlinkedAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return AccountPassportLinksCompanion(
      id: id ?? this.id,
      accountEntryId: accountEntryId ?? this.accountEntryId,
      passportId: passportId ?? this.passportId,
      relationType: relationType ?? this.relationType,
      isUnlinked: isUnlinked ?? this.isUnlinked,
      unlinkedAt: unlinkedAt ?? this.unlinkedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountEntryId.present) {
      map['account_entry_id'] = Variable<String>(accountEntryId.value);
    }
    if (passportId.present) {
      map['passport_id'] = Variable<String>(passportId.value);
    }
    if (relationType.present) {
      map['relation_type'] = Variable<String>(relationType.value);
    }
    if (isUnlinked.present) {
      map['is_unlinked'] = Variable<int>(isUnlinked.value);
    }
    if (unlinkedAt.present) {
      map['unlinked_at'] = Variable<int>(unlinkedAt.value);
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
    return (StringBuffer('AccountPassportLinksCompanion(')
          ..write('id: $id, ')
          ..write('accountEntryId: $accountEntryId, ')
          ..write('passportId: $passportId, ')
          ..write('relationType: $relationType, ')
          ..write('isUnlinked: $isUnlinked, ')
          ..write('unlinkedAt: $unlinkedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SecurityAuditLogsTable extends SecurityAuditLogs
    with TableInfo<$SecurityAuditLogsTable, SecurityAuditLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SecurityAuditLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INFO'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventType,
    subjectId,
    detail,
    severity,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'security_audit_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SecurityAuditLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SecurityAuditLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SecurityAuditLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      ),
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SecurityAuditLogsTable createAlias(String alias) {
    return $SecurityAuditLogsTable(attachedDatabase, alias);
  }
}

class SecurityAuditLogRow extends DataClass
    implements Insertable<SecurityAuditLogRow> {
  final String id;
  final String eventType;
  final String? subjectId;
  final String? detail;
  final String severity;
  final int createdAt;
  const SecurityAuditLogRow({
    required this.id,
    required this.eventType,
    this.subjectId,
    this.detail,
    required this.severity,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || subjectId != null) {
      map['subject_id'] = Variable<String>(subjectId);
    }
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    map['severity'] = Variable<String>(severity);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SecurityAuditLogsCompanion toCompanion(bool nullToAbsent) {
    return SecurityAuditLogsCompanion(
      id: Value(id),
      eventType: Value(eventType),
      subjectId: subjectId == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectId),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
      severity: Value(severity),
      createdAt: Value(createdAt),
    );
  }

  factory SecurityAuditLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SecurityAuditLogRow(
      id: serializer.fromJson<String>(json['id']),
      eventType: serializer.fromJson<String>(json['eventType']),
      subjectId: serializer.fromJson<String?>(json['subjectId']),
      detail: serializer.fromJson<String?>(json['detail']),
      severity: serializer.fromJson<String>(json['severity']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventType': serializer.toJson<String>(eventType),
      'subjectId': serializer.toJson<String?>(subjectId),
      'detail': serializer.toJson<String?>(detail),
      'severity': serializer.toJson<String>(severity),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  SecurityAuditLogRow copyWith({
    String? id,
    String? eventType,
    Value<String?> subjectId = const Value.absent(),
    Value<String?> detail = const Value.absent(),
    String? severity,
    int? createdAt,
  }) => SecurityAuditLogRow(
    id: id ?? this.id,
    eventType: eventType ?? this.eventType,
    subjectId: subjectId.present ? subjectId.value : this.subjectId,
    detail: detail.present ? detail.value : this.detail,
    severity: severity ?? this.severity,
    createdAt: createdAt ?? this.createdAt,
  );
  SecurityAuditLogRow copyWithCompanion(SecurityAuditLogsCompanion data) {
    return SecurityAuditLogRow(
      id: data.id.present ? data.id.value : this.id,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      detail: data.detail.present ? data.detail.value : this.detail,
      severity: data.severity.present ? data.severity.value : this.severity,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SecurityAuditLogRow(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('subjectId: $subjectId, ')
          ..write('detail: $detail, ')
          ..write('severity: $severity, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, eventType, subjectId, detail, severity, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SecurityAuditLogRow &&
          other.id == this.id &&
          other.eventType == this.eventType &&
          other.subjectId == this.subjectId &&
          other.detail == this.detail &&
          other.severity == this.severity &&
          other.createdAt == this.createdAt);
}

class SecurityAuditLogsCompanion extends UpdateCompanion<SecurityAuditLogRow> {
  final Value<String> id;
  final Value<String> eventType;
  final Value<String?> subjectId;
  final Value<String?> detail;
  final Value<String> severity;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SecurityAuditLogsCompanion({
    this.id = const Value.absent(),
    this.eventType = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.detail = const Value.absent(),
    this.severity = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SecurityAuditLogsCompanion.insert({
    required String id,
    required String eventType,
    this.subjectId = const Value.absent(),
    this.detail = const Value.absent(),
    this.severity = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventType = Value(eventType),
       createdAt = Value(createdAt);
  static Insertable<SecurityAuditLogRow> custom({
    Expression<String>? id,
    Expression<String>? eventType,
    Expression<String>? subjectId,
    Expression<String>? detail,
    Expression<String>? severity,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventType != null) 'event_type': eventType,
      if (subjectId != null) 'subject_id': subjectId,
      if (detail != null) 'detail': detail,
      if (severity != null) 'severity': severity,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SecurityAuditLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? eventType,
    Value<String?>? subjectId,
    Value<String?>? detail,
    Value<String>? severity,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return SecurityAuditLogsCompanion(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      subjectId: subjectId ?? this.subjectId,
      detail: detail ?? this.detail,
      severity: severity ?? this.severity,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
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
    return (StringBuffer('SecurityAuditLogsCompanion(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('subjectId: $subjectId, ')
          ..write('detail: $detail, ')
          ..write('severity: $severity, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$VaultDatabase extends GeneratedDatabase {
  _$VaultDatabase(QueryExecutor e) : super(e);
  $VaultDatabaseManager get managers => $VaultDatabaseManager(this);
  late final $VaultMetaTable vaultMeta = $VaultMetaTable(this);
  late final $IdentityPassportsTable identityPassports =
      $IdentityPassportsTable(this);
  late final $AppGroupsTable appGroups = $AppGroupsTable(this);
  late final $AccountEntriesTable accountEntries = $AccountEntriesTable(this);
  late final $AccountPassportLinksTable accountPassportLinks =
      $AccountPassportLinksTable(this);
  late final $SecurityAuditLogsTable securityAuditLogs =
      $SecurityAuditLogsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    vaultMeta,
    identityPassports,
    appGroups,
    accountEntries,
    accountPassportLinks,
    securityAuditLogs,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'app_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('account_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'account_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('account_passport_links', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'identity_passports',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('account_passport_links', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$VaultMetaTableCreateCompanionBuilder = VaultMetaCompanion Function({
  Value<int> id,
  Value<int> schemaVersion,
  required String kdfSalt,
  Value<int> biometricEnabled,
  Value<int> autoLockSeconds,
  Value<int> clipboardClearSeconds,
  Value<String?> autoBackupUri,
  Value<String?> lastCdnManifestEtag,
  Value<String?> lastCdnVersionNotified,
  required int createdAt,
  required int updatedAt,
});
typedef $$VaultMetaTableUpdateCompanionBuilder = VaultMetaCompanion Function({
  Value<int> id,
  Value<int> schemaVersion,
  Value<String> kdfSalt,
  Value<int> biometricEnabled,
  Value<int> autoLockSeconds,
  Value<int> clipboardClearSeconds,
  Value<String?> autoBackupUri,
  Value<String?> lastCdnManifestEtag,
  Value<String?> lastCdnVersionNotified,
  Value<int> createdAt,
  Value<int> updatedAt,
});

class $$VaultMetaTableFilterComposer
    extends Composer<_$VaultDatabase, $VaultMetaTable> {
  $$VaultMetaTableFilterComposer({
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

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kdfSalt => $composableBuilder(
    column: $table.kdfSalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get biometricEnabled => $composableBuilder(
    column: $table.biometricEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get autoLockSeconds => $composableBuilder(
    column: $table.autoLockSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clipboardClearSeconds => $composableBuilder(
    column: $table.clipboardClearSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autoBackupUri => $composableBuilder(
    column: $table.autoBackupUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastCdnManifestEtag => $composableBuilder(
    column: $table.lastCdnManifestEtag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastCdnVersionNotified => $composableBuilder(
    column: $table.lastCdnVersionNotified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VaultMetaTableOrderingComposer
    extends Composer<_$VaultDatabase, $VaultMetaTable> {
  $$VaultMetaTableOrderingComposer({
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

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kdfSalt => $composableBuilder(
    column: $table.kdfSalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get biometricEnabled => $composableBuilder(
    column: $table.biometricEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoLockSeconds => $composableBuilder(
    column: $table.autoLockSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clipboardClearSeconds => $composableBuilder(
    column: $table.clipboardClearSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autoBackupUri => $composableBuilder(
    column: $table.autoBackupUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCdnManifestEtag => $composableBuilder(
    column: $table.lastCdnManifestEtag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCdnVersionNotified => $composableBuilder(
    column: $table.lastCdnVersionNotified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VaultMetaTableAnnotationComposer
    extends Composer<_$VaultDatabase, $VaultMetaTable> {
  $$VaultMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kdfSalt =>
      $composableBuilder(column: $table.kdfSalt, builder: (column) => column);

  GeneratedColumn<int> get biometricEnabled => $composableBuilder(
    column: $table.biometricEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get autoLockSeconds => $composableBuilder(
    column: $table.autoLockSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get clipboardClearSeconds => $composableBuilder(
    column: $table.clipboardClearSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get autoBackupUri => $composableBuilder(
    column: $table.autoBackupUri,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastCdnManifestEtag => $composableBuilder(
    column: $table.lastCdnManifestEtag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastCdnVersionNotified => $composableBuilder(
    column: $table.lastCdnVersionNotified,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$VaultMetaTableTableManager
    extends
        RootTableManager<
          _$VaultDatabase,
          $VaultMetaTable,
          VaultMetaRow,
          $$VaultMetaTableFilterComposer,
          $$VaultMetaTableOrderingComposer,
          $$VaultMetaTableAnnotationComposer,
          $$VaultMetaTableCreateCompanionBuilder,
          $$VaultMetaTableUpdateCompanionBuilder,
          (
            VaultMetaRow,
            BaseReferences<_$VaultDatabase, $VaultMetaTable, VaultMetaRow>,
          ),
          VaultMetaRow,
          PrefetchHooks Function()
        > {
  $$VaultMetaTableTableManager(_$VaultDatabase db, $VaultMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaultMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaultMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaultMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> kdfSalt = const Value.absent(),
                Value<int> biometricEnabled = const Value.absent(),
                Value<int> autoLockSeconds = const Value.absent(),
                Value<int> clipboardClearSeconds = const Value.absent(),
                Value<String?> autoBackupUri = const Value.absent(),
                Value<String?> lastCdnManifestEtag = const Value.absent(),
                Value<String?> lastCdnVersionNotified = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => VaultMetaCompanion(
                id: id,
                schemaVersion: schemaVersion,
                kdfSalt: kdfSalt,
                biometricEnabled: biometricEnabled,
                autoLockSeconds: autoLockSeconds,
                clipboardClearSeconds: clipboardClearSeconds,
                autoBackupUri: autoBackupUri,
                lastCdnManifestEtag: lastCdnManifestEtag,
                lastCdnVersionNotified: lastCdnVersionNotified,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required String kdfSalt,
                Value<int> biometricEnabled = const Value.absent(),
                Value<int> autoLockSeconds = const Value.absent(),
                Value<int> clipboardClearSeconds = const Value.absent(),
                Value<String?> autoBackupUri = const Value.absent(),
                Value<String?> lastCdnManifestEtag = const Value.absent(),
                Value<String?> lastCdnVersionNotified = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => VaultMetaCompanion.insert(
                id: id,
                schemaVersion: schemaVersion,
                kdfSalt: kdfSalt,
                biometricEnabled: biometricEnabled,
                autoLockSeconds: autoLockSeconds,
                clipboardClearSeconds: clipboardClearSeconds,
                autoBackupUri: autoBackupUri,
                lastCdnManifestEtag: lastCdnManifestEtag,
                lastCdnVersionNotified: lastCdnVersionNotified,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VaultMetaTable, VaultMetaRow>(table),
                  BaseReferences<
                    _$VaultDatabase,
                    $VaultMetaTable,
                    VaultMetaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaultMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$VaultDatabase,
      $VaultMetaTable,
      VaultMetaRow,
      $$VaultMetaTableFilterComposer,
      $$VaultMetaTableOrderingComposer,
      $$VaultMetaTableAnnotationComposer,
      $$VaultMetaTableCreateCompanionBuilder,
      $$VaultMetaTableUpdateCompanionBuilder,
      (
        VaultMetaRow,
        BaseReferences<_$VaultDatabase, $VaultMetaTable, VaultMetaRow>,
      ),
      VaultMetaRow,
      PrefetchHooks Function()
    >;
typedef $$IdentityPassportsTableCreateCompanionBuilder =
    IdentityPassportsCompanion Function({
      required String id,
      required String passportType,
      required String displayName,
      required String identifierValue,
      required String accentColorHex,
      Value<int> is2faProtected,
      Value<String> migrationStatus,
      Value<String?> notes,
      Value<int> sortOrder,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$IdentityPassportsTableUpdateCompanionBuilder =
    IdentityPassportsCompanion Function({
      Value<String> id,
      Value<String> passportType,
      Value<String> displayName,
      Value<String> identifierValue,
      Value<String> accentColorHex,
      Value<int> is2faProtected,
      Value<String> migrationStatus,
      Value<String?> notes,
      Value<int> sortOrder,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$IdentityPassportsTableReferences
    extends
        BaseReferences<_$VaultDatabase, $IdentityPassportsTable, PassportRow> {
  $$IdentityPassportsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $AccountPassportLinksTable,
    List<AccountPassportLinkRow>
  >
  _accountPassportLinksRefsTable(_$VaultDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.accountPassportLinks,
        aliasName:
            'identity_passports__id__account_passport_links__passport_id',
      );

  $$AccountPassportLinksTableProcessedTableManager
  get accountPassportLinksRefs {
    final manager = $$AccountPassportLinksTableTableManager(
      $_db,
      $_db.accountPassportLinks,
    ).filter((f) => f.passportId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _accountPassportLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IdentityPassportsTableFilterComposer
    extends Composer<_$VaultDatabase, $IdentityPassportsTable> {
  $$IdentityPassportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passportType => $composableBuilder(
    column: $table.passportType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get identifierValue => $composableBuilder(
    column: $table.identifierValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get is2faProtected => $composableBuilder(
    column: $table.is2faProtected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get migrationStatus => $composableBuilder(
    column: $table.migrationStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> accountPassportLinksRefs(
    Expression<bool> Function($$AccountPassportLinksTableFilterComposer f) f,
  ) {
    final $$AccountPassportLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accountPassportLinks,
      getReferencedColumn: (t) => t.passportId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountPassportLinksTableFilterComposer(
            $db: $db,
            $table: $db.accountPassportLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IdentityPassportsTableOrderingComposer
    extends Composer<_$VaultDatabase, $IdentityPassportsTable> {
  $$IdentityPassportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passportType => $composableBuilder(
    column: $table.passportType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get identifierValue => $composableBuilder(
    column: $table.identifierValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get is2faProtected => $composableBuilder(
    column: $table.is2faProtected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get migrationStatus => $composableBuilder(
    column: $table.migrationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IdentityPassportsTableAnnotationComposer
    extends Composer<_$VaultDatabase, $IdentityPassportsTable> {
  $$IdentityPassportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get passportType => $composableBuilder(
    column: $table.passportType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get identifierValue => $composableBuilder(
    column: $table.identifierValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get is2faProtected => $composableBuilder(
    column: $table.is2faProtected,
    builder: (column) => column,
  );

  GeneratedColumn<String> get migrationStatus => $composableBuilder(
    column: $table.migrationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> accountPassportLinksRefs<T extends Object>(
    Expression<T> Function($$AccountPassportLinksTableAnnotationComposer a) f,
  ) {
    final $$AccountPassportLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.accountPassportLinks,
          getReferencedColumn: (t) => t.passportId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AccountPassportLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.accountPassportLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$IdentityPassportsTableTableManager
    extends
        RootTableManager<
          _$VaultDatabase,
          $IdentityPassportsTable,
          PassportRow,
          $$IdentityPassportsTableFilterComposer,
          $$IdentityPassportsTableOrderingComposer,
          $$IdentityPassportsTableAnnotationComposer,
          $$IdentityPassportsTableCreateCompanionBuilder,
          $$IdentityPassportsTableUpdateCompanionBuilder,
          (PassportRow, $$IdentityPassportsTableReferences),
          PassportRow,
          PrefetchHooks Function({bool accountPassportLinksRefs})
        > {
  $$IdentityPassportsTableTableManager(
    _$VaultDatabase db,
    $IdentityPassportsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IdentityPassportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IdentityPassportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IdentityPassportsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> passportType = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> identifierValue = const Value.absent(),
                Value<String> accentColorHex = const Value.absent(),
                Value<int> is2faProtected = const Value.absent(),
                Value<String> migrationStatus = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IdentityPassportsCompanion(
                id: id,
                passportType: passportType,
                displayName: displayName,
                identifierValue: identifierValue,
                accentColorHex: accentColorHex,
                is2faProtected: is2faProtected,
                migrationStatus: migrationStatus,
                notes: notes,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String passportType,
                required String displayName,
                required String identifierValue,
                required String accentColorHex,
                Value<int> is2faProtected = const Value.absent(),
                Value<String> migrationStatus = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => IdentityPassportsCompanion.insert(
                id: id,
                passportType: passportType,
                displayName: displayName,
                identifierValue: identifierValue,
                accentColorHex: accentColorHex,
                is2faProtected: is2faProtected,
                migrationStatus: migrationStatus,
                notes: notes,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IdentityPassportsTable, PassportRow>(table),
                  $$IdentityPassportsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountPassportLinksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (accountPassportLinksRefs) db.accountPassportLinks,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (accountPassportLinksRefs)
                    await $_getPrefetchedDataByColumns<
                      PassportRow,
                      $IdentityPassportsTable,
                      AccountPassportLinkRow,
                      $AccountPassportLinksTable
                    >(
                      currentTable: table,
                      referencedTable: $$IdentityPassportsTableReferences
                          ._accountPassportLinksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$IdentityPassportsTableReferences(
                            db,
                            table,
                            p0,
                          ).accountPassportLinksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'passport_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$IdentityPassportsTableProcessedTableManager =
    ProcessedTableManager<
      _$VaultDatabase,
      $IdentityPassportsTable,
      PassportRow,
      $$IdentityPassportsTableFilterComposer,
      $$IdentityPassportsTableOrderingComposer,
      $$IdentityPassportsTableAnnotationComposer,
      $$IdentityPassportsTableCreateCompanionBuilder,
      $$IdentityPassportsTableUpdateCompanionBuilder,
      (PassportRow, $$IdentityPassportsTableReferences),
      PassportRow,
      PrefetchHooks Function({bool accountPassportLinksRefs})
    >;
typedef $$AppGroupsTableCreateCompanionBuilder = AppGroupsCompanion Function({
  required String id,
  required String appName,
  Value<String?> packageName,
  Value<String?> websiteUrl,
  Value<String> iconSourceType,
  Value<String?> iconRef,
  Value<String> dominantColorHex,
  Value<int> isPinned,
  Value<int> sortOrder,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$AppGroupsTableUpdateCompanionBuilder = AppGroupsCompanion Function({
  Value<String> id,
  Value<String> appName,
  Value<String?> packageName,
  Value<String?> websiteUrl,
  Value<String> iconSourceType,
  Value<String?> iconRef,
  Value<String> dominantColorHex,
  Value<int> isPinned,
  Value<int> sortOrder,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$AppGroupsTableReferences
    extends BaseReferences<_$VaultDatabase, $AppGroupsTable, AppGroupRow> {
  $$AppGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AccountEntriesTable, List<AccountEntryRow>>
  _accountEntriesRefsTable(_$VaultDatabase db) => MultiTypedResultKey.fromTable(
    db.accountEntries,
    aliasName: 'app_groups__id__account_entries__app_group_id',
  );

  $$AccountEntriesTableProcessedTableManager get accountEntriesRefs {
    final manager = $$AccountEntriesTableTableManager(
      $_db,
      $_db.accountEntries,
    ).filter((f) => f.appGroupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_accountEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AppGroupsTableFilterComposer
    extends Composer<_$VaultDatabase, $AppGroupsTable> {
  $$AppGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appName => $composableBuilder(
    column: $table.appName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get websiteUrl => $composableBuilder(
    column: $table.websiteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconSourceType => $composableBuilder(
    column: $table.iconSourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconRef => $composableBuilder(
    column: $table.iconRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dominantColorHex => $composableBuilder(
    column: $table.dominantColorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> accountEntriesRefs(
    Expression<bool> Function($$AccountEntriesTableFilterComposer f) f,
  ) {
    final $$AccountEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accountEntries,
      getReferencedColumn: (t) => t.appGroupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountEntriesTableFilterComposer(
            $db: $db,
            $table: $db.accountEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AppGroupsTableOrderingComposer
    extends Composer<_$VaultDatabase, $AppGroupsTable> {
  $$AppGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appName => $composableBuilder(
    column: $table.appName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get websiteUrl => $composableBuilder(
    column: $table.websiteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconSourceType => $composableBuilder(
    column: $table.iconSourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconRef => $composableBuilder(
    column: $table.iconRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dominantColorHex => $composableBuilder(
    column: $table.dominantColorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppGroupsTableAnnotationComposer
    extends Composer<_$VaultDatabase, $AppGroupsTable> {
  $$AppGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get appName =>
      $composableBuilder(column: $table.appName, builder: (column) => column);

  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get websiteUrl => $composableBuilder(
    column: $table.websiteUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconSourceType => $composableBuilder(
    column: $table.iconSourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconRef =>
      $composableBuilder(column: $table.iconRef, builder: (column) => column);

  GeneratedColumn<String> get dominantColorHex => $composableBuilder(
    column: $table.dominantColorHex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> accountEntriesRefs<T extends Object>(
    Expression<T> Function($$AccountEntriesTableAnnotationComposer a) f,
  ) {
    final $$AccountEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accountEntries,
      getReferencedColumn: (t) => t.appGroupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.accountEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AppGroupsTableTableManager
    extends
        RootTableManager<
          _$VaultDatabase,
          $AppGroupsTable,
          AppGroupRow,
          $$AppGroupsTableFilterComposer,
          $$AppGroupsTableOrderingComposer,
          $$AppGroupsTableAnnotationComposer,
          $$AppGroupsTableCreateCompanionBuilder,
          $$AppGroupsTableUpdateCompanionBuilder,
          (AppGroupRow, $$AppGroupsTableReferences),
          AppGroupRow,
          PrefetchHooks Function({bool accountEntriesRefs})
        > {
  $$AppGroupsTableTableManager(_$VaultDatabase db, $AppGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> appName = const Value.absent(),
                Value<String?> packageName = const Value.absent(),
                Value<String?> websiteUrl = const Value.absent(),
                Value<String> iconSourceType = const Value.absent(),
                Value<String?> iconRef = const Value.absent(),
                Value<String> dominantColorHex = const Value.absent(),
                Value<int> isPinned = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppGroupsCompanion(
                id: id,
                appName: appName,
                packageName: packageName,
                websiteUrl: websiteUrl,
                iconSourceType: iconSourceType,
                iconRef: iconRef,
                dominantColorHex: dominantColorHex,
                isPinned: isPinned,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String appName,
                Value<String?> packageName = const Value.absent(),
                Value<String?> websiteUrl = const Value.absent(),
                Value<String> iconSourceType = const Value.absent(),
                Value<String?> iconRef = const Value.absent(),
                Value<String> dominantColorHex = const Value.absent(),
                Value<int> isPinned = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppGroupsCompanion.insert(
                id: id,
                appName: appName,
                packageName: packageName,
                websiteUrl: websiteUrl,
                iconSourceType: iconSourceType,
                iconRef: iconRef,
                dominantColorHex: dominantColorHex,
                isPinned: isPinned,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppGroupsTable, AppGroupRow>(table),
                  $$AppGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (accountEntriesRefs) db.accountEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (accountEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      AppGroupRow,
                      $AppGroupsTable,
                      AccountEntryRow,
                      $AccountEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$AppGroupsTableReferences
                          ._accountEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AppGroupsTableReferences(
                            db,
                            table,
                            p0,
                          ).accountEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'app_group_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AppGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$VaultDatabase,
      $AppGroupsTable,
      AppGroupRow,
      $$AppGroupsTableFilterComposer,
      $$AppGroupsTableOrderingComposer,
      $$AppGroupsTableAnnotationComposer,
      $$AppGroupsTableCreateCompanionBuilder,
      $$AppGroupsTableUpdateCompanionBuilder,
      (AppGroupRow, $$AppGroupsTableReferences),
      AppGroupRow,
      PrefetchHooks Function({bool accountEntriesRefs})
    >;
typedef $$AccountEntriesTableCreateCompanionBuilder =
    AccountEntriesCompanion Function({
      required String id,
      required String appGroupId,
      Value<String> accountAlias,
      required String authMethod,
      Value<String?> usernameOrAccount,
      Value<String?> encryptedPassword,
      Value<int?> passwordStrengthScore,
      Value<String?> passwordHashFingerprint,
      Value<String?> totpSecret,
      Value<int> totpDigits,
      Value<int> totpPeriod,
      Value<String?> securityQuestionsJson,
      Value<int?> expireAt,
      Value<String?> notes,
      required int passwordUpdatedAt,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AccountEntriesTableUpdateCompanionBuilder =
    AccountEntriesCompanion Function({
      Value<String> id,
      Value<String> appGroupId,
      Value<String> accountAlias,
      Value<String> authMethod,
      Value<String?> usernameOrAccount,
      Value<String?> encryptedPassword,
      Value<int?> passwordStrengthScore,
      Value<String?> passwordHashFingerprint,
      Value<String?> totpSecret,
      Value<int> totpDigits,
      Value<int> totpPeriod,
      Value<String?> securityQuestionsJson,
      Value<int?> expireAt,
      Value<String?> notes,
      Value<int> passwordUpdatedAt,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$AccountEntriesTableReferences
    extends
        BaseReferences<_$VaultDatabase, $AccountEntriesTable, AccountEntryRow> {
  $$AccountEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AppGroupsTable _appGroupIdTable(_$VaultDatabase db) =>
      db.appGroups.createAlias('account_entries__app_group_id__app_groups__id');

  $$AppGroupsTableProcessedTableManager get appGroupId {
    final $_column = $_itemColumn<String>('app_group_id')!;

    final manager = $$AppGroupsTableTableManager(
      $_db,
      $_db.appGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appGroupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $AccountPassportLinksTable,
    List<AccountPassportLinkRow>
  >
  _accountPassportLinksRefsTable(_$VaultDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.accountPassportLinks,
        aliasName:
            'account_entries__id__account_passport_links__account_entry_id',
      );

  $$AccountPassportLinksTableProcessedTableManager
  get accountPassportLinksRefs {
    final manager = $$AccountPassportLinksTableTableManager(
      $_db,
      $_db.accountPassportLinks,
    ).filter((f) => f.accountEntryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _accountPassportLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountEntriesTableFilterComposer
    extends Composer<_$VaultDatabase, $AccountEntriesTable> {
  $$AccountEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountAlias => $composableBuilder(
    column: $table.accountAlias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authMethod => $composableBuilder(
    column: $table.authMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usernameOrAccount => $composableBuilder(
    column: $table.usernameOrAccount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encryptedPassword => $composableBuilder(
    column: $table.encryptedPassword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get passwordStrengthScore => $composableBuilder(
    column: $table.passwordStrengthScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHashFingerprint => $composableBuilder(
    column: $table.passwordHashFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get totpSecret => $composableBuilder(
    column: $table.totpSecret,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totpDigits => $composableBuilder(
    column: $table.totpDigits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totpPeriod => $composableBuilder(
    column: $table.totpPeriod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get securityQuestionsJson => $composableBuilder(
    column: $table.securityQuestionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expireAt => $composableBuilder(
    column: $table.expireAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get passwordUpdatedAt => $composableBuilder(
    column: $table.passwordUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AppGroupsTableFilterComposer get appGroupId {
    final $$AppGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appGroupId,
      referencedTable: $db.appGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppGroupsTableFilterComposer(
            $db: $db,
            $table: $db.appGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> accountPassportLinksRefs(
    Expression<bool> Function($$AccountPassportLinksTableFilterComposer f) f,
  ) {
    final $$AccountPassportLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accountPassportLinks,
      getReferencedColumn: (t) => t.accountEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountPassportLinksTableFilterComposer(
            $db: $db,
            $table: $db.accountPassportLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountEntriesTableOrderingComposer
    extends Composer<_$VaultDatabase, $AccountEntriesTable> {
  $$AccountEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountAlias => $composableBuilder(
    column: $table.accountAlias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authMethod => $composableBuilder(
    column: $table.authMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usernameOrAccount => $composableBuilder(
    column: $table.usernameOrAccount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encryptedPassword => $composableBuilder(
    column: $table.encryptedPassword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get passwordStrengthScore => $composableBuilder(
    column: $table.passwordStrengthScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHashFingerprint => $composableBuilder(
    column: $table.passwordHashFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get totpSecret => $composableBuilder(
    column: $table.totpSecret,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totpDigits => $composableBuilder(
    column: $table.totpDigits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totpPeriod => $composableBuilder(
    column: $table.totpPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get securityQuestionsJson => $composableBuilder(
    column: $table.securityQuestionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expireAt => $composableBuilder(
    column: $table.expireAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get passwordUpdatedAt => $composableBuilder(
    column: $table.passwordUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AppGroupsTableOrderingComposer get appGroupId {
    final $$AppGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appGroupId,
      referencedTable: $db.appGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.appGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountEntriesTableAnnotationComposer
    extends Composer<_$VaultDatabase, $AccountEntriesTable> {
  $$AccountEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountAlias => $composableBuilder(
    column: $table.accountAlias,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authMethod => $composableBuilder(
    column: $table.authMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get usernameOrAccount => $composableBuilder(
    column: $table.usernameOrAccount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get encryptedPassword => $composableBuilder(
    column: $table.encryptedPassword,
    builder: (column) => column,
  );

  GeneratedColumn<int> get passwordStrengthScore => $composableBuilder(
    column: $table.passwordStrengthScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get passwordHashFingerprint => $composableBuilder(
    column: $table.passwordHashFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get totpSecret => $composableBuilder(
    column: $table.totpSecret,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totpDigits => $composableBuilder(
    column: $table.totpDigits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totpPeriod => $composableBuilder(
    column: $table.totpPeriod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get securityQuestionsJson => $composableBuilder(
    column: $table.securityQuestionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expireAt =>
      $composableBuilder(column: $table.expireAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get passwordUpdatedAt => $composableBuilder(
    column: $table.passwordUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$AppGroupsTableAnnotationComposer get appGroupId {
    final $$AppGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appGroupId,
      referencedTable: $db.appGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.appGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> accountPassportLinksRefs<T extends Object>(
    Expression<T> Function($$AccountPassportLinksTableAnnotationComposer a) f,
  ) {
    final $$AccountPassportLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.accountPassportLinks,
          getReferencedColumn: (t) => t.accountEntryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AccountPassportLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.accountPassportLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AccountEntriesTableTableManager
    extends
        RootTableManager<
          _$VaultDatabase,
          $AccountEntriesTable,
          AccountEntryRow,
          $$AccountEntriesTableFilterComposer,
          $$AccountEntriesTableOrderingComposer,
          $$AccountEntriesTableAnnotationComposer,
          $$AccountEntriesTableCreateCompanionBuilder,
          $$AccountEntriesTableUpdateCompanionBuilder,
          (AccountEntryRow, $$AccountEntriesTableReferences),
          AccountEntryRow,
          PrefetchHooks Function({
            bool appGroupId,
            bool accountPassportLinksRefs,
          })
        > {
  $$AccountEntriesTableTableManager(
    _$VaultDatabase db,
    $AccountEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> appGroupId = const Value.absent(),
                Value<String> accountAlias = const Value.absent(),
                Value<String> authMethod = const Value.absent(),
                Value<String?> usernameOrAccount = const Value.absent(),
                Value<String?> encryptedPassword = const Value.absent(),
                Value<int?> passwordStrengthScore = const Value.absent(),
                Value<String?> passwordHashFingerprint = const Value.absent(),
                Value<String?> totpSecret = const Value.absent(),
                Value<int> totpDigits = const Value.absent(),
                Value<int> totpPeriod = const Value.absent(),
                Value<String?> securityQuestionsJson = const Value.absent(),
                Value<int?> expireAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> passwordUpdatedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountEntriesCompanion(
                id: id,
                appGroupId: appGroupId,
                accountAlias: accountAlias,
                authMethod: authMethod,
                usernameOrAccount: usernameOrAccount,
                encryptedPassword: encryptedPassword,
                passwordStrengthScore: passwordStrengthScore,
                passwordHashFingerprint: passwordHashFingerprint,
                totpSecret: totpSecret,
                totpDigits: totpDigits,
                totpPeriod: totpPeriod,
                securityQuestionsJson: securityQuestionsJson,
                expireAt: expireAt,
                notes: notes,
                passwordUpdatedAt: passwordUpdatedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String appGroupId,
                Value<String> accountAlias = const Value.absent(),
                required String authMethod,
                Value<String?> usernameOrAccount = const Value.absent(),
                Value<String?> encryptedPassword = const Value.absent(),
                Value<int?> passwordStrengthScore = const Value.absent(),
                Value<String?> passwordHashFingerprint = const Value.absent(),
                Value<String?> totpSecret = const Value.absent(),
                Value<int> totpDigits = const Value.absent(),
                Value<int> totpPeriod = const Value.absent(),
                Value<String?> securityQuestionsJson = const Value.absent(),
                Value<int?> expireAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required int passwordUpdatedAt,
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AccountEntriesCompanion.insert(
                id: id,
                appGroupId: appGroupId,
                accountAlias: accountAlias,
                authMethod: authMethod,
                usernameOrAccount: usernameOrAccount,
                encryptedPassword: encryptedPassword,
                passwordStrengthScore: passwordStrengthScore,
                passwordHashFingerprint: passwordHashFingerprint,
                totpSecret: totpSecret,
                totpDigits: totpDigits,
                totpPeriod: totpPeriod,
                securityQuestionsJson: securityQuestionsJson,
                expireAt: expireAt,
                notes: notes,
                passwordUpdatedAt: passwordUpdatedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountEntriesTable, AccountEntryRow>(table),
                  $$AccountEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({appGroupId = false, accountPassportLinksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (accountPassportLinksRefs) db.accountPassportLinks,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (appGroupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.appGroupId,
                            referencedTable: $$AccountEntriesTableReferences
                                ._appGroupIdTable(db),
                            referencedColumn: $$AccountEntriesTableReferences
                                ._appGroupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (accountPassportLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountEntryRow,
                          $AccountEntriesTable,
                          AccountPassportLinkRow,
                          $AccountPassportLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountEntriesTableReferences
                              ._accountPassportLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).accountPassportLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_entry_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AccountEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$VaultDatabase,
      $AccountEntriesTable,
      AccountEntryRow,
      $$AccountEntriesTableFilterComposer,
      $$AccountEntriesTableOrderingComposer,
      $$AccountEntriesTableAnnotationComposer,
      $$AccountEntriesTableCreateCompanionBuilder,
      $$AccountEntriesTableUpdateCompanionBuilder,
      (AccountEntryRow, $$AccountEntriesTableReferences),
      AccountEntryRow,
      PrefetchHooks Function({bool appGroupId, bool accountPassportLinksRefs})
    >;
typedef $$AccountPassportLinksTableCreateCompanionBuilder =
    AccountPassportLinksCompanion Function({
      required String id,
      required String accountEntryId,
      required String passportId,
      Value<String> relationType,
      Value<int> isUnlinked,
      Value<int?> unlinkedAt,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$AccountPassportLinksTableUpdateCompanionBuilder =
    AccountPassportLinksCompanion Function({
      Value<String> id,
      Value<String> accountEntryId,
      Value<String> passportId,
      Value<String> relationType,
      Value<int> isUnlinked,
      Value<int?> unlinkedAt,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$AccountPassportLinksTableReferences
    extends
        BaseReferences<
          _$VaultDatabase,
          $AccountPassportLinksTable,
          AccountPassportLinkRow
        > {
  $$AccountPassportLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountEntriesTable _accountEntryIdTable(_$VaultDatabase db) =>
      db.accountEntries.createAlias(
        'account_passport_links__account_entry_id__account_entries__id',
      );

  $$AccountEntriesTableProcessedTableManager get accountEntryId {
    final $_column = $_itemColumn<String>('account_entry_id')!;

    final manager = $$AccountEntriesTableTableManager(
      $_db,
      $_db.accountEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $IdentityPassportsTable _passportIdTable(_$VaultDatabase db) =>
      db.identityPassports.createAlias(
        'account_passport_links__passport_id__identity_passports__id',
      );

  $$IdentityPassportsTableProcessedTableManager get passportId {
    final $_column = $_itemColumn<String>('passport_id')!;

    final manager = $$IdentityPassportsTableTableManager(
      $_db,
      $_db.identityPassports,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_passportIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AccountPassportLinksTableFilterComposer
    extends Composer<_$VaultDatabase, $AccountPassportLinksTable> {
  $$AccountPassportLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationType => $composableBuilder(
    column: $table.relationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isUnlinked => $composableBuilder(
    column: $table.isUnlinked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlinkedAt => $composableBuilder(
    column: $table.unlinkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountEntriesTableFilterComposer get accountEntryId {
    final $$AccountEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountEntryId,
      referencedTable: $db.accountEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountEntriesTableFilterComposer(
            $db: $db,
            $table: $db.accountEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IdentityPassportsTableFilterComposer get passportId {
    final $$IdentityPassportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.passportId,
      referencedTable: $db.identityPassports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IdentityPassportsTableFilterComposer(
            $db: $db,
            $table: $db.identityPassports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountPassportLinksTableOrderingComposer
    extends Composer<_$VaultDatabase, $AccountPassportLinksTable> {
  $$AccountPassportLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationType => $composableBuilder(
    column: $table.relationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isUnlinked => $composableBuilder(
    column: $table.isUnlinked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlinkedAt => $composableBuilder(
    column: $table.unlinkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountEntriesTableOrderingComposer get accountEntryId {
    final $$AccountEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountEntryId,
      referencedTable: $db.accountEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.accountEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IdentityPassportsTableOrderingComposer get passportId {
    final $$IdentityPassportsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.passportId,
      referencedTable: $db.identityPassports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IdentityPassportsTableOrderingComposer(
            $db: $db,
            $table: $db.identityPassports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountPassportLinksTableAnnotationComposer
    extends Composer<_$VaultDatabase, $AccountPassportLinksTable> {
  $$AccountPassportLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get relationType => $composableBuilder(
    column: $table.relationType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isUnlinked => $composableBuilder(
    column: $table.isUnlinked,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unlinkedAt => $composableBuilder(
    column: $table.unlinkedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$AccountEntriesTableAnnotationComposer get accountEntryId {
    final $$AccountEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountEntryId,
      referencedTable: $db.accountEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.accountEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IdentityPassportsTableAnnotationComposer get passportId {
    final $$IdentityPassportsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.passportId,
          referencedTable: $db.identityPassports,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$IdentityPassportsTableAnnotationComposer(
                $db: $db,
                $table: $db.identityPassports,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AccountPassportLinksTableTableManager
    extends
        RootTableManager<
          _$VaultDatabase,
          $AccountPassportLinksTable,
          AccountPassportLinkRow,
          $$AccountPassportLinksTableFilterComposer,
          $$AccountPassportLinksTableOrderingComposer,
          $$AccountPassportLinksTableAnnotationComposer,
          $$AccountPassportLinksTableCreateCompanionBuilder,
          $$AccountPassportLinksTableUpdateCompanionBuilder,
          (AccountPassportLinkRow, $$AccountPassportLinksTableReferences),
          AccountPassportLinkRow,
          PrefetchHooks Function({bool accountEntryId, bool passportId})
        > {
  $$AccountPassportLinksTableTableManager(
    _$VaultDatabase db,
    $AccountPassportLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountPassportLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountPassportLinksTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AccountPassportLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountEntryId = const Value.absent(),
                Value<String> passportId = const Value.absent(),
                Value<String> relationType = const Value.absent(),
                Value<int> isUnlinked = const Value.absent(),
                Value<int?> unlinkedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountPassportLinksCompanion(
                id: id,
                accountEntryId: accountEntryId,
                passportId: passportId,
                relationType: relationType,
                isUnlinked: isUnlinked,
                unlinkedAt: unlinkedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountEntryId,
                required String passportId,
                Value<String> relationType = const Value.absent(),
                Value<int> isUnlinked = const Value.absent(),
                Value<int?> unlinkedAt = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AccountPassportLinksCompanion.insert(
                id: id,
                accountEntryId: accountEntryId,
                passportId: passportId,
                relationType: relationType,
                isUnlinked: isUnlinked,
                unlinkedAt: unlinkedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AccountPassportLinksTable,
                    AccountPassportLinkRow
                  >(table),
                  $$AccountPassportLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({accountEntryId = false, passportId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (accountEntryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountEntryId,
                            referencedTable:
                                $$AccountPassportLinksTableReferences
                                    ._accountEntryIdTable(db),
                            referencedColumn:
                                $$AccountPassportLinksTableReferences
                                    ._accountEntryIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (passportId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.passportId,
                            referencedTable:
                                $$AccountPassportLinksTableReferences
                                    ._passportIdTable(db),
                            referencedColumn:
                                $$AccountPassportLinksTableReferences
                                    ._passportIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$AccountPassportLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$VaultDatabase,
      $AccountPassportLinksTable,
      AccountPassportLinkRow,
      $$AccountPassportLinksTableFilterComposer,
      $$AccountPassportLinksTableOrderingComposer,
      $$AccountPassportLinksTableAnnotationComposer,
      $$AccountPassportLinksTableCreateCompanionBuilder,
      $$AccountPassportLinksTableUpdateCompanionBuilder,
      (AccountPassportLinkRow, $$AccountPassportLinksTableReferences),
      AccountPassportLinkRow,
      PrefetchHooks Function({bool accountEntryId, bool passportId})
    >;
typedef $$SecurityAuditLogsTableCreateCompanionBuilder =
    SecurityAuditLogsCompanion Function({
      required String id,
      required String eventType,
      Value<String?> subjectId,
      Value<String?> detail,
      Value<String> severity,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$SecurityAuditLogsTableUpdateCompanionBuilder =
    SecurityAuditLogsCompanion Function({
      Value<String> id,
      Value<String> eventType,
      Value<String?> subjectId,
      Value<String?> detail,
      Value<String> severity,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$SecurityAuditLogsTableFilterComposer
    extends Composer<_$VaultDatabase, $SecurityAuditLogsTable> {
  $$SecurityAuditLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SecurityAuditLogsTableOrderingComposer
    extends Composer<_$VaultDatabase, $SecurityAuditLogsTable> {
  $$SecurityAuditLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SecurityAuditLogsTableAnnotationComposer
    extends Composer<_$VaultDatabase, $SecurityAuditLogsTable> {
  $$SecurityAuditLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SecurityAuditLogsTableTableManager
    extends
        RootTableManager<
          _$VaultDatabase,
          $SecurityAuditLogsTable,
          SecurityAuditLogRow,
          $$SecurityAuditLogsTableFilterComposer,
          $$SecurityAuditLogsTableOrderingComposer,
          $$SecurityAuditLogsTableAnnotationComposer,
          $$SecurityAuditLogsTableCreateCompanionBuilder,
          $$SecurityAuditLogsTableUpdateCompanionBuilder,
          (
            SecurityAuditLogRow,
            BaseReferences<
              _$VaultDatabase,
              $SecurityAuditLogsTable,
              SecurityAuditLogRow
            >,
          ),
          SecurityAuditLogRow,
          PrefetchHooks Function()
        > {
  $$SecurityAuditLogsTableTableManager(
    _$VaultDatabase db,
    $SecurityAuditLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SecurityAuditLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SecurityAuditLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SecurityAuditLogsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String?> subjectId = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<String> severity = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SecurityAuditLogsCompanion(
                id: id,
                eventType: eventType,
                subjectId: subjectId,
                detail: detail,
                severity: severity,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventType,
                Value<String?> subjectId = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<String> severity = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SecurityAuditLogsCompanion.insert(
                id: id,
                eventType: eventType,
                subjectId: subjectId,
                detail: detail,
                severity: severity,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SecurityAuditLogsTable, SecurityAuditLogRow>(
                    table,
                  ),
                  BaseReferences<
                    _$VaultDatabase,
                    $SecurityAuditLogsTable,
                    SecurityAuditLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SecurityAuditLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$VaultDatabase,
      $SecurityAuditLogsTable,
      SecurityAuditLogRow,
      $$SecurityAuditLogsTableFilterComposer,
      $$SecurityAuditLogsTableOrderingComposer,
      $$SecurityAuditLogsTableAnnotationComposer,
      $$SecurityAuditLogsTableCreateCompanionBuilder,
      $$SecurityAuditLogsTableUpdateCompanionBuilder,
      (
        SecurityAuditLogRow,
        BaseReferences<
          _$VaultDatabase,
          $SecurityAuditLogsTable,
          SecurityAuditLogRow
        >,
      ),
      SecurityAuditLogRow,
      PrefetchHooks Function()
    >;

class $VaultDatabaseManager {
  final _$VaultDatabase _db;
  $VaultDatabaseManager(this._db);
  $$VaultMetaTableTableManager get vaultMeta =>
      $$VaultMetaTableTableManager(_db, _db.vaultMeta);
  $$IdentityPassportsTableTableManager get identityPassports =>
      $$IdentityPassportsTableTableManager(_db, _db.identityPassports);
  $$AppGroupsTableTableManager get appGroups =>
      $$AppGroupsTableTableManager(_db, _db.appGroups);
  $$AccountEntriesTableTableManager get accountEntries =>
      $$AccountEntriesTableTableManager(_db, _db.accountEntries);
  $$AccountPassportLinksTableTableManager get accountPassportLinks =>
      $$AccountPassportLinksTableTableManager(_db, _db.accountPassportLinks);
  $$SecurityAuditLogsTableTableManager get securityAuditLogs =>
      $$SecurityAuditLogsTableTableManager(_db, _db.securityAuditLogs);
}
