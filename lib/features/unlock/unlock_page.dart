import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/vault_controller.dart';
import '../../core/theme/atlas_palette.dart';
import '../../shared/brand/atlas_logo.dart';
import '../../shared/glass/glass_panel.dart';

/// 解锁页：A 字玻璃呼吸动效 + 主密码 +（可选）生物识别。
class UnlockPage extends ConsumerStatefulWidget {
  const UnlockPage({super.key});

  @override
  ConsumerState<UnlockPage> createState() => _UnlockPageState();
}

class _UnlockPageState extends ConsumerState<UnlockPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _password = TextEditingController();
  late final AnimationController _breathing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  bool _obscure = true;

  @override
  void dispose() {
    _password.dispose();
    _breathing.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _breathing.stop();
    } else if (!_breathing.isAnimating) {
      _breathing.repeat(reverse: true);
    }
  }

  Future<void> _unlock() async {
    if (_password.text.isEmpty) return;
    final String value = _password.text;
    _password.clear();
    await ref.read(vaultControllerProvider.notifier).unlockWithPassword(value);
  }

  @override
  Widget build(BuildContext context) {
    final VaultUiState state = ref.watch(vaultControllerProvider);
    final Animation<double> scale = Tween<double>(
      begin: 0.94,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _breathing, curve: Curves.easeInOut));

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ScaleTransition(
                    scale: scale,
                    child: const AtlasLogo(size: 112),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'ATLAS',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      letterSpacing: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '数字身份金库',
                    style: TextStyle(
                      color: AtlasPalette.slate,
                      fontSize: 13,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 32),
                  GlassPanel(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                    focused: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        TextField(
                          controller: _password,
                          obscureText: _obscure,
                          autofocus: false,
                          textInputAction: TextInputAction.go,
                          onSubmitted: (_) => _unlock(),
                          decoration: InputDecoration(
                            labelText: '主密码',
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
                        if (state.error != null) ...<Widget>[
                          const SizedBox(height: 12),
                          Text(
                            state.error!,
                            style: const TextStyle(
                              color: AtlasPalette.danger,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: state.busy ? null : _unlock,
                          child: state.busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('解锁金库'),
                        ),
                        if (state.biometricAvailable &&
                            state.biometricBound) ...<Widget>[
                          const SizedBox(height: 10),
                          TextButton.icon(
                            onPressed: state.busy
                                ? null
                                : () => ref
                                      .read(vaultControllerProvider.notifier)
                                      .unlockWithBiometric(),
                            icon: const Icon(Icons.fingerprint, size: 22),
                            label: const Text('使用生物识别解锁'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (state.biometricWarning != null) ...<Widget>[
                    const SizedBox(height: 14),
                    Text(
                      state.biometricWarning!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AtlasPalette.amber,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
