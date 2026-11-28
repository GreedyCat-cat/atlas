import 'package:material_ui/material_ui.dart';

import '../../../core/database/vault_database.dart';
import '../../../core/theme/atlas_palette.dart';

/// 认证方式（与 `account_entries.auth_method` 的枚举值一一对应）。
enum AuthMethod {
  password('PASSWORD', '独立密码', AtlasPalette.accent),
  smsCode('SMS_CODE', '手机验证码', AtlasPalette.mint),
  oauthWechat('OAUTH_WECHAT', '微信一键登录', AtlasPalette.violet),
  oauthApple('OAUTH_APPLE', 'Apple 登录', AtlasPalette.violet),
  oauthOther('OAUTH_OTHER', '第三方授权', AtlasPalette.violet),
  passkey('PASSKEY', 'Passkey', AtlasPalette.amber);

  const AuthMethod(this.dbValue, this.label, this.badgeColor);

  final String dbValue;
  final String label;
  final Color badgeColor;

  static AuthMethod fromDb(String? value) {
    for (final AuthMethod method in AuthMethod.values) {
      if (method.dbValue == value) return method;
    }
    return AuthMethod.password;
  }

  bool get supportsPassword =>
      this == AuthMethod.password || this == AuthMethod.smsCode;
}

/// Logo 来源（`app_groups.icon_source_type`）。
enum IconSourceType {
  installedApp('INSTALLED_APP'),
  builtinPack('BUILTIN_PACK'),
  monogram('MONOGRAM');

  const IconSourceType(this.dbValue);

  final String dbValue;

  static IconSourceType fromDb(String? value) {
    for (final IconSourceType type in IconSourceType.values) {
      if (type.dbValue == value) return type;
    }
    return IconSourceType.monogram;
  }
}

/// 一张卡与其下所有小号。
final class WalletGroup {
  const WalletGroup({required this.group, required this.accounts});

  final AppGroupRow group;
  final List<AccountEntryRow> accounts;

  int get accountCount => accounts.length;

  Color get tint => parseHexColor(group.dominantColorHex);

  /// 首字母徽章字符：中文取首字，英文取首字母大写。
  String get monogram {
    final String name = group.appName.trim();
    if (name.isEmpty) return '?';
    final String first = name.substring(0, 1);
    return RegExp(r'[a-zA-Z]').hasMatch(first) ? first.toUpperCase() : first;
  }

  WalletGroup copyWith({List<AccountEntryRow>? accounts}) =>
      WalletGroup(group: group, accounts: accounts ?? this.accounts);
}

/// 解析 `#RRGGBB`；非法时返回晴空蓝。
Color parseHexColor(String? hex, {Color fallback = AtlasPalette.accent}) {
  if (hex == null) return fallback;
  final String cleaned = hex.replaceFirst('#', '').trim();
  if (cleaned.length != 6) return fallback;
  final int? value = int.tryParse(cleaned, radix: 16);
  if (value == null) return fallback;
  return Color(0xFF000000 | value);
}

/// 序列化为 `#RRGGBB`。
String toHexColor(Color color) {
  final int value = color.toARGB32() & 0xFFFFFF;
  return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
