import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'vault_kind.dart';

/// 金库所有落盘路径的唯一解析点。
///
/// 全部位于应用私有目录（`getApplicationSupportDirectory()/vault`），
/// 不触碰外部存储；备份目录由 SAF 单独授权，不在此处。
final class VaultPaths {
  const VaultPaths(this.root);

  final Directory root;

  static Future<VaultPaths> open() async {
    final base = await getApplicationSupportDirectory();
    final root = Directory(p.join(base.path, 'vault'));
    if (!await root.exists()) {
      await root.create(recursive: true);
    }
    return VaultPaths(root);
  }

  File databaseFile(VaultKind kind) =>
      File(p.join(root.path, kind.databaseFileName));

  File envelopeFile(VaultKind kind) =>
      File(p.join(root.path, kind.envelopeFileName));

  Directory get iconCacheDirectory => Directory(p.join(root.path, 'app_icons'));

  Directory get snapshotDirectory => Directory(p.join(root.path, 'snapshots'));

  /// 数据库旁路文件（WAL / SHM），锁定时一并清理句柄即可，不做删除。
  List<File> databaseSidecarFiles(VaultKind kind) => <File>[
    File('${databaseFile(kind).path}-wal'),
    File('${databaseFile(kind).path}-shm'),
  ];
}
