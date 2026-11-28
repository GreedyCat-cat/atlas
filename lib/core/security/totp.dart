import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// 离线 TOTP（RFC 6238）实现。
///
/// 支持标准 `otpauth://totp/...` 参数与手动 Base32 密钥；
/// 不依赖任何第三方 OTP 包，算法可在测试中用 RFC 附录 B 向量验证。
final class TotpConfig {
  const TotpConfig({
    required this.secretBase32,
    this.digits = 6,
    this.period = 30,
    this.algorithm = TotpAlgorithm.sha1,
    this.issuer,
    this.accountName,
  });

  final String secretBase32;
  final int digits;
  final int period;
  final TotpAlgorithm algorithm;
  final String? issuer;
  final String? accountName;

  TotpConfig copyWith({
    String? secretBase32,
    int? digits,
    int? period,
    String? issuer,
    String? accountName,
  }) {
    return TotpConfig(
      secretBase32: secretBase32 ?? this.secretBase32,
      digits: digits ?? this.digits,
      period: period ?? this.period,
      algorithm: algorithm,
      issuer: issuer ?? this.issuer,
      accountName: accountName ?? this.accountName,
    );
  }

  /// 解析 `otpauth://totp/Issuer:account?secret=...&digits=6&period=30`。
  static TotpConfig? parseUri(String raw) {
    final Uri? uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'otpauth' || uri.host != 'totp') {
      return null;
    }
    final String? secret = uri.queryParameters['secret'];
    if (secret == null || secret.isEmpty) return null;

    final String label = uri.path.startsWith('/')
        ? uri.path.substring(1)
        : uri.path;
    final List<String> parts = Uri.decodeComponent(label).split(':');
    return TotpConfig(
      secretBase32: normalizeBase32(secret),
      digits: int.tryParse(uri.queryParameters['digits'] ?? '') ?? 6,
      period: int.tryParse(uri.queryParameters['period'] ?? '') ?? 30,
      issuer:
          uri.queryParameters['issuer'] ??
          (parts.length > 1 ? parts.first : null),
      accountName: parts.length > 1
          ? parts.last
          : (parts.isEmpty ? null : parts.first),
    );
  }
}

enum TotpAlgorithm { sha1 }

/// 校验并规范化 Base32（去空格、补 padding 前视为大写）。
String normalizeBase32(String value) {
  return value
      .replaceAll(RegExp(r'[\s-]'), '')
      .replaceAll('=', '')
      .toUpperCase();
}

bool isValidBase32(String value) {
  final String normalized = normalizeBase32(value);
  if (normalized.isEmpty) return false;
  return RegExp(r'^[A-Z2-7]+$').hasMatch(normalized);
}

/// Base32 解码（RFC 4648，无 padding 亦可）。
Uint8List decodeBase32(String value) {
  final String normalized = normalizeBase32(value);
  if (!RegExp(r'^[A-Z2-7]+$').hasMatch(normalized)) {
    throw const FormatException('Base32 密钥包含非法字符');
  }

  final List<int> output = <int>[];
  int buffer = 0;
  int bits = 0;
  for (int i = 0; i < normalized.length; i++) {
    buffer = (buffer << 5) | _alphabet.indexOf(normalized[i]);
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      output.add((buffer >> bits) & 0xFF);
    }
  }
  return Uint8List.fromList(output);
}

const String _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

/// 生成指定时间片的 TOTP。
String generateTotp({
  required String secretBase32,
  int digits = 6,
  int period = 30,
  DateTime? at,
}) {
  final Uint8List key = decodeBase32(secretBase32);
  final int epochSeconds =
      (at ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000;
  final int counter = epochSeconds ~/ period;

  final Uint8List counterBytes = Uint8List(8);
  final ByteData view = ByteData.view(counterBytes.buffer);
  view.setUint32(4, counter & 0xFFFFFFFF);
  view.setUint32(0, (counter >> 32) & 0xFFFFFFFF);

  final List<int> hash = Hmac(sha1, key).convert(counterBytes).bytes;
  final int offset = hash[hash.length - 1] & 0x0F;
  final int binary =
      ((hash[offset] & 0x7F) << 24) |
      ((hash[offset + 1] & 0xFF) << 16) |
      ((hash[offset + 2] & 0xFF) << 8) |
      (hash[offset + 3] & 0xFF);
  final int code = binary % _pow10(digits);
  return code.toString().padLeft(digits, '0');
}

/// 把 6 位验证码排成 `482 910`。
String formatOtpGroups(String code) {
  if (code.length != 6) return code;
  return '${code.substring(0, 3)} ${code.substring(3)}';
}

/// 当前时间片剩余秒数与进度（1 → 0）。
({int remainingSeconds, double progress}) totpProgress({
  int period = 30,
  DateTime? at,
}) {
  final int epochSeconds =
      (at ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000;
  final int elapsed = epochSeconds % period;
  final int remaining = period - elapsed;
  return (remainingSeconds: remaining, progress: remaining / period);
}

int _pow10(int digits) {
  var value = 1;
  for (var i = 0; i < digits; i++) {
    value *= 10;
  }
  return value;
}
