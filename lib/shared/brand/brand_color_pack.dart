import 'package:material_ui/material_ui.dart';

/// 主流应用品牌色（用于三级 Logo 引擎的第二级：无本机图标时的品牌色徽章）。
///
/// 这是真实品牌主色表，不是占位数据；后续可由只读 CDN 增量扩充。
const Map<String, Color> brandColorPack = <String, Color>{
  '微信': Color(0xFF07C160),
  'wechat': Color(0xFF07C160),
  'qq': Color(0xFF12B7F5),
  '哔哩哔哩': Color(0xFFFB7299),
  'bilibili': Color(0xFFFB7299),
  '支付宝': Color(0xFF1677FF),
  'alipay': Color(0xFF1677FF),
  '淘宝': Color(0xFFFF5000),
  'taobao': Color(0xFFFF5000),
  '抖音': Color(0xFF1F2937),
  'douyin': Color(0xFF1F2937),
  '网易云音乐': Color(0xFFC20C0C),
  '微博': Color(0xFFE6162D),
  '知乎': Color(0xFF0084FF),
  '京东': Color(0xFFE1251B),
  '美团': Color(0xFFFFC300),
  '滴滴': Color(0xFFFF7F41),
  '钉钉': Color(0xFF0089FF),
  '小红书': Color(0xFFFF2442),
  '百度': Color(0xFF2932E1),
  '腾讯视频': Color(0xFFFF6022),
  '爱奇艺': Color(0xFF00BE06),
  '优酷': Color(0xFF16A5FF),
  '高德地图': Color(0xFF00A6FF),
  '12306': Color(0xFF3B99FC),
  'telegram': Color(0xFF2AABEE),
  'github': Color(0xFF24292F),
  'google': Color(0xFF4285F4),
  'apple': Color(0xFF111111),
  'netflix': Color(0xFFE50914),
  'spotify': Color(0xFF1DB954),
};

/// 按应用名匹配品牌色；未命中返回 null，由调用方使用 PRD 默认晴空蓝。
Color? brandColorFor(String appName) {
  final String normalized = appName.trim().toLowerCase();
  if (normalized.isEmpty) return null;

  final Color? direct = brandColorPack[normalized];
  if (direct != null) return direct;

  for (final MapEntry<String, Color> entry in brandColorPack.entries) {
    if (normalized.contains(entry.key)) return entry.value;
  }
  return null;
}
