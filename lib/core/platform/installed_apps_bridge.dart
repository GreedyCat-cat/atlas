import 'package:flutter/services.dart';

/// 本机已安装应用（仅 LAUNCHER 可见范围）。
final class InstalledAppInfo {
  const InstalledAppInfo({
    required this.packageName,
    required this.label,
    required this.isSystem,
  });

  final String packageName;
  final String label;
  final bool isSystem;

  static InstalledAppInfo? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final String? packageName = raw['packageName'] as String?;
    if (packageName == null || packageName.isEmpty) return null;
    return InstalledAppInfo(
      packageName: packageName,
      label: (raw['label'] as String?) ?? packageName,
      isSystem: raw['isSystem'] == true,
    );
  }
}

/// `atlas/packages` 通道的 Dart 封装。
///
/// 原生不可用（非 Android / 测试环境）时返回空列表与 null，界面自动退化为
/// 「手动输入应用名 + 首字母徽章」。
final class InstalledAppsBridge {
  InstalledAppsBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('atlas/packages');

  final MethodChannel _channel;

  Future<List<InstalledAppInfo>> listInstalledApps({
    bool includeSystem = false,
  }) async {
    try {
      final Object? raw = await _channel.invokeMethod<Object?>(
        'listInstalledApps',
        <String, Object?>{'includeSystem': includeSystem},
      );
      if (raw is! List) return const <InstalledAppInfo>[];
      return raw
          .map(InstalledAppInfo.fromMap)
          .whereType<InstalledAppInfo>()
          .toList(growable: false);
    } on MissingPluginException {
      return const <InstalledAppInfo>[];
    } on PlatformException {
      return const <InstalledAppInfo>[];
    }
  }

  Future<Uint8List?> loadIcon(String packageName, {int sizePx = 144}) async {
    try {
      final Object? raw = await _channel.invokeMethod<Object?>(
        'loadIcon',
        <String, Object?>{'packageName': packageName, 'sizePx': sizePx},
      );
      return raw is Uint8List ? raw : null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<String?> currentForegroundPackage() async {
    try {
      return await _channel.invokeMethod<String>('currentForegroundPackage');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
