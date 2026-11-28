import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/vault_controller.dart';
import '../../../core/backup/csv_import.dart';
import '../../../core/backup/emergency_card_pdf.dart';
import '../../../core/backup/vault_snapshot_service.dart';
import '../../../core/database/vault_database.dart';
import '../../../core/platform/files_bridge.dart';
import '../../../core/security/vault_paths.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../shared/glass/atlas_canvas.dart';
import '../../../shared/glass/liquid_glass_card.dart';
import '../../constellation/application/constellation_providers.dart';
import '../../constellation/domain/constellation_models.dart';
import '../application/elevation_providers.dart';
import '../application/restore_flow.dart';
import 'air_bridge_page.dart';

/// 安全中心：加密备份/恢复、CSV 导入、应急卡、局域网闪传与自动快照。
class SecurityCenterPage extends ConsumerWidget {
  const SecurityCenterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<File>> snapshots = ref.watch(vaultSnapshotsProvider);

    return Scaffold(
      body: AtlasCanvas(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 20, 4),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      tooltip: '返回',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 4),
                    Text('安全中心', style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                  children: <Widget>[
                    const _SectionLabel('加密备份'),
                    _ActionTile(
                      icon: Icons.lock_outline,
                      title: '导出 .atlas 加密备份',
                      subtitle: 'ATLS 头 + Argon2id + AES-256-GCM，口令独立于主密码',
                      onTap: () => _export(context, ref),
                    ),
                    const SizedBox(height: 10),
                    _ActionTile(
                      icon: Icons.settings_backup_restore,
                      title: '从备份恢复',
                      subtitle: '选择 .atlas 文件，校验口令后覆盖当前金库',
                      onTap: () => _restore(context, ref),
                    ),
                    const SizedBox(height: 22),
                    const _SectionLabel('数据迁移'),
                    _ActionTile(
                      icon: Icons.table_chart_outlined,
                      title: '导入浏览器密码 CSV',
                      subtitle: 'Chrome / Edge 导出格式，按应用名合并为卡片',
                      onTap: () => _importCsv(context, ref),
                    ),
                    const SizedBox(height: 10),
                    _ActionTile(
                      icon: Icons.wifi_tethering,
                      title: '局域网面对面闪传',
                      subtitle: 'Air-Bridge：X25519 + AES-256-GCM，数据不出局域网',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              const AirBridgePage(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const _SectionLabel('纸质应急'),
                    _ActionTile(
                      icon: Icons.picture_as_pdf_outlined,
                      title: '生成 A4 应急恢复卡',
                      subtitle: '含恢复二维码与手写主密码提示栏，不打印任何明文密钥',
                      onTap: () => _exportPdf(context, ref),
                    ),
                    const SizedBox(height: 22),
                    const _SectionLabel('自动快照'),
                    _SnapshotCard(async: snapshots),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final VaultDatabase? database = ref
        .read(vaultControllerProvider.notifier)
        .database;
    if (database == null) {
      _toast(context, '金库未解锁');
      return;
    }
    final String? passphrase = await askAtlasPassphrase(
      context,
      title: '导出加密备份',
      description: '备份口令独立于主密码，忘记后将无法解密这份备份。请牢记或单独保管。',
      confirm: true,
    );
    if (passphrase == null || !context.mounted) return;

    final VaultPaths paths = await ref.read(vaultPathsProvider.future);
    if (!context.mounted) return;
    try {
      final Uint8List? bytes = await runWithBusy(
        context,
        () => ref
            .read(atlasBackupServiceProvider)
            .export(database: database, paths: paths, passphrase: passphrase),
      );
      if (bytes == null || !context.mounted) return;
      final String? saved = await FilesBridge().createDocument(
        fileName:
            'atlas_${DateTime.now().millisecondsSinceEpoch.toString()}.atlas',
        mimeType: 'application/octet-stream',
        bytes: bytes,
      );
      if (!context.mounted) return;
      _toast(context, saved == null ? '已取消保存' : '备份已保存');
    } catch (_) {
      if (context.mounted) _toast(context, '导出失败，请重试');
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final PickedFile? file = await FilesBridge().openDocument();
    if (file == null || !context.mounted) return;
    await restoreAtlasContainer(context, ref, file.bytes);
  }

  Future<void> _importCsv(BuildContext context, WidgetRef ref) async {
    final PickedFile? file = await FilesBridge().openDocument(
      mimeType: 'text/*',
    );
    if (file == null || !context.mounted) return;

    final List<CsvCredential> credentials = parsePasswordCsv(
      decodeCsvBytes(file.bytes),
    );
    if (credentials.isEmpty) {
      _toast(context, '没有解析到可用凭据');
      return;
    }
    final VaultDatabase? database = ref
        .read(vaultControllerProvider.notifier)
        .database;
    if (database == null) {
      _toast(context, '金库未解锁');
      return;
    }
    try {
      final int? imported = await runWithBusy(
        context,
        () => CsvImportService(database).import(credentials),
      );
      if (context.mounted && imported != null) {
        _toast(context, '已导入 $imported 条凭据');
      }
    } catch (_) {
      if (context.mounted) _toast(context, '导入失败，请检查 CSV 格式');
    }
  }

  Future<void> _exportPdf(BuildContext context, WidgetRef ref) async {
    final VaultDatabase? database = ref
        .read(vaultControllerProvider.notifier)
        .database;
    if (database == null) {
      _toast(context, '金库未解锁');
      return;
    }
    final VaultMetaRow? meta = await database.readMeta();
    if (!context.mounted) return;

    final ConstellationGraph? graph = ref
        .read(constellationGraphProvider)
        .value;
    final int accountCount = graph == null
        ? 0
        : graph.groups.fold<int>(
            0,
            (int sum, group) => sum + group.accounts.length,
          );
    final String payload =
        'atlas-recovery://v1?label=Atlas&salt=${meta?.kdfSalt ?? ''}'
        '&created=${meta?.createdAt ?? 0}';

    try {
      final Uint8List? bytes = await runWithBusy(
        context,
        () => EmergencyCardPdf.build(
          vaultLabel: 'Atlas Vault',
          createdAt: _formatDate(meta?.createdAt),
          recoveryPayload: payload,
          passportCount: graph?.passports.length ?? 0,
          accountCount: accountCount,
        ),
      );
      if (bytes == null || !context.mounted) return;
      final String? saved = await FilesBridge().createDocument(
        fileName: 'atlas_recovery_card.pdf',
        mimeType: 'application/pdf',
        bytes: bytes,
      );
      if (!context.mounted) return;
      _toast(context, saved == null ? '已取消保存' : '应急卡已保存为 PDF');
    } catch (_) {
      if (context.mounted) _toast(context, '生成应急卡失败');
    }
  }

  static String _formatDate(int? millis) {
    if (millis == null) return '—';
    final DateTime date = DateTime.fromMillisecondsSinceEpoch(millis);
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  static void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: AtlasPalette.slate,
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      tint: AtlasPalette.accent,
      padding: const EdgeInsets.fromLTRB(16, 15, 12, 15),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AtlasPalette.accent.withValues(alpha: 0.10),
            ),
            child: Icon(icon, size: 19, color: AtlasPalette.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AtlasPalette.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AtlasPalette.slate,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: AtlasPalette.slate),
        ],
      ),
    );
  }
}

class _SnapshotCard extends StatelessWidget {
  const _SnapshotCard({required this.async});

  final AsyncValue<List<File>> async;

  @override
  Widget build(BuildContext context) {
    final List<File> snapshots = async.value ?? const <File>[];
    return LiquidGlassCard(
      tint: AtlasPalette.mint,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.history, size: 18, color: AtlasPalette.mint),
              const SizedBox(width: 8),
              Text(
                '滚动快照 ${snapshots.length}/${VaultSnapshotService.keep}',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AtlasPalette.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            snapshots.isEmpty
                ? '首次锁定后会自动保存一份加密库副本（含密钥信封）。'
                : '最近一份：${_stamp(snapshots.first)}。每次锁定自动保存并仅保留最近 ${VaultSnapshotService.keep} 份。',
            style: const TextStyle(
              fontSize: 11,
              color: AtlasPalette.slate,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  static String _stamp(File file) {
    final String name = file.uri.pathSegments.last;
    if (!name.startsWith('atlas_') || name.length < 25) return name;
    final String digits = name.substring(6, 23);
    return '${digits.substring(0, 4)}-${digits.substring(4, 6)}-'
        '${digits.substring(6, 8)} ${digits.substring(8, 10)}:'
        '${digits.substring(10, 12)}';
  }
}
