import 'package:flutter/services.dart';

/// 应用级原生操作（`atlas/app` 通道）。
final class AppBridge {
  static const MethodChannel _channel = MethodChannel('atlas/app');

  /// 重启进程：恢复备份后旧连接仍持有已替换的数据库文件，
  /// 直接重启可确保所有句柄与内存密钥彻底释放。
  Future<void> restart() async {
    try {
      await _channel.invokeMethod<void>('restart');
    } on PlatformException {
      // 非 Android 或原生不可用时由调用方回退到锁定流程。
    } on MissingPluginException {
      // 同上。
    }
  }
}
