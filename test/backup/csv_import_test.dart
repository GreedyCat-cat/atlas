import 'dart:convert';

import 'package:atlas/core/backup/csv_import.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('解析 Chrome 导出的密码 CSV（含引号与逗号）', () {
    const String content =
        'name,url,username,password\n'
        'GitHub,https://github.com,octocat,"Atlas,2026#x"\n'
        'Example,https://example.com,alice@example.com,"pa""ss"\n';
    final List<CsvCredential> rows = parsePasswordCsv(content);

    expect(rows, hasLength(2));
    expect(rows.first.name, 'GitHub');
    expect(rows.first.username, 'octocat');
    expect(rows.first.password, 'Atlas,2026#x');
    expect(rows.last.password, 'pa"ss');
  });

  test('无表头时按列位解析', () {
    const String content =
        'Bilibili,https://www.bilibili.com,13812348899,Bili#2026\n';
    final List<CsvCredential> rows = parsePasswordCsv(content);
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Bilibili');
    expect(rows.single.username, '13812348899');
  });

  test('跳过空行与缺少密码列的行', () {
    const String content =
        'name,url,username,password\n'
        ',\n'
        'OnlyName,https://a.com,user\n';
    expect(parsePasswordCsv(content), isEmpty);
  });

  test('UTF-8 解码保留中文', () {
    final List<int> bytes = utf8.encode('名称,链接,账号,密码\n');
    expect(decodeCsvBytes(bytes), '名称,链接,账号,密码\n');
  });
}
