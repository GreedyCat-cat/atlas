import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backup/atlas_backup_service.dart';
import '../../../core/backup/vault_snapshot_service.dart';
import '../../../core/security/vault_paths.dart';
import '../../../core/sync/cdn_sync.dart';
import '../../constellation/application/constellation_providers.dart';
import '../domain/security_audit.dart';

/// 晴雨表报告：由星图快照实时推导，不落库、不额外查询。
final Provider<AsyncValue<SecurityReport>> securityReportProvider =
    Provider<AsyncValue<SecurityReport>>((Ref ref) {
      return ref
          .watch(constellationGraphProvider)
          .whenData((graph) => SecurityAuditor.analyze(graph));
    });

final Provider<AtlasBackupService> atlasBackupServiceProvider =
    Provider<AtlasBackupService>((Ref ref) => const AtlasBackupService());

final FutureProvider<VaultPaths> vaultPathsProvider =
    FutureProvider<VaultPaths>((Ref ref) => VaultPaths.open());

final FutureProvider<List<File>> vaultSnapshotsProvider =
    FutureProvider<List<File>>((Ref ref) async {
      final VaultPaths paths = await ref.watch(vaultPathsProvider.future);
      return VaultSnapshotService(paths: paths).list();
    });

/// 只读 CDN 公告；未注入 `ATLAS_CDN_MANIFEST` 时直接返回 null（不发起网络）。
final FutureProvider<CdnManifest?> cdnManifestProvider =
    FutureProvider<CdnManifest?>((Ref ref) async {
      if (atlasCdnManifestUrl.isEmpty) return null;
      final CdnFetchResult result = await const CdnSyncService().fetch(
        manifestUri: Uri.parse(atlasCdnManifestUrl),
      );
      return result.manifest;
    });
