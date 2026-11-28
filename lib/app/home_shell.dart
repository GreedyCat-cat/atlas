import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/atlas_palette.dart';
import '../features/authenticator/presentation/tools_page.dart';
import '../features/constellation/presentation/constellation_page.dart';
import '../features/elevation/presentation/elevation_page.dart';
import '../features/wallet/presentation/app_picker_sheet.dart';
import '../features/wallet/presentation/edit_account_page.dart';
import '../features/wallet/presentation/wallet_page.dart';
import '../shared/glass/glass_island.dart';

/// 已解锁后的主壳：卡包 / 星图 / 工具 / 晴雨表 + 底部玻璃岛。
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  Future<void> _addCard() async {
    final AppPickerResult? selection = await showAppPicker(context);
    if (selection == null || !mounted) return;
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) =>
            EditAccountPage(selection: selection),
      ),
    );
    if (saved == true && mounted) {
      setState(() => _index = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          IndexedStack(
            index: _index,
            children: const <Widget>[
              WalletPage(),
              ConstellationPage(),
              ToolsPage(),
              ElevationPage(),
            ],
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: AtlasPalette.thumbIslandInset,
            child: GlassIsland(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _NavItem(
                      icon: Icons.credit_card,
                      label: '卡包',
                      selected: _index == 0,
                      onTap: () => setState(() => _index = 0),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.hub_outlined,
                      label: '星图',
                      selected: _index == 1,
                      onTap: () => setState(() => _index = 1),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.build_outlined,
                      label: '工具',
                      selected: _index == 2,
                      onTap: () => setState(() => _index = 2),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.wb_sunny_outlined,
                      label: '晴雨表',
                      selected: _index == 3,
                      onTap: () => setState(() => _index = 3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FilledButton.icon(
                    onPressed: _addCard,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('新建'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AtlasPalette.accent : AtlasPalette.slate;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
