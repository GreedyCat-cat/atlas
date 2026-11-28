import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/vault_controller.dart';
import '../../core/theme/atlas_palette.dart';
import '../../shared/brand/atlas_logo.dart';
import '../../shared/glass/glass_panel.dart';

/// 初始化向导：设置主密码、（可选）伪装密码与生物识别。
class SetupPage extends ConsumerStatefulWidget {
  const SetupPage({super.key});

  @override
  ConsumerState<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends ConsumerState<SetupPage> {
  final TextEditingController _primary = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  final TextEditingController _decoy = TextEditingController();

  bool _enableDecoy = false;
  bool _enableBiometric = true;
  bool _obscure = true;
  String? _localError;

  @override
  void dispose() {
    _primary.dispose();
    _confirm.dispose();
    _decoy.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final VaultUiState state = ref.read(vaultControllerProvider);
    final String primary = _primary.text;
    final String confirm = _confirm.text;
    final String decoy = _decoy.text;

    if (primary.length < 8) {
      setState(() => _localError = '主密码至少 8 位字符');
      return;
    }
    if (primary != confirm) {
      setState(() => _localError = '两次输入的主密码不一致');
      return;
    }
    if (_enableDecoy) {
      if (decoy.length < 8) {
        setState(() => _localError = '伪装密码至少 8 位字符');
        return;
      }
      if (decoy == primary) {
        setState(() => _localError = '伪装密码必须与主密码不同');
        return;
      }
    }

    setState(() => _localError = null);
    await ref
        .read(vaultControllerProvider.notifier)
        .createVault(
          primaryPassword: primary,
          decoyPassword: _enableDecoy ? decoy : null,
          bindBiometric: _enableBiometric && state.biometricAvailable,
        );
    _primary.clear();
    _confirm.clear();
    _decoy.clear();
  }

  @override
  Widget build(BuildContext context) {
    final VaultUiState state = ref.watch(vaultControllerProvider);
    final String? error = _localError ?? state.error;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Center(child: AtlasLogo(size: 104, showWordmark: true)),
                  const SizedBox(height: 28),
                  GlassPanel(
                    padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          '创建你的金库',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '主密码绝不落盘，仅在本机内存中派生密钥。忘记密码将无法恢复数据。',
                          style: TextStyle(
                            color: AtlasPalette.slate,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 22),
                        TextField(
                          controller: _primary,
                          obscureText: _obscure,
                          autofillHints: const <String>[
                            AutofillHints.newPassword,
                          ],
                          decoration: InputDecoration(
                            labelText: '主密码',
                            hintText: '至少 8 位，建议混合大小写与符号',
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _confirm,
                          obscureText: _obscure,
                          decoration: const InputDecoration(labelText: '确认主密码'),
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile.adaptive(
                          value: _enableDecoy,
                          onChanged: (bool value) =>
                              setState(() => _enableDecoy = value),
                          contentPadding: EdgeInsets.zero,
                          title: const Text('设置伪装金库'),
                          subtitle: const Text(
                            '用另一套口令进入一套独立的平行金库，界面完全一致',
                            style: TextStyle(
                              fontSize: 12,
                              color: AtlasPalette.slate,
                            ),
                          ),
                        ),
                        if (_enableDecoy) ...<Widget>[
                          const SizedBox(height: 6),
                          TextField(
                            controller: _decoy,
                            obscureText: _obscure,
                            decoration: const InputDecoration(
                              labelText: '伪装密码',
                              hintText: '必须与主密码不同',
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        SwitchListTile.adaptive(
                          value: state.biometricAvailable && _enableBiometric,
                          onChanged: state.biometricAvailable
                              ? (bool value) =>
                                    setState(() => _enableBiometric = value)
                              : null,
                          contentPadding: EdgeInsets.zero,
                          title: const Text('启用生物识别解锁'),
                          subtitle: Text(
                            state.biometricAvailable
                                ? '通过 Android Keystore 绑定，每次解锁都需指纹验证'
                                : '本机未检测到 Class 3 生物识别硬件',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AtlasPalette.slate,
                            ),
                          ),
                        ),
                        if (error != null) ...<Widget>[
                          const SizedBox(height: 12),
                          Text(
                            error,
                            style: const TextStyle(
                              color: AtlasPalette.danger,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: state.busy ? null : _submit,
                          child: state.busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('创建并进入金库'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '纯本地离线 · 无账号 · 无云端',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AtlasPalette.slate,
                      fontSize: 12,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
