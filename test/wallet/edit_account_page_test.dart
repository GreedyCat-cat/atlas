import 'package:atlas/features/wallet/presentation/app_picker_sheet.dart';
import 'package:atlas/features/wallet/presentation/edit_account_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('新建账号表单可完整布局（回归：底部保存按钮无限宽约束）', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: EditAccountPage(
            selection: AppPickerResult(
              label: 'GitHub',
              tint: Color(0xFF24292F),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('新建账号'), findsOneWidget);
    expect(find.text('应用名称'), findsOneWidget);
    expect(find.text('登录方式'), findsOneWidget);
    expect(find.text('保存'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
