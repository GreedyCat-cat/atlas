import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/installed_apps_bridge.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../shared/brand/brand_color_pack.dart';
import '../../../shared/brand/dominant_color.dart';
import '../../../shared/glass/atlas_canvas.dart';
import '../application/wallet_providers.dart';

/// 应用选择结果：名称、包名、环境色。
final class AppPickerResult {
  const AppPickerResult({
    required this.label,
    required this.tint,
    this.packageName,
  });

  final String label;
  final String? packageName;
  final Color tint;
}

/// 以整页路由打开本机应用选择器（比模态 sheet 在 Impeller 下更稳定）。
Future<AppPickerResult?> showAppPicker(BuildContext context) {
  return Navigator.of(context).push<AppPickerResult>(
    MaterialPageRoute<AppPickerResult>(
      builder: (BuildContext context) => const AppPickerPage(),
    ),
  );
}

class AppPickerPage extends ConsumerStatefulWidget {
  const AppPickerPage({super.key});

  @override
  ConsumerState<AppPickerPage> createState() => _AppPickerPageState();
}

class _AppPickerPageState extends ConsumerState<AppPickerPage> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _selectApp(InstalledAppInfo app) async {
    // 优先使用品牌色表，避免在部分 GPU/模拟器上解码图标纹理带来的渲染风险。
    Color? tint = brandColorFor(app.label);
    if (tint == null) {
      final Uint8List? icon = await ref.read(
        appIconProvider(app.packageName).future,
      );
      if (icon != null) {
        tint = await dominantColorFromPng(icon);
      }
    }
    if (!mounted) return;
    Navigator.of(context).pop(
      AppPickerResult(
        label: app.label,
        packageName: app.packageName,
        tint: tint ?? AtlasPalette.accent,
      ),
    );
  }

  void _manual() {
    Navigator.of(context)
        .pop(const AppPickerResult(label: '', tint: AtlasPalette.accent));
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<InstalledAppInfo>> apps = ref.watch(
      installedAppsProvider,
    );
    final String query = _query.text.trim().toLowerCase();

    return Scaffold(
      body: AtlasCanvas(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Text(
                      '选择应用',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _manual,
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('手动输入'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: TextField(
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: '搜索本机应用',
                    prefixIcon: Icon(Icons.search, size: 20),
                    isDense: true,
                  ),
                ),
              ),
              Expanded(
                child: apps.when(
                  loading: () => const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  error: (Object error, StackTrace stack) => const Center(
                    child: Text(
                      '无法读取本机应用列表',
                      style: TextStyle(color: AtlasPalette.slate),
                    ),
                  ),
                  data: (List<InstalledAppInfo> list) {
                    final List<InstalledAppInfo> filtered = query.isEmpty
                        ? list
                        : list
                              .where(
                                (InstalledAppInfo app) =>
                                    app.label.toLowerCase().contains(query) ||
                                    app.packageName.toLowerCase().contains(
                                      query,
                                    ),
                              )
                              .toList(growable: false);
                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            query.isEmpty
                                ? '本机没有可枚举的应用，请使用手动输入'
                                : '没有匹配的应用，可改用手动输入',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AtlasPalette.slate),
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: filtered.length,
                      itemBuilder: (BuildContext context, int index) {
                        final InstalledAppInfo app = filtered[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: _PickerIcon(packageName: app.packageName),
                          title: Text(
                            app.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            app.packageName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AtlasPalette.slate,
                            ),
                          ),
                          onTap: () => _selectApp(app),
                        );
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
}

class _PickerIcon extends ConsumerWidget {
  const _PickerIcon({required this.packageName});

  final String packageName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Uint8List? bytes = ref.watch(appIconProvider(packageName)).value;
    if (bytes == null) {
      return const SizedBox(
        width: 36,
        height: 36,
        child: Center(
          child: Icon(Icons.apps, size: 18, color: AtlasPalette.slate),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.memory(bytes, width: 36, height: 36, fit: BoxFit.cover),
    );
  }
}
