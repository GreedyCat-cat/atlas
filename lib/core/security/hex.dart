import 'dart:typed_data';

const String _hexDigits = '0123456789abcdef';

/// 小写 hex 编码。用于向 SQLCipher 传递 raw key（`x'...'`）。
String encodeHex(List<int> bytes) {
  final chars = List<String>.filled(bytes.length * 2, '');
  for (var i = 0; i < bytes.length; i++) {
    final value = bytes[i] & 0xFF;
    chars[i * 2] = _hexDigits[value >> 4];
    chars[i * 2 + 1] = _hexDigits[value & 0x0F];
  }
  return chars.join();
}

/// hex 解码；输入非法时返回 `null`。
Uint8List? decodeHex(String hex) {
  if (hex.length.isOdd) return null;
  final out = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    final high = _digit(hex.codeUnitAt(i * 2));
    final low = _digit(hex.codeUnitAt(i * 2 + 1));
    if (high < 0 || low < 0) return null;
    out[i] = (high << 4) | low;
  }
  return out;
}

int _digit(int codeUnit) {
  if (codeUnit >= 0x30 && codeUnit <= 0x39) return codeUnit - 0x30;
  if (codeUnit >= 0x61 && codeUnit <= 0x66) return codeUnit - 0x61 + 10;
  if (codeUnit >= 0x41 && codeUnit <= 0x46) return codeUnit - 0x41 + 10;
  return -1;
}
