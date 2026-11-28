# 05 · 原生桥接

> 权威来源：`.claude/skills/atlas-android-native/SKILL.md`。通道名一经登记不得改名；新增须先改本页。

## 1. 通道总表

| Channel | 类型 | 方法 / 事件 | Dart 封装 |
| :--- | :--- | :--- | :--- |
| `atlas/security` | MethodChannel | `setFlagSecure`、`isFlagSecureEnabled`、`copySensitive`、`clearClipboardIfMatches`、`clearClipboard`、`isBiometricAvailable`、`authenticate`、`wrapDekForBiometric`、`unwrapDekWithBiometric`、`hasBiometricDek`、`forgetBiometricDek`、`moveToBackground` | `SecurityBridge` |
| `atlas/packages` | MethodChannel | `listInstalledApps(includeSystem)`、`loadIcon(packageName, sizePx)`、`currentForegroundPackage` | `InstalledAppsBridge`（Phase 3） |
| `atlas/lifecycle` | EventChannel | `onAppBackgrounded`、`onAppForegrounded`（原生 `onStop` / `onStart` 触发） | `LifecycleBridge` |
| `atlas/autofill` | MethodChannel | `updateCache(entries)`、`clearCache` | `AutofillBridge`（Phase 3） |
| `atlas/files` | MethodChannel | `openDocument(mimeType)`、`createDocument(fileName, mimeType, bytes)`（SAF，无存储权限） | `FilesBridge`（Phase 5） |
| `atlas/app` | MethodChannel | `restart`（恢复备份后重启进程，释放旧库句柄与内存密钥） | `AppBridge`（Phase 5） |

> 计划中的 `atlas/quick_tile` 与 `atlas/home_widget` 通道未落地：速查浮窗与桌面小组件直接读取进程内 `AutofillCache`，不经过 Dart 往返，也不落盘任何载荷。

约定：
* 所有方法返回 `Future<Map<String, Object?>>`，统一 `{ok: bool, data: ..., error: {code, message}}`。
* Dart 侧遇到 `MissingPluginException` / `PlatformException` 必须降级（生物识别不可用 → 仅密码；图标取不到 → Monogram）。
* 禁止在通道上传送 DEK、明文密码、TOTP secret。锁屏内容一律由 Dart 解密后直接写剪贴板。

## 2. Kotlin 组件

| 文件 | 职责 |
| :--- | :--- |
| `MainActivity.kt` | 继承 `FlutterFragmentActivity`（BiometricPrompt 需要 FragmentActivity 宿主）；注册通道、`FLAG_SECURE`、生命周期转发、`setRecentsScreenshotEnabled(false)` |
| `security/SecurityBridge.kt` | 防截屏开关（仅当前会话生效，不持久化）、剪贴板敏感标记（`android.content.extra.IS_SENSITIVE`）、BiometricPrompt 封装 |
| `security/BiometricKeyStore.kt` | Keystore AES-256-GCM（`atlas_dek_wrap_v1`，`AUTH_BIOMETRIC_STRONG`，新增指纹即失效）；落盘 `[1B 版本][12B IV][CT‖Tag]` |
| `packages/InstalledAppsBridge.kt` | `PackageManager` 列表 + 图标 PNG 缓存 |
| `autofill/AtlasAutofillService.kt` | 系统自动填充 |
| `autofill/AutofillCache.kt` | 进程内账号缓存（解锁推送、锁定清空） |
| `tile/AtlasQuickTileService.kt` | 通知栏磁贴 |
| `tile/QuickOverlayActivity.kt` | 透明 Activity + 鉴权 + 迷你卡 |
| `files/FilesBridge.kt` | SAF `ACTION_OPEN_DOCUMENT` / `ACTION_CREATE_DOCUMENT`，读写均流式限制大小 |
| `platform/AppBridge.kt` | `atlas/app.restart`：重启 Activity 并退出旧进程 |
| `widget/AtlasWidgetProvider.kt` | 2×2 / 4×2 小组件，读取 `AutofillCache`，脱敏渲染，点击行打开速查浮窗 |

## 3. 权限与清单

```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>
<uses-permission android:name="android.permission.INTERNET"/>
<!-- 可选：POST_NOTIFICATIONS（Android 13+，仅用于速查磁贴提示） -->
```

* `android:allowBackup="false"`、`android:fullBackupContent="false"`、`android:dataExtractionRules="@xml/data_extraction_rules"`（排除 `databases/`、`files/app_icons/`、`files/backups/`）。
* 可见性用 `<queries>` 声明 LAUNCHER intent，默认不申请 `QUERY_ALL_PACKAGES`。
* `minSdk = 29`、`targetSdk = 35`（跟随 Flutter 默认；如需 36 另行验证）。
* `usesCleartextTraffic = false`。

## 4. AutofillService 行为

1. 解析 `AssistStructure`，收集用户名/密码字段（`autofillHints` + `inputType`）。
2. 金库未解锁 → 返回空响应；已解锁 → 按包名匹配内存缓存 `AutofillCache`。
3. 命中多小号时返回多个数据集（上限 5），标题为「别名 · 脱敏账号」。
4. 只填用户名与密码；`onSaveRequest` 明确不接管，避免系统回写明文。
5. 缓存仅存在于进程内：Dart 解锁后 `atlas/autofill.updateCache` 推送，锁定时 `clearCache`。

## 5. Quick Tile / Overlay

* `TileService.onClick()` → `startActivityAndCollapse(QuickOverlayActivity)`。
* Overlay：透明主题、`FLAG_SECURE`、先 `BiometricPrompt`；通过后读取进程内 `AutofillCache` 前 6 条，点击复制。
* 复制在原生完成（仅从内存取值），并安排 30 秒后按内容比对清空剪贴板。

## 6. 桌面小组件

* `2×2`：标题 + 账号数 + 最多 2 条脱敏账号；`4×2`：左侧标题/提示 + 右侧最多 3 条。
* 数据源：进程内 `AutofillCache`（与自动填充共用）。进程被杀或金库锁定时小组件显示「已锁定」，不残留任何可读凭据。
* 刷新：`AutofillBridge` 的 `updateCache` / `clearCache` 调用 `AtlasWidgetRefresher.refresh`，向两个 Provider 广播 `APPWIDGET_UPDATE`。
* 点击：任意行 → `QuickOverlayActivity`（透明 + `FLAG_SECURE` + `BIOMETRIC_STRONG`）；点击标题/提示 → 主 App。

## 7. 通道版本演进

新增方法必须在 Dart 侧先做 `MissingPluginException` 降级，再合并原生实现；删除方法需保留一个 Phase 的兼容期并在 `06-decision-log.md` 记录。
