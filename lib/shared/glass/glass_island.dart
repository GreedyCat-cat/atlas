import 'package:material_ui/material_ui.dart';

import '../../core/theme/atlas_palette.dart';
import 'liquid_glass_card.dart';

/// 底部拇指热区悬浮玻璃岛（距底 16dp）。
class GlassIsland extends StatelessWidget {
  const GlassIsland({required this.child, super.key, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      radius: 32,
      tint: AtlasPalette.accent,
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: child,
    );
  }
}
