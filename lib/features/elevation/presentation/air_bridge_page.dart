import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/backup/air_bridge.dart';
import '../../../core/platform/files_bridge.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../shared/glass/atlas_canvas.dart';
import '../../../shared/glass/liquid_glass_card.dart';
import '../application/restore_flow.dart';

/// Atlas Air-Bridge：面对面交换 `.atlas` 容器。
///
/// 配对码为 Base64Url JSON（IP + 端口 + X25519 公钥），只在本机屏幕上展示，
/// 不经任何云端；传输内容用 SHA-256(ECDH) 派生的 AES-256-GCM 会话密钥加密。
class AirBridgePage extends ConsumerStatefulWidget {
  const AirBridgePage({super.key});

  @override
  ConsumerState<AirBridgePage> createState() => _AirBridgePageState();
}

class _AirBridgePageState extends ConsumerState<AirBridgePage> {
  final TextEditingController _code = TextEditingController();
  AirBridgeService? _service;
  AirBridgeOffer? _offer;
  bool _hosting = false;
  bool _sending = false;
  String? _status;

  @override
  void dispose() {
    _code.dispose();
    unawaited(_offer?.close() ?? Future<void>.value());
    super.dispose();
  }

  Future<void> _startReceive() async {
    if (_hosting) return;
    final AirBridgeService service = AirBridgeService();
    _service = service;
    setState(() {
      _hosting = true;
      _status = '正在监听局域网…';
    });
    try {
      final AirBridgeOffer offer = await service.host(
        timeout: const Duration(minutes: 5),
      );
      if (!mounted) {
        await offer.close();
        return;
      }
      setState(() {
        _offer = offer;
        _status = '等待对端输入配对码';
      });
      final Uint8List? payload = await offer.received;
      if (!mounted) return;
      setState(() {
        _hosting = false;
        _offer = null;
        _status = payload == null ? '等待超时，未收到数据' : '已收到 ${payload.length} 字节';
      });
      if (payload != null) {
        await _handleReceived(payload);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _hosting = false;
          _status = '监听失败，请确认两台设备在同一局域网';
        });
      }
    }
  }

  Future<void> _stopReceive() async {
    await _offer?.close();
    _offer = null;
    _service = null;
    if (mounted) {
      setState(() {
        _hosting = false;
        _status = '已停止接收';
      });
    }
  }

  Future<void> _handleReceived(Uint8List payload) async {
    if (!mounted) return;
    final String? action = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('收到加密备份'),
        content: Text(
          '共 ${payload.length} 字节。可以保存为 .atlas 文件，或立即用它恢复当前金库。',
          style: const TextStyle(fontSize: 13, height: 1.6),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('save'),
            child: const Text('保存文件'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop('restore'),
            child: const Text('立即恢复'),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;

    if (action == 'save') {
      final String? saved = await FilesBridge().createDocument(
        fileName:
            'atlas_airbridge_${DateTime.now().millisecondsSinceEpoch}.atlas',
        mimeType: 'application/octet-stream',
        bytes: payload,
      );
      if (mounted) setState(() => _status = saved == null ? '已取消保存' : '已保存到本地');
      return;
    }
    await restoreAtlasContainer(context, ref, payload);
  }

  Future<void> _send() async {
    final String code = _code.text.trim();
    if (code.isEmpty) {
      setState(() => _status = '请先粘贴接收方的配对码');
      return;
    }
    final PickedFile? file = await FilesBridge().openDocument();
    if (file == null || !mounted) return;

    setState(() {
      _sending = true;
      _status = '正在建立加密通道…';
    });
    try {
      await (_service ?? AirBridgeService()).send(
        code: code,
        payload: file.bytes,
      );
      if (mounted) setState(() => _status = '已发送 ${file.bytes.length} 字节');
    } on FormatException {
      if (mounted) setState(() => _status = '配对码格式不正确');
    } catch (_) {
      if (mounted) setState(() => _status = '发送失败，请确认配对码与局域网');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AtlasCanvas(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 20, 4),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      tooltip: '返回',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '局域网闪传',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                  children: <Widget>[
                    const Text(
                      '两台设备连接同一 Wi-Fi 或热点。接收方展示配对码，发送方粘贴后选择 .atlas 文件。'
                      '公钥只在局域网内交换，内容端到端加密。',
                      style: TextStyle(
                        fontSize: 12,
                        color: AtlasPalette.slate,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ReceiverCard(
                      hosting: _hosting,
                      code: _offer?.code,
                      onStart: _startReceive,
                      onStop: _stopReceive,
                    ),
                    const SizedBox(height: 14),
                    _SenderCard(
                      controller: _code,
                      sending: _sending,
                      onSend: _send,
                    ),
                    if (_status != null) ...<Widget>[
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.info_outline,
                            size: 15,
                            color: AtlasPalette.slate,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _status!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AtlasPalette.slate,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiverCard extends StatelessWidget {
  const _ReceiverCard({
    required this.hosting,
    required this.code,
    required this.onStart,
    required this.onStop,
  });

  final bool hosting;
  final String? code;
  final Future<void> Function() onStart;
  final Future<void> Function() onStop;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      tint: AtlasPalette.accent,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.download_outlined,
                size: 19,
                color: AtlasPalette.accent,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  '接收备份',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AtlasPalette.ink,
                  ),
                ),
              ),
              FilledButton(
                onPressed: hosting ? onStop : onStart,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(76, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: Text(hosting ? '停止' : '开始接收'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (code == null)
            const Text(
              '点击「开始接收」后，这里会显示一次性配对码。',
              style: TextStyle(
                fontSize: 11.5,
                color: AtlasPalette.slate,
                height: 1.5,
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                code!,
                style: const TextStyle(
                  fontSize: 10.5,
                  height: 1.5,
                  fontFamily: 'monospace',
                  color: AtlasPalette.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SenderCard extends StatelessWidget {
  const _SenderCard({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final Future<void> Function() onSend;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      tint: AtlasPalette.violet,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.upload_outlined,
                size: 19,
                color: AtlasPalette.violet,
              ),
              const SizedBox(width: 8),
              const Text(
                '发送备份',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AtlasPalette.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            minLines: 2,
            maxLines: 4,
            style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
            decoration: const InputDecoration(
              hintText: '粘贴接收方屏幕上的配对码',
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: sending ? null : onSend,
              icon: sending
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.folder_open_outlined, size: 17),
              label: Text(sending ? '发送中…' : '选择 .atlas 并发送'),
            ),
          ),
        ],
      ),
    );
  }
}
