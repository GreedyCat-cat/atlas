import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/vault_controller.dart';
import '../../core/theme/atlas_palette.dart';
import '../../shared/brand/atlas_logo.dart';
import '../../shared/glass/glass_panel.dart';

/// 卡包主页骨架。
///
/// Phase 1 只提供「已解锁」的安全落脚点与锁定入口；
/// Phase 3 会在这里接入堆叠/轮播双态与 1.586:1 银行卡。
class WalletShell extends ConsumerWidget {
  const WalletShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  const AtlasLogo(size: 32),
                  const SizedBox(width: 10),
                  Text(
                    '卡包',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: '立即锁定',
                    onPressed: () =>
                        ref.read(vaultControllerProvider.notifier).lock(),
                    icon: const Icon(Icons.lock_outline),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Center(
                  child: GlassPanel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 34,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AtlasPalette.accent.withValues(alpha: 0.10),
                          ),
                          child: const Icon(
                            Icons.credit_card_outlined,
                            color: AtlasPalette.accent,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          '金库已就绪',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '数据库已通过 SQLCipher 加密并锁定在当前会话中。\n银行卡与账号将在后续阶段接入这里。',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AtlasPalette.slate,
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
