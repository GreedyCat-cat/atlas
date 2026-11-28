import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/unlock/setup_page.dart';
import '../features/unlock/unlock_page.dart';
import '../shared/brand/atlas_logo.dart';
import '../shared/glass/privacy_curtain.dart';
import 'atlas_navigator.dart';
import 'home_shell.dart';
import 'vault_controller.dart';

/// 根路由：按金库状态在「初始化 / 解锁 / 卡包」之间切换，并在切后台时覆盖隐私遮罩。
class VaultGate extends ConsumerStatefulWidget {
  const VaultGate({super.key});

  @override
  ConsumerState<VaultGate> createState() => _VaultGateState();
}

class _VaultGateState extends ConsumerState<VaultGate>
    with WidgetsBindingObserver {
  bool _obscured = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _obscured =
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final bool shouldObscure = state != AppLifecycleState.resumed;
    if (shouldObscure != _obscured) {
      setState(() => _obscured = shouldObscure);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 锁定（含自动锁、恢复备份前的主动锁）时把压在上层的子页面全部弹回根路由，
    // 否则卡包详情、安全中心等页面会继续盖在解锁页之上。
    ref.listen<VaultUiState>(vaultControllerProvider, (
      VaultUiState? previous,
      VaultUiState next,
    ) {
      if (next.phase == VaultPhase.unlocked) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        popToRootRoute();
      });
    });

    final VaultUiState state = ref.watch(vaultControllerProvider);
    return Stack(
      children: <Widget>[
        Positioned.fill(child: _pageFor(state)),
        if (_obscured) const Positioned.fill(child: PrivacyCurtain()),
      ],
    );
  }

  Widget _pageFor(VaultUiState state) {
    return switch (state.phase) {
      VaultPhase.booting => const _BootSplash(),
      VaultPhase.needsSetup => const SetupPage(),
      VaultPhase.locked => const UnlockPage(),
      VaultPhase.unlocked => const HomeShell(),
    };
  }
}

class _BootSplash extends StatelessWidget {
  const _BootSplash();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.transparent,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AtlasLogo(size: 96),
            SizedBox(height: 24),
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      ),
    );
  }
}
