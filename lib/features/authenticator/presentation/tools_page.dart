import 'package:material_ui/material_ui.dart';

import '../../../core/theme/atlas_palette.dart';
import '../../../shared/glass/atlas_canvas.dart';
import '../../authenticator/presentation/authenticator_page.dart';
import '../../authenticator/presentation/password_generator_page.dart';

/// 安全工具：强密码生成器 + 离线 2FA。
class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: AtlasCanvas(
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Text(
                    '安全工具',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TabBar(
                  indicatorColor: AtlasPalette.accent,
                  labelColor: AtlasPalette.ink,
                  unselectedLabelColor: AtlasPalette.slate,
                  tabs: const <Widget>[
                    Tab(text: '密码生成器'),
                    Tab(text: '离线 2FA'),
                  ],
                ),
                const Expanded(
                  child: TabBarView(
                    children: <Widget>[
                      PasswordGeneratorPanel(),
                      AuthenticatorPanel(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
