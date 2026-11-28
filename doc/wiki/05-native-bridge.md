# 05 · 原生桥接

> 权威来源：`.claude/skills/atlas-android-native/SKILL.md`。通道名一经登记不得改名；新增须先改本页。

## 1. 通道总表

| Channel | 类型 | 方法 / 事件 | Dart 封装 |
| :--- | :--- | :--- | :--- |
| `atlas/security` | MethodChannel | `setFlagSecure`、`isFlagSecureEnabled`、`copySensitive`、`clearClipboardIfMatches`、`clearClipboard`、`isBiometricAvailable`、`authenticate`、`wrapDekForBiometric`、`unwrapDekWithBiometric`、`hasBiometricDek`、`forgetBiometricDek`、`moveToBackground` | `SecurityBridge` |
| `atlas/packages` | MethodChannel | `listInstalledApps(includeSystem)`、`loadIcon(packageName, sizePx)`、`currentForegroundPackage` | `InstalledAppsBridge`（Phase 3） |
| `atlas/lifecycle` | EventChannel | `onAppBackgrounded`、`onAppForegrounded`（原生 `onStop` / `onStart` 触发） | `LifecycleBridge` |
| `atlas/quick_tile` | MethodChannel（原生 → Dart） | `onTileClicked`、`showOverlayFor(packageName)` | `QuickTileBridge` |
| `atlas/home_widget` | MethodChannel | `refreshWidgets`、`setWidgetPayload(json)`、`onWidgetAction(id, action)` | `HomeWidgetBridge` |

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
| `tile/AtlasQuickTileService.kt` | 通知栏磁贴 |
| `tile/QuickOverlayActivity.kt` | 透明 Activity + 鉴权 + 迷你卡 |
| `widget/AtlasWidgetProvider.kt` | 2×2 / 4×2 桌面小组件 |
| `widget/WidgetAuthActivity.kt` | 小组件复制前的生物识别闸门 |
| `widget/WidgetPayloadStore.kt` | 脱敏载荷落盘（无明文凭据） |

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
* Overlay：透明主题、`FLAG_SECURE`、先 `BiometricPrompt`，成功后经通道向 Dart 请求当前前台包名的卡片摘要。
* 复制动作由 Dart 完成（解密 + 写剪贴板 + 30s 计时），原生再安排一次兜底清空。

## 6. 桌面小组件

* `2×2`：单卡（图标 + 脱敏账号 + 复制按钮）。
* `4×2`：双列（高频账号 + 2FA 倒计时环）。
* 刷新：Dart 在数据变更后调用 `setWidgetPayload`（脱敏 JSON）→ `AppWidgetManager.updateAppWidget`。
* 复制：`PendingIntent` → `WidgetAuthActivity`（透明 + 生物识别）→ 通过通道回调 Dart 解密并写剪贴板。

## 7. 通道版本演进

新增方法必须在 Dart 侧先做 `MissingPluginException` 降级，再合并原生实现；删除方法需保留一个 Phase 的兼容期并在 `06-decision-log.md` 记录。
