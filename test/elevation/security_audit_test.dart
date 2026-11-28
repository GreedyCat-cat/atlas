import 'package:atlas/core/database/vault_database.dart';
import 'package:atlas/features/constellation/domain/constellation_models.dart';
import 'package:atlas/features/elevation/domain/security_audit.dart';
import 'package:atlas/features/wallet/domain/wallet_models.dart';
import 'package:flutter_test/flutter_test.dart';

PassportRow _passport(String id) {
  return PassportRow(
    id: id,
    passportType: 'PHONE',
    displayName: '主手机号',
    identifierValue: '13800000000',
    accentColorHex: '#0EA5E9',
    is2faProtected: 0,
    migrationStatus: 'ACTIVE',
    notes: null,
    sortOrder: 0,
    createdAt: 1,
    updatedAt: 1,
  );
}

AppGroupRow _group(String id, String name) {
  return AppGroupRow(
    id: id,
    appName: name,
    packageName: null,
    websiteUrl: null,
    iconSourceType: 'MONOGRAM',
    iconRef: null,
    dominantColorHex: '#0EA5E9',
    isPinned: 0,
    sortOrder: 0,
    createdAt: 1,
    updatedAt: 1,
  );
}

AccountEntryRow _account(
  String id,
  String groupId, {
  required String password,
  required int strength,
  required int updatedAt,
  String? totp,
  String? questions,
}) {
  return AccountEntryRow(
    id: id,
    appGroupId: groupId,
    accountAlias: '小号 $id',
    authMethod: 'PASSWORD',
    usernameOrAccount: 'user_$id',
    encryptedPassword: password,
    passwordStrengthScore: strength,
    passwordHashFingerprint: null,
    totpSecret: totp,
    totpDigits: 6,
    totpPeriod: 30,
    securityQuestionsJson: questions,
    expireAt: null,
    notes: null,
    passwordUpdatedAt: updatedAt,
    createdAt: 1,
    updatedAt: 1,
  );
}

AccountPassportLinkRow _link(String id, String accountId, String passportId) {
  return AccountPassportLinkRow(
    id: id,
    accountEntryId: accountId,
    passportId: passportId,
    relationType: 'PRIMARY_LOGIN',
    isUnlinked: 0,
    unlinkedAt: null,
    createdAt: 1,
  );
}

/// 40 个账号全部挂在同一张未开 2FA 的手机号上，制造单点；
/// 其中两个账号复用同一弱密码且超期，另一个应用里留一个三无孤岛。
ConstellationGraph _buildAuditFixture() {
  final DateTime now = DateTime.fromMillisecondsSinceEpoch(
    200 * 24 * 3600 * 1000,
  );
  final int fresh = now.millisecondsSinceEpoch;
  final PassportRow passport = _passport('p1');
  final AppGroupRow github = _group('g1', 'GitHub');
  final AppGroupRow island = _group('g2', '孤岛应用');

  final List<AccountEntryRow> accounts = <AccountEntryRow>[];
  final List<AccountPassportLinkRow> links = <AccountPassportLinkRow>[];
  for (var i = 0; i < 40; i++) {
    final bool reused = i == 0 || i == 1;
    accounts.add(
      _account(
        'a$i',
        'g1',
        password: reused ? 'same-weak-pass' : 'unique-pass-$i',
        strength: i == 0 ? 20 : 60,
        updatedAt: i == 0 ? 0 : fresh,
      ),
    );
    links.add(_link('l$i', 'a$i', 'p1'));
  }
  final AccountEntryRow orphan = _account(
    'island-1',
    'g2',
    password: 'island-pass',
    strength: 60,
    updatedAt: fresh,
  );

  return ConstellationGraph(
    passports: <PassportRow>[passport],
    groups: <WalletGroup>[
      WalletGroup(group: github, accounts: accounts),
      WalletGroup(group: island, accounts: <AccountEntryRow>[orphan]),
    ],
    links: links,
  );
}

void main() {
  test('晴雨表识别复用、弱密码、超期、单点与孤岛', () {
    final ConstellationGraph graph = _buildAuditFixture();
    final SecurityReport report = SecurityAuditor.analyze(
      graph,
      now: DateTime.fromMillisecondsSinceEpoch(200 * 24 * 3600 * 1000),
    );

    expect(report.totalAccounts, 41);
    expect(report.countOf(SecurityIssueType.reusedPassword), 1);
    expect(report.countOf(SecurityIssueType.weakPassword), 1);
    expect(report.countOf(SecurityIssueType.stalePassword), 1);
    expect(report.countOf(SecurityIssueType.singlePoint), 1);
    expect(report.countOf(SecurityIssueType.orphanAccount), 1);
    expect(report.score, 65);
    expect(report.grade, '阴天');
  });

  test('健康金库评分 100', () {
    final ConstellationGraph graph = ConstellationGraph(
      passports: <PassportRow>[],
      groups: <WalletGroup>[],
      links: <AccountPassportLinkRow>[],
    );
    final SecurityReport report = SecurityAuditor.analyze(graph);
    expect(report.score, 100);
    expect(report.issues, isEmpty);
    expect(report.grade, '晴朗');
  });
}
