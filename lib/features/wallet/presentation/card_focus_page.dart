import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/vault_database.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../shared/brand/app_logo.dart';
import '../../../shared/glass/atlas_canvas.dart';
import '../../../shared/glass/liquid_glass_card.dart';
import '../application/wallet_providers.dart';
import '../data/wallet_repository.dart';
import '../domain/wallet_models.dart';
import 'bank_card.dart';
import 'edit_account_page.dart';

/// 聚焦卡片页：左右切换小号、轻点翻转、长按扇形展开。
class CardFocusPage extends ConsumerStatefulWidget {
  const CardFocusPage({
    required this.groupId,
    super.key,
    this.initialIndex = 0,
  });

  final String groupId;
  final int initialIndex;

  @override
  ConsumerState<CardFocusPage> createState() => _CardFocusPageState();
}

class _CardFocusPageState extends ConsumerState<CardFocusPage> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
    viewportFraction: 0.9,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<WalletGroup>> async = ref.watch(walletGroupsProvider);
    final WalletGroup? group = async.value
        ?.where((WalletGroup item) => item.group.id == widget.groupId)
        .firstOrNull;

    return Scaffold(
      body: AtlasCanvas(
        child: SafeArea(
          child: group == null
              ? _MissingCard(onBack: () => Navigator.of(context).pop())
              : Column(
                  children: <Widget>[
                    _Header(
                      group: group,
                      onBack: () => Navigator.of(context).pop(),
                      onAdd: () => _openEditor(group),
                      onEdit: () => _openEditor(
                        group,
                        account: group.accounts.isEmpty
                            ? null
                            : group.accounts[_index.clamp(
                                0,
                                group.accounts.length - 1,
                              )],
                      ),
                      onDelete: () => _confirmDelete(group),
                    ),
                    Expanded(
                      child: group.accounts.isEmpty
                          ? _EmptyAccounts(onAdd: () => _openEditor(group))
                          : PageView.builder(
                              controller: _controller,
                              itemCount: group.accounts.length,
                              onPageChanged: (int index) =>
                                  setState(() => _index = index),
                              itemBuilder: (BuildContext context, int index) {
                                final AccountEntryRow account =
                                    group.accounts[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 24,
                                  ),
                                  child: Center(
                                    child: GestureDetector(
                                      onLongPress: () => _showFanOut(group),
                                      child: FlipBankCard(
                                        group: group,
                                        account: account,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 0, 24, 20),
                      child: Text(
                        '左右滑动切换小号 · 长按扇形展开 · 轻点翻转',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: AtlasPalette.slate,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _openEditor(
    WalletGroup group, {
    AccountEntryRow? account,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) =>
            EditAccountPage(group: group, account: account),
      ),
    );
  }

  Future<void> _confirmDelete(WalletGroup group) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('删除这张卡？'),
        content: Text('「${group.group.appName}」下的全部小号与绑定关系都会一并删除。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              '删除',
              style: TextStyle(color: AtlasPalette.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final WalletRepository? repository = ref.read(walletRepositoryProvider);
    await repository?.deleteGroup(group.group.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _showFanOut(WalletGroup group) async {
    if (group.accounts.length < 2) return;
    final int? selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        final double middle = (group.accounts.length - 1) / 2;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: LiquidGlassCard(
              radius: 28,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${group.group.appName} · ${group.accounts.length} 个账号',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 130,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        for (var i = 0; i < group.accounts.length; i++)
                          Transform.translate(
                            offset: Offset(
                              (i - middle) * 74,
                              (i - middle).abs() * 6,
                            ),
                            child: Transform.rotate(
                              angle: (i - middle) * 0.10,
                              child: _FanCard(
                                group: group,
                                account: group.accounts[i],
                                active: i == _index,
                                onTap: () => Navigator.of(context).pop(i),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (selected != null && _controller.hasClients) {
      await _controller.animateToPage(
        selected,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.group,
    required this.onBack,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final WalletGroup group;
  final VoidCallback onBack;
  final VoidCallback onAdd;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 0),
      child: Row(
        children: <Widget>[
          IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
          AppLogo(
            appName: group.group.appName,
            packageName: group.group.packageName,
            tint: group.tint,
            size: 28,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              group.group.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(
            tooltip: '新增小号',
            onPressed: onAdd,
            icon: const Icon(Icons.add_circle_outline),
          ),
          PopupMenuButton<String>(
            onSelected: (String value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (BuildContext context) =>
                const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(value: 'edit', child: Text('编辑当前小号')),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text(
                      '删除这张卡',
                      style: TextStyle(color: AtlasPalette.danger),
                    ),
                  ),
                ],
          ),
        ],
      ),
    );
  }
}

class _FanCard extends StatelessWidget {
  const _FanCard({
    required this.group,
    required this.account,
    required this.active,
    required this.onTap,
  });

  final WalletGroup group;
  final AccountEntryRow account;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 138,
        height: 96,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white.withValues(alpha: active ? 0.94 : 0.78),
          border: Border.all(
            color: active
                ? group.tint.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.9),
            width: active ? 1.4 : 1,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: group.tint.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              account.accountAlias,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              account.usernameOrAccount ?? '未填写账号',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: AtlasPalette.slate),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissingCard extends StatelessWidget {
  const _MissingCard({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.credit_card_off_outlined,
            size: 36,
            color: AtlasPalette.slate,
          ),
          const SizedBox(height: 12),
          const Text('这张卡已被删除', style: TextStyle(color: AtlasPalette.slate)),
          const SizedBox(height: 8),
          TextButton(onPressed: onBack, child: const Text('返回卡包')),
        ],
      ),
    );
  }
}

class _EmptyAccounts extends StatelessWidget {
  const _EmptyAccounts({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onAdd,
        icon: const Icon(Icons.add),
        label: const Text('添加第一个小号'),
      ),
    );
  }
}
