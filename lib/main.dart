import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/atlas_app.dart';
import 'core/platform/security_bridge.dart';
import 'shared/glass/atlas_noise_texture.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AtlasNoiseTexture.ensureLoaded();

  // 仅用于 QA 截图验收：必须显式传入
  // --dart-define=ATLAS_ALLOW_SCREENSHOTS=true 且处于 debug 构建。
  // release 构建中 kDebugMode 为 false，该分支不可达。
  if (kDebugMode && const bool.fromEnvironment('ATLAS_ALLOW_SCREENSHOTS')) {
    await SecurityBridge().setFlagSecure(false);
  }

  runApp(const ProviderScope(child: AtlasApp()));
}
