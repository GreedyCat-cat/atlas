import 'package:material_ui/material_ui.dart';

/// 环境色感知融合（Ambient Tint）。
///
/// 取品牌主色的色相，把饱和度压到 15%，得到温和的玻璃基底色，
/// 避免高饱和品牌色直接铺满卡面造成的视觉噪音。
abstract final class AmbientTint {
  static const double saturation = 0.15;
  static const double baseLightness = 0.96;

  static Color fromHue(double hue, {double lightness = baseLightness}) {
    final double normalized = ((hue % 360) + 360) % 360;
    return HSLColor.fromAHSL(1, normalized, saturation, lightness).toColor();
  }

  static Color fromSource(Color source) {
    return fromHue(HSLColor.fromColor(source).hue);
  }

  /// 把环境色轻覆到白色基底上，作为玻璃层的第一段渐变。
  static Color veil(Color tint, {double amount = 0.18}) {
    return Color.alphaBlend(tint.withValues(alpha: amount), Colors.white);
  }
}
