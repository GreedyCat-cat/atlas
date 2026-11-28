import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../core/theme/atlas_palette.dart';
import 'atlas_noise_texture.dart';
import 'glass_surface_painter.dart';
import 'liquid_glass_focus_painter.dart';
import 'liquid_glass_program.dart';

/// 液态玻璃卡片：静态玻璃基底 + 可选焦点着色器层。
///
/// * 默认（[focused] = false）：纯静态渐变 + 噪点 + 菲涅尔描边，可安全用于滚动列表；
/// * 聚焦（[focused] = true）：额外挂载 GLSL 焦点层，响应触摸水波与陀螺仪扫光。
class LiquidGlassCard extends StatefulWidget {
  const LiquidGlassCard({
    required this.child,
    super.key,
    this.tint,
    this.radius = AtlasPalette.cardRadius,
    this.padding = EdgeInsets.zero,
    this.focused = false,
    this.onTap,
  });

  final Widget child;

  /// 环境色（通常来自 App Logo 主色相）。
  final Color? tint;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool focused;
  final VoidCallback? onTap;

  @override
  State<LiquidGlassCard> createState() => _LiquidGlassCardState();
}

class _LiquidGlassCardState extends State<LiquidGlassCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  final ValueNotifier<Offset> _touch = ValueNotifier<Offset>(
    const Offset(0.5, -0.4),
  );
  final ValueNotifier<Offset> _tilt = ValueNotifier<Offset>(Offset.zero);

  LiquidGlassProgram? _program;
  StreamSubscription<AccelerometerEvent>? _sensor;
  bool _programRequested = false;

  @override
  void initState() {
    super.initState();
    if (widget.focused) {
      _activate();
    }
  }

  @override
  void didUpdateWidget(covariant LiquidGlassCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focused == oldWidget.focused) return;
    if (widget.focused) {
      _activate();
    } else {
      _deactivate();
    }
  }

  @override
  void dispose() {
    _deactivate();
    _clock.dispose();
    _touch.dispose();
    _tilt.dispose();
    super.dispose();
  }

  void _activate() {
    _clock.repeat();
    _ensureProgram();
    _sensor ??=
        accelerometerEventStream(
          samplingPeriod: const Duration(milliseconds: 33),
        ).listen((AccelerometerEvent event) {
          final double dx = (-event.x / 9.81).clamp(-1.0, 1.0).toDouble();
          final double dy = (event.y / 9.81).clamp(-1.0, 1.0).toDouble();
          _tilt.value = Offset(dx, dy);
        }, onError: (Object _) {});
  }

  void _deactivate() {
    _clock.stop();
    _sensor?.cancel();
    _sensor = null;
    _tilt.value = Offset.zero;
  }

  void _ensureProgram() {
    if (_programRequested) return;
    _programRequested = true;
    unawaited(
      LiquidGlassProgram.load().then((LiquidGlassProgram? program) {
        assert(() {
          debugPrint(
            'Atlas: liquid_glass shader ${program == null ? 'unavailable' : 'ready'}',
          );
          return true;
        }());
        if (!mounted || !widget.focused) return;
        setState(() => _program = program);
      }),
    );
  }

  void _trackPointer(PointerEvent event) {
    final Size? size = context.size;
    if (size == null || size.isEmpty) return;
    final double dx = (event.localPosition.dx / size.width).clamp(0.0, 1.0);
    final double dy = (event.localPosition.dy / size.height).clamp(0.0, 1.0);
    _touch.value = Offset(dx, dy);
  }

  @override
  Widget build(BuildContext context) {
    final Color tint = widget.tint ?? AtlasPalette.accent;
    final LiquidGlassProgram? program = _program;

    Widget stack = Stack(
      children: <Widget>[
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: GlassSurfacePainter(
                tint: tint,
                radius: widget.radius,
                noise: AtlasNoiseTexture.image,
              ),
            ),
          ),
        ),
        if (widget.focused && program != null)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: LiquidGlassFocusPainter(
                    program: program,
                    clock: _clock,
                    touch: _touch,
                    tilt: _tilt,
                    tint: tint,
                    radius: widget.radius,
                  ),
                ),
              ),
            ),
          ),
        Padding(padding: widget.padding, child: widget.child),
        // 内容之上再叠一层低强度高光，让水波与扫光能掠过输入框与按钮，
        // 形成真实的玻璃表面反射；强度压低以免影响文字对比度。
        if (widget.focused && program != null)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: LiquidGlassFocusPainter(
                    program: program,
                    clock: _clock,
                    touch: _touch,
                    tilt: _tilt,
                    tint: tint,
                    radius: widget.radius,
                    intensity: 0.28,
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    stack = ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: stack,
    );

    stack = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _trackPointer,
      onPointerMove: _trackPointer,
      // 抬手后把水波中心移出卡片，让表面回到干净玻璃态（保留陀螺仪扫光）。
      onPointerUp: (_) => _touch.value = const Offset(0.5, -0.4),
      onPointerCancel: (_) => _touch.value = const Offset(0.5, -0.4),
      child: stack,
    );

    if (widget.onTap != null) {
      stack = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: stack,
      );
    }

    return stack;
  }
}
