import 'package:material_ui/material_ui.dart';

import 'atlas_palette.dart';

/// 排版系统：字号阶梯 + 等宽数字规范。
///
/// 2FA 验证码、倒计时、编号一律使用 [tabularFigures]，避免数字跳动导致布局抖动。
abstract final class AtlasTypography {
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextTheme textTheme() {
    final TextTheme base = Typography.material2021().black;
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontSize: 28,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: AtlasPalette.ink,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 22,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: AtlasPalette.ink,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AtlasPalette.ink,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AtlasPalette.ink,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AtlasPalette.ink,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.5,
        color: AtlasPalette.ink,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.55,
        color: AtlasPalette.ink,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12,
        height: 1.5,
        color: AtlasPalette.slate,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AtlasPalette.slate,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        color: AtlasPalette.slate,
      ),
    );
  }

  /// 2FA 动态码：34sp、3+3 分组由调用方插入空格，等宽数字 + 宽字距。
  static TextStyle otpCode(TextTheme text) =>
      (text.headlineSmall ?? const TextStyle()).copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w600,
        letterSpacing: 4,
        fontFeatures: tabularFigures,
        color: AtlasPalette.ink,
      );

  /// 环形倒计时 / 秒数 / 计数。
  static TextStyle timer(TextTheme text) =>
      (text.labelMedium ?? const TextStyle()).copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        fontFeatures: tabularFigures,
        color: AtlasPalette.slate,
      );

  /// 卡片上的脱敏账号，保持数字等宽。
  static TextStyle maskedAccount(TextTheme text) =>
      (text.bodyMedium ?? const TextStyle()).copyWith(
        fontSize: 14,
        letterSpacing: 0.6,
        fontFeatures: tabularFigures,
        color: AtlasPalette.slate,
      );
}
