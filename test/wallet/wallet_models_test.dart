import 'package:atlas/features/wallet/domain/wallet_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('parseHexColor / toHexColor', () {
    test('解析 #RRGGBB', () {
      expect(parseHexColor('#0EA5E9'), const Color(0xFF0EA5E9));
      expect(parseHexColor('0EA5E9'), const Color(0xFF0EA5E9));
    });

    test('非法值回退晴空蓝', () {
      expect(parseHexColor(null), const Color(0xFF0EA5E9));
      expect(parseHexColor('#XYZXYZ'), const Color(0xFF0EA5E9));
    });

    test('序列化保留大小写与六位', () {
      expect(toHexColor(const Color(0xFFFB7299)), '#FB7299');
    });
  });

  group('AuthMethod', () {
    test('数据库枚举往返', () {
      for (final AuthMethod method in AuthMethod.values) {
        expect(AuthMethod.fromDb(method.dbValue), method);
      }
      expect(AuthMethod.fromDb('UNKNOWN'), AuthMethod.password);
      expect(AuthMethod.password.supportsPassword, isTrue);
      expect(AuthMethod.oauthWechat.supportsPassword, isFalse);
    });
  });
}
