import 'package:material_ui/material_ui.dart';

/// 动效令牌。数值与 `doc/atlas.md` §3.3 及 wiki 设计系统页一致。
abstract final class AtlasMotion {
  /// 3D 翻转。
  static const Duration flip = Duration(milliseconds: 420);
  static const Curve flipCurve = Curves.easeInOutCubic;

  /// 长按扇形展开（配合弹簧）。
  static const Duration fanOut = Duration(milliseconds: 320);

  /// 焦点高亮 / 背景退隐。
  static const Duration focus = Duration(milliseconds: 180);
  static const Curve focusCurve = Curves.easeOut;

  /// 换号核销连线变色。
  static const Duration migration = Duration(milliseconds: 280);

  /// 解锁页呼吸。
  static const Duration breath = Duration(milliseconds: 2400);

  /// 星图脉冲（3 圈）。
  static const Duration blastPulse = Duration(milliseconds: 900);
}
