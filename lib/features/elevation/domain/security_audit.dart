import '../../../core/database/vault_database.dart';
import '../../constellation/domain/constellation_models.dart';

/// 安全审计问题类型。
enum SecurityIssueType {
  reusedPassword('密码复用'),
  weakPassword('弱密码'),
  stalePassword('超 180 天未改'),
  singlePoint('高风险单点通行证'),
  orphanAccount('三无孤岛账号');

  const SecurityIssueType(this.label);

  final String label;
}

final class SecurityIssue {
  const SecurityIssue({
    required this.type,
    required this.title,
    required this.detail,
    required this.severity,
    this.accountIds = const <String>[],
    this.passportId,
  });

  final SecurityIssueType type;
  final String title;
  final String detail;

  /// 1 = 提示，2 = 警告，3 = 严重。
  final int severity;
  final List<String> accountIds;
  final String? passportId;
}

final class SecurityReport {
  const SecurityReport({
    required this.score,
    required this.issues,
    required this.totalAccounts,
  });

  final int score;
  final List<SecurityIssue> issues;
  final int totalAccounts;

  int countOf(SecurityIssueType type) =>
      issues.where((SecurityIssue issue) => issue.type == type).length;

  String get grade {
    if (score >= 90) return '晴朗';
    if (score >= 75) return '多云';
    if (score >= 55) return '阴天';
    return '雷暴';
  }
}

/// 纯本地安全晴雨表：不改库、只读分析。
abstract final class SecurityAuditor {
  static SecurityReport analyze(ConstellationGraph graph, {DateTime? now}) {
    final DateTime moment = now ?? DateTime.now();
    final List<SecurityIssue> issues = <SecurityIssue>[];

    // 1) 密码复用：按明文分组（仅在内存中比较，不落盘）。
    final Map<String, List<AccountEntryRow>> byPassword =
        <String, List<AccountEntryRow>>{};
    for (final group in graph.groups) {
      for (final AccountEntryRow account in group.accounts) {
        final String? password = account.encryptedPassword;
        if (password == null || password.isEmpty) continue;
        byPassword
            .putIfAbsent(password, () => <AccountEntryRow>[])
            .add(account);
      }
    }
    for (final MapEntry<String, List<AccountEntryRow>> entry
        in byPassword.entries) {
      if (entry.value.length < 2) continue;
      issues.add(
        SecurityIssue(
          type: SecurityIssueType.reusedPassword,
          title: '${entry.value.length} 个账号使用相同密码',
          detail: entry.value
              .map((AccountEntryRow account) {
                final AppGroupRow? group = graph.groupsByAccountId[account.id];
                return '${group?.appName ?? '未知'}·${account.accountAlias}';
              })
              .take(4)
              .join('、'),
          severity: 3,
          accountIds: entry.value.map((AccountEntryRow a) => a.id).toList(),
        ),
      );
    }

    // 2) 弱密码
    final List<AccountEntryRow> weak = <AccountEntryRow>[
      for (final group in graph.groups)
        for (final AccountEntryRow account in group.accounts)
          if ((account.passwordStrengthScore ?? 100) < 50 &&
              (account.encryptedPassword ?? '').isNotEmpty)
            account,
    ];
    if (weak.isNotEmpty) {
      issues.add(
        SecurityIssue(
          type: SecurityIssueType.weakPassword,
          title: '${weak.length} 个弱密码',
          detail: '强度评分低于 50，建议用生成器替换',
          severity: 2,
          accountIds: weak.map((AccountEntryRow a) => a.id).toList(),
        ),
      );
    }

    // 3) 超过 180 天未改
    final int staleThreshold = moment
        .subtract(const Duration(days: 180))
        .millisecondsSinceEpoch;
    final List<AccountEntryRow> stale = <AccountEntryRow>[
      for (final group in graph.groups)
        for (final AccountEntryRow account in group.accounts)
          if (account.passwordUpdatedAt < staleThreshold &&
              (account.encryptedPassword ?? '').isNotEmpty)
            account,
    ];
    if (stale.isNotEmpty) {
      issues.add(
        SecurityIssue(
          type: SecurityIssueType.stalePassword,
          title: '${stale.length} 个密码超过 180 天未更换',
          detail: '建议按整改队列逐个轮换',
          severity: 2,
          accountIds: stale.map((AccountEntryRow a) => a.id).toList(),
        ),
      );
    }

    // 4) 高风险单点通行证
    for (final PassportRow passport in graph.passports) {
      if (graph.isSinglePointOfFailure(passport)) {
        issues.add(
          SecurityIssue(
            type: SecurityIssueType.singlePoint,
            title: '${passport.displayName} 是高风险单点',
            detail: '关联 ${graph.directAccountCount(passport.id)} 个账号且自身未开启 2FA',
            severity: 3,
            passportId: passport.id,
          ),
        );
      }
    }

    // 5) 三无孤岛
    final List<AccountEntryRow> orphans = graph.orphanAccounts;
    if (orphans.isNotEmpty) {
      issues.add(
        SecurityIssue(
          type: SecurityIssueType.orphanAccount,
          title: '${orphans.length} 个三无孤岛账号',
          detail: '无通行证绑定、无 2FA、无密保',
          severity: 1,
          accountIds: orphans.map((AccountEntryRow a) => a.id).toList(),
        ),
      );
    }

    final int totalAccounts = graph.groups.fold<int>(
      0,
      (int sum, group) => sum + group.accounts.length,
    );
    return SecurityReport(
      score: _score(issues),
      issues: issues,
      totalAccounts: totalAccounts,
    );
  }

  static int _score(List<SecurityIssue> issues) {
    double score = 100;
    for (final SecurityIssue issue in issues) {
      score -= switch (issue.type) {
        SecurityIssueType.reusedPassword => 10.0,
        SecurityIssueType.weakPassword => 6.0,
        SecurityIssueType.stalePassword => 4.0,
        SecurityIssueType.singlePoint => 12.0,
        SecurityIssueType.orphanAccount => 3.0,
      };
    }
    return score.round().clamp(0, 100);
  }
}
