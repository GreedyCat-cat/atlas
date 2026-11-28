# Atlas 构建状态账本（BUILD_STATE）

> 最后更新：2026-11-29 · Phase 5 完成
> 维护规则：每个 Phase 结束时更新本文件；新增/改名任何跨模块契约（表、类、Provider、通道）必须先在本文登记，再写代码。

---

## 1. 阶段状态总览

| Phase | 负责 Agent | 状态 | 交付摘要 |
| :--- | :--- | :--- | :--- |
| 0 工具链武装 | Tooling Scout | ✅ 完成 | MCP ×4、Skill ×5（双写）、门禁脚本、Wiki 骨架 |
| 1 脚手架与安全存储 | Architect + Android Native | ✅ 完成 | SQLCipher 加密库、双金库密钥体系、SecureBuffer、FLAG_SECURE、初始化/解锁页 |
| 2 设计系统与着色器 | Shader & UI Craft | ✅ 完成 | 排版/动效/Ambient Tint、`liquid_glass.frag`、`LiquidGlassCard`、晨雾画布 |
| 3 卡包与原生快捷呼出 | Core Feature + Android Native | ✅ 完成 | 三级 Logo、堆叠/聚焦、3D 翻转、多小号、编辑表单、Autofill、速查磁贴 |
| 4 星图与安全工具 | Core Feature | ✅ 完成 | 双环星图、级联半径、核销清单、TOTP、密码生成器、三视图主壳 |
| 5 容灾与小组件 | Architect + Android Native | ✅ 完成 | `.atlas` 备份/恢复、CSV 导入、滚动快照、Air-Bridge、晴雨表、应急卡 PDF、2×2/4×2 小组件、CDN 公告 |
| 6 六维审计 | QA & Audit | ✅ 完成 | `AUDIT_REPORT.md`、六维证据、8 项修复、debug/profile APK 构建验收 |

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

### 4.6 设计系统与玻璃组件（Phase 2）

| 文件 | 契约 |
| :--- | :--- |
| `lib/core/theme/atlas_palette.dart` | 7 个 PRD 色值常量 + `cardAspectRatio = 1.586`、`cardRadius = 24`、`thumbIslandInset = 16` |
| `lib/core/theme/atlas_typography.dart` | `textTheme()`；`otpCode()`（34sp + 等宽数字）、`timer()`、`maskedAccount()`；`tabularFigures` 常量 |
| `lib/core/theme/atlas_motion.dart` | `flip 420ms`、`fanOut 320ms`、`focus 180ms`、`migration 280ms`、`breath 2400ms`、`blastPulse 900ms` |
| `lib/core/theme/ambient_tint.dart` | `fromHue()`/`fromSource()`（S=0.15, L=0.96）、`veil(tint, amount)` |
| `lib/core/theme/atlas_theme.dart` | 透明 Scaffold + 排版 + 表单主题（画布由 `AtlasCanvas` 承担） |
| `shaders/liquid_glass.frag` | 11 个 float uniform：`uSize(0,1)`、`uTime(2)`、`uTouch(3,4)`、`uTilt(5,6)`、`uTint(7,8,9)`、`uIntensity(10)` |
| `lib/shared/glass/liquid_glass_program.dart` | `LiquidGlassProgram.load()`（全局缓存，失败返回 null）；`writeLiquidGlassUniforms()` |
| `lib/shared/glass/glass_surface_painter.dart` | 静态层：Ambient Tint 渐变 + 噪点平铺 + 1px 菲涅尔描边 + 顶部脊线 |
| `lib/shared/glass/liquid_glass_focus_painter.dart` | 焦点层：`repaint: merge(clock, touch, tilt)`，不触发 Widget 重建 |
| `lib/shared/glass/liquid_glass_card.dart` | `LiquidGlassCard({child, tint, radius, padding, focused, onTap})`；抬手后水波中心移出卡片 |
| `lib/shared/glass/glass_panel.dart` | 旧 API 保留，内部委托 `LiquidGlassCard` |
| `lib/shared/glass/atlas_canvas.dart` | 晨雾渐变 + 两团静止光晕 |
| `lib/shared/glass/atlas_noise_texture.dart` | `ensureLoaded()`；128×128 全项目共享一张噪点纹理 |
| `assets/noise/noise_128.png` | 由固定种子生成的灰度噪点 |

### 4.7 依赖（Phase 2 新增）

| 包 | 版本 | 用途 |
| :--- | :--- | :--- |
| `sensors_plus` | 7.1.1 | 加速度计 → 陀螺仪倾角扫光（33ms 采样，仅聚焦卡片订阅） |

### 4.8 卡包与原生能力（Phase 3）

| 文件 | 契约 |
| :--- | :--- |
| `lib/features/wallet/domain/wallet_models.dart` | `AuthMethod` / `IconSourceType` 枚举（DB 值往返）、`WalletGroup`、`parseHexColor` / `toHexColor` |
| `lib/features/wallet/data/wallet_repository.dart` | `watchGroups()`（JOIN + 置顶排序）、`createGroupWithAccount`、`addAccount`、`updateAccount`、`deleteAccount`、`deleteGroup`、`togglePinned`、`exportAutofillEntries()` |
| `lib/features/wallet/application/wallet_providers.dart` | `vaultDatabaseProvider`、`walletRepositoryProvider`、`walletGroupsProvider`、`walletQueryProvider`、`filteredWalletProvider`、`clipboardGuardProvider`、`installedAppsProvider`、`appIconProvider` |
| `lib/features/wallet/presentation/wallet_page.dart` | 堆叠卡包（`itemExtent = 卡高×28%` + `OverflowBox`）、搜索、底部玻璃岛 |
| `lib/features/wallet/presentation/bank_card.dart` | `BankCardFront`、`FlipBankCard`（Y 轴 420ms）、背面 `_SecretRow`（30s 环形倒计时） |
| `lib/features/wallet/presentation/card_focus_page.dart` | 横向 PageView 切小号、长按扇形展开、编辑/删除入口 |
| `lib/features/wallet/presentation/edit_account_page.dart` | 新建/编辑/追加小号、强度条、置顶、删除 |
| `lib/features/wallet/presentation/app_picker_sheet.dart` | 整页应用选择器（含手动输入），品牌色优先、未知名才解码图标 |
| `lib/shared/brand/app_logo.dart` | 三级 Logo：本机图标 → 品牌色徽章 → 玻璃首字母 |
| `lib/shared/brand/brand_color_pack.dart` | 30 个真实品牌主色 |
| `lib/shared/brand/dominant_color.dart` | 饱和度加权主色相提取（32×32 采样） |
| `lib/core/security/account_mask.dart` | `maskAccount()`、`estimatePasswordStrength()`、`passwordStrengthLabel()` |
| `lib/core/platform/installed_apps_bridge.dart` | `listInstalledApps` / `loadIcon` / `currentForegroundPackage` |
| `lib/core/platform/autofill_bridge.dart` | `updateCache(entries)` / `clearCache()` |

原生：
* `packages/InstalledAppsBridge.kt`：LAUNCHER 枚举 + 图标 PNG 缓存（`filesDir/app_icons`）。
* `autofill/AutofillCache.kt` + `autofill/AtlasAutofillService.kt` + `autofill/AutofillBridge.kt`：
  仅内存缓存，解锁推送、锁定清空；数据集上限 5，不接管 `onSaveRequest`。
* `tile/AtlasQuickTileService.kt` + `tile/QuickOverlayActivity.kt`：
  磁贴 → 透明浮窗 → 生物识别 → 展示前 6 条 → 复制并 30s 清理。
* `MainActivity` 生命周期内注册/释放 `InstalledAppsBridge` 与 `AutofillBridge`。

### 4.9 依赖（Phase 3）

无新增依赖（`uuid`、`sensors_plus` 已在 Phase 1/2 引入）。

### 4.10 星图、TOTP 与主壳（Phase 4）

| 文件 | 契约 |
| :--- | :--- |
| `lib/features/constellation/domain/constellation_models.dart` | `PassportType` / `MigrationStatus` / `RelationType` 枚举；`ConstellationGraph`（直连计数、孤岛、`blastRadius` 二跳 BFS、单点故障）；`ConstellationLayout`（内圈/外圈布局 + 命中测试） |
| `lib/features/constellation/data/constellation_repository.dart` | `watchGraph()`（三流合并）、`createPassport`、`updatePassport`、`setMigrationStatus`、`deletePassport`、`setLinkUnlinked`、`linkAccount`、`deleteLink` |
| `lib/features/constellation/presentation/constellation_painter.dart` | 双环 + 星尘 + 贝塞尔边（主登录实线/密保虚线/授权紫线，已核销薄荷）+ 焦点退隐 + 冲击波脉冲 |
| `lib/features/constellation/presentation/constellation_page.dart` | 点选高亮、长按级联半径抽屉、换号核销清单（勾选变色、全部核销后可归档）、绑定小号、新建/编辑/删除通行证 |
| `lib/core/security/totp.dart` | RFC 6238：`decodeBase32`、`generateTotp`、`formatOtpGroups`、`totpProgress`、`TotpConfig.parseUri` |
| `lib/features/authenticator/presentation/authenticator_page.dart` | 3+3 动态码 + 环形倒计时（最后 5 秒琥珀）、Base32/otpauth 录入、移除密钥 |
| `lib/features/authenticator/presentation/password_generator_page.dart` | 长度 8–32、四类字符集、排除易混淆、实时熵值条、复制/重生成 |
| `lib/app/home_shell.dart` | IndexedStack 四视图（卡包/星图/工具/晴雨表）+ 底部玻璃岛导航 + 新建入口 |
| `lib/features/wallet/presentation/bank_card.dart` | 背面新增 `_TotpInline` 实时 2FA 行 |

### 4.11 容灾、晴雨表与小组件（Phase 5）

| 文件 | 契约 |
| :--- | :--- |
| `lib/core/backup/atlas_backup_service.dart` | `AtlasBackupService({KeyDerivation, KdfParams})`；`export({database, paths, passphrase})`（`VACUUM INTO` 临时库 → 装入 JSON → 加密）；`decrypt({container, passphrase}) → AtlasBackupPayload`；`restore({paths, payload})`；`headerLength=33`；`magic=[A,T,L,S]`、`formatVersion=1`、AAD=`magic‖version` |
| `lib/core/backup/vault_snapshot_service.dart` | `VaultSnapshotService({paths})`；`rotateFromFiles({kind}) → List<File>`（锁定后复制已关闭库）；`list()`；`keep=5`；快照 = `atlas_<时间戳>.db` + `.db.key` |
| `lib/core/backup/csv_import.dart` | `parsePasswordCsv(String)`（RFC 4180，含表头/无表头）；`CsvCredential`；`CsvImportService(db).import(credentials) → int`；`decodeCsvBytes` |
| `lib/core/backup/emergency_card_pdf.dart` | `EmergencyCardPdf.build({vaultLabel, created, recoveryPayload, passportCount, accountCount}) → Uint8List`（A4、QR、手写提示栏） |
| `lib/core/backup/air_bridge.dart` | `AirBridgeService.host({ipOverride, timeout}) → AirBridgeOffer(code, received, close)`；`send({code, payload})`；`parseCode`；协议：4B 大端长度前缀帧、X25519 公钥交换、`SHA-256(sharedSecret)` → AES-256-GCM |
| `lib/core/sync/cdn_sync.dart` | `atlasCdnManifestUrl`（`--dart-define=ATLAS_CDN_MANIFEST`）；`CdnManifest.tryParse`；`CdnSyncService.fetch({manifestUri, etag}) → CdnFetchResult`；仅发 `User-Agent: Atlas/<version>` |
| `lib/core/platform/files_bridge.dart` | `FilesBridge.openDocument({mimeType}) → PickedFile?`；`createDocument({fileName, mimeType, bytes}) → String?`；原生流式读取上限 64 MiB |
| `lib/core/platform/app_bridge.dart` | `AppBridge.restart()` → 原生 `atlas/app` 重启进程（恢复备份后释放旧句柄与密钥） |
| `lib/features/elevation/domain/security_audit.dart` | `SecurityIssueType`（复用/弱/超期/单点/孤岛）；`SecurityIssue`；`SecurityReport(score, issues, totalAccounts, grade)`；`SecurityAuditor.analyze(graph, {now})`；扣分 10/6/4/12/3 |
| `lib/features/elevation/application/elevation_providers.dart` | `securityReportProvider`、`atlasBackupServiceProvider`、`vaultPathsProvider`、`vaultSnapshotsProvider`、`cdnManifestProvider` |
| `lib/features/elevation/application/restore_flow.dart` | `runWithBusy`（OverlayEntry 遮罩）、`askAtlasPassphrase`、`restoreAtlasContainer`（解密 → 替换文件 → `atlas/app.restart`，失败回退锁定提示） |
| `lib/features/elevation/presentation/elevation_page.dart` | 评分天气卡、四格统计、问题列表、整改清单、安全中心入口、公告卡 |
| `lib/features/elevation/presentation/security_center_page.dart` | 导出/恢复、CSV、应急卡、Air-Bridge、快照（立即快照 + 计数） |
| `lib/features/elevation/presentation/air_bridge_page.dart` | 接收方一次性配对码（可选中复制）、发送方粘贴码 + SAF 选文件 |
| `lib/app/vault_gate.dart` | 锁定/恢复时 `popUntil(isFirst)`，防止子页面盖在解锁页之上 |
| `android/.../files/FilesBridge.kt` | SAF 打开/保存；64 MiB 上限；`onActivityResult` 转发 |
| `android/.../widget/AtlasWidgetProvider.kt` | `AtlasWidgetProvider`（2×2）/`AtlasWideWidgetProvider`（4×2）/`AtlasWidgetRefresher`；只读 `AutofillCache`、脱敏、点击行 → `QuickOverlayActivity` |
| `android/.../res/layout/widget_atlas_small.xml`、`widget_atlas_wide.xml`、`widget_atlas_row.xml` | RemoteViews 布局 |
| `android/.../res/xml/atlas_widget_small.xml`、`atlas_widget_wide.xml` | AppWidget 元数据（2×2 / 4×2） |

---

## 5. Riverpod Provider 注册表

| Provider | 类型 | 所在文件 | 状态 |
| :--- | :--- | :--- | :--- |
| `vaultControllerProvider` | `NotifierProvider<VaultController, VaultUiState>` | `lib/app/vault_controller.dart` | ✅ |
| `vaultDatabaseProvider` | `Provider<VaultDatabase?>` | `lib/features/wallet/application/wallet_providers.dart` | ✅ |
| `walletRepositoryProvider` | `Provider<WalletRepository?>` | 同上 | ✅ |
| `walletGroupsProvider` | `StreamProvider<List<WalletGroup>>` | 同上 | ✅ |
| `walletQueryProvider` | `NotifierProvider<WalletQueryController, String>` | 同上 | ✅ |
| `filteredWalletProvider` | `Provider<AsyncValue<List<WalletGroup>>>` | 同上 | ✅ |
| `clipboardGuardProvider` | `Provider<ClipboardGuard?>` | 同上 | ✅ |
| `installedAppsProvider` | `FutureProvider<List<InstalledAppInfo>>` | 同上 | ✅ |
| `appIconProvider` | `FutureProvider.family<Uint8List?, String>` | 同上 | ✅ |
| `constellationRepositoryProvider` | `Provider<ConstellationRepository?>` | `lib/features/constellation/application/constellation_providers.dart` | ✅ |
| `constellationGraphProvider` | `StreamProvider<ConstellationGraph>` | 同上 | ✅ |
| `totpTickProvider` | `StreamProvider<int>`（1s） | `lib/features/authenticator/application/authenticator_providers.dart` | ✅ |
| `allAccountsProvider` / `totpAccountsProvider` | `Provider<List<AccountWithGroup>>` | 同上 | ✅ |
| `totpStateProvider(accountId)` | `Provider.family<TotpState?, String>` | 同上 | ✅ |
| `securityReportProvider` | `Provider<AsyncValue<SecurityReport>>` | `lib/features/elevation/application/elevation_providers.dart` | ✅ |
| `atlasBackupServiceProvider` | `Provider<AtlasBackupService>` | 同上 | ✅ |
| `vaultPathsProvider` | `FutureProvider<VaultPaths>` | 同上 | ✅ |
| `vaultSnapshotsProvider` | `FutureProvider<List<File>>` | 同上 | ✅ |
| `cdnManifestProvider` | `FutureProvider<CdnManifest?>` | 同上 | ✅ |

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
| `sensors_plus` | 7.1.1 | 陀螺仪倾角 → 玻璃扫光 |
| `flutter_svg` | 2.5.1 | 品牌 SVG |
| `path` / `path_provider` | 1.9.1 / 2.1.6 | 路径 |
| `uuid` | 4.6.0 | 主键 |
| `build_runner` | 2.17.1 | 生成器宿主 |
| `flutter_lints` | 6.0.0 | Lint |
| `pdf` | 3.13.1 | 应急恢复卡（纯 Dart，无原生依赖） |

Phase 2–5 待加入：`printing`、`mobile_scanner`、`file_picker`、`share_plus`、`qr_flutter`、`shelf`、`web_socket_channel`、`network_info_plus`。
Phase 5 实际裁决：SAF 用原生 `atlas/files`（不引入 `file_picker`）；Air-Bridge 用 `dart:io` Socket + `cryptography` X25519（不引入 `shelf`/`web_socket_channel`/`network_info_plus`）；PDF 只用 `pdf`（不引入 `printing`/`qr_flutter`）。

---

## 7. 关键实现裁决

1. **密钥材料落在库外信封文件**：`vault_meta` 在加密库内，解锁前不可读，因此盐与「被封装的 DEK」写入 `<support>/vault/atlas_vault.key`（JSON），`vault_meta.kdf_salt` 仅作诊断留存。
2. **恒定工作量解锁**：`VaultManager.unlock` 对所有存在的信封各执行一次完整 Argon2id + GCM，命中与否都跑完，再决定路由（防时序侧信道）。
3. **伪装金库命名中立化**：`atlas_vault_2.db` / `atlas_vault_2.key`，界面与生物识别弹窗统一显示「Atlas 金库」，不暴露当前所在金库。
4. **SQLCipher 走 sqlite3 hooks + GitHub 镜像**：`url_pattern` 指向 `gh-proxy.com`，下载内容仍由包内 sha256 校验（ADR-003）。
5. **Material 入口**：全项目 `package:material_ui/material_ui.dart`（ADR-004）。
6. **数据库在后台 isolate**：`NativeDatabase.createInBackground`，锁定时 `close()` 并销毁 DEK。
7. **Git 已初始化**：用户确认后执行 `git init`，Phase 0+1 为首个提交 `855ea75`；此后每个 Phase 结束创建独立提交。
8. **近白画布上的着色器策略**：加光（`BlendMode.plus`）在 `#F4F8FB` 上几乎不可见，改为「仅在触摸水波与陀螺仪光带处叠加冷调折射色」；水波以 `exp(-dist*5.5)` 快速衰减，抬手后把 `uTouch` 移出卡片，表面回到干净玻璃态（ADR-016）。
9. **焦点层双层绘制**：内容之下强度 1.0、内容之上强度 0.28（仅掠过输入框/按钮表面），既能看到玻璃反射，又不损害文字对比度（ADR-017）。
10. **QA 截图开关**：`--dart-define=ATLAS_ALLOW_SCREENSHOTS=true` 仅在 debug 构建生效，且 `FLAG_SECURE` 关闭**只作用于当前会话、不再持久化**，避免污染后续构建（ADR-018）。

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

### 9.1 Phase 2 验收证据

| 项目 | 结果 |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **0 issue** |
| `flutter test` | **18/18 通过**（新增 Ambient Tint、排版等宽数字、玻璃卡片静态/聚焦降级） |
| 着色器编译 | `build/.../flutter_assets/shaders/liquid_glass.frag` 产物存在，APK 构建通过 |
| 着色器运行 | logcat：`Atlas: liquid_glass shader ready`；无 GLSL/Impeller 报错 |
| 动画证据 | 面板区域连续两帧平均通道差 `0.255`，同帧背景区域为 `0`（仅焦点层在动） |
| 视觉验收 | QA 构建截图：晨雾画布、玻璃面板、触摸点局部冰蓝光晕、文字清晰；`ATLAS_ALLOW_SCREENSHOTS` 仅用于该次构建 |
| 防截屏回归 | 恢复普通构建后 `adb screencap` 再次全黑（9 KB），确认截图开关不持久化 |

### 9.2 Phase 3 验收证据

| 项目 | 结果 |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **0 issue** |
| `flutter test` | **33/33 通过**（新增卡包仓储 CRUD、脱敏/强度、枚举往返、编辑页布局回归） |
| APK 构建 | 成功；原生服务在 `dumpsys package` 中带正确权限注册 |
| 真机建卡 | 应用选择器 → 手动输入 → 保存，卡包出现 GitHub 卡片（玻璃徽章 G、独立密码徽章、`oc****at`） |
| 聚焦与翻转 | 聚焦页按 1.586:1 展示；轻点后背面显示完整账号、密码掩码、复制按钮 |
| 复制倒计时 | 点击复制出现薄荷色环形 `29` 秒倒计时，30 秒后自动清理剪贴板 |
| 自动填充/磁贴 | `AtlasAutofillService`（BIND_AUTOFILL_SERVICE）与 `AtlasQuickTileService`（BIND_QUICK_SETTINGS_TILE）均已注册 |
| 防截屏 | 普通构建 `screencap` 全黑（9087 B），QA 构建可截图 |

### 9.3 Phase 4 验收证据

| 项目 | 结果 |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **0 issue** |
| `flutter test` | **52/52 通过**（新增 RFC 6238 向量、密码生成器、星图二跳/孤岛/布局/命中） |
| 星图渲染 | 真机出现双环、星尘、通行证恒星与应用行星 |
| 绑定与核销 | 绑定 GitHub 小号后出现发光贝塞尔边；勾选核销后连线由琥珀金变薄荷青，状态转「待迁移」 |
| 三视图壳 | 底部玻璃岛可在卡包 / 星图 / 工具之间切换 |
| 工具页 | 密码生成器 20 位、熵 131 bit「极高」；2FA 标签页可用（RFC 向量单测覆盖） |

---

### 9.4 Phase 5 验收证据（真机 SM G9900 / Android 15）

| 项目 | 结果 |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **0 issue** |
| `flutter test` | **63/63 通过**（新增备份往返、Air-Bridge 回环、CSV、审计评分） |
| 晴雨表 | 2 账号 / 2 待整改：87 分「多云」，列出复用密码×2、三无孤岛×2；截图 `wiki/assets/phase5-elevation.png` |
| 安全中心 | 备份/恢复、CSV、闪传、应急卡、快照 5/5；截图 `wiki/assets/phase5-security-center.png` |
| 导出 `.atlas` | SAF 保存成功，109,772 B，头 5 字节 `41 54 4C 53 01`（`ATLS` + v1） |
| 错误口令 | 提示「备份口令不正确」，不锁定、不改库 |
| 恢复备份 | 确认 → 口令 → 文件替换 → 进程 PID 28452→28713 重启 → 解锁页；解锁后恢复前新增的临时卡片消失，仅剩备份内 2 张 |
| 自动快照 | 每次锁定生成 `vault/snapshots/atlas_<ts>.db(.key)`，第 6 份落盘时裁剪最旧，始终 ≤5 份 |
| 自动锁定 | 退到后台 65s 回来：解锁页显示「已因超时自动锁定」，且 Air-Bridge 子页面被弹回根路由 |
| Air-Bridge | 接收方展示 Base64Url 配对码（IP/端口/X25519 公钥）；回环单测加密传输通过；截图 `wiki/assets/phase5-airbridge.png` |
| 应急卡 PDF | SAF 生成成功（取消保存，PDF 构建单测级验证） |
| 小组件 | `dumpsys package` 确认 `AtlasWidgetProvider` / `AtlasWideWidgetProvider` 与 2×2/4×2 元数据已注册；未在启动器内完成拖放验收 |
| APK | `flutter build apk --debug` 成功 |

---

### 9.5 Phase 6 验收证据

| 项目 | 结果 |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **0 issue** |
| `flutter test` | **63/63 通过** |
| `flutter build apk --debug` | 成功，226,155,700 B；`app-debug.apk` |
| `flutter build apk --profile` | 成功，97.2 MB（用于帧分析） |
| FLAG_SECURE 回归 | 普通构建 `adb screencap` 9,087 B 纯黑；竖屏锁定后旋转设置仍为 `ROTATION_0` |
| 数据库密文 | 库头 16B `3c e0 dc 2d …`，非 SQLite 明文 |
| 备份密文 | 109,772 B 文件 ASCII 扫描无 `atlas_demo` / 口令 / JSON 字段 |
| 恢复端到端 | PID 28452 → 28713，解锁后仅剩备份内 2 张卡 |
| 工具链隔离 | 项目内 `.mcp.json`、`.claude/skills`、`.cursor/*`；`~/.claude`、`~/.cursor`、`~/.trae` 均不存在 |
| 六维报告 | `doc/AUDIT_REPORT.md`：安全 A / 性能 B+（条件）/ 美学 A- / 权限 A / 工具链 A / 容错 A-；修复 8 项 |
| 性能限制 | 测试屏 `renderFrameRate 60.000004`，120 fps 无法在本环境验证（R24） |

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
| R9 | 近白背景下加光着色器不可见 | ✅ 已解决 | 改为局部冷调折射带（ADR-016） |
| R10 | QA 截图开关可能遗留关闭防截屏 | ✅ 已解决 | 关闭仅当次会话生效，不落盘（ADR-018），并已回归验证 |
| R11 | 聚焦态双层着色器在低端机的开销 | ⚠️ 待压测 | Phase 6 用 profile 模式测 FrameTiming；必要时把上层强度层降为静态渐变 |
| R12 | 背面 3D `Transform` 下无障碍语义坐标偏移 | ⚠️ 已知 | 视觉与点击正常；TalkBack 定位可能偏移，Phase 6 评估改用 2D 翻转或显式 Semantics |
| R13 | Autofill 与速查磁贴仅完成注册验证 | ⚠️ 未端到端 | 需用户在系统设置中启用 Atlas 自动填充/添加磁贴后复测 |
| R14 | 多小号扇形展开仅代码路径验证 | ⚠️ 未真机 | 模拟器仅建 1 个账号；Phase 6 补第二小号验收 |
| R15 | 模拟器可枚举应用很少 | ℹ️ 环境限制 | 手动输入路径已覆盖；真机图标提取由 PackageManager 桥保证 |
| R16 | 2FA 暂不支持摄像头扫码 | ⚠️ 待补 | 已支持 Base32 手动录入与 `otpauth://` 链接解析；扫码需引入相机依赖，Phase 5 评估 |
| R17 | 星图长按脉冲仅一轮验证 | ⚠️ 部分 | 逻辑与抽屉已验证；3 圈脉冲视觉需真机慢动作确认 |
| R18 | Drift 在查询流活跃时 `close()` 偶发长时间不返回 | ⚠️ 已降级 | 锁定用 3s 超时兜底；恢复备份改为替换文件后 `atlas/app.restart` 重启进程（ADR-019） |
| R19 | 桌面小组件未在启动器内拖放验收 | ⚠️ 未端到端 | 已确认 Provider/元数据注册与 RemoteViews 编译；需真机启动器手动添加复测 |
| R20 | Air-Bridge 用手动配对码而非扫码 | ℹ️ 设计裁决 | 不引入相机权限（ADR-020）；协议已具备，扫码仅作为输入方式待补 |
| R21 | 应急恢复卡字段为英文 | ℹ️ 设计裁决 | `pdf` 内置 Helvetica，无中文字形；二维码不含主密码（ADR-022） |
| R22 | CDN 公告默认关闭，图标包同步未实现 | ℹ️ 设计裁决 | `ATLAS_CDN_MANIFEST` 未注入即完全离线；图标仍走本机 PackageManager（ADR-023） |
| R23 | 快照只在锁定后生成 | ℹ️ 已裁决 | 进程被杀会丢失上次锁定后的改动；跨设备真源仍是 `.atlas` 备份（ADR-019） |
| R24 | 120 fps 未在目标刷新率验证 | ⚠️ 待复测 | 测试屏仅 60Hz；设计上无模糊/持续动画，需 120Hz 真机 profile + FrameTiming |

---

## 11. 变更日志

| 日期 | Phase | 变更 |
| :--- | :--- | :--- |
| 2026-11-28 | 0 | 建立账本；登记工具链、命名裁决、依赖目标版本、风险 R1–R5 |
| 2026-11-28 | 1 | 落地 SQLCipher 加密库与双金库密钥体系、SecureBuffer、剪贴板守卫、FLAG_SECURE、初始化/解锁/卡包骨架；真机验收通过；补充 R6–R8 |
| 2026-11-28 | 2 | 建立排版/动效/Ambient Tint 令牌；`liquid_glass.frag`（水波 + 陀螺仪扫光）落地并在真机加载；`LiquidGlassCard` 双层玻璃；晨雾画布；修复截图开关持久化缺陷；补充 R9–R11 |
| 2026-11-29 | 3 | 卡包堆叠/聚焦、3D 翻转、多小号、应用选择器、自动填充缓存、速查磁贴 |
| 2026-11-29 | 4 | 星图双环/二跳爆炸半径/核销、TOTP、密码生成器、工具页；补充 R12–R17 |
| 2026-11-29 | 5 | `.atlas` 加密备份/恢复、CSV 导入、应急卡 PDF、Air-Bridge、晴雨表、5 份滚动快照、2×2/4×2 小组件、CDN 公告；修复锁定时 Drift 关闭卡死与恢复后页面残留；补充 R18–R23 |
| 2026-11-29 | 6 | 六维审计与 8 项修复（快照时序、close 超时、恢复重启、Overlay 遮罩、根路由弹栈、释放幂等、SAF 64MiB、竖屏锁定）；生成 `AUDIT_REPORT.md`；补 R24 |
| 2026-11-29 | 3 | 卡包数据层与仓储、堆叠/聚焦/翻转、多小号胶囊、编辑表单、三级 Logo；PackageManager 桥、AutofillService、速查磁贴与透明浮窗；真机建卡与复制倒计时验收；补充 R12–R15 |
| 2026-11-29 | 4 | 双环星图与冲击波半径、换号核销清单、通行证 CRUD 与绑定；RFC 6238 TOTP、密码生成器、三视图主壳；真机验证连线与核销变色；补充 R16–R17 |
