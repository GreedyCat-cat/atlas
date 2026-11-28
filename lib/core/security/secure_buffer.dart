import 'dart:typed_data';

/// 敏感字节的安全容器。
///
/// 设计目标：所有密钥、明文密码与 TOTP 中间值都通过它传递，并在生命周期结束时
/// 执行全零覆写（`0x00`），避免 Dart 堆中被回收前的残留窗口。
///
/// 约束：
/// * 不允许把内部 [Uint8List] 长期持有到容器之外；
/// * [destroy] 之后任何访问都会抛 [StateError]；
/// * 不做隐式拷贝，拷贝即意味着多一份无法擦除的内存。
final class SecureBuffer {
  SecureBuffer(int length) : _bytes = Uint8List(length), _destroyed = false;

  SecureBuffer.from(List<int> source)
    : _bytes = Uint8List.fromList(source),
      _destroyed = false;

  final Uint8List _bytes;
  bool _destroyed;

  bool get isDestroyed => _destroyed;

  int get length => _bytes.length;

  /// 直接视图。调用方必须保证不缓存、不外传，仅在当前同步块内使用。
  Uint8List get bytes {
    _ensureAlive();
    return _bytes;
  }

  /// 在受控作用域内使用字节，异常路径同样会保证容器仍然可用（但不会销毁）。
  T use<T>(T Function(Uint8List bytes) body) {
    _ensureAlive();
    return body(_bytes);
  }

  /// 全零覆写并标记销毁。可重复调用。
  void destroy() {
    if (_destroyed) return;
    _bytes.fillRange(0, _bytes.length, 0);
    _destroyed = true;
  }

  void _ensureAlive() {
    if (_destroyed) {
      throw StateError('SecureBuffer 已被销毁');
    }
  }

  /// 就地擦除任意字节数组（用于必须使用裸 `Uint8List` 的边界）。
  static void wipe(Uint8List bytes) {
    bytes.fillRange(0, bytes.length, 0);
  }
}
