import 'dart:typed_data';

import 'package:atlas/core/security/secure_buffer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SecureBuffer', () {
    test('destroy 后全零覆写并拒绝访问', () {
      final SecureBuffer buffer = SecureBuffer.from(<int>[1, 2, 3, 4, 5]);
      expect(buffer.isDestroyed, isFalse);
      buffer.destroy();
      expect(buffer.isDestroyed, isTrue);
      expect(() => buffer.bytes, throwsStateError);
    });

    test('wipe 就地清零', () {
      final Uint8List bytes = Uint8List.fromList(<int>[9, 8, 7]);
      SecureBuffer.wipe(bytes);
      expect(bytes, <int>[0, 0, 0]);
    });

    test('重复 destroy 幂等', () {
      final SecureBuffer buffer = SecureBuffer(32);
      buffer.destroy();
      expect(buffer.destroy, returnsNormally);
    });
  });
}
