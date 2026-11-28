import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

/// 局域网面对面闪传（Atlas Air-Bridge）。
///
/// 配对码（Base64Url JSON）：`{v, ip, port, pub}`；两端各自生成临时 X25519 密钥，
/// 明文交换公钥后用 `SHA-256(sharedSecret)` 派生 AES-256-GCM 会话密钥，
/// 传输内容（通常是 `.atlas` 容器）只在本地网络内端到端加密。
final class AirBridgeService {
  AirBridgeService({X25519? algorithm}) : _algorithm = algorithm ?? X25519();

  final X25519 _algorithm;

  /// 接收方：启动监听，返回配对码与「收到内容」的 Future。
  Future<AirBridgeOffer> host({
    Duration timeout = const Duration(minutes: 5),
    String? ipOverride,
  }) async {
    final KeyPair keyPair = await _algorithm.newKeyPair();
    final SimplePublicKey publicKey =
        await keyPair.extractPublicKey() as SimplePublicKey;
    final ServerSocket server = await ServerSocket.bind(
      InternetAddress.anyIPv4,
      0,
    );
    final String ip = ipOverride ?? await _localIpv4();
    final String code = base64UrlEncode(
      utf8.encode(
        jsonEncode(<String, Object?>{
          'v': 1,
          'ip': ip,
          'port': server.port,
          'pub': base64Encode(publicKey.bytes),
        }),
      ),
    );

    final Completer<Uint8List?> completer = Completer<Uint8List?>();
    StreamSubscription<Socket>? subscription;

    Future<void> finish() async {
      await subscription?.cancel();
      await server.close();
    }

    subscription = server.listen(
      (Socket socket) async {
        try {
          final Uint8List? payload = await _receive(socket, keyPair);
          if (!completer.isCompleted) completer.complete(payload);
        } catch (error, stackTrace) {
          if (!completer.isCompleted) {
            completer.completeError(error, stackTrace);
          }
        } finally {
          socket.destroy();
          await finish();
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!completer.isCompleted) completer.completeError(error, stackTrace);
      },
      cancelOnError: true,
    );

    // 超时兜底：到点仍未收到连接则结束会话。
    unawaited(
      Future<void>.delayed(timeout).then((_) async {
        if (!completer.isCompleted) {
          completer.complete(null);
          await finish();
        }
      }),
    );

    return AirBridgeOffer(
      code: code,
      received: completer.future,
      close: finish,
    );
  }

  /// 发送方：解析配对码并把 [payload] 加密后发送。
  Future<void> send({
    required String code,
    required Uint8List payload,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final AirBridgeEndpoint endpoint = parseCode(code);
    final KeyPair keyPair = await _algorithm.newKeyPair();
    final SimplePublicKey publicKey =
        await keyPair.extractPublicKey() as SimplePublicKey;

    final Socket socket = await Socket.connect(
      endpoint.ip,
      endpoint.port,
      timeout: timeout,
    );
    final _BufferedReader reader = _BufferedReader(socket);
    try {
      socket.add(_frame(publicKey.bytes));
      await socket.flush();

      final Uint8List hostPublic = await _readFrame(reader);
      if (hostPublic.length != 32) {
        throw const FormatException('接收方公钥长度非法');
      }
      final Uint8List keyBytes = await _sessionKeyBytes(keyPair, hostPublic);

      final Uint8List nonce = _randomBytes(12);
      final SecretBox box = await AesGcm.with256bits().encrypt(
        payload,
        secretKey: SecretKeyData(keyBytes),
        nonce: nonce,
      );
      final Uint8List cipherText = Uint8List.fromList(box.cipherText);
      final Uint8List tag = Uint8List.fromList(box.mac.bytes);
      final Uint8List body = Uint8List(12 + cipherText.length + tag.length)
        ..setRange(0, 12, nonce)
        ..setRange(12, 12 + cipherText.length, cipherText)
        ..setRange(
          12 + cipherText.length,
          12 + cipherText.length + tag.length,
          tag,
        );

      socket.add(_frame(body));
      await socket.flush();
    } finally {
      await reader.close();
      socket.destroy();
    }
  }

  Future<Uint8List?> _receive(Socket socket, KeyPair hostKeyPair) async {
    final _BufferedReader reader = _BufferedReader(socket);
    try {
      final Uint8List clientPublic = await _readFrame(reader);
      if (clientPublic.length != 32) {
        throw const FormatException('客户端公钥长度非法');
      }
      final SimplePublicKey hostPublic =
          await hostKeyPair.extractPublicKey() as SimplePublicKey;
      socket.add(_frame(hostPublic.bytes));
      await socket.flush();

      final Uint8List keyBytes = await _sessionKeyBytes(
        hostKeyPair,
        clientPublic,
      );
      final Uint8List body = await _readFrame(reader);
      if (body.length <= 28) {
        throw const FormatException('传输帧长度非法');
      }
      final List<int> clear = await AesGcm.with256bits().decrypt(
        SecretBox(
          body.sublist(12, body.length - 16),
          nonce: body.sublist(0, 12),
          mac: Mac(body.sublist(body.length - 16)),
        ),
        secretKey: SecretKeyData(keyBytes),
      );
      return Uint8List.fromList(clear);
    } finally {
      await reader.close();
    }
  }

  Future<Uint8List> _sessionKeyBytes(
    KeyPair keyPair,
    Uint8List remotePublic,
  ) async {
    final SecretKey shared = await _algorithm.sharedSecretKey(
      keyPair: keyPair,
      remotePublicKey: SimplePublicKey(remotePublic, type: KeyPairType.x25519),
    );
    final List<int> digest = crypto.sha256
        .convert(await shared.extractBytes())
        .bytes;
    return Uint8List.fromList(digest);
  }

  Future<String> _localIpv4() async {
    final List<NetworkInterface> interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );
    for (final NetworkInterface interface in interfaces) {
      for (final InternetAddress address in interface.addresses) {
        if (!address.isLoopback) return address.address;
      }
    }
    return '127.0.0.1';
  }

  static AirBridgeEndpoint parseCode(String code) {
    final Object? decoded = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(code.trim()))),
    );
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('配对码格式非法');
    }
    final Object? ip = decoded['ip'];
    final Object? port = decoded['port'];
    if (ip is! String || port is! num) {
      throw const FormatException('配对码缺少地址');
    }
    return AirBridgeEndpoint(ip: ip, port: port.toInt());
  }

  static Uint8List _frame(List<int> payload) {
    final Uint8List length = Uint8List(4);
    ByteData.sublistView(length).setUint32(0, payload.length);
    return Uint8List.fromList(<int>[...length, ...payload]);
  }

  /// 读取一帧：4 字节大端长度前缀 + 载荷。
  static Future<Uint8List> _readFrame(_BufferedReader reader) async {
    final int length = ByteData.sublistView(await reader.read(4)).getUint32(0);
    if (length <= 0 || length > 32 * 1024 * 1024) {
      throw const FormatException('传输帧长度非法');
    }
    return reader.read(length);
  }

  static Uint8List _randomBytes(int length) {
    final math.Random random = math.Random.secure();
    final Uint8List bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = random.nextInt(256);
    }
    return bytes;
  }
}

final class AirBridgeEndpoint {
  const AirBridgeEndpoint({required this.ip, required this.port});

  final String ip;
  final int port;
}

final class AirBridgeOffer {
  const AirBridgeOffer({
    required this.code,
    required this.received,
    required this.close,
  });

  final String code;
  final Future<Uint8List?> received;
  final Future<void> Function() close;
}

/// 带缓冲的 socket 读取器：处理「一次 read 只取所需字节」的边界。
final class _BufferedReader {
  _BufferedReader(Stream<List<int>> stream)
    : _iterator = StreamIterator<List<int>>(stream);

  final StreamIterator<List<int>> _iterator;
  final List<int> _buffer = <int>[];

  Future<Uint8List> read(int count) async {
    while (_buffer.length < count) {
      final bool hasNext = await _iterator.moveNext();
      if (!hasNext) {
        throw const SocketException('连接提前关闭');
      }
      _buffer.addAll(_iterator.current);
    }
    final Uint8List result = Uint8List.fromList(_buffer.sublist(0, count));
    _buffer.removeRange(0, count);
    return result;
  }

  Future<void> close() => _iterator.cancel();
}
