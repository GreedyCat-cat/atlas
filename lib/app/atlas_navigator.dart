import 'package:material_ui/material_ui.dart';

/// 根 Navigator 的全局键。
///
/// 锁定金库时需要把压在根路由之上的详情页、安全中心等全部弹出；
/// 仅靠 `Navigator.of(context)` 在部分异步时机（恢复备份、自动锁定）
/// 拿不到可用的 Navigator，因此统一走这个键。
final GlobalKey<NavigatorState> atlasNavigatorKey = GlobalKey<NavigatorState>();

/// 把导航栈弹回根路由；幂等，可在任意异步回调中调用。
void popToRootRoute() {
  final NavigatorState? navigator = atlasNavigatorKey.currentState;
  if (navigator == null) return;
  navigator.popUntil((Route<dynamic> route) => route.isFirst);
}
