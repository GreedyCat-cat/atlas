import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'key_derivation.dart';
import 'key_envelope.dart';
import 'secure_buffer.dart';
import 'vault_kind.dart';
import 'vault_paths.dart';
import 'vault_session.dart';

sealed class VaultUnlockResult {
  const VaultUnlockResult();
}

final class VaultUnlocked extends VaultUnlockResult {
  const VaultUnlocked(this.session);

  final VaultSession session;
}

final class VaultUnlockFailure extends VaultUnlockResult {
  const VaultUnlockFailure({required this.hadVault});

  final bool hadVault;
}

/// 金库生命周期管理：创建、恒定工作量解锁、生物识别解封。
///
/// 该类不持有数据库句柄，只负责密钥材料；数据库由上层控制器打开与关闭。
final class VaultManager {
  VaultManager({
    required this.paths,
    KeyDerivation keyDerivation = const Argon2idKeyDerivation(),
  }) : _derivation = keyDerivation;

  final VaultPaths paths;
  final KeyDerivation _derivation;

  Future<bool> hasVault(VaultKind kind) => paths.envelopeFile(kind).exists();

  Future<bool> get isProvisioned => hasVault(VaultKind.primary);

  /// 创建（或覆盖）一个金库，返回信封与会话。
  Future<({VaultKeyEnvelope envelope, VaultSession session})> createVault({
    required VaultKind kind,
    required Uint8List passwordBytes,
    KdfParams params = const KdfParams(),
  }) async {
    final salt = _randomBytes(VaultKeyEnvelope.saltLength);
    final kek = await _derivation.deriveKek(
      passwordBytes: passwordBytes,
      salt: salt,
      params: params,
    );
    try {
      final created = await VaultKeyEnvelope.create(
        kind: kind,
        kek: kek,
        params: params,
        saltOverride: salt,
      );
      await _writeEnvelope(created.envelope);
      return (
        envelope: created.envelope,
        session: VaultSession(kind: kind, key: created.dek),
      );
    } finally {
      kek.destroy();
    }
  }

  /// 用口令解锁。
  ///
  /// 关键安全属性：无论主库是否命中，都会对**所有存在的金库**完整执行一次
  /// Argon2id + GCM 尝试，避免通过耗时差异区分“主库/伪装库”。
  Future<VaultUnlockResult> unlock(Uint8List passwordBytes) async {
    final envelopes = <VaultKind, VaultKeyEnvelope>{};
    for (final kind in VaultKind.values) {
      final envelope = await _readEnvelope(kind);
      if (envelope != null) envelopes[kind] = envelope;
    }
    if (envelopes.isEmpty) {
      return const VaultUnlockFailure(hadVault: false);
    }

    final unlocked = <VaultKind, SecureBuffer>{};
    for (final entry in envelopes.entries) {
      final envelope = entry.value;
      final kek = await _derivation.deriveKek(
        passwordBytes: passwordBytes,
        salt: envelope.salt,
        params: envelope.params,
      );
      try {
        unlocked[entry.key] = await envelope.unwrap(kek);
      } on SecretBoxAuthenticationError {
        // 口令不匹配：继续尝试下一个金库，保持恒定工作量。
      } catch (_) {
        // 信封损坏或其他异常：同样不提前退出。
      } finally {
        kek.destroy();
      }
    }

    if (unlocked.isEmpty) {
      return VaultUnlockFailure(hadVault: true);
    }

    final kind = unlocked.containsKey(VaultKind.primary)
        ? VaultKind.primary
        : VaultKind.decoy;
    for (final entry in unlocked.entries) {
      if (entry.key != kind) {
        entry.value.destroy();
      }
    }
    return VaultUnlocked(VaultSession(kind: kind, key: unlocked[kind]!));
  }

  /// 生物识别解封（DEK 由 Keystore 中受生物识别保护的密钥解出）。
  ///
  /// 解封得到的字节会立即复制进 [SecureBuffer] 并清零临时数组。
  Future<VaultSession> unlockWithBiometric({
    required VaultKind kind,
    required Future<Uint8List> Function(VaultKind kind) unwrap,
  }) async {
    final bytes = await unwrap(kind);
    try {
      if (bytes.length != VaultKeyEnvelope.dekLength) {
        throw const FormatException('生物识别返回的 DEK 长度非法');
      }
      return VaultSession(kind: kind, key: SecureBuffer.from(bytes));
    } finally {
      SecureBuffer.wipe(bytes);
    }
  }

  Future<VaultKeyEnvelope?> _readEnvelope(VaultKind kind) async {
    final file = paths.envelopeFile(kind);
    if (!await file.exists()) return null;
    try {
      return VaultKeyEnvelope.decode(await file.readAsString(), expected: kind);
    } on FormatException {
      return null;
    }
  }

  Future<void> _writeEnvelope(VaultKeyEnvelope envelope) async {
    final target = paths.envelopeFile(envelope.kind);
    final temporary = File('${target.path}.tmp');
    await temporary.writeAsString(envelope.encode(), flush: true);
    await temporary.rename(target.path);
  }

  Uint8List _randomBytes(int length) {
    final random = Random.secure();
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = random.nextInt(256);
    }
    return bytes;
  }
}
