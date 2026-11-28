import 'package:material_ui/material_ui.dart';

import '../../core/theme/atlas_palette.dart';

/// 晨雾画布：低饱和冷调渐变 + 两团静止光晕，作为所有页面的底层。
///
/// 纯渐变填充，不含模糊滤镜，滚动时零额外开销。
class AtlasCanvas extends StatelessWidget {
  const AtlasCanvas({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFF8FCFE),
            AtlasPalette.canvas,
            Color(0xFFEDF5FA),
          ],
          stops: <double>[0, 0.45, 1],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: -140,
            right: -90,
            child: _Glow(color: AtlasPalette.brandSky, diameter: 360),
          ),
          Positioned(
            bottom: -160,
            left: -120,
            child: _Glow(color: AtlasPalette.brandMint, diameter: 400),
          ),
          child,
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.diameter});

  final Color color;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              color.withValues(alpha: 0.18),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
