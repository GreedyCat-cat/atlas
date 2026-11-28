import 'dart:convert';
import 'dart:io';

/// 构建时注入：`--dart-define=ATLAS_CDN_MANIFEST=https://…/manifest.json`。
/// 留空即关闭公告拉取，应用保持完全离线。
const String atlasCdnManifestUrl = String.fromEnvironment('ATLAS_CDN_MANIFEST');

/// 只读静态 CDN 清单（`manifest.json`）。
///
/// 严格零设备标识：请求头只有 `User-Agent: Atlas/<version>` 与可选 ETag。
final class CdnManifest {
  const CdnManifest({
    required this.version,
    required this.announcement,
    required this.uninstallGuides,
    required this.iconPackVersion,
  });

  final String version;
  final String? announcement;
  final Map<String, String> uninstallGuides;
  final String? iconPackVersion;

  static CdnManifest? tryParse(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      final Object? version = decoded['version'];
      if (version is! String || version.isEmpty) return null;

      final Map<String, String> guides = <String, String>{};
      final Object? guidesRaw = decoded['uninstallGuides'];
      if (guidesRaw is Map) {
        for (final MapEntry<Object?, Object?> entry in guidesRaw.entries) {
          if (entry.key is String && entry.value is String) {
            guides[entry.key! as String] = entry.value! as String;
          }
        }
      }

      return CdnManifest(
        version: version,
        announcement: decoded['announcement'] as String?,
        uninstallGuides: guides,
        iconPackVersion: decoded['iconPackVersion'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}

final class CdnFetchResult {
  const CdnFetchResult({this.manifest, this.etag, this.notModified = false});

  final CdnManifest? manifest;
  final String? etag;
  final bool notModified;
}

final class CdnSyncService {
  const CdnSyncService({this.appVersion = '1.0.0'});

  final String appVersion;

  Future<CdnFetchResult> fetch({
    required Uri manifestUri,
    String? etag,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final HttpClient client = HttpClient()..connectionTimeout = timeout;
    try {
      final HttpClientRequest request = await client.getUrl(manifestUri);
      request.headers.set(HttpHeaders.userAgentHeader, 'Atlas/$appVersion');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (etag != null && etag.isNotEmpty) {
        request.headers.set(HttpHeaders.ifNoneMatchHeader, etag);
      }
      final HttpClientResponse response = await request.close().timeout(
        timeout,
      );
      if (response.statusCode == HttpStatus.notModified) {
        return const CdnFetchResult(notModified: true);
      }
      if (response.statusCode != HttpStatus.ok) {
        return const CdnFetchResult();
      }
      final String body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(timeout);
      return CdnFetchResult(
        manifest: CdnManifest.tryParse(body),
        etag: response.headers.value(HttpHeaders.etagHeader),
      );
    } catch (_) {
      return const CdnFetchResult();
    } finally {
      client.close(force: true);
    }
  }
}
