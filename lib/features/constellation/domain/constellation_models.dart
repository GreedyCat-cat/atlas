import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/database/vault_database.dart';
import '../../wallet/domain/wallet_models.dart';

/// 通行证类型（`identity_passports.passport_type`）。
enum PassportType {
  phone('PHONE', '手机号', Color(0xFF0EA5E9)),
  email('EMAIL', '邮箱', Color(0xFF8B5CF6)),
  wechat('WECHAT', '微信', Color(0xFF07C160)),
  appleId('APPLE_ID', 'Apple ID', Color(0xFF111111)),
  google('GOOGLE', 'Google', Color(0xFF4285F4)),
  qq('QQ', 'QQ', Color(0xFF12B7F5)),
  other('OTHER', '其他', Color(0xFF475569));

  const PassportType(this.dbValue, this.label, this.color);

  final String dbValue;
  final String label;
  final Color color;

  static PassportType fromDb(String? value) {
    for (final PassportType type in PassportType.values) {
      if (type.dbValue == value) return type;
    }
    return PassportType.other;
  }
}

/// 迁移状态机：ACTIVE → MIGRATING → ARCHIVED。
enum MigrationStatus {
  active('ACTIVE'),
  migrating('MIGRATING'),
  archived('ARCHIVED');

  const MigrationStatus(this.dbValue);

  final String dbValue;

  static MigrationStatus fromDb(String? value) {
    for (final MigrationStatus status in MigrationStatus.values) {
      if (status.dbValue == value) return status;
    }
    return MigrationStatus.active;
  }
}

enum RelationType {
  primaryLogin('PRIMARY_LOGIN', '主登录'),
  recoveryBinding('RECOVERY_BINDING', '密保/换绑'),
  oauthGrant('OAUTH_GRANT', '第三方授权');

  const RelationType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static RelationType fromDb(String? value) {
    for (final RelationType type in RelationType.values) {
      if (type.dbValue == value) return type;
    }
    return RelationType.primaryLogin;
  }
}

/// 星图数据快照。
final class ConstellationGraph {
  ConstellationGraph({
    required this.passports,
    required this.groups,
    required this.links,
  });

  final List<PassportRow> passports;
  final List<WalletGroup> groups;
  final List<AccountPassportLinkRow> links;

  late final Map<String, AccountEntryRow> accountsById =
      <String, AccountEntryRow>{
        for (final WalletGroup group in groups)
          for (final AccountEntryRow account in group.accounts)
            account.id: account,
      };

  late final Map<String, AppGroupRow> groupsByAccountId = <String, AppGroupRow>{
    for (final WalletGroup group in groups)
      for (final AccountEntryRow account in group.accounts)
        account.id: group.group,
  };

  late final Map<String, List<AccountPassportLinkRow>> linksByPassport =
      <String, List<AccountPassportLinkRow>>{
        for (final PassportRow passport in passports)
          passport.id: links
              .where(
                (AccountPassportLinkRow link) => link.passportId == passport.id,
              )
              .toList(growable: false),
      };

  bool get isEmpty => passports.isEmpty && groups.isEmpty;

  /// 与某通行证直连的小号数量（不区分关系类型）。
  int directAccountCount(String passportId) =>
      linksByPassport[passportId]?.length ?? 0;

  /// 该小号关联的通行证 id 集合。
  Set<String> passportIdsOfAccount(String accountId) => links
      .where((AccountPassportLinkRow link) => link.accountEntryId == accountId)
      .map((AccountPassportLinkRow link) => link.passportId)
      .toSet();

  /// 三无孤岛：无绑定、无 2FA、无密保。
  bool isOrphan(AccountEntryRow account) {
    final bool noLinks = passportIdsOfAccount(account.id).isEmpty;
    final bool noTotp = (account.totpSecret ?? '').isEmpty;
    final bool noQuestions = (account.securityQuestionsJson ?? '').isEmpty;
    return noLinks && noTotp && noQuestions;
  }

  List<AccountEntryRow> get orphanAccounts => <AccountEntryRow>[
    for (final WalletGroup group in groups)
      for (final AccountEntryRow account in group.accounts)
        if (isOrphan(account)) account,
  ];

  /// 级联影响半径：一跳直连 + 二跳「同应用下通过其他通行证做密保找回」的小号。
  BlastRadius blastRadius(String passportId) {
    final Set<String> hop1 = <String>{};
    for (final AccountPassportLinkRow link
        in linksByPassport[passportId] ?? const <AccountPassportLinkRow>[]) {
      hop1.add(link.accountEntryId);
    }

    final Set<String> hop2 = <String>{};
    final Set<String> groupsTouched = <String>{
      for (final String accountId in hop1)
        if (groupsByAccountId[accountId] != null)
          groupsByAccountId[accountId]!.id,
    };
    for (final WalletGroup group in groups) {
      if (!groupsTouched.contains(group.group.id)) continue;
      for (final AccountEntryRow account in group.accounts) {
        if (hop1.contains(account.id)) continue;
        final bool recovery = links.any(
          (AccountPassportLinkRow link) =>
              link.accountEntryId == account.id &&
              link.passportId != passportId &&
              link.relationType == RelationType.recoveryBinding.dbValue,
        );
        if (recovery) hop2.add(account.id);
      }
    }
    return BlastRadius(
      passportId: passportId,
      directAccountIds: hop1,
      secondaryAccountIds: hop2,
    );
  }

  /// 通行证是否为高风险单点（> 40 个账号且自身未开 2FA）。
  bool isSinglePointOfFailure(PassportRow passport) =>
      passport.is2faProtected == 0 && directAccountCount(passport.id) >= 40;

  /// 每条边对应的行星节点（应用卡）id。
  String? groupIdOfLink(AccountPassportLinkRow link) =>
      groupsByAccountId[link.accountEntryId]?.id;
}

final class BlastRadius {
  const BlastRadius({
    required this.passportId,
    required this.directAccountIds,
    required this.secondaryAccountIds,
  });

  final String passportId;
  final Set<String> directAccountIds;
  final Set<String> secondaryAccountIds;

  int get total => directAccountIds.length + secondaryAccountIds.length;
  bool contains(String accountId) =>
      directAccountIds.contains(accountId) ||
      secondaryAccountIds.contains(accountId);
}

/// 星图布局：内圈恒星（通行证）+ 外圈行星（应用卡）。
final class ConstellationLayout {
  ConstellationLayout._({
    required this.center,
    required this.passportPositions,
    required this.groupPositions,
    required this.innerRadius,
    required this.outerRadius,
  });

  final Offset center;
  final Map<String, Offset> passportPositions;
  final Map<String, Offset> groupPositions;
  final double innerRadius;
  final double outerRadius;

  static ConstellationLayout compute({
    required Size size,
    required ConstellationGraph graph,
  }) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double shortest = math.min(size.width, size.height);
    final double innerRadius = math.min(shortest * 0.23, 108);
    final double outerRadius = math.min(shortest * 0.43, 196);

    final Map<String, Offset> passportPositions = <String, Offset>{};
    final List<PassportRow> passports = graph.passports;
    for (var i = 0; i < passports.length; i++) {
      final double angle = -math.pi / 2 + (2 * math.pi * i) / passports.length;
      passportPositions[passports[i].id] = Offset(
        center.dx + innerRadius * math.cos(angle),
        center.dy + innerRadius * math.sin(angle),
      );
    }

    final Map<String, Offset> groupPositions = <String, Offset>{};
    final List<WalletGroup> groups = graph.groups;
    if (graph.passports.isEmpty) {
      for (var i = 0; i < groups.length; i++) {
        final double angle = -math.pi / 2 + (2 * math.pi * i) / groups.length;
        groupPositions[groups[i].group.id] = Offset(
          center.dx + outerRadius * math.cos(angle),
          center.dy + outerRadius * math.sin(angle),
        );
      }
      return ConstellationLayout._(
        center: center,
        passportPositions: passportPositions,
        groupPositions: groupPositions,
        innerRadius: innerRadius,
        outerRadius: outerRadius,
      );
    }

    // 按「主导通行证」分组到扇区，未绑定的卡片放到末尾的孤儿扇区。
    final int sectors = graph.passports.length + 1;
    final Map<int, List<WalletGroup>> bySector = <int, List<WalletGroup>>{
      for (var i = 0; i < sectors; i++) i: <WalletGroup>[],
    };

    for (final WalletGroup group in groups) {
      final Set<String> passportIds = <String>{};
      for (final AccountEntryRow account in group.accounts) {
        passportIds.addAll(graph.passportIdsOfAccount(account.id));
      }
      if (passportIds.isEmpty) {
        bySector[sectors - 1]!.add(group);
        continue;
      }
      final int index = graph.passports.indexWhere(
        (PassportRow passport) => passport.id == passportIds.first,
      );
      bySector[(index < 0 ? sectors - 1 : index)]!.add(group);
    }

    for (var sector = 0; sector < sectors; sector++) {
      final List<WalletGroup> sectorGroups = bySector[sector]!;
      final double sectorStart =
          -math.pi / 2 + (2 * math.pi * sector) / sectors;
      final double sectorSize = (2 * math.pi) / sectors;
      for (var i = 0; i < sectorGroups.length; i++) {
        final double angle =
            sectorStart +
            sectorSize * ((i + 0.5) / math.max(sectorGroups.length, 1));
        final double radius = outerRadius - (i.isEven ? 0 : 12);
        groupPositions[sectorGroups[i].group.id] = Offset(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
      }
    }

    return ConstellationLayout._(
      center: center,
      passportPositions: passportPositions,
      groupPositions: groupPositions,
      innerRadius: innerRadius,
      outerRadius: outerRadius,
    );
  }

  String? passportAt(Offset point, {double hitRadius = 34}) {
    for (final MapEntry<String, Offset> entry in passportPositions.entries) {
      if ((entry.value - point).distance <= hitRadius) return entry.key;
    }
    return null;
  }

  String? groupAt(Offset point, {double hitRadius = 28}) {
    for (final MapEntry<String, Offset> entry in groupPositions.entries) {
      if ((entry.value - point).distance <= hitRadius) return entry.key;
    }
    return null;
  }
}
