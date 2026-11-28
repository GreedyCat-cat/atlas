import 'package:atlas/core/security/totp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Base32', () {
    test('解码 RFC 4648 示例', () {
      final List<int> bytes = decodeBase32('GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ');
      expect(String.fromCharCodes(bytes), '12345678901234567890');
    });

    test('规范化忽略空格、短横线与 padding', () {
      expect(normalizeBase32('jbsw y3dp-ehpk3pxp=='), 'JBSWY3DPEHPK3PXP');
      expect(isValidBase32('JBSWY3DPEHPK3PXP'), isTrue);
      expect(isValidBase32('JBSWY3DPEHPK3PX0'), isFalse);
    });
  });

  group('TOTP RFC 6238 向量', () {
    const String secret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';

    test('T=59 生成 94287082', () {
      final String code = generateTotp(
        secretBase32: secret,
        digits: 8,
        at: DateTime.fromMillisecondsSinceEpoch(59000, isUtc: true),
      );
      expect(code, '94287082');
    });

    test('T=1111111109 生成 07081804', () {
      final String code = generateTotp(
        secretBase32: secret,
        digits: 8,
        at: DateTime.fromMillisecondsSinceEpoch(1111111109000, isUtc: true),
      );
      expect(code, '07081804');
    });

    test('6 位截断与 3+3 分组', () {
      final String code = generateTotp(
        secretBase32: secret,
        at: DateTime.fromMillisecondsSinceEpoch(59000, isUtc: true),
      );
      expect(code, '287082');
      expect(formatOtpGroups(code), '287 082');
    });
  });

  group('TotpConfig.parseUri', () {
    test('解析 otpauth 链接', () {
      final TotpConfig? config = TotpConfig.parseUri(
        'otpauth://totp/GitHub:alice?secret=JBSWY3DPEHPK3PXP&issuer=GitHub&digits=6&period=30',
      );
      expect(config, isNotNull);
      expect(config!.secretBase32, 'JBSWY3DPEHPK3PXP');
      expect(config.digits, 6);
      expect(config.period, 30);
      expect(config.issuer, 'GitHub');
      expect(config.accountName, 'alice');
    });

    test('拒绝非 otpauth 链接', () {
      expect(TotpConfig.parseUri('https://example.com'), isNull);
      expect(TotpConfig.parseUri('otpauth://hotp/x?secret=AA'), isNull);
    });
  });

  test('进度包含剩余秒数', () {
    final progress = totpProgress(
      period: 30,
      at: DateTime.fromMillisecondsSinceEpoch(59000, isUtc: true),
    );
    expect(progress.remainingSeconds, 1);
    expect(progress.progress, closeTo(1 / 30, 0.001));
  });
}
