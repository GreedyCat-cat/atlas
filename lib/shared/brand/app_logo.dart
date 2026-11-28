import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/wallet/application/wallet_providers.dart';
import 'brand_color_pack.dart';

/// 三级 App Logo：
/// 1. 本机已安装应用（`PackageManager` 高清图标，原生缓存）；
/// 2. 品牌色徽章（`brandColorPack`，可被 CDN 增量扩充）；
/// 3. 液态玻璃首字母徽章（兜底）。
class AppLogo extends ConsumerWidget {
  const AppLogo({
    required this.appName,
    required this.tint,
    super.key,
    this.packageName,
    this.iconRef,
    this.size = 44,
  });

  final String appName;
  final Color tint;
  final String? packageName;
  final String? iconRef;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? pkg = packageName;
    if (pkg != null && pkg.isNotEmpty) {
      final AsyncValue<Uint8List?> icon = ref.watch(appIconProvider(pkg));
      final Uint8List? bytes = icon.value;
      if (bytes != null && bytes.isNotEmpty) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.28),
          child: Image.memory(
            bytes,
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
          ),
        );
      }
    }
    return MonogramBadge(label: _initial(appName), tint: tint, size: size);
  }

  static String _initial(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final String first = trimmed.substring(0, 1);
    return RegExp('[a-zA-Z]').hasMatch(first) ? first.toUpperCase() : first;
  }
}

/// 玻璃首字母徽章：品牌色相 + 1px 高光描边。
class MonogramBadge extends StatelessWidget {
  const MonogramBadge({
    required this.label,
    required this.tint,
    super.key,
    this.size = 44,
  });

  final String label;
  final Color tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    final HSLColor hsl = HSLColor.fromColor(tint);
    final Color textColor = HSLColor.fromAHSL(1, hsl.hue, 0.55, 0.34).toColor();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.alphaBlend(tint.withValues(alpha: 0.20), Colors.white),
            Colors.white.withValues(alpha: 0.94),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.95),
          width: 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: tint.withValues(alpha: 0.18),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w600,
          color: textColor,
          height: 1,
        ),
      ),
    );
  }
}

/// 由应用名推导卡片环境色：优先品牌色表，其次 PRD 默认晴空蓝。
Color tintForApp(String appName, {Color? fallback}) {
  return brandColorFor(appName) ?? fallback ?? const Color(0xFF0EA5E9);
}
