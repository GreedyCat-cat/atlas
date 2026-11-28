import 'package:flutter/services.dart';

final class PickedFile {
  const PickedFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// `atlas/files`：基于 SAF 的打开/保存，不申请存储权限。
final class FilesBridge {
  FilesBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('atlas/files');

  final MethodChannel _channel;

  Future<PickedFile?> openDocument({String mimeType = '*/*'}) async {
    try {
      final Object? raw = await _channel.invokeMethod<Object?>(
        'openDocument',
        <String, Object?>{'mimeType': mimeType},
      );
      if (raw is! Map) return null;
      final Object? bytes = raw['bytes'];
      if (bytes is! Uint8List) return null;
      return PickedFile(
        name: (raw['name'] as String?) ?? 'atlas_file',
        bytes: bytes,
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<String?> createDocument({
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  }) async {
    try {
      return await _channel.invokeMethod<String>(
        'createDocument',
        <String, Object?>{
          'fileName': fileName,
          'mimeType': mimeType,
          'bytes': bytes,
        },
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
