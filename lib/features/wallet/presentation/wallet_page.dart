import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/vault_controller.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../shared/brand/atlas_logo.dart';
import '../../../shared/glass/atlas_canvas.dart';
import '../../../shared/glass/glass_island.dart';
import '../../../shared/glass/glass_panel.dart';
import '../application/wallet_providers.dart';
import '../domain/wallet_models.dart';
import 'app_picker_sheet.dart';
import 'bank_card.dart';
import 'card_focus_page.dart';
import 'edit_account_page.dart';

/// 卡包主页：钱包堆叠态 + 底部玻璃岛。
class WalletPage extends ConsumerStatefulWidget {
  const WalletPage({super.key});

  @override
  ConsumerState<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends ConsumerState<WalletPage> {
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _searchOpen = false;

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() => _searchOpen = !_searchOpen);
    if (_searchOpen) {
      _searchFocus.requestFocus();
    } else {
      _search.clear();
      ref.read(walletQueryProvider.notifier).clear();
    }
  }

  Future<void> _addCard() async {
    final AppPickerResult? selection = await showAppPicker(context);
    if (selection == null || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) =>
            EditAccountPage(selection: selection),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<WalletGroup>> async = ref.watch(
      filteredWalletProvider,
    );
    final List<WalletGroup> groups = async.value ?? const <WalletGroup>[];
    final int accountCount = groups.fold<int>(
      0,
      (int sum, WalletGroup group) => sum + group.accountCount,
    );

    return Scaffold(
      body: AtlasCanvas(
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 12, 4),
                    child: Row(
                      children: <Widget>[
                        const AtlasLogo(size: 30),
                        const SizedBox(width: 10),
                        Text(
                          '卡包',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: _searchOpen ? '关闭搜索' : '搜索',
                          onPressed: _toggleSearch,
                          icon: Icon(_searchOpen ? Icons.close : Icons.search),
                        ),
                        IconButton(
                          tooltip: '立即锁定',
                          onPressed: () =>
                              ref.read(vaultControllerProvider.notifier).lock(),
                          icon: const Icon(Icons.lock_outline),
                        ),
                      ],
                    ),
                  ),
                  if (_searchOpen)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      child: TextField(
                        controller: _search,
                        focusNode: _searchFocus,
                        textInputAction: TextInputAction.search,
                        onChanged: (String value) => ref
                            .read(walletQueryProvider.notifier)
                            .update(value),
                        decoration: const InputDecoration(
                          hintText: '搜索应用、小号备注或账号',
                          isDense: true,
                          prefixIcon: Icon(Icons.search, size: 20),
                        ),
                      ),
                    ),
                  Expanded(
                    child: async.when(
                      loading: () => const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      error: (Object error, StackTrace stack) => Center(
                        child: Text(
                          '读取卡包失败',
                          style: TextStyle(color: AtlasPalette.danger),
                        ),
                      ),
                      data: (List<WalletGroup> data) => data.isEmpty
                          ? _EmptyWallet(
                              searching: _search.text.trim().isNotEmpty,
                              onAdd: _addCard,
                            )
                          : _WalletStack(groups: data),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: AtlasPalette.thumbIslandInset,
                child: GlassIsland(
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        tooltip: '搜索',
                        onPressed: _toggleSearch,
                        icon: const Icon(Icons.search, size: 20),
                      ),
                      Expanded(
                        child: Text(
                          '$accountCount 个小号 · ${groups.length} 张卡',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AtlasPalette.slate,
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: _addCard,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('新建'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletStack extends StatelessWidget {
  const _WalletStack({required this.groups});

  final List<WalletGroup> groups;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth - 40;
        final double cardHeight = width / AtlasPalette.cardAspectRatio;
        final double peek = cardHeight * 0.28;

        return ListView.builder(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 6,
            bottom: cardHeight * 0.8 + 100,
          ),
          itemExtent: peek,
          itemCount: groups.length,
          itemBuilder: (BuildContext context, int index) {
            final WalletGroup group = groups[index];
            return OverflowBox(
              alignment: Alignment.topCenter,
              minHeight: cardHeight,
              maxHeight: cardHeight,
              child: SizedBox(
                width: width,
                height: cardHeight,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          CardFocusPage(groupId: group.group.id),
                    ),
                  ),
                  child: BankCardFront(group: group),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _EmptyWallet extends StatelessWidget {
  const _EmptyWallet({required this.searching, required this.onAdd});

  final bool searching;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AtlasPalette.accent.withValues(alpha: 0.10),
                ),
                child: Icon(
                  searching ? Icons.search_off : Icons.credit_card_outlined,
                  color: AtlasPalette.accent,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                searching ? '没有匹配的卡片' : '卡包还是空的',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                searching ? '换个关键词，或新建一张卡' : '从本机应用里挑一个，开始建立你的数字身份金库',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AtlasPalette.slate,
                  height: 1.5,
                ),
              ),
              if (!searching) ...<Widget>[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('添加第一张卡'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
