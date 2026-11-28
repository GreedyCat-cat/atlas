import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:atlas/core/database/vault_database.dart';
import 'package:atlas/core/security/key_derivation.dart';
import 'package:atlas/core/security/secure_buffer.dart';
import 'package:atlas/core/security/vault_kind.dart';
import 'package:atlas/core/security/vault_manager.dart';
import 'package:atlas/core/security/vault_paths.dart';
import 'package:atlas/core/security/vault_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const KdfParams _testParams = KdfParams(
  memoryKib: 1024,
  iterations: 1,
  parallelism: 1,
);

Uint8List _password(String value) => Uint8List.fromList(utf8.encode(value));

Uint8List _key(int seed) =>
    Uint8List.fromList(List<int>.generate(32, (int i) => (seed + i) & 0xFF));

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('atlas_vault_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('VaultDatabase + SQLCipher', () {
    test('正确密钥可读写，错误密钥无法读取', () async {
      final File file = File(p.join(tempDir.path, 'atlas_vault.db'));
      final VaultSession session = VaultSession(
        kind: VaultKind.primary,
        key: SecureBuffer.from(_key(1)),
      );

      final VaultDatabase database = openVaultDatabase(
        file: file,
        session: session,
        background: false,
      );
      await database.bootstrapMeta(kdfSalt: 'c2FsdA==', nowMillis: 1000);
      await database
          .into(database.appGroups)
          .insert(
            AppGroupsCompanion.insert(
              id: 'group-1',
              appName: '哔哩哔哩',
              createdAt: 1000,
              updatedAt: 1000,
            ),
          );
      await database.close();
      session.close();

      expect(await file.exists(), isTrue);
      final List<int> header = await file.openRead(0, 16).first;
      expect(
        utf8.decode(header, allowMalformed: true),
        isNot(contains('SQLite format 3')),
      );

      final VaultSession reopenedSession = VaultSession(
        kind: VaultKind.primary,
        key: SecureBuffer.from(_key(1)),
      );
      final VaultDatabase reopened = openVaultDatabase(
        file: file,
        session: reopenedSession,
        background: false,
      );
      final meta = await reopened.readMeta();
      expect(meta, isNotNull);
      expect(meta!.autoLockSeconds, 60);
      expect(meta.clipboardClearSeconds, 30);
      final groups = await reopened.select(reopened.appGroups).get();
      expect(groups.single.appName, '哔哩哔哩');
      await reopened.close();
      reopenedSession.close();

      final VaultSession wrongSession = VaultSession(
        kind: VaultKind.primary,
        key: SecureBuffer.from(_key(9)),
      );
      final VaultDatabase broken = openVaultDatabase(
        file: file,
        session: wrongSession,
        background: false,
      );
      await expectLater(broken.readMeta(), throwsA(anything));
      await broken.close();
      wrongSession.close();
    });
  });

  group('VaultManager 双层金库', () {
    test('主密码与伪装密码分别路由到对应金库', () async {
      final VaultPaths paths = VaultPaths(tempDir);
      final VaultManager manager = VaultManager(paths: paths);

      final created = await manager.createVault(
        kind: VaultKind.primary,
        passwordBytes: _password('primary-pass'),
        params: _testParams,
      );
      created.session.close();
      final decoy = await manager.createVault(
        kind: VaultKind.decoy,
        passwordBytes: _password('decoy-pass'),
        params: _testParams,
      );
      decoy.session.close();

      final primaryUnlock = await manager.unlock(_password('primary-pass'));
      expect(primaryUnlock, isA<VaultUnlocked>());
      expect((primaryUnlock as VaultUnlocked).session.kind, VaultKind.primary);
      primaryUnlock.session.close();

      final decoyUnlock = await manager.unlock(_password('decoy-pass'));
      expect(decoyUnlock, isA<VaultUnlocked>());
      expect((decoyUnlock as VaultUnlocked).session.kind, VaultKind.decoy);
      decoyUnlock.session.close();

      final failure = await manager.unlock(_password('nope-nope'));
      expect(failure, isA<VaultUnlockFailure>());
      expect((failure as VaultUnlockFailure).hadVault, isTrue);
    });

    test('未创建金库时解锁返回 hadVault=false', () async {
      final VaultManager manager = VaultManager(paths: VaultPaths(tempDir));
      final result = await manager.unlock(_password('anything'));
      expect(result, isA<VaultUnlockFailure>());
      expect((result as VaultUnlockFailure).hadVault, isFalse);
    });
  });
}
