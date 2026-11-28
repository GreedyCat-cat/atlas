import 'dart:async';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/atlas_navigator.dart';
import '../../../app/vault_controller.dart';
import '../../../core/backup/atlas_backup_service.dart';
import '../../../core/platform/app_bridge.dart';
import '../../../core/security/vault_paths.dart';
import '../../../core/theme/atlas_palette.dart';
import '../application/elevation_providers.dart';

/// 显示一个不可取消的进度对话框并执行 [action]；结束时关闭对话框。
/// 显示一层不可点击的进度遮罩并执行 [action]。
///
/// 直接用 [OverlayEntry] 而不是 `showDialog`：口令对话框刚关闭时导航器仍在
/// 过渡中，新的 DialogRoute 可能迟迟不构建，导致遮罩关不掉。
Future<T?> runWithBusy<T>(
  BuildContext context,
  Future<T> Function() action,
) async {
  final OverlayState? overlay = Overlay.maybeOf(context, rootOverlay: true);
  final OverlayEntry entry = OverlayEntry(
    builder: (BuildContext context) => const _BusyCurtain(),
  );
  overlay?.insert(entry);
  await SchedulerBinding.instance.endOfFrame;
  try {
    return await action();
  } finally {
    if (entry.mounted) entry.remove();
    entry.dispose();
  }
}

class _BusyCurtain extends StatelessWidget {
  const _BusyCurtain();

  @override
  Widget build(BuildContext context) {
    return const Positioned.fill(
      child: AbsorbPointer(
        child: ColoredBox(
          color: Color(0x59000000),
          child: Center(
            child: SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// 备份口令输入框；[confirm] 为真时要求二次确认且至少 8 位。
Future<String?> askAtlasPassphrase(
  BuildContext context, {
  required String title,
  required String description,
  bool confirm = false,
}) async {
  final TextEditingController first = TextEditingController();
  final TextEditingController second = TextEditingController();
  String? error;
  var obscure = true;

  final String? result = await showDialog<String>(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AtlasPalette.slate,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: first,
                  autofocus: true,
                  obscureText: obscure,
                  onChanged: (_) => setState(() => error = null),
                  decoration: InputDecoration(
                    labelText: '备份口令',
                    isDense: true,
                    suffixIcon: IconButton(
                      tooltip: obscure ? '显示' : '隐藏',
                      onPressed: () => setState(() => obscure = !obscure),
                      icon: Icon(
                        obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                if (confirm) ...<Widget>[
                  const SizedBox(height: 12),
                  TextField(
                    controller: second,
                    obscureText: obscure,
                    onChanged: (_) => setState(() => error = null),
                    decoration: const InputDecoration(
                      labelText: '再次输入',
                      isDense: true,
                    ),
                  ),
                ],
                if (error != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    error!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AtlasPalette.danger,
                    ),
                  ),
                ],
              ],
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () {
                  final String value = first.text;
                  if (value.isEmpty) {
                    setState(() => error = '口令不能为空');
                    return;
                  }
                  if (confirm && value.length < 8) {
                    setState(() => error = '备份口令至少 8 位');
                    return;
                  }
                  if (confirm && value != second.text) {
                    setState(() => error = '两次输入不一致');
                    return;
                  }
                  Navigator.of(dialogContext).pop(value);
                },
                child: const Text('确认'),
              ),
            ],
          );
        },
      );
    },
  );

  first.dispose();
  second.dispose();
  return result;
}

/// 解密 `.atlas` / Air-Bridge 收到的容器，确认后锁定并覆盖当前金库。
///
/// 成功后停留在锁定页，并提示用户使用「备份时的主密码」重新解锁。
Future<bool> restoreAtlasContainer(
  BuildContext context,
  WidgetRef ref,
  Uint8List container,
) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: const Text('覆盖当前金库？'),
      content: const Text(
        '恢复会立即锁定当前金库，并用备份内容替换本地数据库与密钥信封。'
        '恢复完成后请使用备份时的主密码解锁。',
        style: TextStyle(fontSize: 13, height: 1.6),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('继续'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  final String? passphrase = await askAtlasPassphrase(
    context,
    title: '恢复金库',
    description: '输入导出这份备份时设置的备份口令。当前金库会被完整替换。',
  );
  if (passphrase == null || !context.mounted) return false;

  final AtlasBackupService service = ref.read(atlasBackupServiceProvider);
  AtlasBackupPayload payload;
  try {
    final AtlasBackupPayload? decrypted = await runWithBusy(
      context,
      () => service.decrypt(container: container, passphrase: passphrase),
    );
    if (decrypted == null) {
      if (context.mounted) _toast(context, '无法读取备份文件');
      return false;
    }
    payload = decrypted;
  } on SecretBoxAuthenticationError {
    if (context.mounted) _toast(context, '备份口令不正确');
    return false;
  } on FormatException catch (error) {
    if (context.mounted) _toast(context, '备份文件损坏：${error.message}');
    return false;
  } catch (_) {
    if (context.mounted) _toast(context, '无法读取备份文件');
    return false;
  }

  if (!context.mounted) return false;
  final VaultPaths paths = await ref.read(vaultPathsProvider.future);
  // 不先锁定：Drift 在多个查询流活跃时 `close()` 可能长时间不返回。
  // Android 允许删除/重命名仍被打开的文件，替换完成后立即重启进程，
  // 由新进程以干净句柄打开恢复后的库，旧内存密钥随进程一起消失。
  await service.restore(paths: paths, payload: payload);
  await AppBridge().restart();
  // 原生重启不可用时回退：正常锁定并在解锁页提示。
  await ref
      .read(vaultControllerProvider.notifier)
      .lock(notice: '金库已从备份恢复，请使用备份时的主密码解锁');
  popToRootRoute();
  return true;
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
