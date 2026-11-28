import 'package:drift/drift.dart';

/// `vault_meta`：金库元数据与全局策略，恒定单行（`id = 1`）。
///
/// 列名与 `doc/atlas.md` §5.2 完全一致；策略默认值同样取自 PRD。
@DataClassName('VaultMetaRow')
class VaultMeta extends Table {
  @override
  String get tableName => 'vault_meta';

  IntColumn get id => integer().named('id')();

  IntColumn get schemaVersion =>
      integer().named('schema_version').withDefault(const Constant(1))();

  /// Base64 编码的 16 字节 Argon2id 盐（与库外密钥信封一致，便于诊断）。
  TextColumn get kdfSalt => text().named('kdf_salt')();

  IntColumn get biometricEnabled =>
      integer().named('biometric_enabled').withDefault(const Constant(1))();

  IntColumn get autoLockSeconds =>
      integer().named('auto_lock_seconds').withDefault(const Constant(60))();

  IntColumn get clipboardClearSeconds => integer()
      .named('clipboard_clear_seconds')
      .withDefault(const Constant(30))();

  TextColumn get autoBackupUri => text().named('auto_backup_uri').nullable()();

  TextColumn get lastCdnManifestEtag =>
      text().named('last_cdn_manifest_etag').nullable()();

  TextColumn get lastCdnVersionNotified =>
      text().named('last_cdn_version_notified').nullable()();

  IntColumn get createdAt => integer().named('created_at')();

  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// `identity_passports`：星图内圈恒星（手机号 / 邮箱 / 微信 / Apple ID …）。
@DataClassName('PassportRow')
class IdentityPassports extends Table {
  @override
  String get tableName => 'identity_passports';

  TextColumn get id => text().named('id')();

  /// `PHONE` / `EMAIL` / `WECHAT` / `APPLE_ID` / `GOOGLE` / `QQ` / `OTHER`
  TextColumn get passportType => text().named('passport_type')();

  TextColumn get displayName => text().named('display_name')();

  TextColumn get identifierValue => text().named('identifier_value')();

  TextColumn get accentColorHex => text().named('accent_color_hex')();

  IntColumn get is2faProtected =>
      integer().named('is_2fa_protected').withDefault(const Constant(0))();

  /// `ACTIVE` / `MIGRATING` / `ARCHIVED`
  TextColumn get migrationStatus =>
      text().named('migration_status').withDefault(const Constant('ACTIVE'))();

  TextColumn get notes => text().named('notes').nullable()();

  IntColumn get sortOrder =>
      integer().named('sort_order').withDefault(const Constant(0))();

  IntColumn get createdAt => integer().named('created_at')();

  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// `app_groups`：卡包中的一张银行卡，可折叠多个小号。
@DataClassName('AppGroupRow')
class AppGroups extends Table {
  @override
  String get tableName => 'app_groups';

  TextColumn get id => text().named('id')();

  TextColumn get appName => text().named('app_name')();

  TextColumn get packageName => text().named('package_name').nullable()();

  TextColumn get websiteUrl => text().named('website_url').nullable()();

  /// `INSTALLED_APP` / `BUILTIN_PACK` / `MONOGRAM`
  TextColumn get iconSourceType => text()
      .named('icon_source_type')
      .withDefault(const Constant('MONOGRAM'))();

  TextColumn get iconRef => text().named('icon_ref').nullable()();

  TextColumn get dominantColorHex => text()
      .named('dominant_color_hex')
      .withDefault(const Constant('#0EA5E9'))();

  IntColumn get isPinned =>
      integer().named('is_pinned').withDefault(const Constant(0))();

  IntColumn get sortOrder =>
      integer().named('sort_order').withDefault(const Constant(0))();

  IntColumn get createdAt => integer().named('created_at')();

  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// `account_entries`：某应用下的具体账号（小号）。
@DataClassName('AccountEntryRow')
class AccountEntries extends Table {
  @override
  String get tableName => 'account_entries';

  TextColumn get id => text().named('id')();

  TextColumn get appGroupId => text()
      .named('app_group_id')
      .references(AppGroups, #id, onDelete: KeyAction.cascade)();

  TextColumn get accountAlias =>
      text().named('account_alias').withDefault(const Constant('默认账号'))();

  /// `PASSWORD` / `SMS_CODE` / `OAUTH_WECHAT` / `OAUTH_APPLE` / `OAUTH_OTHER` / `PASSKEY`
  TextColumn get authMethod => text().named('auth_method')();

  TextColumn get usernameOrAccount =>
      text().named('username_or_account').nullable()();

  /// 整库已由 SQLCipher 加密，此处不再二次加密。
  TextColumn get encryptedPassword =>
      text().named('encrypted_password').nullable()();

  IntColumn get passwordStrengthScore => integer()
      .named('password_strength_score')
      .nullable()
      .withDefault(const Constant(0))();

  TextColumn get passwordHashFingerprint =>
      text().named('password_hash_fingerprint').nullable()();

  TextColumn get totpSecret => text().named('totp_secret').nullable()();

  IntColumn get totpDigits =>
      integer().named('totp_digits').withDefault(const Constant(6))();

  IntColumn get totpPeriod =>
      integer().named('totp_period').withDefault(const Constant(30))();

  TextColumn get securityQuestionsJson =>
      text().named('security_questions_json').nullable()();

  IntColumn get expireAt => integer().named('expire_at').nullable()();

  TextColumn get notes => text().named('notes').nullable()();

  IntColumn get passwordUpdatedAt => integer().named('password_updated_at')();

  IntColumn get createdAt => integer().named('created_at')();

  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// `account_passport_links`：小号与通行证的血缘边（星图与核销清单的数据源）。
@DataClassName('AccountPassportLinkRow')
class AccountPassportLinks extends Table {
  @override
  String get tableName => 'account_passport_links';

  TextColumn get id => text().named('id')();

  TextColumn get accountEntryId => text()
      .named('account_entry_id')
      .references(AccountEntries, #id, onDelete: KeyAction.cascade)();

  TextColumn get passportId => text()
      .named('passport_id')
      .references(IdentityPassports, #id, onDelete: KeyAction.cascade)();

  /// `PRIMARY_LOGIN` / `RECOVERY_BINDING` / `OAUTH_GRANT`
  TextColumn get relationType => text()
      .named('relation_type')
      .withDefault(const Constant('PRIMARY_LOGIN'))();

  IntColumn get isUnlinked =>
      integer().named('is_unlinked').withDefault(const Constant(0))();

  IntColumn get unlinkedAt => integer().named('unlinked_at').nullable()();

  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{accountEntryId, passportId, relationType},
  ];
}

/// `security_audit_logs`：增量扩展表（PRD DDL 未含），仅记录事件元数据。
@DataClassName('SecurityAuditLogRow')
class SecurityAuditLogs extends Table {
  @override
  String get tableName => 'security_audit_logs';

  TextColumn get id => text().named('id')();

  TextColumn get eventType => text().named('event_type')();

  TextColumn get subjectId => text().named('subject_id').nullable()();

  TextColumn get detail => text().named('detail').nullable()();

  TextColumn get severity =>
      text().named('severity').withDefault(const Constant('INFO'))();

  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// 与 PRD §5.2 完全一致的索引语句（含降序置顶索引）。
const List<String> atlasIndexStatements = <String>[
  'CREATE INDEX IF NOT EXISTS idx_app_groups_pinned_sort '
      'ON app_groups(is_pinned DESC, sort_order ASC)',
  'CREATE INDEX IF NOT EXISTS idx_account_entries_group '
      'ON account_entries(app_group_id)',
  'CREATE INDEX IF NOT EXISTS idx_account_entries_fingerprint '
      'ON account_entries(password_hash_fingerprint)',
  'CREATE INDEX IF NOT EXISTS idx_links_passport '
      'ON account_passport_links(passport_id)',
  'CREATE INDEX IF NOT EXISTS idx_links_account '
      'ON account_passport_links(account_entry_id)',
];
