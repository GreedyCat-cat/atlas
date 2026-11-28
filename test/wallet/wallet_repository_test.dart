import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:atlas/core/database/vault_database.dart';
import 'package:atlas/core/security/secure_buffer.dart';
import 'package:atlas/core/security/vault_kind.dart';
import 'package:atlas/core/security/vault_session.dart';
import 'package:atlas/features/wallet/data/wallet_repository.dart';
import 'package:atlas/features/wallet/domain/wallet_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Uint8List _key() =>
    Uint8List.fromList(List<int>.generate(32, (int i) => (7 + i) & 0xFF));

void main() {
  late Directory tempDir;
  late VaultSession session;
  late VaultDatabase database;
  late WalletRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('atlas_wallet_test_');
    final File file = File(p.join(tempDir.path, 'atlas_vault.db'));
    session = VaultSession(
      kind: VaultKind.primary,
      key: SecureBuffer.from(_key()),
    );
    database = openVaultDatabase(
      file: file,
      session: session,
      background: false,
    );
    await database.bootstrapMeta(
      kdfSalt: base64Encode(List<int>.filled(16, 1)),
      nowMillis: 1000,
    );
    repository = WalletRepository(database);
  });

  tearDown(() async {
    await database.close();
    session.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('创建卡片与小号后可按置顶排序读取', () async {
    await repository.createGroupWithAccount(
      appName: '哔哩哔哩',
      packageName: 'tv.danmaku.bili',
      iconSourceType: IconSourceType.installedApp,
      iconRef: 'tv.danmaku.bili',
      dominantColorHex: '#FB7299',
      accountAlias: '默认账号',
      authMethod: AuthMethod.oauthWechat,
      username: '13812348899',
      password: 'Bili#2026',
    );
    await repository.createGroupWithAccount(
      appName: '知乎',
      packageName: null,
      iconSourceType: IconSourceType.monogram,
      dominantColorHex: '#0084FF',
      accountAlias: '工作号',
      authMethod: AuthMethod.password,
      username: 'atlas@example.com',
      password: 'Zhihu#2026',
      isPinned: true,
    );

    final List<WalletGroup> groups = await repository.watchGroups().first;
    expect(groups, hasLength(2));
    expect(groups.first.group.appName, '知乎');
    expect(groups.first.accounts.single.accountAlias, '工作号');
  });

  test('追加、编辑与删除小号', () async {
    final String groupId = await repository.createGroupWithAccount(
      appName: '微信',
      iconSourceType: IconSourceType.monogram,
      dominantColorHex: '#07C160',
      accountAlias: '大号',
      authMethod: AuthMethod.smsCode,
      username: 'wx_main',
    );

    await repository.addAccount(
      groupId: groupId,
      accountAlias: '小号',
      authMethod: AuthMethod.password,
      username: 'wx_second',
      password: 'Wx#2026pass',
    );

    WalletGroup group = (await repository.watchGroups().first).single;
    expect(group.accountCount, 2);

    final accountId = group.accounts.last.id;
    await repository.updateAccount(
      accountId: accountId,
      groupId: groupId,
      accountAlias: '工作小号',
      authMethod: AuthMethod.password,
      username: 'wx_work',
      password: 'Wx#2026work',
    );

    group = (await repository.watchGroups().first).single;
    expect(group.accounts.last.accountAlias, '工作小号');
    expect(group.accounts.last.usernameOrAccount, 'wx_work');

    await repository.deleteAccount(accountId);
    group = (await repository.watchGroups().first).single;
    expect(group.accountCount, 1);

    await repository.deleteGroup(groupId);
    expect(await repository.watchGroups().first, isEmpty);
  });

  test('自动填充导出只包含有包名且有密码的条目', () async {
    await repository.createGroupWithAccount(
      appName: '哔哩哔哩',
      packageName: 'tv.danmaku.bili',
      iconSourceType: IconSourceType.installedApp,
      dominantColorHex: '#FB7299',
      accountAlias: '默认账号',
      authMethod: AuthMethod.password,
      username: '13812348899',
      password: 'Bili#2026',
    );
    await repository.createGroupWithAccount(
      appName: '无包名应用',
      iconSourceType: IconSourceType.monogram,
      dominantColorHex: '#0EA5E9',
      accountAlias: '默认账号',
      authMethod: AuthMethod.password,
      username: 'user',
      password: 'NoPkg#2026',
    );

    final entries = await repository.exportAutofillEntries();
    expect(entries, hasLength(1));
    expect(entries.single.packageName, 'tv.danmaku.bili');
    expect(entries.single.password, 'Bili#2026');
  });
}
