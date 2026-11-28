# Atlas 构建状态账本（BUILD_STATE）

> 最后更新：2026-11-28 · Phase 1 完成
> 维护规则：每个 Phase 结束时更新本文件；新增/改名任何跨模块契约（表、类、Provider、通道）必须先在本文登记，再写代码。

---

## 1. 阶段状态总览

| Phase | 负责 Agent | 状态 | 交付摘要 |
| :--- | :--- | :--- | :--- |
| 0 工具链武装 | Tooling Scout | ✅ 完成 | MCP ×4、Skill ×5（双写）、门禁脚本、Wiki 骨架 |
| 1 脚手架与安全存储 | Architect + Android Native | ✅ 完成 | SQLCipher 加密库、双金库密钥体系、SecureBuffer、FLAG_SECURE、初始化/解锁页 |
| 2 设计系统与着色器 | Shader & UI Craft | ⬜ 未开始 | 色板/字体、`liquid_glass.frag`、`LiquidGlassCard` |
| 3 卡包与原生快捷呼出 | Core Feature + Android Native | ⬜ 未开始 | 三级 Logo、堆叠/轮播、3D 翻转、多小号、Autofill、Quick Tile |
| 4 星图与安全工具 | Core Feature | ⬜ 未开始 | 双环星图、Blast Radius、核销清单、TOTP、密码生成器 |
| 5 容灾与小组件 | Architect + Android Native | ⬜ 未开始 | `.atlas` 备份、Air-Bridge、晴雨表、应急卡 PDF、桌面小组件 |
| 6 六维审计 | QA & Audit | ⬜ 未开始 | `AUDIT_REPORT.md`、APK 构建验收 |

---

## 2. 唯一真理源与命名裁决

`doc/atlas.md` §5.2 的 DDL 为**表结构唯一真理**。总控指令 Phase 1 中出现的旧称按下表映射，**代码内只允许使用左列**：

| 权威表名（DDL） | 总控指令旧称 | Drift 类 |
| :--- | :--- | :--- |
| `vault_meta` | — | `VaultMeta` |
| `identity_passports` | `passports` | `IdentityPassports` |
| `app_groups` | `app_entries` | `AppGroups` |
| `account_entries` | `account_items` | `AccountEntries` |
| `account_passport_links` | 同名 | `AccountPassportLinks` |
| `security_audit_logs` | 同名 | `SecurityAuditLogs`（**增量扩展**，DDL 未含） |

所有多词列均通过 `.named('snake_case')` 锁定为 DDL 原名；`tableName` 显式覆写，不依赖 Drift 默认推导。

---

## 3. 目录所有权（禁止越界）

```
lib/
├── app/                  # 路由、DI 装配、VaultController、VaultGate
├── core/
│   ├── security/         # 密钥、SecureBuffer、信封、双金库、剪贴板
│   ├── database/         # Drift + SQLCipher
│   ├── backup/           # Phase 5
│   ├── sync/             # Phase 5
│   ├── platform/         # SecurityBridge / LifecycleBridge
│   └── theme/            # AtlasPalette / AtlasTheme（Phase 2 扩展）
├── shared/
│   ├── glass/            # GlassPanel / PrivacyCurtain
│   └── brand/            # AtlasLogo
├── features/
│   ├── unlock/           # SetupPage / UnlockPage
│   ├── wallet/           # WalletShell（Phase 3 扩展）
│   ├── constellation/    # Phase 4
│   ├── authenticator/    # Phase 4
│   └── elevation/        # Phase 4/5
shaders/                  # Phase 2
android/app/src/main/kotlin/com/atlas/vault/  # MainActivity + security/ + platform/
```

依赖方向：`core ← shared ← features ← app`。`features` 之间禁止互相 import。

---

## 4. 已落地契约（Phase 1 实测通过）

### 4.1 安全层 `lib/core/security/`

| 文件 | 公开契约 |
| :--- | :--- |
| `secure_buffer.dart` | `SecureBuffer(int length)` / `.from(List<int>)`；`Uint8List get bytes`；`T use<T>(T Function(Uint8List))`；`void destroy()`（全零覆写，幂等）；`static void wipe(Uint8List)` |
| `hex.dart` | `String encodeHex(List<int>)`；`Uint8List? decodeHex(String)` |
| `key_derivation.dart` | `KdfParams({memoryKib=65536, iterations=3, parallelism=2, hashLength=32})`；`abstract interface class KeyDerivation { Future<SecureBuffer> deriveKek({passwordBytes, salt, params}) }`；`Argon2idKeyDerivation`（`Isolate.run` 内计算） |
| `vault_kind.dart` | `enum VaultKind { primary, decoy }`；`databaseFileName`（`atlas_vault.db` / `atlas_vault_2.db`）；`envelopeFileName`；`neutralLabel = 'Atlas 金库'` |
| `key_envelope.dart` | `VaultKeyEnvelope.create({kind, kek, params, saltOverride}) → ({envelope, dek})`；`Future<SecureBuffer> unwrap(SecureBuffer kek)`；`encode()/decode(raw, expected:)`；`static aadFor(kind)`；常量 `saltLength=16, nonceLength=12, dekLength=32, authTagLength=16` |
| `vault_paths.dart` | `VaultPaths(Directory root)`；`static Future<VaultPaths> open()`（`getApplicationSupportDirectory()/vault`）；`databaseFile`/`envelopeFile`/`iconCacheDirectory`/`snapshotDirectory` |
| `vault_session.dart` | `VaultSession({required kind, required SecureBuffer key})`；`Uint8List get dekBytes`；`String dekHex()`（仅用于 SQLCipher 打开，禁止存储）；`void close()` |
| `vault_manager.dart` | `VaultManager({required VaultPaths paths, KeyDerivation keyDerivation})`；`isProvisioned`；`createVault({kind, passwordBytes, params})`；`Future<VaultUnlockResult> unlock(Uint8List passwordBytes)`（**恒定工作量**）；`unlockWithBiometric({kind, unwrap})`；sealed `VaultUnlockResult`：`VaultUnlocked(session)` / `VaultUnlockFailure(hadVault)` |
| `clipboard_guard.dart` | `ClipboardGuard({required SecurityBridge platformBridge, Duration clearAfter = 30s, onClipboardCleared})`；`Future<bool> copy(String)`；`Future<void> purgeIfOwned()`；`dispose()` |

### 4.2 数据库 `lib/core/database/`

| 文件 | 公开契约 |
| :--- | :--- |
| `tables.dart` | `VaultMeta`、`IdentityPassports`、`AppGroups`、`AccountEntries`、`AccountPassportLinks`、`SecurityAuditLogs`；`const atlasIndexStatements`（5 条与 PRD 一致的索引 SQL） |
| `vault_database.dart` | `VaultDatabase(QueryExecutor)`；`schemaVersion = 1`；`bootstrapMeta({kdfSalt, nowMillis, autoLockSeconds=60, clipboardClearSeconds=30})`；`Future<VaultMetaRow?> readMeta()`；`updatePolicy(...)`；`appendAudit(...)`；顶层 `VaultDatabase openVaultDatabase({required File file, required VaultSession session, bool background = true})` |
| `vault_database.g.dart` | build_runner 生成（已入库） |

SQLCipher 打开序列（必须保持顺序）：`PRAGMA key = "x'…'"` → `cipher_memory_security=ON` → `foreign_keys=ON` → `journal_mode=WAL` → `synchronous=NORMAL`。

### 4.3 平台桥 `lib/core/platform/`

| 文件 | 方法 |
| :--- | :--- |
| `security_bridge.dart` | `setFlagSecure`、`isFlagSecureEnabled`、`copySensitive`、`clearClipboardIfMatches`、`clearClipboard`、`isBiometricAvailable`、`authenticate`、`wrapDekForBiometric`、`unwrapDekWithBiometric`、`hasBiometricDek`、`forgetBiometricDek`、`moveToBackground`；`PlatformSecurityException(code, message)` |
| `lifecycle_bridge.dart` | `Stream<AppLifecycleSignal> get signals`（`backgrounded` / `foregrounded`） |

### 4.4 应用层 `lib/app/` 与页面

| 文件 | 契约 |
| :--- | :--- |
| `vault_controller.dart` | `enum VaultPhase { booting, needsSetup, locked, unlocked }`；`VaultUiState`（phase/kind/error/busy/biometricAvailable/biometricBound/biometricWarning/autoLockSeconds/clipboardSeconds）；`VaultController`：`createVault`、`unlockWithPassword`、`unlockWithBiometric`、`lock` |
| `vault_gate.dart` | 状态路由 + `WidgetsBindingObserver` 隐私遮罩 |
| `atlas_app.dart` | `ProviderScope` 内的 `MaterialApp`（`AtlasTheme.light()`） |
| `features/unlock/setup_page.dart` | 主密码 + 确认 + 可选伪装密码 + 可选生物识别 |
| `features/unlock/unlock_page.dart` | 呼吸动效（尊重 `MediaQuery.disableAnimations`）+ 口令解锁 + 生物识别按钮 |
| `features/wallet/wallet_shell.dart` | 已解锁落脚点 + 立即锁定 |

### 4.5 Android 原生

| 文件 | 职责 |
| :--- | :--- |
| `MainActivity.kt` | `FlutterFragmentActivity`；注册 `atlas/security` 与 `atlas/lifecycle`；默认 `FLAG_SECURE`；API 33+ `setRecentsScreenshotEnabled(false)`；`onStart/onStop` 转发前后台 |
| `security/SecurityBridge.kt` | 上述 12 个方法；剪贴板写入带 `android.content.extra.IS_SENSITIVE`；`BiometricPrompt`（仅 `BIOMETRIC_STRONG`） |
| `security/BiometricKeyStore.kt` | Keystore AES-256-GCM 密钥 `atlas_dek_wrap_v1`（`setUserAuthenticationRequired(true)` + `AUTH_BIOMETRIC_STRONG` + `setInvalidatedByBiometricEnrollment(true)`）；文件格式 `[1B 版本][12B IV][CT||Tag]` |
| `platform/LifecycleBridge.kt` | `EventChannel('atlas/lifecycle')` |
| `res/xml/backup_rules.xml`、`data_extraction_rules.xml` | 禁止云备份/迁移携带金库 |
| `android/build.gradle.kts` | 修正为 Kotlin DSL 的阿里云镜像仓库声明 |
| `android/gradle.properties` | `kotlin.incremental=false`（规避 Windows 增量缓存锁冲突） |

---

## 5. Riverpod Provider 注册表

| Provider | 类型 | 所在文件 | 状态 |
| :--- | :--- | :--- | :--- |
| `vaultControllerProvider` | `NotifierProvider<VaultController, VaultUiState>` | `lib/app/vault_controller.dart` | ✅ 已实现 |

> 决策：会话控制器使用手写 `NotifierProvider`（ADR-013），不使用 `riverpod_generator`；`riverpod_annotation/generator` 因此尚未加入依赖。

后续规划（Phase 3/4 落地时补充）：`walletGroupsProvider`、`groupAccountsProvider(groupId)`、`constellationProvider`、`migrationQueueProvider`、`elevationReportProvider`。

---

## 6. 依赖版本（pubspec.lock 实际解析）

| 包 | 锁定版本 | 用途 |
| :--- | :--- | :--- |
| `material_ui` | 1.11.1 | Material 组件（替代已弃用的 `flutter/material.dart`） |
| `flutter_riverpod` | 3.5.0 | 状态管理 |
| `drift` / `drift_dev` | 2.35.4 / 2.35.3 | ORM 与代码生成 |
| `sqlite3` | 3.9.2 | FFI + build hooks（`source: sqlcipher`） |
| `cryptography` | 2.9.0 | Argon2id / AES-256-GCM |
| `local_auth` | 3.0.2 | 已引入（当前生物识别走原生 Keystore 通道，包暂未直接调用） |
| `crypto` | 3.0.8 | Phase 4 TOTP 预留 |
| `flutter_svg` | 2.5.1 | 品牌 SVG |
| `path` / `path_provider` | 1.9.1 / 2.1.6 | 路径 |
| `uuid` | 4.6.0 | 主键 |
| `build_runner` | 2.17.1 | 生成器宿主 |
| `flutter_lints` | 6.0.0 | Lint |

Phase 2–5 待加入：`sensors_plus`、`pdf`、`printing`、`mobile_scanner`、`file_picker`、`share_plus`、`qr_flutter`、`shelf`、`web_socket_channel`、`network_info_plus`。

---

## 7. 关键实现裁决

1. **密钥材料落在库外信封文件**：`vault_meta` 在加密库内，解锁前不可读，因此盐与「被封装的 DEK」写入 `<support>/vault/atlas_vault.key`（JSON），`vault_meta.kdf_salt` 仅作诊断留存。
2. **恒定工作量解锁**：`VaultManager.unlock` 对所有存在的信封各执行一次完整 Argon2id + GCM，命中与否都跑完，再决定路由（防时序侧信道）。
3. **伪装金库命名中立化**：`atlas_vault_2.db` / `atlas_vault_2.key`，界面与生物识别弹窗统一显示「Atlas 金库」，不暴露当前所在金库。
4. **SQLCipher 走 sqlite3 hooks + GitHub 镜像**：`url_pattern` 指向 `gh-proxy.com`，下载内容仍由包内 sha256 校验（ADR-003）。
5. **Material 入口**：全项目 `package:material_ui/material_ui.dart`（ADR-004）。
6. **数据库在后台 isolate**：`NativeDatabase.createInBackground`，锁定时 `close()` 并销毁 DEK。
7. **未初始化 Git**：工作区仍非 git 仓库；未执行 `git init`（ADR-012）。

---

## 8. 环境与命令速查

```powershell
# 依赖与生成
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# 质量门禁
flutter analyze --fatal-infos
flutter test
./.tools/atlas_gate.ps1

# 构建与真机
flutter build apk --debug
flutter run -d 192.168.10.10:34057 --profile
adb -s 192.168.10.10:34057 install -r build/app/outputs/flutter-apk/app-debug.apk
```

---

## 9. Phase 1 验收证据（真机 SM G9900 / Android 15）

| 项目 | 结果 |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **0 issue** |
| `flutter test` | **10/10 通过**（SecureBuffer、信封加解密/AAD、SQLCipher 正误密钥、双金库路由） |
| `flutter build apk --debug` | 成功，产物 `build/app/outputs/flutter-apk/app-debug.apk` |
| 初始化向导 | 真机输入主密码 → 进入卡包；`files/vault/` 生成 `atlas_vault.db`(4 KiB) + `-wal` + `atlas_vault.key`(287 B) |
| 数据库加密 | 文件头 16 字节为随机密文，不含 `SQLite format 3` |
| 密钥信封 | JSON：`version=1`、`vault=primary`、`kdf=argon2id(m=65536,t=3,p=2,len=32)` |
| 防截屏 | `adb shell screencap` 全黑（中心与角落 RGB 均 0,0,0，PNG 仅 9 KB） |
| 锁定/解锁 | 「立即锁定」→ 输入口令 → 重新进入卡包，会话重建成功 |
| 渲染后端 | Impeller Vulkan（`android_context_vk_impeller.cc` 日志确认） |

---

## 10. 风险与待决事项

| # | 风险 | 状态 | 应对 |
| :--- | :--- | :--- | :--- |
| R1 | SQLCipher 预编译库需从 GitHub 下载 | ✅ 已缓解 | `url_pattern` 走 `gh-proxy.com`；sha256 校验；离线构建需预热 `.dart_tool/hooks_runner` |
| R2 | Riverpod 3.x / material_ui API 差异 | ✅ 已适配 | 直接 import `flutter_riverpod`；手写 Notifier |
| R3 | FLAG_SECURE 行为 | ✅ 真机验证 | 截图为全黑 |
| R4 | 未初始化 Git | ⚠️ 存在 | 需用户执行 `git init` 后才能建立回滚点 |
| R5 | Argon2id 64 MiB/3 次解锁耗时 | ⚠️ 待量化 | 已放 isolate；Phase 2 用 `Stopwatch` 打点并评估低端机降参策略 |
| R6 | 测试机无 Class 3 生物识别 | ⚠️ 未真机验证 | 生物识别绑定/解封逻辑仅单元与编译级验证，需真指纹设备复测 |
| R7 | 伪装金库未在真机端到端创建 | ⚠️ 部分验证 | 单元测试覆盖双库路由；Phase 2 补真机双库验收 |
| R8 | Windows Kotlin 增量缓存偶发锁冲突 | ✅ 已缓解 | `kotlin.incremental=false` |

---

## 11. 变更日志

| 日期 | Phase | 变更 |
| :--- | :--- | :--- |
| 2026-11-28 | 0 | 建立账本；登记工具链、命名裁决、依赖目标版本、风险 R1–R5 |
| 2026-11-28 | 1 | 落地 SQLCipher 加密库与双金库密钥体系、SecureBuffer、剪贴板守卫、FLAG_SECURE、初始化/解锁/卡包骨架；真机验收通过；补充 R6–R8 |
