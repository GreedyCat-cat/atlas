import 'dart:math' as math;

/// 账号脱敏：手机号 `138****8899`、邮箱 `ab***@domain`、其他保留首尾各两位。
String maskAccount(String? value) {
  if (value == null) return '未填写账号';
  final String trimmed = value.trim();
  if (trimmed.isEmpty) return '未填写账号';

  if (trimmed.contains('@')) {
    final List<String> parts = trimmed.split('@');
    final String name = parts.first;
    final String domain = parts.length > 1 ? parts.last : '';
    final String maskedName = name.length <= 2
        ? '*' * name.length
        : '${name.substring(0, 2)}***';
    return domain.isEmpty ? maskedName : '$maskedName@$domain';
  }

  if (RegExp(r'^\d{7,}$').hasMatch(trimmed)) {
    return '${trimmed.substring(0, 3)}****${trimmed.substring(trimmed.length - 4)}';
  }

  if (trimmed.length <= 4) return '****';
  return '${trimmed.substring(0, 2)}****${trimmed.substring(trimmed.length - 2)}';
}

/// 密码强度评分（0–100）。
///
/// 以字符池熵为主，叠加长度奖励与重复/序列惩罚；Phase 4 的生成器复用同一评估器。
int estimatePasswordStrength(String password) {
  if (password.isEmpty) return 0;

  int pool = 0;
  if (RegExp('[a-z]').hasMatch(password)) pool += 26;
  if (RegExp('[A-Z]').hasMatch(password)) pool += 26;
  if (RegExp('[0-9]').hasMatch(password)) pool += 10;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) pool += 33;
  if (pool == 0) return 0;

  final double entropyBits = password.length * (math.log(pool) / math.ln2);
  double score = entropyBits * 1.6;

  // 连续重复字符惩罚
  int repeats = 0;
  for (var i = 1; i < password.length; i++) {
    if (password.codeUnitAt(i) == password.codeUnitAt(i - 1)) repeats++;
  }
  score -= repeats * 6;

  // 长度不足惩罚
  if (password.length < 8) score -= (8 - password.length) * 8.0;

  return score.round().clamp(0, 100);
}

/// 强度对应的文案与语义分档。
String passwordStrengthLabel(int score) {
  if (score >= 80) return '很强';
  if (score >= 60) return '强';
  if (score >= 40) return '中等';
  if (score >= 20) return '偏弱';
  return '弱';
}
