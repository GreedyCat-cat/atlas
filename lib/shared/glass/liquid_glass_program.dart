import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// `shaders/liquid_glass.frag` 的加载与 uniform 写入。
///
/// 程序只编译一次并全局缓存；每张聚焦卡片各自持有独立 [ui.FragmentShader]，
/// 避免多卡片共享同一 shader 实例导致的 uniform 竞态。
final class LiquidGlassProgram {
  LiquidGlassProgram._(this._program);

  static const String assetKey = 'shaders/liquid_glass.frag';

  static LiquidGlassProgram? _cached;
  static Future<LiquidGlassProgram?>? _pending;

  static bool get isLoaded => _cached != null;

  static Future<LiquidGlassProgram?> load() {
    final LiquidGlassProgram? cached = _cached;
    if (cached != null) {
      return Future<LiquidGlassProgram?>.value(cached);
    }
    return _pending ??= _load();
  }

  static Future<LiquidGlassProgram?> _load() async {
    try {
      final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
        assetKey,
      );
      final LiquidGlassProgram wrapper = LiquidGlassProgram._(program);
      _cached = wrapper;
      return wrapper;
    } catch (_) {
      // 测试环境或渲染后端不支持时返回 null，调用方退化为静态玻璃层。
      return null;
    } finally {
      _pending = null;
    }
  }

  final ui.FragmentProgram _program;

  ui.FragmentShader createShader() => _program.fragmentShader();
}

/// 按 `liquid_glass.frag` 的 uniform 声明顺序写入。
///
/// vec2 占两个浮点槽位；下标必须与 shader 中的顺序严格一致。
void writeLiquidGlassUniforms(
  ui.FragmentShader shader, {
  required Size size,
  required double time,
  required Offset touch,
  required Offset tilt,
  required Color tint,
  required double intensity,
}) {
  shader
    ..setFloat(0, size.width)
    ..setFloat(1, size.height)
    ..setFloat(2, time)
    ..setFloat(3, touch.dx.clamp(0.0, 1.0).toDouble())
    ..setFloat(4, touch.dy.clamp(0.0, 1.0).toDouble())
    ..setFloat(5, tilt.dx.clamp(-1.0, 1.0).toDouble())
    ..setFloat(6, tilt.dy.clamp(-1.0, 1.0).toDouble())
    ..setFloat(7, tint.r)
    ..setFloat(8, tint.g)
    ..setFloat(9, tint.b)
    ..setFloat(10, intensity.clamp(0.0, 1.0).toDouble());
}
