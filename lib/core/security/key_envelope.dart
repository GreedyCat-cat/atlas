import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'key_derivation.dart';
import 'secure_buffer.dart';
import 'vault_kind.dart';

/// 金库密钥信封：把随机 DEK 用口令派生的 KEK 以 AES-256-GCM 封装后落盘。
///
/// 为什么需要独立文件：`vault_meta` 位于加密数据库内部，解锁前无法读取，
/// 因此盐与「被封装的 DEK」必须存放在库外的信封文件中。
final class VaultKeyEnvelope {
  const VaultKeyEnvelope({
    required this.kind,
    required this.params,
    required this.salt,
    required this.nonce,
    required this.wrappedDek,
  });

  static const int formatVersion = 1;
  static const int saltLength = 16;
  static const int nonceLength = 12;
  static const int dekLength = 32;
  static const int authTagLength = 16;

  final VaultKind kind;
  final KdfParams params;
  final Uint8List salt;
  final Uint8List nonce;

  /// `ciphertext(32B) || authTag(16B)`
  final Uint8List wrappedDek;

  /// 信封绑定的 AAD：防止把伪装金库的信封替换成主金库的。
  static Uint8List aadFor(VaultKind kind) =>
      Uint8List.fromList(utf8.encode('atlas.kek.v1|${kind.name}'));

  /// 生成全新 DEK 并封装。
  ///
  /// 返回的 [SecureBuffer] 由调用方负责销毁。
  static Future<({VaultKeyEnvelope envelope, SecureBuffer dek})> create({
    required VaultKind kind,
    required SecureBuffer kek,
    required KdfParams params,
    Uint8List? saltOverride,
  }) async {
    final random = Random.secure();
    final salt = saltOverride ?? _randomBytes(random, saltLength);
    final nonce = _randomBytes(random, nonceLength);
    final dek = SecureBuffer(dekLength);
    for (var i = 0; i < dekLength; i++) {
      dek.bytes[i] = random.nextInt(256);
    }

    final algorithm = AesGcm.with256bits();
    final box = await algorithm.encrypt(
      dek.bytes,
      secretKey: SecretKeyData(kek.bytes),
      nonce: nonce,
      aad: aadFor(kind),
    );

    final wrapped = Uint8List(dekLength + authTagLength);
    wrapped.setRange(0, dekLength, box.cipherText);
    wrapped.setRange(dekLength, dekLength + authTagLength, box.mac.bytes);

    return (
      envelope: VaultKeyEnvelope(
        kind: kind,
        params: params,
        salt: salt,
        nonce: nonce,
        wrappedDek: wrapped,
      ),
      dek: dek,
    );
  }

  /// 用 KEK 解封 DEK。口令错误时抛 [SecretBoxAuthenticationError]。
  Future<SecureBuffer> unwrap(SecureBuffer kek) async {
    final tag = wrappedDek.sublist(dekLength);
    final cipherText = wrappedDek.sublist(0, dekLength);
    final box = SecretBox(cipherText, nonce: nonce, mac: Mac(tag));
    final algorithm = AesGcm.with256bits();
    final clear = await algorithm.decrypt(
      box,
      secretKey: SecretKeyData(kek.bytes),
      aad: aadFor(kind),
    );
    final clearBytes = Uint8List.fromList(clear);
    final buffer = SecureBuffer.from(clearBytes);
    SecureBuffer.wipe(clearBytes);
    return buffer;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': formatVersion,
    'vault': kind.name,
    'kdf': params.toJson(),
    'salt': base64Encode(salt),
    'nonce': base64Encode(nonce),
    'wrappedDek': base64Encode(wrappedDek),
  };

  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());

  static VaultKeyEnvelope decode(String raw, {required VaultKind expected}) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('密钥信封格式非法');
    }
    final version = (decoded['version'] as num?)?.toInt();
    if (version != formatVersion) {
      throw FormatException('不支持的密钥信封版本: $version');
    }
    final vault = decoded['vault'];
    if (vault != expected.name) {
      throw FormatException('密钥信封与目标金库不匹配: $vault');
    }
    final kdfJson = decoded['kdf'];
    if (kdfJson is! Map<String, Object?>) {
      throw const FormatException('缺少 KDF 参数');
    }
    final salt = _decodeFixed(decoded['salt'], saltLength, 'salt');
    final nonce = _decodeFixed(decoded['nonce'], nonceLength, 'nonce');
    final wrapped = _decodeFixed(
      decoded['wrappedDek'],
      dekLength + authTagLength,
      'wrappedDek',
    );

    return VaultKeyEnvelope(
      kind: expected,
      params: KdfParams.fromJson(kdfJson),
      salt: salt,
      nonce: nonce,
      wrappedDek: wrapped,
    );
  }

  static Uint8List _decodeFixed(
    Object? value,
    int expectedLength,
    String field,
  ) {
    if (value is! String) {
      throw FormatException('字段 $field 缺失');
    }
    final bytes = base64Decode(value);
    if (bytes.length != expectedLength) {
      throw FormatException(
        '字段 $field 长度应为 $expectedLength，实际 ${bytes.length}',
      );
    }
    return bytes;
  }

  static Uint8List _randomBytes(Random random, int length) {
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = random.nextInt(256);
    }
    return bytes;
  }
}
