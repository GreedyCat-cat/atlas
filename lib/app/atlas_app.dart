import 'package:material_ui/material_ui.dart';

import '../core/theme/atlas_theme.dart';
import '../shared/glass/atlas_canvas.dart';
import 'atlas_navigator.dart';
import 'vault_gate.dart';

class AtlasApp extends StatelessWidget {
  const AtlasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atlas',
      debugShowCheckedModeBanner: false,
      navigatorKey: atlasNavigatorKey,
      theme: AtlasTheme.light(),
      home: const AtlasCanvas(child: VaultGate()),
    );
  }
}
