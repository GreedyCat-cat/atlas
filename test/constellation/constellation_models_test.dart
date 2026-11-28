import 'package:atlas/core/database/vault_database.dart';
import 'package:atlas/features/constellation/domain/constellation_models.dart';
import 'package:atlas/features/wallet/domain/wallet_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

PassportRow _passport(String id, {int sortOrder = 0, String type = 'PHONE'}) {
  return PassportRow(
    id: id,
    passportType: type,
    displayName: '通行证 $id',
    identifierValue: '1380000$id',
    accentColorHex: '#0EA5E9',
    is2faProtected: 0,
    migrationStatus: 'ACTIVE',
    notes: null,
    sortOrder: sortOrder,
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
  String? totp,
  String? questions,
}) {
  return AccountEntryRow(
    id: id,
    appGroupId: groupId,
    accountAlias: '账号 $id',
    authMethod: 'PASSWORD',
    usernameOrAccount: 'user_$id',
    encryptedPassword: 'pass',
    passwordStrengthScore: 60,
    passwordHashFingerprint: null,
    totpSecret: totp,
    totpDigits: 6,
    totpPeriod: 30,
    securityQuestionsJson: questions,
    expireAt: null,
    notes: null,
    passwordUpdatedAt: 1,
    createdAt: 1,
    updatedAt: 1,
  );
}

AccountPassportLinkRow _link(
  String id,
  String accountId,
  String passportId, {
  String relation = 'PRIMARY_LOGIN',
  int unlinked = 0,
}) {
  return AccountPassportLinkRow(
    id: id,
    accountEntryId: accountId,
    passportId: passportId,
    relationType: relation,
    isUnlinked: unlinked,
    unlinkedAt: null,
    createdAt: 1,
  );
}

void main() {
  final PassportRow passportA = _passport('a');
  final PassportRow passportB = _passport('b', sortOrder: 1, type: 'EMAIL');
  final AppGroupRow group1 = _group('g1', 'GitHub');
  final AppGroupRow group2 = _group('g2', '知乎');
  final AppGroupRow group3 = _group('g3', '孤岛应用');

  final AccountEntryRow accountX = _account('x', 'g1');
  final AccountEntryRow accountY = _account('y', 'g1');
  final AccountEntryRow accountZ = _account('z', 'g2');
  final AccountEntryRow orphan = _account(
    'o',
    'g3',
    totp: null,
    questions: null,
  );

  final ConstellationGraph graph = ConstellationGraph(
    passports: <PassportRow>[passportA, passportB],
    groups: <WalletGroup>[
      WalletGroup(
        group: group1,
        accounts: <AccountEntryRow>[accountX, accountY],
      ),
      WalletGroup(group: group2, accounts: <AccountEntryRow>[accountZ]),
      WalletGroup(group: group3, accounts: <AccountEntryRow>[orphan]),
    ],
    links: <AccountPassportLinkRow>[
      _link('l1', 'x', 'a'),
      _link('l2', 'y', 'b', relation: 'RECOVERY_BINDING'),
      _link('l3', 'z', 'a'),
    ],
  );

  test('直连计数与孤岛识别', () {
    expect(graph.directAccountCount('a'), 2);
    expect(graph.isOrphan(orphan), isTrue);
    expect(graph.isOrphan(accountX), isFalse);
    expect(graph.orphanAccounts.map((AccountEntryRow a) => a.id), <String>[
      'o',
    ]);
  });

  test('级联影响半径包含一跳与二跳', () {
    final BlastRadius radius = graph.blastRadius('a');
    expect(radius.directAccountIds, <String>{'x', 'z'});
    expect(radius.secondaryAccountIds, <String>{'y'});
    expect(radius.total, 3);
    expect(radius.contains('y'), isTrue);
  });

  test('布局把通行证放在内圈、卡片放在外圈', () {
    final ConstellationLayout layout = ConstellationLayout.compute(
      size: const Size(400, 600),
      graph: graph,
    );
    expect(layout.passportPositions.length, 2);
    expect(layout.groupPositions.length, 3);

    for (final Offset position in layout.passportPositions.values) {
      expect(
        (position - layout.center).distance,
        closeTo(layout.innerRadius, 0.5),
      );
    }
    for (final Offset position in layout.groupPositions.values) {
      final double distance = (position - layout.center).distance;
      expect(distance, lessThanOrEqualTo(layout.outerRadius + 0.5));
      expect(distance, greaterThan(layout.innerRadius));
    }
  });

  test('命中测试可区分通行证与卡片', () {
    final ConstellationLayout layout = ConstellationLayout.compute(
      size: const Size(400, 600),
      graph: graph,
    );
    final Offset passportPos = layout.passportPositions['a']!;
    expect(layout.passportAt(passportPos), 'a');
    expect(layout.passportAt(const Offset(2, 2)), isNull);

    final Offset groupPos = layout.groupPositions['g2']!;
    expect(layout.groupAt(groupPos), 'g2');
  });

  test('单点故障判定', () {
    expect(graph.isSinglePointOfFailure(passportA), isFalse);
  });
}
