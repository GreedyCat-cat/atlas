import 'package:atlas/core/theme/ambient_tint.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AmbientTint', () {
    test('保留色相并把饱和度压到 15%', () {
      const Color source = Color(0xFFE11D48);
      final double sourceHue = HSLColor.fromColor(source).hue;

      final Color tinted = AmbientTint.fromSource(source);
      final HSLColor hsl = HSLColor.fromColor(tinted);

      // 低饱和度下 8bit RGB 往返会带来少量色相量化误差，10° 内视为保持。
      expect(hsl.hue, closeTo(sourceHue, 10.0));
      expect(hsl.saturation, closeTo(0.15, 0.01));
      expect(hsl.lightness, closeTo(0.96, 0.01));
    });

    test('色相超出 360 度时归一化', () {
      final Color color = AmbientTint.fromHue(400);
      expect(HSLColor.fromColor(color).hue, closeTo(40, 0.5));
    });

    test('veil 以低透明度叠加到白色上', () {
      const Color tint = Color(0xFF0EA5E9);
      final Color veiled = AmbientTint.veil(tint, amount: 0.2);
      final HSLColor hsl = HSLColor.fromColor(veiled);
      expect(hsl.lightness, greaterThan(0.85));
    });
  });
}
