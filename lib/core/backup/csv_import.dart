import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/vault_database.dart';
import '../security/account_mask.dart';

final class CsvCredential {
  const CsvCredential({
    required this.name,
    required this.url,
    required this.username,
    required this.password,
  });

  final String name;
  final String url;
  final String username;
  final String password;
}

/// 解析 Chrome / Edge 导出的密码 CSV（RFC 4180：引号、逗号、换行）。
List<CsvCredential> parsePasswordCsv(String content) {
  final List<List<String>> rows = _parseRows(content);
  if (rows.isEmpty) return const <CsvCredential>[];

  int nameIndex = 0;
  int urlIndex = 1;
  int usernameIndex = 2;
  int passwordIndex = 3;
  int start = 0;

  final List<String> header = rows.first
      .map((String v) => v.toLowerCase())
      .toList();
  if (header.contains('username') || header.contains('password')) {
    nameIndex = _indexOf(header, 'name');
    urlIndex = _indexOf(header, 'url');
    usernameIndex = _indexOf(header, 'username');
    passwordIndex = _indexOf(header, 'password');
    start = 1;
  }

  final List<CsvCredential> result = <CsvCredential>[];
  for (var i = start; i < rows.length; i++) {
    final List<String> row = rows[i];
    if (row.length <= passwordIndex) continue;
    final String url = row[urlIndex].trim();
    final String username = row[usernameIndex].trim();
    final String password = row[passwordIndex];
    if (username.isEmpty && password.isEmpty) continue;
    final String name = row[nameIndex].trim();
    result.add(
      CsvCredential(
        name: name.isEmpty ? _hostOf(url) : name,
        url: url,
        username: username,
        password: password,
      ),
    );
  }
  return result;
}

/// 导入结果：按应用名合并为一张卡，每条凭据一个小号。
final class CsvImportService {
  CsvImportService(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final VaultDatabase _db;
  final Uuid _uuid;

  Future<int> import(List<CsvCredential> credentials) async {
    if (credentials.isEmpty) return 0;
    final int now = DateTime.now().millisecondsSinceEpoch;
    final Map<String, String> groupIds = <String, String>{};
    var imported = 0;

    await _db.transaction(() async {
      for (final CsvCredential credential in credentials) {
        final String key = credential.name.toLowerCase();
        String? groupId = groupIds[key];
        if (groupId == null) {
          groupId = _uuid.v4();
          groupIds[key] = groupId;
          await _db
              .into(_db.appGroups)
              .insert(
                AppGroupsCompanion.insert(
                  id: groupId,
                  appName: credential.name,
                  websiteUrl: Value<String?>(
                    credential.url.isEmpty ? null : credential.url,
                  ),
                  iconSourceType: const Value<String>('MONOGRAM'),
                  dominantColorHex: const Value<String>('#0EA5E9'),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        }
        await _db
            .into(_db.accountEntries)
            .insert(
              AccountEntriesCompanion.insert(
                id: _uuid.v4(),
                appGroupId: groupId,
                accountAlias: const Value<String>('CSV 导入'),
                authMethod: 'PASSWORD',
                usernameOrAccount: Value<String?>(
                  credential.username.isEmpty ? null : credential.username,
                ),
                encryptedPassword: Value<String?>(
                  credential.password.isEmpty ? null : credential.password,
                ),
                passwordStrengthScore: Value<int?>(
                  estimatePasswordStrength(credential.password),
                ),
                notes: const Value<String?>('来自浏览器密码 CSV'),
                passwordUpdatedAt: now,
                createdAt: now,
                updatedAt: now,
              ),
            );
        imported++;
      }
    });
    return imported;
  }
}

List<List<String>> _parseRows(String content) {
  final List<List<String>> rows = <List<String>>[];
  final List<String> current = <String>[];
  final StringBuffer field = StringBuffer();
  var inQuotes = false;

  for (var i = 0; i < content.length; i++) {
    final String char = content[i];
    if (inQuotes) {
      if (char == '"') {
        if (i + 1 < content.length && content[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(char);
      }
      continue;
    }
    switch (char) {
      case '"':
        inQuotes = true;
      case ',':
        current.add(field.toString());
        field.clear();
      case '\r':
        break;
      case '\n':
        current.add(field.toString());
        field.clear();
        if (current.any((String value) => value.isNotEmpty)) {
          rows.add(List<String>.from(current));
        }
        current.clear();
      default:
        field.write(char);
    }
  }
  if (field.isNotEmpty || current.isNotEmpty) {
    current.add(field.toString());
    if (current.any((String value) => value.isNotEmpty)) {
      rows.add(current);
    }
  }
  return rows;
}

int _indexOf(List<String> header, String name) {
  final int index = header.indexOf(name);
  return index < 0 ? 0 : index;
}

String _hostOf(String url) {
  if (url.isEmpty) return '导入的账号';
  try {
    final Uri? uri = Uri.tryParse(url);
    final String host = uri?.host ?? '';
    if (host.isEmpty) return url;
    return host.replaceFirst('www.', '');
  } catch (_) {
    return url;
  }
}

/// 读取 CSV 文件的便捷入口（通过 SAF 选择后调用）。
String decodeCsvBytes(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes, allowInvalid: true);
  }
}

/// 避免死代码告警：保留 File 导入以支持内部读取。
String decodeCsvFile(File file) => decodeCsvBytes(file.readAsBytesSync());
