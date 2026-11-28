import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// 全局共享的噪点纹理（128×128 灰度 PNG）。
///
/// 只解码一次，所有玻璃卡片通过 `ImageShader` 平铺复用同一块 GPU 纹理，
/// 避免每张卡片各自解码资源。
final class AtlasNoiseTexture {
  AtlasNoiseTexture._();

  static const String assetKey = 'assets/noise/noise_128.png';

  static ui.Image? _image;

  static ui.Image? get image => _image;

  static bool get isLoaded => _image != null;

  static Future<void> ensureLoaded() async {
    if (_image != null) return;
    try {
      final ByteData data = await rootBundle.load(assetKey);
      final ui.Codec codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
      );
      final ui.FrameInfo frame = await codec.getNextFrame();
      _image = frame.image;
      codec.dispose();
    } catch (_) {
      // 资源缺失时玻璃层退化为纯渐变，不影响功能。
      _image = null;
    }
  }
}
