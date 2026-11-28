import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'secure_buffer.dart';

/// Argon2id 参数。默认值与 `doc/atlas.md` §2.3 一致：64 MiB / 3 次迭代 / 并行度 2。
final class KdfParams {
  const KdfParams({
    this.memoryKib = 65536,
    this.iterations = 3,
    this.parallelism = 2,
    this.hashLength = 32,
  }) : assert(memoryKib > 0),
       assert(iterations > 0),
       assert(parallelism > 0),
       assert(hashLength == 32);

  /// 内存开销，单位 KiB（65536 KiB = 64 MiB）。
  final int memoryKib;
  final int iterations;
  final int parallelism;
  final int hashLength;

  Map<String, Object?> toJson() => <String, Object?>{
    'algo': 'argon2id',
    'm': memoryKib,
    't': iterations,
    'p': parallelism,
    'len': hashLength,
  };

  static KdfParams fromJson(Map<String, Object?> json) {
    if (json['algo'] != 'argon2id') {
      throw const FormatException('不支持的 KDF 算法');
    }
    return KdfParams(
      memoryKib: (json['m'] as num).toInt(),
      iterations: (json['t'] as num).toInt(),
      parallelism: (json['p'] as num).toInt(),
      hashLength: (json['len'] as num?)?.toInt() ?? 32,
    );
  }

  @override
  String toString() =>
      'KdfParams(m=$memoryKib KiB, t=$iterations, p=$parallelism)';
}

/// 口令 → KEK 的派生契约。
abstract interface class KeyDerivation {
  Future<SecureBuffer> deriveKek({
    required Uint8List passwordBytes,
    required Uint8List salt,
    required KdfParams params,
  });
}

/// 基于 `package:cryptography` 的纯 Dart Argon2id 实现。
///
/// 计算放在独立 isolate 中执行，避免 64 MiB 内存填充阻塞 UI 线程。
final class Argon2idKeyDerivation implements KeyDerivation {
  const Argon2idKeyDerivation();

  @override
  Future<SecureBuffer> deriveKek({
    required Uint8List passwordBytes,
    required Uint8List salt,
    required KdfParams params,
  }) async {
    final derived = await Isolate.run(
      () => _deriveArgon2id(passwordBytes, salt, params),
    );
    final buffer = SecureBuffer.from(derived);
    SecureBuffer.wipe(derived);
    return buffer;
  }
}

Future<Uint8List> _deriveArgon2id(
  Uint8List passwordBytes,
  Uint8List salt,
  KdfParams params,
) async {
  final algorithm = Argon2id(
    parallelism: params.parallelism,
    memory: params.memoryKib,
    iterations: params.iterations,
    hashLength: params.hashLength,
  );
  final key = await algorithm.deriveKey(
    secretKey: SecretKeyData(passwordBytes),
    nonce: salt,
  );
  final bytes = await key.extractBytes();
  return Uint8List.fromList(bytes);
}
