import 'package:material_ui/material_ui.dart';

import '../../core/theme/atlas_palette.dart';

/// 液态玻璃面板的静态实现（Phase 1 版本）。
///
/// 只使用渐变 + 1px 菲涅尔描边，不含任何实时模糊，因此可以安全地出现在滚动列表中。
/// Phase 2 会补上 Ambient Tint 与着色器焦点态。
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(24),
    this.radius = AtlasPalette.cardRadius,
    this.tint,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// 环境色（通常来自 App Logo 主色相），缺省为晴空蓝。
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final Color accent = tint ?? AtlasPalette.accent;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.alphaBlend(accent.withValues(alpha: 0.06), Colors.white),
            Colors.white.withValues(alpha: 0.72),
          ],
        ),
        border: Border.all(
          color: AtlasPalette.rimIce.withValues(alpha: 0.85),
          width: 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: accent.withValues(alpha: 0.10),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
