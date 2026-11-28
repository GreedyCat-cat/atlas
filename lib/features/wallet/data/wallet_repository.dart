import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/tables.dart';
import '../../../core/database/vault_database.dart';
import '../../../core/platform/autofill_bridge.dart';
import '../../../core/security/account_mask.dart';
import '../domain/wallet_models.dart';

/// 卡包数据访问层：唯一允许写 `app_groups` / `account_entries` 的地方。
///
/// 所有写操作都在事务内完成并统一维护 `created_at` / `updated_at`。
final class WalletRepository {
  WalletRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final VaultDatabase _db;
  final Uuid _uuid;

  Stream<List<WalletGroup>> watchGroups() {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        _db.select(_db.appGroups).join(<Join<HasResultSet, dynamic>>[
          leftOuterJoin(
            _db.accountEntries,
            _db.accountEntries.appGroupId.equalsExp(_db.appGroups.id),
          ),
        ])..orderBy(<OrderingTerm>[
          OrderingTerm(
            expression: _db.appGroups.isPinned,
            mode: OrderingMode.desc,
          ),
          OrderingTerm(expression: _db.appGroups.sortOrder),
          OrderingTerm(expression: _db.appGroups.appName),
        ]);

    return query.watch().map((List<TypedResult> rows) {
      final Map<String, List<AccountEntryRow>> accountsByGroup =
          <String, List<AccountEntryRow>>{};
      final List<AppGroupRow> groups = <AppGroupRow>[];

      for (final TypedResult row in rows) {
        final AppGroupRow group = row.readTable(_db.appGroups);
        if (!accountsByGroup.containsKey(group.id)) {
          accountsByGroup[group.id] = <AccountEntryRow>[];
          groups.add(group);
        }
        final AccountEntryRow? account = row.readTableOrNull(
          _db.accountEntries,
        );
        if (account != null) {
          accountsByGroup[group.id]!.add(account);
        }
      }

      return groups
          .map(
            (AppGroupRow group) => WalletGroup(
              group: group,
              accounts: accountsByGroup[group.id]!
                ..sort(
                  (AccountEntryRow a, AccountEntryRow b) =>
                      a.createdAt.compareTo(b.createdAt),
                ),
            ),
          )
          .toList(growable: false);
    });
  }

  Future<String> createGroupWithAccount({
    required String appName,
    String? packageName,
    String? websiteUrl,
    required IconSourceType iconSourceType,
    String? iconRef,
    required String dominantColorHex,
    required String accountAlias,
    required AuthMethod authMethod,
    String? username,
    String? password,
    String? notes,
    String? totpSecret,
    bool isPinned = false,
  }) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    final String groupId = _uuid.v4();
    final String accountId = _uuid.v4();

    await _db.transaction(() async {
      await _db
          .into(_db.appGroups)
          .insert(
            AppGroupsCompanion.insert(
              id: groupId,
              appName: appName,
              packageName: Value<String?>(packageName),
              websiteUrl: Value<String?>(websiteUrl),
              iconSourceType: Value<String>(iconSourceType.dbValue),
              iconRef: Value<String?>(iconRef),
              dominantColorHex: Value<String>(dominantColorHex),
              isPinned: Value<int>(isPinned ? 1 : 0),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _db
          .into(_db.accountEntries)
          .insert(
            AccountEntriesCompanion.insert(
              id: accountId,
              appGroupId: groupId,
              accountAlias: Value<String>(accountAlias),
              authMethod: authMethod.dbValue,
              usernameOrAccount: Value<String?>(username),
              encryptedPassword: Value<String?>(password),
              passwordStrengthScore: Value<int?>(
                password == null ? 0 : estimatePasswordStrength(password),
              ),
              totpSecret: Value<String?>(totpSecret),
              notes: Value<String?>(notes),
              passwordUpdatedAt: now,
              createdAt: now,
              updatedAt: now,
            ),
          );
    });

    return groupId;
  }

  Future<void> addAccount({
    required String groupId,
    required String accountAlias,
    required AuthMethod authMethod,
    String? username,
    String? password,
    String? notes,
    String? totpSecret,
  }) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await _db
          .into(_db.accountEntries)
          .insert(
            AccountEntriesCompanion.insert(
              id: _uuid.v4(),
              appGroupId: groupId,
              accountAlias: Value<String>(accountAlias),
              authMethod: authMethod.dbValue,
              usernameOrAccount: Value<String?>(username),
              encryptedPassword: Value<String?>(password),
              passwordStrengthScore: Value<int?>(
                password == null ? 0 : estimatePasswordStrength(password),
              ),
              totpSecret: Value<String?>(totpSecret),
              notes: Value<String?>(notes),
              passwordUpdatedAt: now,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _touchGroup(groupId, now);
    });
  }

  Future<void> updateAccount({
    required String accountId,
    required String groupId,
    required String accountAlias,
    required AuthMethod authMethod,
    String? username,
    String? password,
    String? notes,
    String? totpSecret,
  }) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await (_db.update(
        _db.accountEntries,
      )..where((AccountEntries table) => table.id.equals(accountId))).write(
        AccountEntriesCompanion(
          accountAlias: Value<String>(accountAlias),
          authMethod: Value<String>(authMethod.dbValue),
          usernameOrAccount: Value<String?>(username),
          encryptedPassword: Value<String?>(password),
          passwordStrengthScore: Value<int?>(
            password == null ? 0 : estimatePasswordStrength(password),
          ),
          totpSecret: Value<String?>(totpSecret),
          notes: Value<String?>(notes),
          passwordUpdatedAt: Value<int>(now),
          updatedAt: Value<int>(now),
        ),
      );
      await _touchGroup(groupId, now);
    });
  }

  Future<void> updateTotpSecret({
    required String accountId,
    required String? secret,
  }) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    await (_db.update(
      _db.accountEntries,
    )..where((AccountEntries table) => table.id.equals(accountId))).write(
      AccountEntriesCompanion(
        totpSecret: Value<String?>(secret),
        updatedAt: Value<int>(now),
      ),
    );
  }

  Future<void> deleteAccount(String accountId) async {
    await (_db.delete(
      _db.accountEntries,
    )..where((AccountEntries table) => table.id.equals(accountId))).go();
  }

  Future<void> deleteGroup(String groupId) async {
    await (_db.delete(
      _db.appGroups,
    )..where((AppGroups table) => table.id.equals(groupId))).go();
  }

  Future<void> togglePinned(String groupId, bool pinned) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    await (_db.update(
      _db.appGroups,
    )..where((AppGroups table) => table.id.equals(groupId))).write(
      AppGroupsCompanion(
        isPinned: Value<int>(pinned ? 1 : 0),
        updatedAt: Value<int>(now),
      ),
    );
  }

  /// 供自动填充缓存同步：仅包含有包名且保存了密码的条目。
  Future<List<AutofillEntry>> exportAutofillEntries() async {
    final List<AppGroupRow> groups = await _db.select(_db.appGroups).get();
    final List<AccountEntryRow> accounts = await _db
        .select(_db.accountEntries)
        .get();
    final Map<String, AppGroupRow> byId = <String, AppGroupRow>{
      for (final AppGroupRow group in groups) group.id: group,
    };

    final List<AutofillEntry> entries = <AutofillEntry>[];
    for (final AccountEntryRow account in accounts) {
      final AppGroupRow? group = byId[account.appGroupId];
      final String? packageName = group?.packageName;
      if (group == null || packageName == null || packageName.isEmpty) {
        continue;
      }
      entries.add(
        AutofillEntry(
          packageName: packageName,
          alias: '${group.appName} · ${account.accountAlias}',
          username: account.usernameOrAccount,
          password: account.encryptedPassword,
        ),
      );
    }
    return entries;
  }

  Future<void> _touchGroup(String groupId, int now) async {
    await (_db.update(_db.appGroups)
          ..where((AppGroups table) => table.id.equals(groupId)))
        .write(AppGroupsCompanion(updatedAt: Value<int>(now)));
  }
}
