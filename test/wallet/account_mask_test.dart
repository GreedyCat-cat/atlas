import 'package:atlas/core/security/account_mask.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('maskAccount', () {
    test('手机号保留前三后四', () {
      expect(maskAccount('13812348899'), '138****8899');
    });

    test('邮箱保留前两位与域名', () {
      expect(maskAccount('alice@example.com'), 'al***@example.com');
      expect(maskAccount('a@b.com'), '*@b.com');
    });

    test('普通用户名保留首尾两位', () {
      expect(maskAccount('atlas_user'), 'at****er');
    });

    test('空值与短串', () {
      expect(maskAccount(null), '未填写账号');
      expect(maskAccount('   '), '未填写账号');
      expect(maskAccount('abc'), '****');
    });
  });

  group('estimatePasswordStrength', () {
    test('长度与字符集提升评分', () {
      final int weak = estimatePasswordStrength('123456');
      final int medium = estimatePasswordStrength('atlas2026');
      final int strong = estimatePasswordStrength(r'Atlas#2026$Vault!x');
      expect(weak, lessThan(medium));
      expect(medium, lessThan(strong));
      expect(strong, greaterThanOrEqualTo(80));
    });

    test('重复字符扣分', () {
      final int normal = estimatePasswordStrength('abcdefgh');
      final int repeated = estimatePasswordStrength('aaaaaaaab');
      expect(repeated, lessThan(normal));
    });

    test('空密码为 0 且标签正确', () {
      expect(estimatePasswordStrength(''), 0);
      expect(passwordStrengthLabel(90), '很强');
      expect(passwordStrengthLabel(10), '弱');
    });
  });
}
