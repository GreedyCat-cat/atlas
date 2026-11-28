import 'dart:math';

import 'package:atlas/core/security/password_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PasswordOptions', () {
    test('字符集与排除易混淆字符', () {
      const PasswordOptions options = PasswordOptions(excludeAmbiguous: true);
      expect(options.alphabet.contains('0'), isFalse);
      expect(options.alphabet.contains('O'), isFalse);
      expect(options.alphabet.contains('l'), isFalse);
      expect(options.alphabet.contains('I'), isFalse);
      expect(options.alphabet, isNotEmpty);
    });

    test('熵随长度增长', () {
      const PasswordOptions short = PasswordOptions(length: 8);
      const PasswordOptions long = PasswordOptions(length: 24);
      expect(long.entropyBits, greaterThan(short.entropyBits));
    });
  });

  group('generatePassword', () {
    test('长度与字符集覆盖', () {
      const PasswordOptions options = PasswordOptions(length: 24);
      final String password = generatePassword(options, random: Random(7));
      expect(password.length, 24);
      expect(RegExp('[a-z]').hasMatch(password), isTrue);
      expect(RegExp('[A-Z]').hasMatch(password), isTrue);
      expect(RegExp('[0-9]').hasMatch(password), isTrue);
      expect(RegExp(r'[^A-Za-z0-9]').hasMatch(password), isTrue);
    });

    test('排除易混淆字符时不会出现', () {
      const PasswordOptions options = PasswordOptions(
        length: 32,
        excludeAmbiguous: true,
      );
      final String password = generatePassword(options, random: Random(11));
      for (final String char in '0O1lI|`'.split('')) {
        expect(password.contains(char), isFalse, reason: '包含 $char');
      }
    });

    test('关闭全部字符集时返回空串', () {
      const PasswordOptions options = PasswordOptions(
        useLowercase: false,
        useUppercase: false,
        useDigits: false,
        useSymbols: false,
      );
      expect(generatePassword(options), '');
      expect(options.entropyBits.isFinite, isFalse);
    });
  });

  test('熵分档文案', () {
    expect(entropyLabel(110), '极高');
    expect(entropyLabel(80), '很高');
    expect(entropyLabel(60), '高');
    expect(entropyLabel(45), '中等');
    expect(entropyLabel(30), '偏低');
  });
}
