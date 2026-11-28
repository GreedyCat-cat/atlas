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
| `/elevation` | 安全晴雨表（评分天气卡 + 整改队列） | 5 ✅ | 派生指标 |
| `/settings` | 安全中心（备份/恢复/CSV/应急卡/闪传/快照） | 5 ✅ | 备份模块 |
| `/settings/backup` | `.atlas` 导出/恢复（SAF）、CSV 导入 | 5 ✅ | `core/backup`、`FilesBridge` |
| `/settings/emergency-card` | A4 应急恢复卡 PDF | 5 ✅ | `pdf` |
| `/air-bridge` | 局域网面对面闪传 | 5 ✅ | X25519 + AES-256-GCM |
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

### F5 晴雨表与安全中心
* `lib/features/elevation/domain/security_audit.dart`：`SecurityAuditor.analyze(graph)`，输出复用 / 弱密码 / 超 180 天未改 / 单点故障 / 三无孤岛五类问题与 0–100 评分（晴朗 / 多云 / 阴天 / 雷暴）。
* `lib/features/elevation/presentation/elevation_page.dart`：评分天气卡、四格统计、问题列表、可展开整改清单。
* `lib/features/elevation/presentation/security_center_page.dart`：`.atlas` 导出/恢复、浏览器 CSV 导入、A4 应急恢复卡、Air-Bridge、滚动快照。
* `lib/core/backup/atlas_backup_service.dart`：`ATLS + 0x01 + 16B Salt + 12B Nonce + AES-256-GCM`（AAD = magic‖version），载荷含 SQLCipher 库、密钥信封与元信息。
* `lib/core/backup/vault_snapshot_service.dart`：解锁 / 锁定边界 `VACUUM INTO`，连同信封滚动保留 5 份。
* `lib/core/backup/csv_import.dart`：RFC 4180 解析 Chrome/Edge CSV，按应用名合并卡片，密码强度即时评估。
* `lib/core/backup/emergency_card_pdf.dart`：A4 单页，含恢复参考二维码与手写主密码提示栏（不打印明文密钥）。
* `lib/core/sync/cdn_sync.dart`：只读公告清单，`ATLAS_CDN_MANIFEST` 未注入时完全离线。

![晴雨表与整改队列](assets/phase5-elevation.png)

![安全中心与滚动快照](assets/phase5-security-center.png)

![Air-Bridge 配对码](assets/phase5-airbridge.png)

### F6 小组件与速查
* `android/.../widget/AtlasWidgetProvider.kt`：2×2 / 4×2 两种 `AppWidgetProvider`，读取进程内 `AutofillCache`，脱敏渲染，点击行 → `QuickOverlayActivity` 生物识别。
* `android/.../tile/AtlasQuickTileService.kt` + `QuickOverlayActivity.kt`：磁贴 → 透明浮窗 → 鉴权 → 复制并 30s 清理。
* 不落盘任何小组件载荷：应用进程结束后小组件自动回到「已锁定」态。

## 3. Provider 注册实况

| 名称 | 类型 | 说明 |
| :--- | :--- | :--- |
| `vaultControllerProvider` | `NotifierProvider<VaultController, VaultUiState>` | 锁定/解锁、自动锁、快照边界 |
| `vaultDatabaseProvider` | `Provider<VaultDatabase?>` | 锁定即 null |
| `walletGroupsProvider` | `StreamProvider<List<WalletGroup>>` | 卡包流 |
| `constellationGraphProvider` | `StreamProvider<ConstellationGraph>` | 三流合并快照 |
| `securityReportProvider` | `Provider<AsyncValue<SecurityReport>>` | 晴雨表派生 |
| `vaultPathsProvider` / `vaultSnapshotsProvider` | `FutureProvider` | 私有路径 / 快照列表 |
| `cdnManifestProvider` | `FutureProvider<CdnManifest?>` | 未注入公告源时返回 null |
| `clipboardGuardProvider` | `Provider<ClipboardGuard?>` | 30s 清理 |

未落地（不在代码中引用）：`vaultSessionProvider`、`groupAccountsProvider`、`migrationQueueProvider`、`appLockProvider` —— 现有等价能力分别由 `VaultController`、卡包 join 流、星图核销抽屉与生命周期监听承担。

## 4. 关键用户旅程（验收脚本）

1. **首启**：设主密码（强度条）→ 设伪装密码 → 生物识别 → 选备份目录 → 进入空卡包（引导新建）。
2. **新建账号**：`+` → 选本机 App → 自动带出图标/包名 → 选登录方式 → 填账号密码（可用生成器）→ 可选绑通行证 → 保存 → 卡片入栈顶。
3. **多小号**：同一 App 再建 → 卡右上胶囊变 `2 账号 ▾` → 左滑切换 → 长按扇形展开对比。
4. **查密码**：点卡翻转 → 复制密码 → 环形 30s 倒计时 → 到期剪贴板自动清空。
5. **换号**：星图点手机号 → 模拟换号 → 抽屉列出受影响 App → 逐个勾选 → 连线琥珀→薄荷 → 全部核销后通行证可归档。
6. **备份**：安全中心导出 `.atlas`（独立口令）→ 改数据 → 恢复 → 数据回到导出点；错口令必须拒绝且不破坏现库。
7. **晴雨表**：制造复用密码 / 弱密码 / 孤岛 → 评分下降并出现对应问题卡 → 点「一键整改」按严重度排队处理。
8. **闪传**：A 机「开始接收」展示配对码 → B 机粘贴码并选 `.atlas` → A 机收到后可直接恢复。
9. **小组件**：桌面添加 2×2 / 4×2 → 解锁后显示脱敏账号 → 点击行弹出系统生物识别 → 验证后展示速查浮窗。

## 5. 与 PRD 的显式取舍

* 伞形「卡片轮播模式」保留，但默认进入堆叠；切换状态持久化在 `vault_meta`（新增列时记 ADR）。
* 2FA 独立页面用于管理列表，编辑仍走账号编辑页内嵌。
* CSV 导入仅映射到「待整理通行证」池，不自动创建通行证（避免误绑）。
