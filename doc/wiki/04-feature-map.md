# 04 · 功能地图

> 权威来源：`doc/atlas.md` §4（F1–F6）。本页把需求映射到路由、模块与数据依赖，避免跨 Agent 接口错位。

## 1. 路由表

| 路由 | 页面 | Phase | 数据依赖 |
| :--- | :--- | :--- | :--- |
| `/unlock` | 解锁页（A 字呼吸 + BiometricPrompt + 主密码键盘） | 1 ✅ | `vault_meta`、Keystore、密钥信封 |
| `/setup` | 初始化向导（设主密码 → 设伪装密码 → 生物识别 → 备份目录） | 1 ✅ | `vault_meta`、密钥信封 |
| `/wallet` | 卡包主页（堆叠 / 轮播双态） | 3（Phase 1 已提供骨架 ✅） | `app_groups` + `account_entries` |
| `/wallet/card/:id` | 聚焦卡详情（翻转背面） | 3 | 同上 + `totp` |
| `/constellation` | 账号星图 | 4 | passports + groups + links |
| `/elevation` | 安全晴雨表 | 4/5 | 派生指标 |
| `/settings` | 设置与安全中心 | 1/5 | `vault_meta` |
| `/settings/backup` | `.atlas` 导出/恢复、SAF、CSV | 5 | 备份模块 |
| `/settings/emergency-card` | A4 应急恢复卡预览/导出 | 5 | `pdf` |
| `/tools/generator` | 强密码生成器 | 4 | 无 |
| `/tools/authenticator` | 2FA 列表（可选独立入口） | 4 | `totp_secret` |

## 2. 功能 → 模块

### F1 解锁与应急恢复卡
* `lib/features/unlock/`：`UnlockPage`、`MasterPasswordField`、`BiometricGate`。
* `lib/core/security/`：`VaultUnlockService`、`VaultSession`、`SecureBuffer`。
* `lib/core/backup/emergency_card_pdf.dart`：A4 PDF（恢复二维码 + 提示栏 + 保管指引）。

### F2 卡包与 Logo 引擎
* `lib/features/wallet/presentation/`：`WalletPage`（堆叠）、`CardFocusPage`（聚焦/翻转/扇形）、`BankCardFront`、`FlipBankCard`、`EditAccountPage`、`AppPickerPage`。
* `lib/features/wallet/domain/`：`AppGroupRow`、`AccountEntryRow`、`AuthMethod`。
* `lib/core/platform/`：`InstalledAppsBridge`（PackageManager）。
* Logo 三级：本机图标（`appIconProvider`）→ 品牌色徽章（`brand_color_pack.dart`）→ 玻璃首字母徽章（`MonogramBadge`）。

![卡包主视图](assets/phase3-wallet.png)

![卡片背面与复制倒计时](assets/phase3-card-back.png)

### F3 星图与核销
* `lib/features/constellation/`：`ConstellationPage`、`ConstellationPainter`、`ConstellationGraph`、`ConstellationLayout`、`_PassportPanel`、`_MigrationSheet`、`PassportEditorSheet`。
* Repository：`ConstellationRepository`（三流合并 + 写操作）。

![星图与核销变色](assets/phase4-constellation.png)

### F4 密码生成器与 2FA
* `lib/features/authenticator/`：`ToolsPage`、`PasswordGeneratorPanel`、`AuthenticatorPanel`。
* `lib/core/security/totp.dart`：RFC 6238（HMAC-SHA1，30s，6 位，3+3 分组）。

![密码生成器](assets/phase4-tools.png)

### F5 晴雨表
* `lib/features/elevation/`：`ElevationPage`、`WeatherCard`、`RemediationQueue`。
* `lib/features/elevation/domain/security_auditor.dart`：复用/弱密码/超期/单点/孤岛五类扫描。

### F6 小组件与速查
* `android/.../widget/AtlasWidgetProvider.kt`、`res/xml/atlas_widget_2x2.xml`、`atlas_widget_4x2.xml`。
* `android/.../tile/AtlasQuickTileService.kt` + `QuickOverlayActivity.kt`。
* `lib/core/platform/home_widget_bridge.dart`：推送脱敏载荷。

## 3. Provider 命名蓝图（Phase 3/4 落地时登记到账本）

| 名称 | 类型 | 说明 |
| :--- | :--- | :--- |
| `vaultSessionProvider` | `Notifier<VaultSessionState>` | 锁定/解锁、DEK 句柄 |
| `vaultDatabaseProvider` | `Provider<VaultDatabase>` | 依赖 session，锁定即 dispose |
| `walletGroupsProvider` | `StreamProvider<List<AppGroup>>` | 卡包流 |
| `groupAccountsProvider(groupId)` | `StreamProvider.family` | 小号流 |
| `constellationProvider` | `FutureProvider<ConstellationGraph>` | 单条聚合 |
| `migrationQueueProvider(passportId)` | `StreamProvider` | 核销清单 |
| `elevationReportProvider` | `FutureProvider<SecurityReport>` | 晴雨表 |
| `clipboardGuardProvider` | `Provider<ClipboardGuard>` | 30s 清理 |
| `appLockProvider` | `Notifier<LockState>` | 前台/后台与自动锁 |

## 4. 关键用户旅程（验收脚本）

1. **首启**：设主密码（强度条）→ 设伪装密码 → 生物识别 → 选备份目录 → 进入空卡包（引导新建）。
2. **新建账号**：`+` → 选本机 App → 自动带出图标/包名 → 选登录方式 → 填账号密码（可用生成器）→ 可选绑通行证 → 保存 → 卡片入栈顶。
3. **多小号**：同一 App 再建 → 卡右上胶囊变 `2 账号 ▾` → 左滑切换 → 长按扇形展开对比。
4. **查密码**：点卡翻转 → 复制密码 → 环形 30s 倒计时 → 到期剪贴板自动清空。
5. **换号**：星图点手机号 → 模拟换号 → 抽屉列出受影响 App → 逐个勾选 → 连线琥珀→薄荷 → 全部核销后通行证可归档。
6. **备份**：安全中心导出 `.atlas`（独立口令）→ 改数据 → 恢复 → 数据回到导出点；错口令必须拒绝且不破坏现库。

## 5. 与 PRD 的显式取舍

* 伞形「卡片轮播模式」保留，但默认进入堆叠；切换状态持久化在 `vault_meta`（新增列时记 ADR）。
* 2FA 独立页面用于管理列表，编辑仍走账号编辑页内嵌。
* CSV 导入仅映射到「待整理通行证」池，不自动创建通行证（避免误绑）。
