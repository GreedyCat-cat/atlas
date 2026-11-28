import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/atlas_palette.dart';
import '../brand/atlas_logo.dart';

/// 切后台 / 进入多任务视图时的隐私遮罩。
///
/// 这是全项目**允许**使用实时高斯模糊的少数场景之一：遮罩出现时列表已不可交互，
/// 且同一时刻只有这一个模糊层。
class PrivacyCurtain extends StatelessWidget {
  const PrivacyCurtain({super.key});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
      child: ColoredBox(
        color: AtlasPalette.canvas.withValues(alpha: 0.78),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AtlasLogo(size: 88),
              SizedBox(height: 18),
              Text(
                'Atlas 已隐藏内容',
                style: TextStyle(
                  color: AtlasPalette.slate,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
