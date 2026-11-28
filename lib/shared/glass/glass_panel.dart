import 'package:material_ui/material_ui.dart';

import '../../core/theme/atlas_palette.dart';
import 'liquid_glass_card.dart';

/// 玻璃面板：Phase 1 的轻量封装，Phase 2 起统一委托给 [LiquidGlassCard]。
///
/// 默认静态渲染；需要着色器焦点效果时传 `focused: true`。
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(24),
    this.radius = AtlasPalette.cardRadius,
    this.tint,
    this.focused = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? tint;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      padding: padding,
      radius: radius,
      tint: tint,
      focused: focused,
      child: child,
    );
  }
}
