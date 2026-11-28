import 'package:flutter/services.dart';

import '../security/vault_kind.dart';

/// 原生安全能力的 Dart 封装（`atlas/security` 通道）。
///
/// 所有方法都必须能在原生实现缺失时安全降级：
/// 生物识别不可用返回 `false`，剪贴板退回 Flutter 自带实现。
final class SecurityBridge {
  SecurityBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('atlas/security');

  final MethodChannel _channel;

  Future<void> setFlagSecure(bool enabled) async {
    await _invoke('setFlagSecure', <String, Object?>{'enabled': enabled});
  }

  Future<bool> isFlagSecureEnabled() async {
    final value = await _invoke(
      'isFlagSecureEnabled',
      const <String, Object?>{},
    );
    return value is bool ? value : true;
  }

  /// 写入剪贴板并标记为敏感（Android 13+ 不展示预览）。
  Future<bool> copySensitive(String text) async {
    try {
      final value = await _channel.invokeMethod<Object?>(
        'copySensitive',
        <String, Object?>{'text': text},
      );
      if (value is bool) return value;
    } on MissingPluginException {
      // 非 Android 平台：退回系统剪贴板。
    } on PlatformException {
      // 原生写入失败时同样退回，保证功能可用。
    }
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  }

  /// 仅当剪贴板内容仍等于 [text] 时清空，避免误删用户后来复制的内容。
  Future<bool> clearClipboardIfMatches(String text) async {
    try {
      final value = await _channel.invokeMethod<Object?>(
        'clearClipboardIfMatches',
        <String, Object?>{'text': text},
      );
      return value is bool && value;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> clearClipboard() async {
    await _invoke('clearClipboard', const <String, Object?>{});
  }

  Future<bool> isBiometricAvailable() async {
    final value = await _invoke(
      'isBiometricAvailable',
      const <String, Object?>{},
    );
    return value is bool && value;
  }

  /// 纯身份校验（不涉及密钥），返回是否通过。
  Future<bool> authenticate(String reason) async {
    final value = await _invoke('authenticate', <String, Object?>{
      'reason': reason,
    });
    return value is bool && value;
  }

  /// 用 Keystore 中「必须生物识别」的密钥封装 DEK。
  ///
  /// 失败时抛 [PlatformSecurityException]，调用方应退化为「不启用生物识别」。
  Future<void> wrapDekForBiometric(VaultKind kind, Uint8List dek) async {
    try {
      await _channel.invokeMethod<Object?>(
        'wrapDekForBiometric',
        <String, Object?>{'vaultId': kind.name, 'dek': dek},
      );
    } on MissingPluginException {
      throw const PlatformSecurityException('UNAVAILABLE', '当前平台不支持生物识别绑定');
    } on PlatformException catch (error) {
      throw PlatformSecurityException(error.code, error.message ?? '生物识别绑定失败');
    }
  }

  /// 生物识别解封 DEK；失败抛 [PlatformSecurityException]。
  Future<Uint8List> unwrapDekWithBiometric(VaultKind kind) async {
    try {
      final value = await _channel.invokeMethod<Object?>(
        'unwrapDekWithBiometric',
        <String, Object?>{'vaultId': kind.name, 'reason': '解锁 Atlas 金库'},
      );
      if (value is Uint8List && value.length == 32) return value;
      throw const PlatformSecurityException('INVALID_DEK', '原生返回的 DEK 长度非法');
    } on MissingPluginException {
      throw const PlatformSecurityException('UNAVAILABLE', '当前平台不支持生物识别解锁');
    } on PlatformException catch (error) {
      throw PlatformSecurityException(error.code, error.message ?? '生物识别解锁失败');
    }
  }

  Future<bool> hasBiometricDek(VaultKind kind) async {
    final value = await _invoke('hasBiometricDek', <String, Object?>{
      'vaultId': kind.name,
    });
    return value is bool && value;
  }

  Future<void> forgetBiometricDek(VaultKind kind) async {
    await _invoke('forgetBiometricDek', <String, Object?>{
      'vaultId': kind.name,
    });
  }

  Future<void> moveToBackground() async {
    await _invoke('moveToBackground', const <String, Object?>{});
  }

  Future<Object?> _invoke(String method, Map<String, Object?> arguments) async {
    try {
      return await _channel.invokeMethod<Object?>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

final class PlatformSecurityException implements Exception {
  const PlatformSecurityException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'PlatformSecurityException($code): $message';
}
