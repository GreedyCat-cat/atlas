import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import 'liquid_glass_program.dart';

/// 焦点层：只在卡片被聚焦（翻转、展开、触摸）时挂载，绘制水波与扫光。
///
/// 通过 `repaint` 监听动画与陀螺仪，不触发 Widget 重建；
/// 同一时刻最多存在一个聚焦卡片，符合 120fps 性能红线。
class LiquidGlassFocusPainter extends CustomPainter {
  LiquidGlassFocusPainter({
    required this.program,
    required this.clock,
    required this.touch,
    required this.tilt,
    required this.tint,
    required this.radius,
    this.intensity = 1,
  }) : super(repaint: Listenable.merge(<Listenable?>[clock, touch, tilt]));

  final LiquidGlassProgram program;
  final Animation<double> clock;
  final ValueListenable<Offset> touch;
  final ValueListenable<Offset> tilt;
  final Color tint;
  final double radius;
  final double intensity;

  static const double _secondsPerCycle = 12;

  ui.FragmentShader? _shader;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final ui.FragmentShader shader = _shader ??= program.createShader();
    writeLiquidGlassUniforms(
      shader,
      size: size,
      time: clock.value * _secondsPerCycle,
      touch: touch.value,
      tilt: tilt.value,
      tint: tint,
      intensity: intensity,
    );
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.drawRRect(rrect, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant LiquidGlassFocusPainter oldDelegate) {
    return oldDelegate.program != program ||
        oldDelegate.tint != tint ||
        oldDelegate.radius != radius ||
        oldDelegate.intensity != intensity;
  }
}
