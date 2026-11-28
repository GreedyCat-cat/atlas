import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/security/password_generator.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../wallet/application/wallet_providers.dart';

/// 集成式强密码生成器。
class PasswordGeneratorPanel extends ConsumerStatefulWidget {
  const PasswordGeneratorPanel({super.key});

  @override
  ConsumerState<PasswordGeneratorPanel> createState() =>
      _PasswordGeneratorPanelState();
}

class _PasswordGeneratorPanelState
    extends ConsumerState<PasswordGeneratorPanel> {
  PasswordOptions _options = const PasswordOptions();
  String _password = '';
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _regenerate();
  }

  void _regenerate() {
    setState(() {
      _password = generatePassword(_options);
      _copied = false;
    });
  }

  Future<void> _copy() async {
    final bool copied =
        await ref.read(clipboardGuardProvider)?.copy(_password) ?? false;
    if (copied && mounted) setState(() => _copied = true);
  }

  void _update(PasswordOptions next) {
    setState(() {
      _options = next;
      _password = generatePassword(next);
      _copied = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double entropy = passwordEntropyBits(_password);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.white.withValues(alpha: 0.9),
            border: Border.all(color: Colors.white),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AtlasPalette.accent.withValues(alpha: 0.10),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SelectableText(
                _password,
                style: const TextStyle(
                  fontSize: 20,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                  color: AtlasPalette.ink,
                  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _copy,
                      icon: Icon(
                        _copied ? Icons.check : Icons.copy_rounded,
                        size: 18,
                      ),
                      label: Text(_copied ? '已复制' : '复制'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _regenerate,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('重新生成'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.white.withValues(alpha: 0.82),
            border: Border.all(color: Colors.white),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Text('长度', style: TextStyle(fontSize: 13)),
                  const Spacer(),
                  Text(
                    '${_options.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              Slider(
                value: _options.length.toDouble(),
                min: 8,
                max: 32,
                divisions: 24,
                label: '${_options.length}',
                onChanged: (double value) =>
                    _update(_options.copyWith(length: value.round())),
              ),
              _OptionSwitch(
                label: '小写字母 a-z',
                value: _options.useLowercase,
                onChanged: (bool value) =>
                    _update(_options.copyWith(useLowercase: value)),
              ),
              _OptionSwitch(
                label: '大写字母 A-Z',
                value: _options.useUppercase,
                onChanged: (bool value) =>
                    _update(_options.copyWith(useUppercase: value)),
              ),
              _OptionSwitch(
                label: '数字 0-9',
                value: _options.useDigits,
                onChanged: (bool value) =>
                    _update(_options.copyWith(useDigits: value)),
              ),
              _OptionSwitch(
                label: '特殊符号 !@#\$',
                value: _options.useSymbols,
                onChanged: (bool value) =>
                    _update(_options.copyWith(useSymbols: value)),
              ),
              _OptionSwitch(
                label: '排除易混淆字符 0/O、1/l/I',
                value: _options.excludeAmbiguous,
                onChanged: (bool value) =>
                    _update(_options.copyWith(excludeAmbiguous: value)),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (entropy / 128).clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: AtlasPalette.rimIce.withValues(alpha: 0.4),
                  color: entropy >= 75
                      ? AtlasPalette.mint
                      : (entropy >= 55
                            ? AtlasPalette.accent
                            : AtlasPalette.amber),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${entropy.toStringAsFixed(0)} bit · ${entropyLabel(entropy)}',
              style: const TextStyle(
                fontSize: 11,
                color: AtlasPalette.slate,
                fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OptionSwitch extends StatelessWidget {
  const _OptionSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(label, style: const TextStyle(fontSize: 13)),
      value: value,
      onChanged: onChanged,
    );
  }
}
