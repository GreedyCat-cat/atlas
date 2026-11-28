import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// 从图标 PNG 中提取主色相（按饱和度加权，忽略接近透明与近白/近黑像素）。
///
/// 采样 32×32 即可代表整体色相，避免大图解码开销。
Future<Color?> dominantColorFromPng(Uint8List bytes) async {
  try {
    final ui.Codec codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 32,
      targetHeight: 32,
    );
    final ui.FrameInfo frame = await codec.getNextFrame();
    final ByteData? data = await frame.image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    frame.image.dispose();
    codec.dispose();
    if (data == null) return null;

    double weightSum = 0;
    double hueX = 0;
    double hueY = 0;

    for (var i = 0; i + 3 < data.lengthInBytes; i += 4) {
      final int alpha = data.getUint8(i + 3);
      if (alpha < 64) continue;
      final HSLColor hsl = HSLColor.fromColor(
        Color.fromARGB(
          255,
          data.getUint8(i),
          data.getUint8(i + 1),
          data.getUint8(i + 2),
        ),
      );
      if (hsl.lightness < 0.12 || hsl.lightness > 0.92) continue;
      final double weight = hsl.saturation * (alpha / 255);
      if (weight <= 0.01) continue;
      final double radians = hsl.hue * math.pi / 180;
      hueX += weight * math.cos(radians);
      hueY += weight * math.sin(radians);
      weightSum += weight;
    }

    if (weightSum <= 0) return null;
    final double hue = math.atan2(hueY, hueX) * 180 / math.pi;
    final double normalized = (hue % 360 + 360) % 360;
    return HSLColor.fromAHSL(1, normalized, 0.62, 0.52).toColor();
  } catch (_) {
    return null;
  }
}
