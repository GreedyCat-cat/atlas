import 'package:atlas/core/theme/atlas_typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AtlasTypography', () {
    final TextTheme textTheme = AtlasTypography.textTheme();

    test('2FA 验证码强制等宽数字且为 34sp', () {
      final TextStyle style = AtlasTypography.otpCode(textTheme);
      expect(style.fontSize, 34);
      expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
      expect(style.letterSpacing, greaterThanOrEqualTo(3));
    });

    test('倒计时与脱敏账号同样使用等宽数字', () {
      expect(
        AtlasTypography.timer(textTheme).fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(
        AtlasTypography.maskedAccount(textTheme).fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });

    test('正文与次级文本使用 PRD 色值', () {
      expect(textTheme.bodyMedium?.color, const Color(0xFF0F172A));
      expect(textTheme.bodySmall?.color, const Color(0xFF475569));
    });
  });
}
