import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../database/vault_database.dart';
import '../platform/files_bridge.dart';
import '../security/key_derivation.dart';
import '../security/key_envelope.dart';
import '../security/secure_buffer.dart';
import '../security/vault_kind.dart';
import '../security/vault_paths.dart';

/// `.atlas` 加密容器：`ATLS` + 版本 + 16B Salt + 12B Nonce + AES-256-GCM(载荷)。
///
/// 载荷为 JSON：数据库字节 + 密钥信封 + 图标占位 + 元信息。
/// 备份口令独立于主密码；Argon2id 参数与库内一致（64 MiB / 3 / 2）。
final class AtlasBackupService {
  const AtlasBackupService({
    KeyDerivation keyDerivation = const Argon2idKeyDerivation(),
    KdfParams kdfParams = const KdfParams(),
  }) : _derivation = keyDerivation,
       _params = kdfParams;

  static const List<int> magic = <int>[0x41, 0x54, 0x4C, 0x53];
  static const int formatVersion = 0x01;
  static const int saltLength = 16;
  static const int nonceLength = 12;
  static const int authTagLength = 16;
  static const int headerLength = 4 + 1 + saltLength + nonceLength;

  final KeyDerivation _derivation;
  final KdfParams _params;

  Uint8List aad() => Uint8List.fromList(<int>[...magic, formatVersion]);

  /// 导出当前打开的金库。
  Future<Uint8List> export({
    required VaultDatabase database,
    required VaultPaths paths,
    required String passphrase,
  }) async {
    final File databaseFile = paths.databaseFile(
      _kindFromEnvelope(await _readEnvelopeKind(paths)),
    );
    final String vacuumPath =
        '${databaseFile.parent.path}/atlas_backup_${DateTime.now().microsecondsSinceEpoch}.db';
    await database.customStatement(
      "VACUUM INTO '${vacuumPath.replaceAll("'", "''")}'",
    );

    final File snapshot = File(vacuumPath);
    final Uint8List databaseBytes;
    try {
      databaseBytes = await snapshot.readAsBytes();
    } finally {
      if (await snapshot.exists()) {
        await snapshot.delete();
      }
    }

    final Uint8List envelopeBytes = await _readEnvelopeBytes(paths);
    final Uint8List? kindBytes = await _readEnvelopeKindBytes(paths);
    final Map<String, Object?> payload = <String, Object?>{
      'format': 'atlas.vault',
      'schema': 1,
      'kind': envelopeBytes.isEmpty ? 'unknown' : utf8.decode(kindBytes!),
      'db': base64Encode(databaseBytes),
      'envelope': base64Encode(envelopeBytes),
      'icons': <String, Object?>{},
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };

    return _seal(
      Uint8List.fromList(utf8.encode(jsonEncode(payload))),
      passphrase,
    );
  }

  /// 解密 `.atlas` 容器；口令错误抛 [SecretBoxAuthenticationError]。
  Future<AtlasBackupPayload> decrypt({
    required Uint8List container,
    required String passphrase,
  }) async {
    if (container.length < headerLength + authTagLength) {
      throw const FormatException('备份文件长度不足');
    }
    for (var i = 0; i < magic.length; i++) {
      if (container[i] != magic[i]) {
        throw const FormatException('不是 Atlas 备份文件');
      }
    }
    if (container[4] != formatVersion) {
      throw FormatException('不支持的备份版本 ${container[4]}');
    }
    final Uint8List salt = container.sublist(5, 5 + saltLength);
    final Uint8List nonce = container.sublist(5 + saltLength, headerLength);
    final Uint8List cipherText = container.sublist(headerLength);

    final SecureBuffer kek = await _deriveKey(passphrase, salt);
    try {
      final int tagStart = cipherText.length - authTagLength;
      final SecretBox box = SecretBox(
        cipherText.sublist(0, tagStart),
        nonce: nonce,
        mac: Mac(cipherText.sublist(tagStart)),
      );
      final List<int> clear = await AesGcm.with256bits().decrypt(
        box,
        secretKey: SecretKeyData(kek.bytes),
        aad: aad(),
      );
      final Object? decoded = jsonDecode(utf8.decode(clear));
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('备份载荷格式非法');
      }
      final Object? db = decoded['db'];
      final Object? envelope = decoded['envelope'];
      if (db is! String || envelope is! String) {
        throw const FormatException('备份缺少数据库或密钥信封');
      }
      return AtlasBackupPayload(
        kind: decoded['kind'] as String? ?? 'unknown',
        databaseBytes: base64Decode(db),
        envelopeBytes: base64Decode(envelope),
        createdAt: (decoded['createdAt'] as num?)?.toInt() ?? 0,
      );
    } finally {
      kek.destroy();
    }
  }

  /// 恢复到本地路径（调用前必须先锁定金库，确保数据库文件已关闭）。
  Future<void> restore({
    required VaultPaths paths,
    required AtlasBackupPayload payload,
  }) async {
    final VaultKind kind = VaultKind.values.firstWhere(
      (VaultKind value) => value.name == payload.kind,
      orElse: () => VaultKind.primary,
    );
    final File dbFile = paths.databaseFile(kind);
    final File keyFile = paths.envelopeFile(kind);

    final File tempDb = File('${dbFile.path}.restore');
    await tempDb.writeAsBytes(payload.databaseBytes, flush: true);
    final File tempKey = File('${keyFile.path}.restore');
    await tempKey.writeAsBytes(payload.envelopeBytes, flush: true);

    for (final File sidecar in paths.databaseSidecarFiles(kind)) {
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }
    if (await dbFile.exists()) {
      await dbFile.delete();
    }
    if (await keyFile.exists()) {
      await keyFile.delete();
    }
    await tempDb.rename(dbFile.path);
    await tempKey.rename(keyFile.path);
  }

  Future<Uint8List> _seal(Uint8List payload, String passphrase) async {
    final Random random = Random.secure();
    final Uint8List salt = _randomBytes(random, saltLength);
    final Uint8List nonce = _randomBytes(random, nonceLength);
    final SecureBuffer kek = await _deriveKey(passphrase, salt);
    try {
      final SecretBox box = await AesGcm.with256bits().encrypt(
        payload,
        secretKey: SecretKeyData(kek.bytes),
        nonce: nonce,
        aad: aad(),
      );
      final Uint8List container = Uint8List(
        headerLength + box.cipherText.length + authTagLength,
      );
      container.setRange(0, 4, magic);
      container[4] = formatVersion;
      container.setRange(5, 5 + saltLength, salt);
      container.setRange(5 + saltLength, headerLength, nonce);
      container.setRange(
        headerLength,
        headerLength + box.cipherText.length,
        box.cipherText,
      );
      container.setRange(
        headerLength + box.cipherText.length,
        container.length,
        box.mac.bytes,
      );
      return container;
    } finally {
      kek.destroy();
    }
  }

  Future<SecureBuffer> _deriveKey(String passphrase, Uint8List salt) {
    return _derivation.deriveKek(
      passwordBytes: Uint8List.fromList(utf8.encode(passphrase)),
      salt: salt,
      params: _params,
    );
  }

  Future<VaultKeyEnvelope?> _readEnvelopeKind(VaultPaths paths) async {
    for (final VaultKind kind in VaultKind.values) {
      final File file = paths.envelopeFile(kind);
      if (await file.exists()) {
        try {
          return VaultKeyEnvelope.decode(
            await file.readAsString(),
            expected: kind,
          );
        } on FormatException {
          return null;
        }
      }
    }
    return null;
  }

  Future<Uint8List> _readEnvelopeBytes(VaultPaths paths) async {
    for (final VaultKind kind in VaultKind.values) {
      final File file = paths.envelopeFile(kind);
      if (await file.exists()) {
        return file.readAsBytes();
      }
    }
    return Uint8List(0);
  }

  Future<Uint8List?> _readEnvelopeKindBytes(VaultPaths paths) async {
    for (final VaultKind kind in VaultKind.values) {
      if (await paths.envelopeFile(kind).exists()) {
        return Uint8List.fromList(utf8.encode(kind.name));
      }
    }
    return null;
  }

  Uint8List _randomBytes(Random random, int length) {
    final Uint8List bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = random.nextInt(256);
    }
    return bytes;
  }

  /// 供 UI 直接保存为文件。
  Future<String?> saveToDevice({
    required Uint8List bytes,
    required FilesBridge files,
    String fileName = 'atlas_backup.atlas',
  }) {
    return files.createDocument(
      fileName: fileName,
      mimeType: 'application/octet-stream',
      bytes: bytes,
    );
  }
}

final class AtlasBackupPayload {
  const AtlasBackupPayload({
    required this.kind,
    required this.databaseBytes,
    required this.envelopeBytes,
    required this.createdAt,
  });

  final String kind;
  final Uint8List databaseBytes;
  final Uint8List envelopeBytes;
  final int createdAt;
}

/// 从 `VaultKind` 推导数据库文件；导出时以信封存在的那一套为准。
VaultKind _kindFromEnvelope(VaultKeyEnvelope? envelope) =>
    envelope?.kind ?? VaultKind.primary;
