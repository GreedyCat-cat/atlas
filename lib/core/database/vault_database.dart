import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../security/vault_session.dart';
import 'tables.dart';

part 'vault_database.g.dart';

/// 单个金库的加密数据库。
///
/// 所有实例都必须由 [openVaultDatabase] 创建，以保证 `PRAGMA key` 在任何语句之前执行。
@DriftDatabase(
  tables: <Type>[
    VaultMeta,
    IdentityPassports,
    AppGroups,
    AccountEntries,
    AccountPassportLinks,
    SecurityAuditLogs,
  ],
)
class VaultDatabase extends _$VaultDatabase {
  VaultDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
      for (final statement in atlasIndexStatements) {
        await customStatement(statement);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// 首次创建金库后写入唯一一行元数据。
  Future<void> bootstrapMeta({
    required String kdfSalt,
    required int nowMillis,
    int autoLockSeconds = 60,
    int clipboardClearSeconds = 30,
  }) async {
    await into(vaultMeta).insert(
      VaultMetaCompanion.insert(
        id: const Value<int>(1),
        kdfSalt: kdfSalt,
        autoLockSeconds: Value<int>(autoLockSeconds),
        clipboardClearSeconds: Value<int>(clipboardClearSeconds),
        createdAt: nowMillis,
        updatedAt: nowMillis,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<VaultMetaRow?> readMeta() {
    return (select(
      vaultMeta,
    )..where((VaultMeta table) => table.id.equals(1))).getSingleOrNull();
  }

  Future<void> updatePolicy({
    required int nowMillis,
    bool? biometricEnabled,
    int? autoLockSeconds,
    int? clipboardClearSeconds,
  }) async {
    await (update(
      vaultMeta,
    )..where((VaultMeta table) => table.id.equals(1))).write(
      VaultMetaCompanion(
        biometricEnabled: biometricEnabled == null
            ? const Value<int>.absent()
            : Value<int>(biometricEnabled ? 1 : 0),
        autoLockSeconds: autoLockSeconds == null
            ? const Value<int>.absent()
            : Value<int>(autoLockSeconds),
        clipboardClearSeconds: clipboardClearSeconds == null
            ? const Value<int>.absent()
            : Value<int>(clipboardClearSeconds),
        updatedAt: Value<int>(nowMillis),
      ),
    );
  }

  /// 仅追加元数据型审计事件，禁止写入任何明文凭据。
  Future<void> appendAudit({
    required String eventType,
    required int nowMillis,
    String? subjectId,
    String? detail,
    String severity = 'INFO',
  }) async {
    await into(securityAuditLogs).insert(
      SecurityAuditLogsCompanion.insert(
        id: '${nowMillis}_$eventType',
        eventType: eventType,
        subjectId: Value<String?>(subjectId),
        detail: Value<String?>(detail),
        severity: Value<String>(severity),
        createdAt: nowMillis,
      ),
    );
  }
}

/// 打开加密金库。
///
/// * [session] 提供 DEK，调用 [VaultSession.dekHex] 生成 SQLCipher raw key；
/// * [background] 为 `true` 时把 SQLite 放进独立 isolate，避免查询阻塞 UI；
/// * [setup] 中的 `PRAGMA key` 必须是数据库上的第一条语句。
VaultDatabase openVaultDatabase({
  required File file,
  required VaultSession session,
  bool background = true,
}) {
  final String keyHex = session.dekHex();

  void setup(sqlite.Database db) {
    db.execute('PRAGMA key = "x\'$keyHex\'";');
    db.execute('PRAGMA cipher_memory_security = ON;');
    db.execute('PRAGMA foreign_keys = ON;');
    db.execute('PRAGMA journal_mode = WAL;');
    db.execute('PRAGMA synchronous = NORMAL;');
  }

  final QueryExecutor executor = background
      ? NativeDatabase.createInBackground(file, setup: setup)
      : NativeDatabase(file, setup: setup);

  return VaultDatabase(executor);
}
