import 'dart:async';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/tables.dart';
import '../../../core/database/vault_database.dart';
import '../../wallet/data/wallet_repository.dart';
import '../../wallet/domain/wallet_models.dart';
import '../domain/constellation_models.dart';

/// 星图数据访问层：唯一允许写 `identity_passports` 与 `account_passport_links` 的地方。
final class ConstellationRepository {
  ConstellationRepository(this._db, this._wallet, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final VaultDatabase _db;
  final WalletRepository _wallet;
  final Uuid _uuid;

  Stream<ConstellationGraph> watchGraph() {
    return _combineLatest3<
      List<PassportRow>,
      List<AccountPassportLinkRow>,
      List<WalletGroup>,
      ConstellationGraph
    >(
      _db.select(_db.identityPassports).watch(),
      _db.select(_db.accountPassportLinks).watch(),
      _wallet.watchGroups(),
      (
        List<PassportRow> passports,
        List<AccountPassportLinkRow> links,
        List<WalletGroup> groups,
      ) {
        passports.sort(
          (PassportRow a, PassportRow b) => a.sortOrder.compareTo(b.sortOrder),
        );
        return ConstellationGraph(
          passports: passports,
          groups: groups,
          links: links,
        );
      },
    );
  }

  Future<String> createPassport({
    required PassportType type,
    required String displayName,
    required String identifierValue,
    bool is2faProtected = false,
    String? notes,
    int sortOrder = 0,
  }) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    final String id = _uuid.v4();
    await _db
        .into(_db.identityPassports)
        .insert(
          IdentityPassportsCompanion.insert(
            id: id,
            passportType: type.dbValue,
            displayName: displayName,
            identifierValue: identifierValue,
            accentColorHex: toHexColor(type.color),
            is2faProtected: Value<int>(is2faProtected ? 1 : 0),
            notes: Value<String?>(notes),
            sortOrder: Value<int>(sortOrder),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> updatePassport({
    required String passportId,
    required String displayName,
    required String identifierValue,
    required bool is2faProtected,
    required MigrationStatus migrationStatus,
    String? notes,
  }) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    await (_db.update(
      _db.identityPassports,
    )..where((IdentityPassports table) => table.id.equals(passportId))).write(
      IdentityPassportsCompanion(
        displayName: Value<String>(displayName),
        identifierValue: Value<String>(identifierValue),
        is2faProtected: Value<int>(is2faProtected ? 1 : 0),
        migrationStatus: Value<String>(migrationStatus.dbValue),
        notes: Value<String?>(notes),
        updatedAt: Value<int>(now),
      ),
    );
  }

  Future<void> setMigrationStatus(
    String passportId,
    MigrationStatus status,
  ) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    await (_db.update(
      _db.identityPassports,
    )..where((IdentityPassports table) => table.id.equals(passportId))).write(
      IdentityPassportsCompanion(
        migrationStatus: Value<String>(status.dbValue),
        updatedAt: Value<int>(now),
      ),
    );
  }

  Future<void> deletePassport(String passportId) async {
    await (_db.delete(
      _db.identityPassports,
    )..where((IdentityPassports table) => table.id.equals(passportId))).go();
  }

  Future<void> setLinkUnlinked(String linkId, bool unlinked) async {
    await (_db.update(
      _db.accountPassportLinks,
    )..where((AccountPassportLinks table) => table.id.equals(linkId))).write(
      AccountPassportLinksCompanion(
        isUnlinked: Value<int>(unlinked ? 1 : 0),
        unlinkedAt: Value<int?>(
          unlinked ? DateTime.now().millisecondsSinceEpoch : null,
        ),
      ),
    );
  }

  Future<void> linkAccount({
    required String accountId,
    required String passportId,
    RelationType relationType = RelationType.primaryLogin,
  }) async {
    await _db
        .into(_db.accountPassportLinks)
        .insert(
          AccountPassportLinksCompanion.insert(
            id: _uuid.v4(),
            accountEntryId: accountId,
            passportId: passportId,
            relationType: Value<String>(relationType.dbValue),
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<void> deleteLink(String linkId) async {
    await (_db.delete(
      _db.accountPassportLinks,
    )..where((AccountPassportLinks table) => table.id.equals(linkId))).go();
  }
}

Stream<R> _combineLatest3<A, B, C, R>(
  Stream<A> first,
  Stream<B> second,
  Stream<C> third,
  R Function(A a, B b, C c) combine,
) {
  late StreamController<R> controller;
  StreamSubscription<A>? subA;
  StreamSubscription<B>? subB;
  StreamSubscription<C>? subC;
  A? latestA;
  B? latestB;
  C? latestC;
  bool hasA = false;
  bool hasB = false;
  bool hasC = false;
  var closed = 0;

  void emit() {
    if (hasA && hasB && hasC && !controller.isClosed) {
      controller.add(combine(latestA as A, latestB as B, latestC as C));
    }
  }

  void onDone() {
    closed++;
    if (closed == 3) {
      unawaited(controller.close());
    }
  }

  controller = StreamController<R>(
    onListen: () {
      subA = first.listen(
        (A value) {
          latestA = value;
          hasA = true;
          emit();
        },
        onError: controller.addError,
        onDone: onDone,
      );
      subB = second.listen(
        (B value) {
          latestB = value;
          hasB = true;
          emit();
        },
        onError: controller.addError,
        onDone: onDone,
      );
      subC = third.listen(
        (C value) {
          latestC = value;
          hasC = true;
          emit();
        },
        onError: controller.addError,
        onDone: onDone,
      );
    },
    onCancel: () async {
      await subA?.cancel();
      await subB?.cancel();
      await subC?.cancel();
    },
  );
  return controller.stream;
}
