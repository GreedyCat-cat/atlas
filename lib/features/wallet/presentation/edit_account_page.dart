import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/vault_database.dart';
import '../../../core/security/account_mask.dart';
import '../../../core/security/totp.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../shared/glass/glass_island.dart';
import '../../../shared/glass/liquid_glass_card.dart';
import '../application/wallet_providers.dart';
import '../data/wallet_repository.dart';
import '../domain/wallet_models.dart';
import 'app_picker_sheet.dart';

/// 新建 / 编辑账号。
///
/// 三种入口：
/// * [selection]：从本机应用选择器新建一张卡；
/// * [group]：给已有卡片追加小号；
/// * [account]：编辑已有小号。
class EditAccountPage extends ConsumerStatefulWidget {
  const EditAccountPage({super.key, this.selection, this.group, this.account});

  final AppPickerResult? selection;
  final WalletGroup? group;
  final AccountEntryRow? account;

  @override
  ConsumerState<EditAccountPage> createState() => _EditAccountPageState();
}

class _EditAccountPageState extends ConsumerState<EditAccountPage> {
  late final TextEditingController _appName = TextEditingController(
    text: widget.group?.group.appName ?? widget.selection?.label ?? '',
  );
  late final TextEditingController _alias = TextEditingController(
    text: widget.account?.accountAlias ?? '默认账号',
  );
  late final TextEditingController _username = TextEditingController(
    text: widget.account?.usernameOrAccount ?? '',
  );
  late final TextEditingController _password = TextEditingController(
    text: widget.account?.encryptedPassword ?? '',
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.account?.notes ?? '',
  );
  late final TextEditingController _totp = TextEditingController(
    text: widget.account?.totpSecret ?? '',
  );

  late AuthMethod _method = AuthMethod.fromDb(widget.account?.authMethod);
  late bool _pinned = (widget.group?.group.isPinned ?? 0) == 1;
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  bool get _isEditing => widget.account != null;
  bool get _isAddingToGroup => widget.group != null && widget.account == null;

  @override
  void dispose() {
    _appName.dispose();
    _alias.dispose();
    _username.dispose();
    _password.dispose();
    _notes.dispose();
    _totp.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final WalletRepository? repository = ref.read(walletRepositoryProvider);
    if (repository == null) {
      setState(() => _error = '金库未解锁');
      return;
    }
    final String appName = _isEditing
        ? (widget.group?.group.appName ?? _appName.text.trim())
        : _appName.text.trim();
    if (appName.isEmpty) {
      setState(() => _error = '请填写应用名称');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    String? totpSecret;
    final String rawTotp = _totp.text.trim();
    if (rawTotp.isNotEmpty) {
      final String? parsed = rawTotp.startsWith('otpauth://')
          ? TotpConfig.parseUri(rawTotp)?.secretBase32
          : normalizeBase32(rawTotp);
      if (parsed == null || !isValidBase32(parsed)) {
        setState(() {
          _busy = false;
          _error = '2FA 密钥不是合法的 Base32 / otpauth 链接';
        });
        return;
      }
      totpSecret = parsed;
    }
    try {
      final String? password = _password.text.isEmpty ? null : _password.text;
      final String? username = _username.text.trim().isEmpty
          ? null
          : _username.text.trim();
      final String? notes = _notes.text.trim().isEmpty
          ? null
          : _notes.text.trim();

      if (_isEditing) {
        await repository.updateAccount(
          accountId: widget.account!.id,
          groupId: widget.account!.appGroupId,
          accountAlias: _alias.text.trim().isEmpty
              ? '默认账号'
              : _alias.text.trim(),
          authMethod: _method,
          username: username,
          password: password,
          notes: notes,
          totpSecret: totpSecret,
        );
      } else if (_isAddingToGroup) {
        await repository.addAccount(
          groupId: widget.group!.group.id,
          accountAlias: _alias.text.trim().isEmpty
              ? '默认账号'
              : _alias.text.trim(),
          authMethod: _method,
          username: username,
          password: password,
          notes: notes,
          totpSecret: totpSecret,
        );
      } else {
        final AppPickerResult? selection = widget.selection;
        final String? packageName = selection?.packageName;
        await repository.createGroupWithAccount(
          appName: appName,
          packageName: packageName,
          iconSourceType: packageName == null
              ? IconSourceType.monogram
              : IconSourceType.installedApp,
          iconRef: packageName,
          dominantColorHex: toHexColor(selection?.tint ?? AtlasPalette.accent),
          accountAlias: _alias.text.trim().isEmpty
              ? '默认账号'
              : _alias.text.trim(),
          authMethod: _method,
          username: username,
          password: password,
          notes: notes,
          totpSecret: totpSecret,
          isPinned: _pinned,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      setState(() {
        _busy = false;
        _error = '保存失败，请重试';
      });
    }
  }

  Future<void> _deleteAccount() async {
    final WalletRepository? repository = ref.read(walletRepositoryProvider);
    if (repository == null || widget.account == null) return;
    await repository.deleteAccount(widget.account!.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final int strength = estimatePasswordStrength(_password.text);

    return Scaffold(
      body: _EditBackground(
        child: SafeArea(
          child: Column(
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
                      _isEditing
                          ? '编辑账号'
                          : (_isAddingToGroup ? '新增小号' : '新建账号'),
                      style: text.titleMedium,
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _busy ? null : _save,
                      child: _busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('保存'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: <Widget>[
                    LiquidGlassCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          TextField(
                            controller: _appName,
                            enabled: !_isEditing,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: '应用名称',
                              hintText: '如 哔哩哔哩',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _alias,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: '小号备注',
                              hintText: '默认账号 / 工作号 / 游戏小号',
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<AuthMethod>(
                            initialValue: _method,
                            decoration: const InputDecoration(
                              labelText: '登录方式',
                            ),
                            items: AuthMethod.values
                                .map(
                                  (AuthMethod method) =>
                                      DropdownMenuItem<AuthMethod>(
                                        value: method,
                                        child: Text(method.label),
                                      ),
                                )
                                .toList(growable: false),
                            onChanged: (AuthMethod? value) {
                              if (value != null) {
                                setState(() => _method = value);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _username,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: '账号 / 手机号 / 邮箱',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _password,
                            obscureText: _obscure,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: '密码',
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _totp,
                            decoration: const InputDecoration(
                              labelText: '2FA 密钥（可选）',
                              hintText: 'Base32 或 otpauth:// 链接',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: strength / 100,
                                    minHeight: 6,
                                    backgroundColor: AtlasPalette.rimIce
                                        .withValues(alpha: 0.4),
                                    color: _strengthColor(strength),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                passwordStrengthLabel(strength),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _strengthColor(strength),
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: AtlasTypography.tabularFigures,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _notes,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: '备注（可选）',
                            ),
                          ),
                          if (!_isEditing && !_isAddingToGroup) ...<Widget>[
                            const SizedBox(height: 4),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              value: _pinned,
                              onChanged: (bool value) =>
                                  setState(() => _pinned = value),
                              title: const Text('置顶这张卡'),
                            ),
                          ],
                          if (_error != null) ...<Widget>[
                            const SizedBox(height: 8),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: AtlasPalette.danger,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (_isEditing) ...<Widget>[
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: _busy ? null : _deleteAccount,
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AtlasPalette.danger,
                          size: 18,
                        ),
                        label: const Text(
                          '删除这个小号',
                          style: TextStyle(color: AtlasPalette.danger),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    const Center(
                      child: Text(
                        '密码仅保存在本机加密金库中',
                        style: TextStyle(
                          fontSize: 11,
                          color: AtlasPalette.slate,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: GlassIsland(
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.lock_outline,
                        size: 18,
                        color: AtlasPalette.mint,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'SQLCipher 加密 · 30 秒剪贴板清理',
                          style: TextStyle(
                            fontSize: 12,
                            color: AtlasPalette.slate,
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: _busy ? null : _save,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(88, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                        ),
                        child: const Text('保存'),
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

  Color _strengthColor(int score) {
    if (score >= 60) return AtlasPalette.mint;
    if (score >= 40) return AtlasPalette.amber;
    return AtlasPalette.danger;
  }
}

/// 表单页背景：纯渐变，不带 Stack，避免在某些设备上出现零尺寸绘制。
class _EditBackground extends StatelessWidget {
  const _EditBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFF8FCFE),
            AtlasPalette.canvas,
            Color(0xFFEDF5FA),
          ],
        ),
      ),
      child: child,
    );
  }
}
