import 'package:material_ui/material_ui.dart';

/// 「晨雾空气感」色彩系统。数值与 `doc/atlas.md` §3.1 一一对应。
abstract final class AtlasPalette {
  /// 画布主背景：晨雾冰白。
  static const Color canvas = Color(0xFFF4F8FB);

  /// 主交互强调色：晴空蓝。
  static const Color accent = Color(0xFF0EA5E9);

  /// 安全与通行态：薄荷青。
  static const Color mint = Color(0xFF10B981);

  /// 第三方授权色：柔光紫。
  static const Color violet = Color(0xFF8B5CF6);

  /// 预警与待办色：琥珀金。
  static const Color amber = Color(0xFFF59E0B);

  /// 主文本：深海墨（对比度 > 13:1）。
  static const Color ink = Color(0xFF0F172A);

  /// 次级文本：板岩灰蓝（对比度 > 7:1）。
  static const Color slate = Color(0xFF475569);

  /// 菲涅尔描边冷端。
  static const Color rimIce = Color(0xFFBAE6FD);

  /// 品牌薄荷。
  static const Color brandMint = Color(0xFF34D399);

  /// 品牌晴空。
  static const Color brandSky = Color(0xFF38BDF8);

  static const Color danger = Color(0xFFDC2626);

  /// 银行卡黄金比例（ISO/IEC 7810 ID-1）。
  static const double cardAspectRatio = 1.586;

  /// 卡片圆角。
  static const double cardRadius = 24;

  /// 底部悬浮玻璃岛距底距离。
  static const double thumbIslandInset = 16;
}
