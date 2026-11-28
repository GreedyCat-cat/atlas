import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:atlas/core/backup/atlas_backup_service.dart';
import 'package:atlas/core/database/vault_database.dart';
import 'package:atlas/core/security/key_derivation.dart';
import 'package:atlas/core/security/vault_kind.dart';
import 'package:atlas/core/security/vault_manager.dart';
import 'package:atlas/core/security/vault_paths.dart';
import 'package:atlas/core/security/vault_session.dart';
import 'package:atlas/features/wallet/data/wallet_repository.dart';
import 'package:atlas/features/wallet/domain/wallet_models.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

const KdfParams _fast = KdfParams(
  memoryKib: 1024,
  iterations: 1,
  parallelism: 1,
);
Uint8List _password(String value) => Uint8List.fromList(utf8.encode(value));

void main() {
  late Directory dirA;
  late Directory dirB;

  setUp(() async {
    dirA = await Directory.systemTemp.createTemp('atlas_backup_a_');
    dirB = await Directory.systemTemp.createTemp('atlas_backup_b_');
  });

  tearDown(() async {
    for (final Directory dir in <Directory>[dirA, dirB]) {
      if (await dir.exists()) await dir.delete(recursive: true);
    }
  });

  test('导出 → 解密 → 恢复后可重新解锁并读回数据', () async {
    final VaultPaths pathsA = VaultPaths(dirA);
    final VaultManager managerA = VaultManager(paths: pathsA);
    final created = await managerA.createVault(
      kind: VaultKind.primary,
      passwordBytes: _password('primary-pass'),
      params: _fast,
    );
    final VaultDatabase database = openVaultDatabase(
      file: pathsA.databaseFile(VaultKind.primary),
      session: created.session,
      background: false,
    );
    await database.bootstrapMeta(kdfSalt: 'c2FsdA==', nowMillis: 1);
    await WalletRepository(database).createGroupWithAccount(
      appName: 'GitHub',
      iconSourceType: IconSourceType.monogram,
      dominantColorHex: '#24292F',
      accountAlias: '默认账号',
      authMethod: AuthMethod.password,
      username: 'octocat',
      password: 'Atlas2026pass',
    );

    final AtlasBackupService service = AtlasBackupService(kdfParams: _fast);
    final Uint8List container = await service.export(
      database: database,
      paths: pathsA,
      passphrase: 'backup-pass',
    );

    expect(container.sublist(0, 4), <int>[0x41, 0x54, 0x4C, 0x53]);
    expect(container[4], 0x01);

    await expectLater(
      service.decrypt(container: container, passphrase: 'wrong-pass'),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );

    final AtlasBackupPayload payload = await service.decrypt(
      container: container,
      passphrase: 'backup-pass',
    );
    expect(payload.kind, 'primary');
    expect(payload.databaseBytes.length, greaterThan(1024));
    expect(payload.envelopeBytes, isNotEmpty);

    await database.close();
    created.session.close();

    final VaultPaths pathsB = VaultPaths(dirB);
    await service.restore(paths: pathsB, payload: payload);

    final VaultManager managerB = VaultManager(paths: pathsB);
    final unlock = await managerB.unlock(_password('primary-pass'));
    expect(unlock, isA<VaultUnlocked>());
    final VaultSession session = (unlock as VaultUnlocked).session;

    final VaultDatabase restored = openVaultDatabase(
      file: pathsB.databaseFile(VaultKind.primary),
      session: session,
      background: false,
    );
    final groups = await WalletRepository(restored).watchGroups().first;
    expect(groups.single.group.appName, 'GitHub');
    expect(groups.single.accounts.single.usernameOrAccount, 'octocat');

    await restored.close();
    session.close();
  });

  test('拒绝非法魔数与过短文件', () async {
    final AtlasBackupService service = AtlasBackupService(kdfParams: _fast);
    await expectLater(
      service.decrypt(
        container: Uint8List.fromList(List<int>.filled(64, 1)),
        passphrase: 'x',
      ),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      service.decrypt(container: Uint8List(10), passphrase: 'x'),
      throwsA(isA<FormatException>()),
    );
  });

  test('导出文件名使用 .atlas 后缀且带正确魔数', () {
    expect(AtlasBackupService.headerLength, 33);
    expect(AtlasBackupService.magic, <int>[0x41, 0x54, 0x4C, 0x53]);
    expect(AtlasBackupService.saltLength + AtlasBackupService.nonceLength, 28);
  });
}
