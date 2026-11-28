import 'dart:async';

import '../platform/security_bridge.dart';

/// 剪贴板守卫：写入敏感内容后启动倒计时，到期（默认 30 秒）且内容未被替换时清空。
final class ClipboardGuard {
  ClipboardGuard({
    required SecurityBridge platformBridge,
    this.clearAfter = const Duration(seconds: 30),
    void Function()? onClipboardCleared,
  }) : _bridge = platformBridge,
       _onCleared = onClipboardCleared;

  final SecurityBridge _bridge;
  final Duration clearAfter;
  final void Function()? _onCleared;

  Timer? _timer;
  String? _ownedText;

  String? get pendingText => _ownedText;

  Future<bool> copy(String text) async {
    final written = await _bridge.copySensitive(text);
    if (!written) return false;
    _ownedText = text;
    _timer?.cancel();
    _timer = Timer(clearAfter, () {
      unawaited(purgeIfOwned());
    });
    return true;
  }

  /// 到期或被锁定时调用；只有在剪贴板仍是自己写入的内容时才清空。
  Future<void> purgeIfOwned() async {
    _timer?.cancel();
    _timer = null;
    final text = _ownedText;
    _ownedText = null;
    if (text == null) return;
    final cleared = await _bridge.clearClipboardIfMatches(text);
    if (cleared) {
      _onCleared?.call();
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _ownedText = null;
  }
}
