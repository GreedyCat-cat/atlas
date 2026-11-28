import 'dart:typed_data';

import 'hex.dart';
import 'secure_buffer.dart';
import 'vault_kind.dart';

/// 一次已解锁的金库会话。
///
/// 会话持有 DEK（[SecureBuffer]），并保证 [close] 后无法再被使用。
/// 上层（Riverpod 控制器）必须在锁定、退后台超时、进程退出前调用 [close]。
final class VaultSession {
  VaultSession({required this.kind, required SecureBuffer key}) : _dek = key;

  final VaultKind kind;
  final SecureBuffer _dek;
  bool _closed = false;

  bool get isClosed => _closed;

  /// 直接字节视图，仅用于打开 SQLCipher 时构造 `x'...'`，不得缓存。
  Uint8List get dekBytes {
    _ensureOpen();
    return _dek.bytes;
  }

  /// SQLCipher raw key 的 hex 形式。
  ///
  /// 注意：String 无法被主动擦除，这是一次不可避免的短生命周期拷贝；
  /// 仅允许在打开数据库的同步调用内使用，禁止存储或打印。
  String dekHex() {
    _ensureOpen();
    return encodeHex(_dek.bytes);
  }

  void _ensureOpen() {
    if (_closed) {
      throw StateError('金库会话已关闭');
    }
  }

  void close() {
    if (_closed) return;
    _dek.destroy();
    _closed = true;
  }
}
