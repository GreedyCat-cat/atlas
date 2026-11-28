import 'package:atlas/shared/glass/liquid_glass_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('静态玻璃卡片渲染子节点且不抛异常', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: LiquidGlassCard(
                  padding: EdgeInsets.all(20),
                  child: Text('Atlas'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Atlas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('聚焦态在着色器不可用时安全退化', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: LiquidGlassCard(
                  focused: true,
                  padding: EdgeInsets.all(20),
                  child: Text('Focus'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Focus'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
