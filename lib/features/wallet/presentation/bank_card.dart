import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/vault_controller.dart';
import '../../../core/database/vault_database.dart';
import '../../../core/security/account_mask.dart';
import '../../../core/security/totp.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../shared/brand/app_logo.dart';
import '../../../shared/glass/liquid_glass_card.dart';
import '../../authenticator/application/authenticator_providers.dart';
import '../application/wallet_providers.dart';
import '../domain/wallet_models.dart';

/// 卡片正面（安全展示态）：Logo、应用名、小号胶囊、认证徽章、脱敏账号。
class BankCardFront extends StatelessWidget {
  const BankCardFront({required this.group, super.key, this.accountIndex = 0});

  final WalletGroup group;
  final int accountIndex;

  @override
  Widget build(BuildContext context) {
    final AccountEntryRow? account = group.accounts.isEmpty
        ? null
        : group.accounts[accountIndex.clamp(0, group.accounts.length - 1)];

    return LiquidGlassCard(
      tint: group.tint,
      radius: AtlasPalette.cardRadius,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppLogo(
                appName: group.group.appName,
                packageName: group.group.packageName,
                tint: group.tint,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      group.group.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (account != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        account.accountAlias,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (group.accountCount > 1)
                _AccountCapsule(count: group.accountCount),
            ],
          ),
          const Spacer(),
          Row(
            children: <Widget>[
              if (account != null)
                _AuthBadge(method: AuthMethod.fromDb(account.authMethod)),
              const Spacer(),
              if (account != null)
                Text(
                  maskAccount(account.usernameOrAccount),
                  style: AtlasTypography.maskedAccount(
                    Theme.of(context).textTheme,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 可翻转的完整卡片：点击绕 Y 轴 180° 翻转。
class FlipBankCard extends ConsumerStatefulWidget {
  const FlipBankCard({required this.group, required this.account, super.key});

  final WalletGroup group;
  final AccountEntryRow account;

  @override
  ConsumerState<FlipBankCard> createState() => _FlipBankCardState();
}

class _FlipBankCardState extends ConsumerState<FlipBankCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  bool _showingBack = false;

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_flip.isAnimating) return;
    setState(() => _showingBack = !_showingBack);
    if (_showingBack) {
      _flip.forward();
    } else {
      _flip.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: AtlasPalette.cardAspectRatio,
      child: GestureDetector(
        onTap: _toggle,
        child: AnimatedBuilder(
          animation: _flip,
          builder: (BuildContext context, Widget? _) {
            final double angle = _flip.value * math.pi;
            final bool showBack = angle > math.pi / 2;
            final Matrix4 transform = Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle);
            return Transform(
              alignment: Alignment.center,
              transform: transform,
              child: showBack
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: _BankCardBack(
                        group: widget.group,
                        account: widget.account,
                      ),
                    )
                  : BankCardFront(group: widget.group),
            );
          },
        ),
      ),
    );
  }
}

class _BankCardBack extends StatelessWidget {
  const _BankCardBack({required this.group, required this.account});

  final WalletGroup group;
  final AccountEntryRow account;

  @override
  Widget build(BuildContext context) {
    final AuthMethod method = AuthMethod.fromDb(account.authMethod);
    return LiquidGlassCard(
      tint: group.tint,
      radius: AtlasPalette.cardRadius,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              AppLogo(
                appName: group.group.appName,
                packageName: group.group.packageName,
                tint: group.tint,
                size: 28,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${group.group.appName} · ${account.accountAlias}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const Icon(
                Icons.flip_to_front,
                size: 16,
                color: AtlasPalette.slate,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _FieldRow(label: '账号', value: account.usernameOrAccount ?? '未填写'),
          const SizedBox(height: 8),
          _SecretRow(
            label: '密码',
            value: account.encryptedPassword,
            enabled: method.supportsPassword,
          ),
          if ((account.totpSecret ?? '').isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            _TotpInline(accountId: account.id),
          ],
          if ((account.notes ?? '').isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            _FieldRow(label: '备注', value: account.notes!),
          ],
          const Spacer(),
          Text(
            '更新于 ${_formatDate(account.updatedAt)}',
            style: const TextStyle(fontSize: 11, color: AtlasPalette.slate),
          ),
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 44,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: AtlasPalette.slate),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, color: AtlasPalette.ink),
          ),
        ),
      ],
    );
  }
}

/// 密码行：掩码展示 + 复制 + 30 秒清理倒计时。
class _SecretRow extends ConsumerStatefulWidget {
  const _SecretRow({
    required this.label,
    required this.value,
    required this.enabled,
  });

  final String label;
  final String? value;
  final bool enabled;

  @override
  ConsumerState<_SecretRow> createState() => _SecretRowState();
}

class _SecretRowState extends ConsumerState<_SecretRow> {
  bool _visible = false;
  DateTime? _copiedAt;
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    final String? value = widget.value;
    if (value == null || value.isEmpty) return;
    final guard = ref.read(clipboardGuardProvider);
    if (guard == null) return;
    final bool copied = await guard.copy(value);
    if (!copied || !mounted) return;
    setState(() => _copiedAt = DateTime.now());
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {});
      final int remaining = _remainingSeconds();
      if (remaining <= 0) {
        timer.cancel();
        setState(() => _copiedAt = null);
      }
    });
  }

  int _remainingSeconds() {
    final DateTime? copiedAt = _copiedAt;
    if (copiedAt == null) return 0;
    final int total = ref.read(vaultControllerProvider).clipboardSeconds;
    final int elapsed = DateTime.now().difference(copiedAt).inMilliseconds;
    return math.max(0, total - elapsed ~/ 1000).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final String? value = widget.value;
    final bool hasValue = widget.enabled && value != null && value.isNotEmpty;
    final int remaining = _remainingSeconds();

    return Row(
      children: <Widget>[
        SizedBox(
          width: 44,
          child: Text(
            widget.label,
            style: const TextStyle(fontSize: 12, color: AtlasPalette.slate),
          ),
        ),
        Expanded(
          child: Text(
            !hasValue
                ? '未保存'
                : (_visible
                      ? value
                      : List<String>.filled(
                          value.length.clamp(6, 12),
                          '•',
                        ).join()),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              color: hasValue ? AtlasPalette.ink : AtlasPalette.slate,
              fontFeatures: AtlasTypography.tabularFigures,
            ),
          ),
        ),
        if (hasValue)
          IconButton(
            tooltip: _visible ? '隐藏' : '显示',
            onPressed: () => setState(() => _visible = !_visible),
            icon: Icon(
              _visible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 18,
            ),
            visualDensity: VisualDensity.compact,
          ),
        if (hasValue)
          _copiedAt != null
              ? _buildCountdown(
                  remaining,
                  ref.read(vaultControllerProvider).clipboardSeconds,
                )
              : IconButton(
                  tooltip: '复制密码',
                  onPressed: _copy,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
      ],
    );
  }

  // 使用倒计时环 + 秒数替代普通图标，提示自动清理。
  Widget _buildCountdown(int remaining, int total) {
    return SizedBox(
      width: 34,
      height: 34,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          CircularProgressIndicator(
            value: total == 0 ? 0 : remaining / total,
            strokeWidth: 2,
            color: AtlasPalette.mint,
            backgroundColor: AtlasPalette.rimIce.withValues(alpha: 0.5),
          ),
          Text(
            '$remaining',
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AtlasPalette.slate,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCapsule extends StatelessWidget {
  const _AccountCapsule({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '$count 账号',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AtlasPalette.slate,
            ),
          ),
          const Icon(Icons.expand_more, size: 14, color: AtlasPalette.slate),
        ],
      ),
    );
  }
}

class _AuthBadge extends StatelessWidget {
  const _AuthBadge({required this.method});

  final AuthMethod method;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: method.badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        method.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: method.badgeColor,
        ),
      ),
    );
  }
}

String _formatDate(int millis) {
  final DateTime date = DateTime.fromMillisecondsSinceEpoch(millis);
  String two(int value) => value.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}

/// 卡片背面的实时 2FA 动态码（3+3 分组 + 环形倒计时）。
class _TotpInline extends ConsumerWidget {
  const _TotpInline({required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TotpState? state = ref.watch(totpStateProvider(accountId));
    if (state == null) return const SizedBox.shrink();
    final bool urgent = state.isExpiringSoon;

    return Row(
      children: <Widget>[
        const SizedBox(
          width: 44,
          child: Text(
            '2FA',
            style: TextStyle(fontSize: 12, color: AtlasPalette.slate),
          ),
        ),
        Text(
          formatOtpGroups(state.code),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
            color: urgent ? AtlasPalette.amber : AtlasPalette.ink,
            fontFeatures: AtlasTypography.tabularFigures,
          ),
        ),
        const Spacer(),
        SizedBox(
          width: 22,
          height: 22,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              CircularProgressIndicator(
                value: state.progress,
                strokeWidth: 2,
                color: urgent ? AtlasPalette.amber : AtlasPalette.mint,
                backgroundColor: AtlasPalette.rimIce.withValues(alpha: 0.4),
              ),
              Text(
                '${state.remainingSeconds}',
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  color: AtlasPalette.slate,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: '复制验证码',
          onPressed: () => ref.read(clipboardGuardProvider)?.copy(state.code),
          icon: const Icon(Icons.copy_rounded, size: 17),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
