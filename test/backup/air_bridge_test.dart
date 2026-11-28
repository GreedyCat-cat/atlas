import 'dart:typed_data';

import 'package:atlas/core/backup/air_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('本机回环完成一次加密闪传', () async {
    final AirBridgeService service = AirBridgeService();
    final AirBridgeOffer offer = await service.host(
      ipOverride: '127.0.0.1',
      timeout: const Duration(seconds: 10),
    );
    final AirBridgeEndpoint endpoint = AirBridgeService.parseCode(offer.code);
    expect(endpoint.ip, '127.0.0.1');
    expect(endpoint.port, greaterThan(0));

    final Uint8List payload = Uint8List.fromList(
      List<int>.generate(2048, (int i) => i & 0xFF),
    );
    await service.send(code: offer.code, payload: payload);
    final Uint8List? received = await offer.received;

    expect(received, isNotNull);
    expect(received, equals(payload));
    await offer.close();
  });

  test('拒绝非法配对码', () {
    expect(() => AirBridgeService.parseCode('not-a-code'), throwsA(anything));
  });
}
