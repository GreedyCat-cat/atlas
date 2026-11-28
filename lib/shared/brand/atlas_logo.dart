import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// 品牌 A 字拱门 + 轨道星环。
class AtlasLogo extends StatelessWidget {
  const AtlasLogo({super.key, this.size = 96, this.showWordmark = false});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final Widget mark = SvgPicture.asset(
      'assets/logo/atlas_logo.svg',
      width: size,
      height: size,
      semanticsLabel: 'Atlas',
    );
    if (!showWordmark) return mark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        mark,
        const SizedBox(height: 12),
        Text(
          'ATLAS',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(letterSpacing: 8, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
