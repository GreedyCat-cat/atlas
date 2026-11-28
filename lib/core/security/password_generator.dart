import 'dart:math';

/// 强密码生成参数。
final class PasswordOptions {
  const PasswordOptions({
    this.length = 20,
    this.useLowercase = true,
    this.useUppercase = true,
    this.useDigits = true,
    this.useSymbols = true,
    this.excludeAmbiguous = true,
  });

  final int length;
  final bool useLowercase;
  final bool useUppercase;
  final bool useDigits;
  final bool useSymbols;
  final bool excludeAmbiguous;

  static const String ambiguous = '0O1lI|`';
  static const String lowercase = 'abcdefghijklmnopqrstuvwxyz';
  static const String uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const String digits = '0123456789';
  static const String symbols = r'!@#$%^&*()-_=+[]{};:,.?/';

  String get alphabet {
    final StringBuffer buffer = StringBuffer();
    if (useLowercase) buffer.write(lowercase);
    if (useUppercase) buffer.write(uppercase);
    if (useDigits) buffer.write(digits);
    if (useSymbols) buffer.write(symbols);
    String result = buffer.toString();
    if (excludeAmbiguous) {
      result = result
          .split('')
          .where((String char) => !ambiguous.contains(char))
          .join();
    }
    return result;
  }

  int get poolSize => alphabet.length;

  double get entropyBits => length * (log(poolSize) / ln2);

  PasswordOptions copyWith({
    int? length,
    bool? useLowercase,
    bool? useUppercase,
    bool? useDigits,
    bool? useSymbols,
    bool? excludeAmbiguous,
  }) {
    return PasswordOptions(
      length: length ?? this.length,
      useLowercase: useLowercase ?? this.useLowercase,
      useUppercase: useUppercase ?? this.useUppercase,
      useDigits: useDigits ?? this.useDigits,
      useSymbols: useSymbols ?? this.useSymbols,
      excludeAmbiguous: excludeAmbiguous ?? this.excludeAmbiguous,
    );
  }
}

/// 生成随机强密码：保证每个已启用字符集至少出现一次，再填充并打乱。
String generatePassword(PasswordOptions options, {Random? random}) {
  final Random rng = random ?? Random.secure();
  final String alphabet = options.alphabet;
  if (alphabet.isEmpty || options.length <= 0) return '';

  final List<String> required = <String>[];
  final StringBuffer combined = StringBuffer();
  if (options.useLowercase) combined.write(PasswordOptions.lowercase);
  if (options.useUppercase) combined.write(PasswordOptions.uppercase);
  if (options.useDigits) combined.write(PasswordOptions.digits);
  if (options.useSymbols) combined.write(PasswordOptions.symbols);

  String filtered(String source) {
    if (!options.excludeAmbiguous) return source;
    return source
        .split('')
        .where((String char) => !PasswordOptions.ambiguous.contains(char))
        .join();
  }

  for (final String group in <String>[
    options.useLowercase ? filtered(PasswordOptions.lowercase) : '',
    options.useUppercase ? filtered(PasswordOptions.uppercase) : '',
    options.useDigits ? filtered(PasswordOptions.digits) : '',
    options.useSymbols ? filtered(PasswordOptions.symbols) : '',
  ]) {
    if (group.isEmpty) continue;
    required.add(group[rng.nextInt(group.length)]);
  }

  final List<String> chars = <String>[...required];
  while (chars.length < options.length) {
    chars.add(alphabet[rng.nextInt(alphabet.length)]);
  }
  while (chars.length > options.length) {
    chars.removeLast();
  }
  for (var i = chars.length - 1; i > 0; i--) {
    final int j = rng.nextInt(i + 1);
    final String temp = chars[i];
    chars[i] = chars[j];
    chars[j] = temp;
  }
  return chars.join();
}

/// 密码熵（bit），用于生成器实时展示。
double passwordEntropyBits(String password) {
  if (password.isEmpty) return 0;
  int pool = 0;
  if (RegExp('[a-z]').hasMatch(password)) pool += 26;
  if (RegExp('[A-Z]').hasMatch(password)) pool += 26;
  if (RegExp('[0-9]').hasMatch(password)) pool += 10;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) pool += 33;
  if (pool == 0) return 0;
  return password.length * (log(pool) / ln2);
}

String entropyLabel(double bits) {
  if (bits >= 100) return '极高';
  if (bits >= 75) return '很高';
  if (bits >= 55) return '高';
  if (bits >= 40) return '中等';
  return '偏低';
}
