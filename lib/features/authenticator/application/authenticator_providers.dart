import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/vault_database.dart';
import '../../../core/security/totp.dart';
import '../../wallet/application/wallet_providers.dart';
import '../../wallet/domain/wallet_models.dart';

typedef AccountWithGroup = ({WalletGroup group, AccountEntryRow account});

/// 每秒触发的时钟，驱动 TOTP 刷新。
final StreamProvider<int> totpTickProvider = StreamProvider<int>((Ref ref) {
  return Stream<int>.periodic(
    const Duration(seconds: 1),
    (_) => DateTime.now().millisecondsSinceEpoch,
  );
});

final Provider<List<AccountWithGroup>> allAccountsProvider =
    Provider<List<AccountWithGroup>>((Ref ref) {
      final AsyncValue<List<WalletGroup>> async = ref.watch(
        walletGroupsProvider,
      );
      final List<WalletGroup> groups = async.value ?? const <WalletGroup>[];
      return <AccountWithGroup>[
        for (final WalletGroup group in groups)
          for (final AccountEntryRow account in group.accounts)
            (group: group, account: account),
      ];
    });

final Provider<List<AccountWithGroup>> totpAccountsProvider =
    Provider<List<AccountWithGroup>>((Ref ref) {
      return ref
          .watch(allAccountsProvider)
          .where(
            (AccountWithGroup item) =>
                (item.account.totpSecret ?? '').isNotEmpty,
          )
          .toList(growable: false);
    });

final totpStateProvider = Provider.family<TotpState?, String>((
  Ref ref,
  String accountId,
) {
  ref.watch(totpTickProvider);
  final AccountEntryRow? account = ref
      .watch(allAccountsProvider)
      .map((AccountWithGroup item) => item.account)
      .where((AccountEntryRow item) => item.id == accountId)
      .firstOrNull;
  final String secret = account?.totpSecret ?? '';
  if (secret.isEmpty) return null;

  try {
    final DateTime now = DateTime.now();
    final String code = generateTotp(
      secretBase32: secret,
      digits: account!.totpDigits,
      period: account.totpPeriod,
      at: now,
    );
    final progress = totpProgress(period: account.totpPeriod, at: now);
    return TotpState(
      code: code,
      remainingSeconds: progress.remainingSeconds,
      progress: progress.progress,
      period: account.totpPeriod,
    );
  } catch (_) {
    return null;
  }
});

final class TotpState {
  const TotpState({
    required this.code,
    required this.remainingSeconds,
    required this.progress,
    required this.period,
  });

  final String code;
  final int remainingSeconds;
  final double progress;
  final int period;

  bool get isExpiringSoon => remainingSeconds <= 5;
}
