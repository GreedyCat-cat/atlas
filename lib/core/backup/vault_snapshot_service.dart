import 'dart:io';

import '../security/vault_kind.dart';
import '../security/vault_paths.dart';

/// 本地自动快照：每次锁定后把已关闭的加密库复制到私有目录，
/// 连同密钥信封一起保留最近 [keep] 份。
///
/// 快照本身仍是 SQLCipher 密文 + 被 KEK 封装的 DEK，落盘不增加暴露面。
final class VaultSnapshotService {
  const VaultSnapshotService({required this.paths});

  final VaultPaths paths;

  static const int keep = 5;

  /// 数据库已关闭后直接复制主库文件生成快照。
  ///
  /// 锁定时先 `close()` 再复制：SQLite 关闭时会完成 WAL 检查点，
  /// 主文件即为一套完整数据；也避免在关闭前执行 `VACUUM` 导致关闭挂起。
  Future<List<File>> rotateFromFiles({required VaultKind kind}) async {
    final Directory directory = paths.snapshotDirectory;
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    final DateTime now = DateTime.now();
    final String stamp = <String>[
      now.year.toString().padLeft(4, '0'),
      now.month.toString().padLeft(2, '0'),
      now.day.toString().padLeft(2, '0'),
      now.hour.toString().padLeft(2, '0'),
      now.minute.toString().padLeft(2, '0'),
      now.second.toString().padLeft(2, '0'),
      now.millisecond.toString().padLeft(3, '0'),
    ].join();
    final File target = File('${directory.path}/atlas_$stamp.db');
    await paths.databaseFile(kind).copy(target.path);
    final File envelope = paths.envelopeFile(kind);
    if (await envelope.exists()) {
      await File('${target.path}.key')
          .writeAsBytes(await envelope.readAsBytes(), flush: true);
    }
    return _prune(await list());
  }

  Future<List<File>> _prune(List<File> snapshots) async {
    for (final File stale in snapshots.skip(keep)) {
      await _delete(stale);
    }
    return snapshots.take(keep).toList(growable: false);
  }

  /// 现存的快照（新 → 旧）。
  Future<List<File>> list() async {
    final Directory directory = paths.snapshotDirectory;
    if (!await directory.exists()) return const <File>[];
    final List<File> files = <File>[];
    await for (final FileSystemEntity entity in directory.list()) {
      if (entity is File && entity.path.endsWith('.db')) {
        files.add(entity);
      }
    }
    files.sort((File a, File b) => b.path.compareTo(a.path));
    return files;
  }

  Future<void> _delete(File snapshot) async {
    if (await snapshot.exists()) {
      await snapshot.delete();
    }
    final File key = File('${snapshot.path}.key');
    if (await key.exists()) {
      await key.delete();
    }
  }
}
