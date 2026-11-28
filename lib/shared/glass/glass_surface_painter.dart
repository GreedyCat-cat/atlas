import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/ambient_tint.dart';
import '../../core/theme/atlas_palette.dart';

/// 玻璃基底绘制：环境色渐变 + 噪点纹理 + 1px 菲涅尔折射描边。
///
/// 全部为静态绘制，不含任何实时模糊，可安全用于滚动列表。
class GlassSurfacePainter extends CustomPainter {
  GlassSurfacePainter({
    required this.tint,
    required this.radius,
    required this.noise,
    this.noiseOpacity = 0.06,
  });

  final Color tint;
  final double radius;
  final ui.Image? noise;
  final double noiseOpacity;

  static final Float64List _identityMatrix = Float64List.fromList(<double>[
    1, 0, 0, 0, //
    0, 1, 0, 0, //
    0, 0, 1, 0, //
    0, 0, 0, 1, //
  ]);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final Rect rect = Offset.zero & size;
    final RRect rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    canvas.save();
    canvas.clipRRect(rrect);

    // 第一层：环境色 → 白 的斜向渐变
    final Paint base = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          AmbientTint.veil(tint, amount: 0.22),
          Colors.white.withValues(alpha: 0.82),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, base);

    // 第二层：噪点（同一张纹理平铺，柔化渐变色带）
    final ui.Image? texture = noise;
    if (texture != null && noiseOpacity > 0) {
      final Paint grain = Paint()
        ..shader = ui.ImageShader(
          texture,
          TileMode.repeated,
          TileMode.repeated,
          _identityMatrix,
        )
        ..blendMode = BlendMode.overlay
        ..color = Colors.white.withValues(alpha: noiseOpacity);
      canvas.drawRect(rect, grain);
    }

    canvas.restore();

    // 第三层：菲涅尔描边（左上纯白 85% → 右下冰蓝 15%）
    final Paint border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Colors.white.withValues(alpha: 0.85),
          AtlasPalette.rimIce.withValues(alpha: 0.15),
        ],
      ).createShader(rect);
    canvas.drawRRect(rrect.deflate(0.5), border);

    // 顶部受光脊线
    final Rect ridgeRect = Rect.fromLTWH(0, 0, size.width, 2);
    final Paint ridge = Paint()
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: <Color>[
          Colors.white.withValues(alpha: 0.65),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(ridgeRect);
    canvas.drawLine(
      Offset(radius * 0.75, 0.6),
      Offset(size.width - radius * 0.75, 0.6),
      ridge,
    );
  }

  @override
  bool shouldRepaint(covariant GlassSurfacePainter oldDelegate) {
    return oldDelegate.tint != tint ||
        oldDelegate.radius != radius ||
        oldDelegate.noise != noise ||
        oldDelegate.noiseOpacity != noiseOpacity;
  }
}
