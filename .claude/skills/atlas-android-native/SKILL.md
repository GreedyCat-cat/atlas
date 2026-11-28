---
name: atlas-android-native
description: Atlas Android 原生桥接契约（MethodChannel/EventChannel）、FLAG_SECURE、后台模糊遮罩、PackageManager 图标、AutofillService、通知栏速查 Tile、桌面小组件。涉及 android/app/src/main/kotlin、lib/core/platform 时必读。
---

# Atlas Android Native Contract

## 1. 通道命名（唯一真名，禁止另起别名）

| Channel | 类型 | 方法 / 事件 |
| :--- | :--- | :--- |
| `atlas/security` | MethodChannel | `setFlagSecure(enabled)`、`isFlagSecureEnabled`、`copySensitive(text)`、`clearClipboardIfMatches(text)`、`clearClipboard`、`isBiometricAvailable`、`authenticate(reason)`、`wrapDekForBiometric(vaultId, dek)`、`unwrapDekWithBiometric(vaultId, reason)`、`hasBiometricDek(vaultId)`、`forgetBiometricDek(vaultId)`、`moveToBackground` |
| `atlas/packages` | MethodChannel | `listInstalledApps(includeSystem)`, `loadIcon(packageName, sizePx)`, `currentForegroundPackage` |
| `atlas/lifecycle` | EventChannel | `backgrounded`（onStop 触发）、`foregrounded`（onStart 触发） |
| `atlas/quick_tile` | MethodChannel（由原生 → Dart 发起） | `onTileClicked`, `showOverlayFor(packageName)` |
| `atlas/home_widget` | MethodChannel | `refreshWidgets`, `setWidgetPayload(json)` |

Dart 侧统一封装在 `lib/core/platform/`，每个通道一个 `Platform*Bridge` 类，`MissingPluginException` 必须降级为安全默认值（例如 `isBiometricAvailable → false`），不得崩溃。

## 2. FLAG_SECURE 与防窥

* `MainActivity` 必须继承 `FlutterFragmentActivity`：`androidx.biometric.BiometricPrompt` 需要 FragmentActivity 宿主。
* `configureFlutterEngine` 中 `window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)`，默认开启；通过 `atlas/security.setFlagSecure` 可关闭（仅调试用，release 不暴露 UI 入口）。
* 监听 `onStop` / `onStart`：向 Flutter 发送 `backgrounded` / `foregrounded`；使用 onStop 而非 onPause，避免系统权限弹窗误触发锁定。
* Flutter 侧在 `AppLifecycleState != resumed` 时覆盖液态玻璃模糊遮罩；遮罩使用 `ImageFilter.blur(sigma: 28)` 覆盖全屏一次（此时非滚动场景，允许 blur）。
* `setRecentsScreenshotEnabled(false)`（API 33+）避免任务卡片缩略图泄露。

## 3. PackageManager 与图标缓存

* `listInstalledApps` 必须在后台线程执行，返回 `[{packageName, label, versionName, isSystem}]`，禁止在返回中携带 icon 字节（图标单独按需取）。
* `loadIcon(packageName, sizePx)` 用 `PackageManager.getApplicationIcon` → `Drawable` → `Bitmap` → PNG bytes；结果缓存到 `filesDir/app_icons/<packageName>_<sizePx>.png`，命中缓存直接返回。
* 权限最小化：使用 `<queries><intent><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent></queries>` 声明可见性，**禁止**申请 `QUERY_ALL_PACKAGES`（除非用户显式开启“显示全部应用”，且需在 UI 说明）。
* 缓存文件属于金库敏感资产：备份时由 `lib/core/backup/` 一并加密，退出登录/销毁金库时清除。

## 4. AutofillService

* 服务类 `AtlasAutofillService`，`android:permission="android.permission.BIND_AUTOFILL_SERVICE"`，`android:exported="true"` 且带 `android:label`。
* 仅当金库已解锁（进程内存在有效会话）才返回数据集；未解锁返回空 `FillResponse` 并附带认证 `IntentSender`。
* 匹配策略：优先 `webDomain`，其次包名精确匹配 `app_groups.package_name`；命中多个小号时提供多数据集（标题带 `account_alias`）。
* 数据集只填充 `AUTOFILL_HINT_USERNAME` / `AUTOFILL_HINT_PASSWORD`；2FA 字段不自动填充。

## 5. 通知栏「Atlas 速查」Tile

* `AtlasQuickTileService : TileService`，`android:exported="true"`，`android:icon`，`android:label="Atlas 速查"`。
* 点击行为：`startActivityAndCollapse` 打开透明主题的 `QuickOverlayActivity`（`windowIsTranslucent=true` + `Theme.Translucent.NoTitleBar`），先 `BiometricPrompt` 鉴权，成功后才展示当前前台包名关联卡片；失败直接 finish。
* Overlay 内复制操作写剪贴板并通知 Dart 侧启动 30s 清理计时；原生侧同时安排 `ClipboardManager.clearPrimaryClip()` 兜底（进程被杀也能清）。

## 6. 桌面小组件（2×2 / 4×2）

* `AtlasWidgetProvider : AppWidgetProvider` + `appwidget-provider` XML（`minWidth/minHeight` 对应 2×2、`updatePeriodMillis=0`，仅事件驱动刷新）。
* 数据来源：Dart 侧通过 `atlas/home_widget.setWidgetPayload` 推送**已脱敏**的 JSON（app 名、脱敏账号、icon 路径、条目 id），原生不得直接读数据库。
* 点击复制：`PendingIntent` → `WidgetAuthActivity`（透明）→ `BiometricPrompt` → 成功回调通过 `atlas/home_widget` 请求 Dart 解密并写剪贴板；**禁止**在 `SharedPreferences` 中存放明文密码。
* 小组件 UI 用 `RemoteViews` 实现玻璃观感：圆角白 85% 背景 + 1px 冰蓝描边（`#BAE6FD`），不支持真实模糊。

## 7. 权限与清单红线

* 仅允许：`USE_BIOMETRIC`、`POST_NOTIFICATIONS`（可选）、`INTERNET`（仅 CDN 拉取）。
* 禁止：`READ_SMS`、`READ_CONTACTS`、`QUERY_ALL_PACKAGES`（默认）、`SYSTEM_ALERT_WINDOW`（用 Tile + 透明 Activity 替代）、`READ/WRITE_EXTERNAL_STORAGE`（用 SAF）。
* `android:allowBackup="false"`、`android:fullBackupContent="false"`、`android:dataExtractionRules` 排除金库文件，防止 ADB/云备份泄密。

## 8. 自查清单

- [ ] 新通道是否登记上表并在 Dart 侧有降级实现？
- [ ] 原生是否在未鉴权路径返回过敏感数据？
- [ ] 清单是否新增了非最小权限？
- [ ] 图标缓存路径是否受金库生命周期管理？
