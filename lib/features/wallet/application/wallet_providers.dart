import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/vault_controller.dart';
import '../../../core/database/vault_database.dart';
import '../../../core/platform/installed_apps_bridge.dart';
import '../../../core/security/clipboard_guard.dart';
import '../data/wallet_repository.dart';
import '../domain/wallet_models.dart';

/// 当前解锁金库的数据库；锁定后立即变为 null。
final Provider<VaultDatabase?> vaultDatabaseProvider = Provider<VaultDatabase?>(
  (Ref ref) {
    final bool unlocked = ref.watch(
      vaultControllerProvider.select(
        (VaultUiState state) => state.phase == VaultPhase.unlocked,
      ),
    );
    if (!unlocked) return null;
    return ref.read(vaultControllerProvider.notifier).database;
  },
);

final Provider<WalletRepository?> walletRepositoryProvider =
    Provider<WalletRepository?>((Ref ref) {
      final VaultDatabase? database = ref.watch(vaultDatabaseProvider);
      return database == null ? null : WalletRepository(database);
    });

final StreamProvider<List<WalletGroup>> walletGroupsProvider =
    StreamProvider<List<WalletGroup>>((Ref ref) {
      final WalletRepository? repository = ref.watch(walletRepositoryProvider);
      if (repository == null) {
        return Stream<List<WalletGroup>>.value(const <WalletGroup>[]);
      }
      return repository.watchGroups();
    });

final NotifierProvider<WalletQueryController, String> walletQueryProvider =
    NotifierProvider<WalletQueryController, String>(WalletQueryController.new);

final class WalletQueryController extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;

  void clear() => state = '';
}

/// 按应用名 / 别名 / 账号模糊过滤后的卡包。
final Provider<AsyncValue<List<WalletGroup>>>
filteredWalletProvider = Provider<AsyncValue<List<WalletGroup>>>((Ref ref) {
  final AsyncValue<List<WalletGroup>> async = ref.watch(walletGroupsProvider);
  final String query = ref.watch(walletQueryProvider).trim().toLowerCase();
  return async.whenData((List<WalletGroup> groups) {
    if (query.isEmpty) return groups;
    return groups
        .where((WalletGroup group) {
          if (group.group.appName.toLowerCase().contains(query)) return true;
          return group.accounts.any((account) {
            final String haystack =
                '${account.accountAlias} ${account.usernameOrAccount ?? ''}'
                    .toLowerCase();
            return haystack.contains(query);
          });
        })
        .toList(growable: false);
  });
});

/// 复用金库会话的剪贴板守卫（复制后 30 秒自动清空）。
final Provider<ClipboardGuard?> clipboardGuardProvider =
    Provider<ClipboardGuard?>((Ref ref) {
      ref.watch(
        vaultControllerProvider.select(
          (VaultUiState state) => state.phase == VaultPhase.unlocked,
        ),
      );
      return ref.read(vaultControllerProvider.notifier).clipboardGuard;
    });

final FutureProvider<List<InstalledAppInfo>> installedAppsProvider =
    FutureProvider<List<InstalledAppInfo>>((Ref ref) {
      return InstalledAppsBridge().listInstalledApps();
    });

/// 本机应用高清图标（原生缓存 + 进程内 FutureProvider 缓存）。
final appIconProvider = FutureProvider.family<Uint8List?, String>((
  Ref ref,
  String packageName,
) {
  return InstalledAppsBridge().loadIcon(packageName);
});
