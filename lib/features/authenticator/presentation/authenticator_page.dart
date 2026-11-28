import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/vault_database.dart';
import '../../../core/security/totp.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../wallet/application/wallet_providers.dart';
import '../application/authenticator_providers.dart';

/// 离线 2FA 列表：3+3 分组验证码 + 环形倒计时。
class AuthenticatorPanel extends ConsumerWidget {
  const AuthenticatorPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<AccountWithGroup> accounts = ref.watch(totpAccountsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: <Widget>[
        if (accounts.isEmpty)
          _EmptyTotp(onAdd: () => _addSecret(context, ref))
        else ...<Widget>[
          for (final AccountWithGroup item in accounts)
            _TotpCard(
              item: item,
              onEdit: () => _editSecret(context, ref, item),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _addSecret(context, ref),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('为其他账号添加 2FA'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
          ),
        ],
      ],
    );
  }

  Future<void> _addSecret(BuildContext context, WidgetRef ref) async {
    final List<AccountWithGroup> candidates = ref
        .read(allAccountsProvider)
        .where(
          (AccountWithGroup item) => (item.account.totpSecret ?? '').isEmpty,
        )
        .toList(growable: false);
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('所有账号都已配置 2FA')));
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AtlasPalette.canvas,
      builder: (BuildContext context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Text(
                  '为哪个账号添加 2FA？',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: candidates.length,
                  itemBuilder: (BuildContext context, int index) {
                    final AccountWithGroup item = candidates[index];
                    return ListTile(
                      title: Text(
                        '${item.group.group.appName} · ${item.account.accountAlias}',
                      ),
                      onTap: () async {
                        Navigator.of(context).pop();
                        await _promptSecret(context, ref, item.account, null);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editSecret(
    BuildContext context,
    WidgetRef ref,
    AccountWithGroup item,
  ) {
    return _promptSecret(context, ref, item.account, item.account.totpSecret);
  }

  Future<void> _promptSecret(
    BuildContext context,
    WidgetRef ref,
    AccountEntryRow account,
    String? existing,
  ) async {
    final TextEditingController controller = TextEditingController(
      text: existing ?? '',
    );
    String? error;
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => AlertDialog(
          title: Text(existing == null ? '添加 2FA 密钥' : '修改 2FA 密钥'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: controller,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Base32 密钥或 otpauth:// 链接',
                  hintText: 'JBSWY3DPEHPK3PXP',
                ),
              ),
              if (error != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  error!,
                  style: const TextStyle(
                    color: AtlasPalette.danger,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
          actions: <Widget>[
            if (existing != null)
              TextButton(
                onPressed: () async {
                  await ref
                      .read(walletRepositoryProvider)
                      ?.updateTotpSecret(accountId: account.id, secret: null);
                  if (context.mounted) Navigator.of(context).pop();
                },
                child: const Text(
                  '移除',
                  style: TextStyle(color: AtlasPalette.danger),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () async {
                final String raw = controller.text.trim();
                final String secret = raw.startsWith('otpauth://')
                    ? (TotpConfig.parseUri(raw)?.secretBase32 ?? '')
                    : normalizeBase32(raw);
                if (!isValidBase32(secret)) {
                  setState(() => error = '不是合法的 Base32 密钥');
                  return;
                }
                await ref
                    .read(walletRepositoryProvider)
                    ?.updateTotpSecret(accountId: account.id, secret: secret);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }
}

class _TotpCard extends ConsumerWidget {
  const _TotpCard({required this.item, required this.onEdit});

  final AccountWithGroup item;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TotpState? state = ref.watch(totpStateProvider(item.account.id));
    if (state == null) return const SizedBox.shrink();
    final bool urgent = state.isExpiringSoon;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withValues(alpha: 0.86),
        border: Border.all(color: Colors.white),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      item.group.group.appName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      item.account.accountAlias,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AtlasPalette.slate,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  formatOtpGroups(state.code),
                  style: AtlasTypography.otpCode(Theme.of(context).textTheme)
                      .copyWith(
                        color: urgent ? AtlasPalette.amber : AtlasPalette.ink,
                      ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                CircularProgressIndicator(
                  value: state.progress,
                  strokeWidth: 2.4,
                  color: urgent ? AtlasPalette.amber : AtlasPalette.mint,
                  backgroundColor: AtlasPalette.rimIce.withValues(alpha: 0.4),
                ),
                Text(
                  '${state.remainingSeconds}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AtlasPalette.slate,
                    fontFeatures: AtlasTypography.tabularFigures,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '复制验证码',
            onPressed: () {
              ref.read(clipboardGuardProvider)?.copy(state.code);
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
          ),
          IconButton(
            tooltip: '编辑密钥',
            onPressed: onEdit,
            icon: const Icon(Icons.more_vert, size: 18),
          ),
        ],
      ),
    );
  }
}

class _EmptyTotp extends StatelessWidget {
  const _EmptyTotp({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.shield_outlined,
            size: 34,
            color: AtlasPalette.slate,
          ),
          const SizedBox(height: 12),
          const Text(
            '还没有配置 2FA',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            '添加 Base32 密钥或 otpauth:// 链接，离线生成动态验证码',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AtlasPalette.slate),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('添加 2FA'),
          ),
        ],
      ),
    );
  }
}
