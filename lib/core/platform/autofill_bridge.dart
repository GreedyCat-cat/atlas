import 'package:flutter/services.dart';

/// 推送给原生自动填充/速查浮窗的内存条目。
///
/// 仅存在于进程内，落盘即违规；锁定时必须清空。
final class AutofillEntry {
  const AutofillEntry({
    required this.packageName,
    required this.alias,
    this.username,
    this.password,
  });

  final String packageName;
  final String alias;
  final String? username;
  final String? password;

  Map<String, Object?> toMap() => <String, Object?>{
    'packageName': packageName,
    'alias': alias,
    'username': username,
    'password': password,
  };
}

/// `atlas/autofill` 通道：解锁后同步内存缓存，锁定时清空。
final class AutofillBridge {
  AutofillBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('atlas/autofill');

  final MethodChannel _channel;

  Future<void> updateCache(List<AutofillEntry> entries) async {
    try {
      await _channel.invokeMethod<Object?>('updateCache', <String, Object?>{
        'entries': entries.map((AutofillEntry entry) => entry.toMap()).toList(),
      });
    } on MissingPluginException {
      // 非 Android 平台：无自动填充能力，忽略。
    } on PlatformException {
      // 原生拒绝时不阻塞业务。
    }
  }

  Future<void> clearCache() async {
    try {
      await _channel.invokeMethod<Object?>('clearCache');
    } on MissingPluginException {
      // 忽略。
    } on PlatformException {
      // 忽略。
    }
  }
}
