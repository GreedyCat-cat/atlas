import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/atlas_palette.dart';
import '../../../core/sync/cdn_sync.dart';
import '../../../shared/glass/atlas_canvas.dart';
import '../../../shared/glass/liquid_glass_card.dart';
import '../application/elevation_providers.dart';
import '../domain/security_audit.dart';
import 'security_center_page.dart';

/// Atlas Elevation（安全晴雨表）：离线健康评分 + 整改队列 + 安全中心入口。
class ElevationPage extends ConsumerWidget {
  const ElevationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<SecurityReport> async = ref.watch(securityReportProvider);

    return Scaffold(
      body: AtlasCanvas(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 4),
                child: Row(
                  children: <Widget>[
                    Text('晴雨表', style: Theme.of(context).textTheme.titleLarge),
                    const Spacer(),
                    IconButton(
                      tooltip: '安全中心',
                      onPressed: () => _openSecurityCenter(context),
                      icon: const Icon(Icons.shield_outlined),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: async.when(
                  loading: () => const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  error: (Object error, StackTrace stack) => Center(
                    child: Text(
                      '无法生成安全报告',
                      style: TextStyle(color: AtlasPalette.danger),
                    ),
                  ),
                  data: (SecurityReport report) => _ReportBody(report: report),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSecurityCenter(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const SecurityCenterPage(),
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody({required this.report});

  final SecurityReport report;

  @override
  Widget build(BuildContext context) {
    final Color tone = switch (report.grade) {
      '晴朗' => AtlasPalette.mint,
      '多云' => AtlasPalette.accent,
      '阴天' => AtlasPalette.amber,
      _ => AtlasPalette.danger,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 150),
      children: <Widget>[
        _WeatherCard(report: report, tone: tone),
        if (atlasCdnManifestUrl.isNotEmpty) ...<Widget>[
          const SizedBox(height: 14),
          const _AnnouncementCard(),
        ],
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            Text('整改队列', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(width: 8),
            if (report.issues.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${report.issues.length}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: tone,
                  ),
                ),
              ),
            const Spacer(),
            if (report.issues.isNotEmpty)
              TextButton(
                onPressed: () => _openQueue(context),
                child: const Text('一键整改'),
              ),
          ],
        ),
        const SizedBox(height: 4),
        if (report.issues.isEmpty)
          const _AllClearCard()
        else
          for (final SecurityIssue issue in report.issues)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _IssueTile(issue: issue),
            ),
        const SizedBox(height: 10),
        Text('数据与容灾', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        _SecurityCenterEntry(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (BuildContext context) => const SecurityCenterPage(),
            ),
          ),
        ),
      ],
    );
  }

  void _openQueue(BuildContext context) {
    final List<SecurityIssue> sorted = <SecurityIssue>[...report.issues]
      ..sort((SecurityIssue a, SecurityIssue b) => b.severity - a.severity);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AtlasPalette.canvas,
      builder: (BuildContext context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (BuildContext context, ScrollController controller) {
          return ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: <Widget>[
              Text('整改清单', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              const Text(
                '按严重程度排序。每完成一项，晴雨表评分会实时回升。',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AtlasPalette.slate,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < sorted.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _QueueStep(index: i + 1, issue: sorted[i]),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({required this.report, required this.tone});

  final SecurityReport report;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      tint: tone,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      tone.withValues(alpha: 0.28),
                      tone.withValues(alpha: 0.04),
                    ],
                  ),
                  border: Border.all(color: tone.withValues(alpha: 0.35)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      '${report.score}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: tone,
                        height: 1.05,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    Text(
                      '分',
                      style: TextStyle(
                        fontSize: 10,
                        color: tone.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      report.grade,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AtlasPalette.ink,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _summary(report),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AtlasPalette.slate,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              _Stat(label: '账号', value: '${report.totalAccounts}'),
              _Stat(label: '待整改', value: '${report.issues.length}'),
              _Stat(
                label: '严重',
                value:
                    '${report.issues.where((SecurityIssue i) => i.severity >= 3).length}',
              ),
              _Stat(
                label: '孤岛',
                value: '${report.countOf(SecurityIssueType.orphanAccount)}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _summary(SecurityReport report) {
    if (report.totalAccounts == 0) {
      return '还没有账号。先在卡包建一张卡，晴雨表会开始工作。';
    }
    if (report.issues.isEmpty) {
      return '未发现复用、弱密码、超期、单点或孤岛问题。';
    }
    return '发现 ${report.issues.length} 类风险，建议按整改队列逐项处理。';
  }
}

class _AnnouncementCard extends ConsumerWidget {
  const _AnnouncementCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<CdnManifest?> async = ref.watch(cdnManifestProvider);
    return async.when(
      loading: () => const SizedBox.shrink(),
      error: (Object error, StackTrace stack) =>
          _OfflineNotice(onRetry: () => ref.invalidate(cdnManifestProvider)),
      data: (CdnManifest? manifest) {
        if (manifest == null) {
          return _OfflineNotice(
            onRetry: () => ref.invalidate(cdnManifestProvider),
          );
        }
        return LiquidGlassCard(
          tint: AtlasPalette.violet,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.campaign_outlined,
                    size: 18,
                    color: AtlasPalette.violet,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '更新公告',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AtlasPalette.ink,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'v${manifest.version}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AtlasPalette.slate,
                    ),
                  ),
                ],
              ),
              if (manifest.announcement != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  manifest.announcement!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AtlasPalette.slate,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      tint: AtlasPalette.slate,
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.cloud_off_outlined,
            size: 16,
            color: AtlasPalette.slate,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              '暂时无法获取公告，已静默降级为离线模式',
              style: TextStyle(fontSize: 11, color: AtlasPalette.slate),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('重试')),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AtlasPalette.ink,
              fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AtlasPalette.slate),
          ),
        ],
      ),
    );
  }
}

class _IssueTile extends StatelessWidget {
  const _IssueTile({required this.issue});

  final SecurityIssue issue;

  Color get _tone => switch (issue.severity) {
    3 => AtlasPalette.danger,
    2 => AtlasPalette.amber,
    _ => AtlasPalette.accent,
  };

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      tint: _tone,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      onTap: () => _openDetail(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _tone.withValues(alpha: 0.14),
            ),
            child: Icon(_iconFor(issue.type), size: 16, color: _tone),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  issue.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AtlasPalette.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  issue.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AtlasPalette.slate,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Icon(
              Icons.chevron_right,
              size: 18,
              color: AtlasPalette.slate,
            ),
          ),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AtlasPalette.canvas,
      builder: (BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 2, 22, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              issue.type.label,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              issue.title,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AtlasPalette.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _adviceFor(issue.type),
              style: const TextStyle(
                fontSize: 12.5,
                color: AtlasPalette.slate,
                height: 1.6,
              ),
            ),
            if (issue.accountIds.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              Text(
                '涉及 ${issue.accountIds.length} 个账号',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AtlasPalette.slate,
                ),
              ),
            ],
            if (issue.passportId != null) ...<Widget>[
              const SizedBox(height: 14),
              const Text(
                '涉及 1 张核心通行证',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AtlasPalette.slate,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _adviceFor(SecurityIssueType type) => switch (type) {
    SecurityIssueType.reusedPassword =>
      '为每个账号生成独立密码：打开卡片 → 编辑 → 使用密码生成器替换，再逐个更新到对应应用。',
    SecurityIssueType.weakPassword =>
      '使用 20 位以上、大小写 + 数字 + 符号的随机密码；生成器会实时显示熵值。',
    SecurityIssueType.stalePassword => '优先轮换邮箱、支付与社交账号的密码，其余按季度错峰更新。',
    SecurityIssueType.singlePoint => '为这张通行证开启 2FA，或把部分账号迁到第二张通行证，降低一次失守的连锁风险。',
    SecurityIssueType.orphanAccount => '给孤岛账号绑定主登录通行证；若已弃用，直接在星图或卡包删除。',
  };

  static IconData _iconFor(SecurityIssueType type) => switch (type) {
    SecurityIssueType.reusedPassword => Icons.copy_all_outlined,
    SecurityIssueType.weakPassword => Icons.trending_down,
    SecurityIssueType.stalePassword => Icons.schedule,
    SecurityIssueType.singlePoint => Icons.warning_amber_rounded,
    SecurityIssueType.orphanAccount => Icons.blur_off,
  };
}

class _QueueStep extends StatelessWidget {
  const _QueueStep({required this.index, required this.issue});

  final int index;
  final SecurityIssue issue;

  @override
  Widget build(BuildContext context) {
    final Color tone = switch (issue.severity) {
      3 => AtlasPalette.danger,
      2 => AtlasPalette.amber,
      _ => AtlasPalette.accent,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tone.withValues(alpha: 0.14),
          ),
          child: Text(
            '$index',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: tone,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${issue.type.label} · ${issue.title}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AtlasPalette.ink,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _IssueTile._adviceFor(issue.type),
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AtlasPalette.slate,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AllClearCard extends StatelessWidget {
  const _AllClearCard();

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      tint: AtlasPalette.mint,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.verified_outlined,
            color: AtlasPalette.mint,
            size: 24,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              '没有待整改项。保持独立密码与定期轮换即可。',
              style: TextStyle(
                fontSize: 12.5,
                color: AtlasPalette.slate,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SecurityCenterEntry extends StatelessWidget {
  const _SecurityCenterEntry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      tint: AtlasPalette.accent,
      padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AtlasPalette.accent.withValues(alpha: 0.12),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  size: 20,
                  color: AtlasPalette.accent,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  '安全中心',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AtlasPalette.ink,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AtlasPalette.slate,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '加密备份与恢复 · 浏览器 CSV 导入 · 应急恢复卡 · 局域网闪传 · 自动快照',
            style: TextStyle(
              fontSize: 11.5,
              color: AtlasPalette.slate,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
