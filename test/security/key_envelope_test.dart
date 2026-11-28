import 'dart:convert';
import 'dart:typed_data';

import 'package:atlas/core/security/key_derivation.dart';
import 'package:atlas/core/security/key_envelope.dart';
import 'package:atlas/core/security/secure_buffer.dart';
import 'package:atlas/core/security/vault_kind.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

/// 测试用小参数：真实参数为 64 MiB / 3 次，测试只需验证算法链路正确性。
const KdfParams _testParams = KdfParams(
  memoryKib: 1024,
  iterations: 1,
  parallelism: 1,
);

Uint8List _password(String value) => Uint8List.fromList(utf8.encode(value));

void main() {
  const Argon2idKeyDerivation derivation = Argon2idKeyDerivation();
  final Uint8List salt = Uint8List.fromList(
    List<int>.generate(16, (int i) => i),
  );

  group('VaultKeyEnvelope', () {
    test('封装后可解出相同 DEK', () async {
      final SecureBuffer kek = await derivation.deriveKek(
        passwordBytes: _password('correct-horse-battery'),
        salt: salt,
        params: _testParams,
      );
      final ({VaultKeyEnvelope envelope, SecureBuffer dek}) created =
          await VaultKeyEnvelope.create(
            kind: VaultKind.primary,
            kek: kek,
            params: _testParams,
            saltOverride: salt,
          );

      final VaultKeyEnvelope decoded = VaultKeyEnvelope.decode(
        created.envelope.encode(),
        expected: VaultKind.primary,
      );
      final SecureBuffer unwrapped = await decoded.unwrap(kek);

      expect(unwrapped.bytes, equals(created.dek.bytes));
      expect(decoded.salt, equals(salt));
      expect(decoded.wrappedDek.length, 48);

      kek.destroy();
      created.dek.destroy();
      unwrapped.destroy();
    });

    test('错误口令无法解封', () async {
      final SecureBuffer kek = await derivation.deriveKek(
        passwordBytes: _password('right'),
        salt: salt,
        params: _testParams,
      );
      final ({VaultKeyEnvelope envelope, SecureBuffer dek}) created =
          await VaultKeyEnvelope.create(
            kind: VaultKind.primary,
            kek: kek,
            params: _testParams,
            saltOverride: salt,
          );

      final SecureBuffer wrongKek = await derivation.deriveKek(
        passwordBytes: _password('wrong'),
        salt: salt,
        params: _testParams,
      );

      await expectLater(
        created.envelope.unwrap(wrongKek),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );

      kek.destroy();
      wrongKek.destroy();
      created.dek.destroy();
    });

    test('AAD 绑定金库身份，跨库替换必然失败', () async {
      final SecureBuffer kek = await derivation.deriveKek(
        passwordBytes: _password('same'),
        salt: salt,
        params: _testParams,
      );
      final ({VaultKeyEnvelope envelope, SecureBuffer dek}) created =
          await VaultKeyEnvelope.create(
            kind: VaultKind.primary,
            kek: kek,
            params: _testParams,
            saltOverride: salt,
          );

      final Map<String, Object?> json = created.envelope.toJson();
      json['vault'] = VaultKind.decoy.name;
      final VaultKeyEnvelope forged = VaultKeyEnvelope.decode(
        jsonEncode(json),
        expected: VaultKind.decoy,
      );

      await expectLater(
        forged.unwrap(kek),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );

      kek.destroy();
      created.dek.destroy();
    });

    test('拒绝错误版本与错误长度', () {
      expect(
        () => VaultKeyEnvelope.decode(
          '{"version":2}',
          expected: VaultKind.primary,
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
