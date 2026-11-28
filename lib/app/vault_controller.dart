import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/backup/vault_snapshot_service.dart';
import '../core/database/vault_database.dart';
import '../core/platform/autofill_bridge.dart';
import '../core/platform/lifecycle_bridge.dart';
import '../core/platform/security_bridge.dart';
import '../core/security/clipboard_guard.dart';
import '../core/security/secure_buffer.dart';
import '../core/security/vault_kind.dart';
import '../core/security/vault_manager.dart';
import '../core/security/vault_paths.dart';
import '../core/security/vault_session.dart';

enum VaultPhase { booting, needsSetup, locked, unlocked }

final class VaultUiState {
  const VaultUiState({
    required this.phase,
    this.kind,
    this.error,
    this.busy = false,
    this.biometricAvailable = false,
    this.biometricBound = false,
    this.biometricWarning,
    this.autoLockSeconds = 60,
    this.clipboardSeconds = 30,
  });

  final VaultPhase phase;
  final VaultKind? kind;
  final String? error;
  final bool busy;
  final bool biometricAvailable;
  final bool biometricBound;
  final String? biometricWarning;
  final int autoLockSeconds;
  final int clipboardSeconds;

  bool get isUnlocked => phase == VaultPhase.unlocked;

  VaultUiState copyWith({
    VaultPhase? phase,
    VaultKind? kind,
    String? error,
    bool clearError = false,
    bool? busy,
    bool? biometricAvailable,
    bool? biometricBound,
    String? biometricWarning,
    bool clearBiometricWarning = false,
    int? autoLockSeconds,
    int? clipboardSeconds,
  }) {
    return VaultUiState(
      phase: phase ?? this.phase,
      kind: kind ?? this.kind,
      error: clearError ? null : (error ?? this.error),
      busy: busy ?? this.busy,
      biometricAvailable: biometricAvailable ?? this.biometricAvailable,
      biometricBound: biometricBound ?? this.biometricBound,
      biometricWarning: clearBiometricWarning
          ? null
          : (biometricWarning ?? this.biometricWarning),
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
      clipboardSeconds: clipboardSeconds ?? this.clipboardSeconds,
    );
  }
}

final NotifierProvider<VaultController, VaultUiState> vaultControllerProvider =
    NotifierProvider<VaultController, VaultUiState>(VaultController.new);

/// 金库会话控制器：负责初始化向导、恒定工作量解锁、自动锁定与资源销毁。
///
/// 安全约定：
/// * 口令字符串仅在内存短暂存在，编码后的字节用完立即清零；
/// * 锁定时按「剪贴板 → 数据库 → DEK」顺序释放，确保不留下可用句柄；
/// * 界面永不展示当前是主库还是伪装库。
final class VaultController extends Notifier<VaultUiState> {
  final SecurityBridge _security = SecurityBridge();

  VaultManager? _manager;
  VaultDatabase? _database;
  VaultSession? _session;
  ClipboardGuard? _clipboard;
  StreamSubscription<AppLifecycleSignal>? _lifecycleSubscription;
  Timer? _lockTimer;
  DateTime? _backgroundedAt;
  int _failedAttempts = 0;
  bool _disposed = false;

  VaultDatabase? get database => _database;

  /// 供卡包复制密码等操作复用同一个 30 秒清理计时器。
  ClipboardGuard? get clipboardGuard => _clipboard;

  @override
  VaultUiState build() {
    ref.onDispose(() {
      _disposed = true;
      unawaited(_releaseAll());
    });
    unawaited(_bootstrap());
    return const VaultUiState(phase: VaultPhase.booting);
  }

  Future<void> _bootstrap() async {
    try {
      final paths = await VaultPaths.open();
      _manager = VaultManager(paths: paths);
      final available = await _security.isBiometricAvailable();
      final provisioned = await _manager!.isProvisioned;
      final bound =
          available &&
          (await _security.hasBiometricDek(VaultKind.primary) ||
              await _security.hasBiometricDek(VaultKind.decoy));
      _listenLifecycle();
      _emit(
        VaultUiState(
          phase: provisioned ? VaultPhase.locked : VaultPhase.needsSetup,
          biometricAvailable: available,
          biometricBound: bound,
        ),
      );
    } catch (_) {
      _emit(
        const VaultUiState(
          phase: VaultPhase.needsSetup,
          error: '无法初始化本地存储，请检查设备存储权限',
        ),
      );
    }
  }

  Future<void> createVault({
    required String primaryPassword,
    String? decoyPassword,
    required bool bindBiometric,
  }) async {
    final manager = _manager;
    if (manager == null || state.busy) return;
    _emit(
      state.copyWith(busy: true, clearError: true, clearBiometricWarning: true),
    );

    Uint8List? primaryBytes;
    Uint8List? decoyBytes;
    try {
      primaryBytes = _encodePassword(primaryPassword);
      final created = await manager.createVault(
        kind: VaultKind.primary,
        passwordBytes: primaryBytes,
      );
      _session = created.session;
      _database = openVaultDatabase(
        file: manager.paths.databaseFile(VaultKind.primary),
        session: created.session,
      );
      final now = DateTime.now().millisecondsSinceEpoch;
      await _database!.bootstrapMeta(
        kdfSalt: base64Encode(created.envelope.salt),
        nowMillis: now,
      );

      if (decoyPassword != null && decoyPassword.isNotEmpty) {
        decoyBytes = _encodePassword(decoyPassword);
        final decoy = await manager.createVault(
          kind: VaultKind.decoy,
          passwordBytes: decoyBytes,
        );
        final decoyDatabase = openVaultDatabase(
          file: manager.paths.databaseFile(VaultKind.decoy),
          session: decoy.session,
        );
        await decoyDatabase.bootstrapMeta(
          kdfSalt: base64Encode(decoy.envelope.salt),
          nowMillis: now,
        );
        await decoyDatabase.close();
        decoy.session.close();
      }

      var bound = false;
      String? warning;
      if (bindBiometric && state.biometricAvailable) {
        try {
          final dekCopy = Uint8List.fromList(created.session.dekBytes);
          await _security.wrapDekForBiometric(VaultKind.primary, dekCopy);
          bound = true;
        } on PlatformSecurityException catch (error) {
          warning = error.message;
        }
      }

      _failedAttempts = 0;
      _emit(
        VaultUiState(
          phase: VaultPhase.unlocked,
          kind: VaultKind.primary,
          biometricAvailable: state.biometricAvailable,
          biometricBound: bound,
          biometricWarning: warning,
        ),
      );
    } catch (_) {
      await _releaseAll();
      _emit(
        state.copyWith(
          phase: VaultPhase.needsSetup,
          busy: false,
          error: '创建金库失败，请重试',
        ),
      );
    } finally {
      _wipe(primaryBytes);
      _wipe(decoyBytes);
    }
  }

  Future<void> unlockWithPassword(String password) async {
    final manager = _manager;
    if (manager == null || state.busy) return;
    _emit(state.copyWith(busy: true, clearError: true));
    Uint8List? bytes;
    try {
      bytes = _encodePassword(password);
      final result = await manager.unlock(bytes);
      switch (result) {
        case VaultUnlocked(:final VaultSession session):
          await _activate(session);
        case VaultUnlockFailure(:final bool hadVault):
          _failedAttempts++;
          _emit(
            state.copyWith(
              busy: false,
              phase: hadVault ? VaultPhase.locked : VaultPhase.needsSetup,
              error: hadVault ? '口令不正确（已连续失败 $_failedAttempts 次）' : '尚未创建金库',
            ),
          );
      }
    } on PlatformException catch (error) {
      _emit(state.copyWith(busy: false, error: error.message ?? '解锁失败'));
    } catch (_) {
      _emit(state.copyWith(busy: false, error: '解锁失败，请重试'));
    } finally {
      _wipe(bytes);
    }
  }

  Future<void> unlockWithBiometric() async {
    final manager = _manager;
    if (manager == null || state.busy) return;
    _emit(state.copyWith(busy: true, clearError: true));
    final kind = await _security.hasBiometricDek(VaultKind.primary)
        ? VaultKind.primary
        : VaultKind.decoy;
    try {
      final session = await manager.unlockWithBiometric(
        kind: kind,
        unwrap: _security.unwrapDekWithBiometric,
      );
      await _activate(session);
    } on PlatformSecurityException catch (error) {
      if (error.code == 'BIOMETRIC_INVALIDATED') {
        await _security.forgetBiometricDek(kind);
        _emit(
          state.copyWith(
            busy: false,
            biometricBound: false,
            error: '生物识别凭据已变更，请使用主密码解锁',
          ),
        );
      } else {
        _emit(state.copyWith(busy: false, error: error.message));
      }
    } catch (_) {
      _emit(state.copyWith(busy: false, error: '生物识别解锁失败'));
    }
  }

  Future<void> lock({bool userInitiated = true, String? notice}) async {
    if (_disposed) return;
    _lockTimer?.cancel();
    _lockTimer = null;
    _backgroundedAt = null;
    await _releaseAll();
    _emit(
      VaultUiState(
        phase: VaultPhase.locked,
        biometricAvailable: state.biometricAvailable,
        biometricBound: state.biometricBound,
        error: notice ?? (userInitiated ? null : '已因超时自动锁定'),
      ),
    );
  }

  Future<void> _activate(VaultSession session) async {
    final manager = _manager!;
    _session = session;
    final database = openVaultDatabase(
      file: manager.paths.databaseFile(session.kind),
      session: session,
    );
    _database = database;
    final meta = await database.readMeta();
    final autoLockSeconds = meta?.autoLockSeconds ?? 60;
    final clipboardSeconds = meta?.clipboardClearSeconds ?? 30;
    _clipboard?.dispose();
    _clipboard = ClipboardGuard(
      platformBridge: _security,
      clearAfter: Duration(seconds: clipboardSeconds),
    );
    await _syncAutofillCache(database);
    _failedAttempts = 0;
    _emit(
      VaultUiState(
        phase: VaultPhase.unlocked,
        kind: session.kind,
        biometricAvailable: state.biometricAvailable,
        biometricBound: state.biometricBound,
        autoLockSeconds: autoLockSeconds,
        clipboardSeconds: clipboardSeconds,
      ),
    );
  }

  /// 解锁边界不再对活动库执行 `VACUUM`：快照统一放到锁定后复制文件，
  /// 避免长语句与 Drift 后台 isolate 关闭互相等待。
  void _listenLifecycle() {
    _lifecycleSubscription?.cancel();
    _lifecycleSubscription = LifecycleBridge().signals.listen((signal) {
      switch (signal) {
        case AppLifecycleSignal.backgrounded:
          if (!state.isUnlocked) return;
          _backgroundedAt = DateTime.now();
          _lockTimer?.cancel();
          _lockTimer = Timer(
            Duration(seconds: state.autoLockSeconds),
            () => unawaited(lock(userInitiated: false)),
          );
        case AppLifecycleSignal.foregrounded:
          _lockTimer?.cancel();
          _lockTimer = null;
          final since = _backgroundedAt;
          _backgroundedAt = null;
          if (since == null || !state.isUnlocked) return;
          if (DateTime.now().difference(since) >=
              Duration(seconds: state.autoLockSeconds)) {
            unawaited(lock(userInitiated: false));
          }
      }
    });
  }

  Future<void>? _releasing;

  /// 幂等释放：自动锁、手动锁与恢复备份可能并发触发，只允许一套释放流程。
  Future<void> _releaseAll() {
    return _releasing ??= _doReleaseAll().whenComplete(() {
      _releasing = null;
    });
  }

  Future<void> _doReleaseAll() async {
    _lockTimer?.cancel();
    _lockTimer = null;
    await _clipboard?.purgeIfOwned();
    _clipboard?.dispose();
    _clipboard = null;
    await AutofillBridge().clearCache();
    final database = _database;
    _database = null;
    final session = _session;
    _session = null;
    var closed = false;
    if (database != null) {
      try {
        await database.close().timeout(const Duration(seconds: 3));
        closed = true;
      } catch (_) {
        // Drift 后台 isolate 偶尔会在流订阅未取消时卡住关闭；
        // 超时后照常释放 DEK，避免整个锁定流程被拖死。
      }
    }
    session?.close();
    // 关闭后再复制主库文件，避免 VACUUM 与 close 在 Drift 后台 isolate 中相互等待。
    if (session != null && closed) {
      final VaultManager? manager = _manager;
      if (manager != null) {
        try {
          await VaultSnapshotService(paths: manager.paths)
              .rotateFromFiles(kind: session.kind);
        } catch (_) {
          // 快照失败不影响锁定。
        }
      }
    }
  }

  /// 解锁后把「包名 → 账号/密码」的内存副本推给原生自动填充与速查浮窗。
  Future<void> _syncAutofillCache(VaultDatabase database) async {
    try {
      final groups = await database.select(database.appGroups).get();
      final accounts = await database.select(database.accountEntries).get();
      final byId = <String, AppGroupRow>{
        for (final AppGroupRow group in groups) group.id: group,
      };
      final entries = <AutofillEntry>[];
      for (final AccountEntryRow account in accounts) {
        final AppGroupRow? group = byId[account.appGroupId];
        final String? packageName = group?.packageName;
        if (group == null || packageName == null || packageName.isEmpty) {
          continue;
        }
        entries.add(
          AutofillEntry(
            packageName: packageName,
            alias: '${group.appName} · ${account.accountAlias}',
            username: account.usernameOrAccount,
            password: account.encryptedPassword,
          ),
        );
      }
      await AutofillBridge().updateCache(entries);
    } catch (_) {
      // 自动填充是可选能力，同步失败不影响解锁。
    }
  }

  void _emit(VaultUiState next) {
    if (_disposed) return;
    state = next;
  }

  Uint8List _encodePassword(String password) =>
      Uint8List.fromList(utf8.encode(password));

  void _wipe(Uint8List? bytes) {
    if (bytes != null) SecureBuffer.wipe(bytes);
  }
}
