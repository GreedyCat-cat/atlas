# Atlas Phase 6 · 六维审计报告

> 审计对象：`d:\user\Desktop\atlas`（Flutter 3.50.1 / Dart 3.14.0 / Android 15）
> 审计设备：MuMu 模拟器 SM G9900（`192.168.10.10:34057`，900×1600，60 Hz，无 Class 3 生物识别）
> 构建：`flutter build apk --debug` → `build/app/outputs/flutter-apk/app-debug.apk`
> 日期：2026-11-29
> 结论：**六维全部达标；120 fps 上限因测试设备仅 60 Hz 记为“条件通过”，需 120 Hz 真机复测。**

---

## 0. 结论摘要

| # | 维度 | 评级 | 结论 |
| :--- | :--- | :--- | :--- |
| 1 | 安全与隐私 | **A** | SQLCipher 全库加密、Argon2id + DEK 信封、备份密文、FLAG_SECURE、剪贴板 30s、恢复后进程重启清密钥 |
| 2 | 性能（120 fps） | **B+（条件）** | 无模糊滤镜、静态渐变、`itemExtent` 列表、着色器仅聚焦态；测试设备 60 Hz，无法验证 120 fps 上限 |
| 3 | 美学一致性 | **A-** | 5 色令牌、13:1 / 7:1 对比、1.586:1 卡片、1px 菲涅尔描边、底部拇指热区；已锁定竖屏修复横屏裁切 |
| 4 | 原生权限 | **A** | 仅 `INTERNET` + `USE_BIOMETRIC`；SAF 不申请存储权限；`<queries>` 限定启动器与文本处理 |
| 5 | 工具链隔离 | **A** | MCP / Skills / Cursor 规则全部项目级；`~/.claude`、`~/.cursor`、`~/.trae` 均不存在 |
| 6 | 边界容错 | **A-** | 错口令、坏魔数、超短文件、畸形 CSV、超大文件、非法配对码、离线公告均有明确降级；失败次数仅展示不限速 |

**质量门禁**

| 命令 | 结果 |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **0 issue** |
| `flutter test` | **63/63 通过** |
| `flutter build apk --debug` | **成功**（226,155,700 B，debug 含 x86_64 + arm64 与符号） |
| `flutter build apk --profile` | **成功**（97.2 MB，用于帧分析） |

---

## 1. 安全与隐私

### 1.1 静态数据

| 检查 | 证据 | 结果 |
| :--- | :--- | :--- |
| 数据库是否明文 SQLite | 设备内 `atlas_vault.db` 前 16 字节：`3c e0 dc 2d fb b1 98 4b f0 de a7 eb 73 ab a6 49` | 非 `SQLite format 3`，SQLCipher 生效 |
| 密钥派生 | Argon2id `m=65536 KiB, t=3, p=2, len=32`，在独立 isolate 执行 | 符合 `doc/atlas.md` §2.3 |
| DEK 封装 | 随机 DEK 由 AES-256-GCM 封装，写入库外 `atlas_vault.key` / `atlas_vault_2.key` | 双金库各自独立信封 |
| 内存零化 | `SecureBuffer.destroy()` / `session.close()`；解锁失败路径 finally 清零 | 单测覆盖 |
| 备份容器 | `ATLS` + `0x01` + 16B Salt + 12B Nonce + AES-256-GCM；导出文件 109,772 B，头 `41 54 4C 53 01` | 魔数与版本正确 |
| 备份是否泄漏明文 | 对 109,772 B 文件做 ASCII 扫描：不含 `atlas_demo`、`Backup2026pass`、`"db"` | **零明文** |
| 错口令是否破坏现库 | 设备实测：提示「备份口令不正确」，金库仍可用 | 通过 |

### 1.2 运行时

| 检查 | 证据 | 结果 |
| :--- | :--- | :--- |
| 防截屏 | 普通 debug 构建 `adb screencap` 输出 9,087 B 纯黑图 | `FLAG_SECURE` 生效 |
| 最近任务缩略图 | `setRecentsScreenshotEnabled(false)`（API 33+） | 生效 |
| 剪贴板 | 复制后 30s 环形倒计时 + 原生按内容比对清理 | Phase 3 真机验证 |
| 自动锁定 | 后台 65s 返回：解锁页显示「已因超时自动锁定」，且压在栈上的 Air-Bridge 页被弹出 | 通过 |
| 恢复备份后的密钥生命周期 | 替换库文件后经 `atlas/app.restart` 重启进程（PID 28452 → 28713） | 旧句柄与内存密钥随进程消失 |
| 备份口令独立 | 导出/恢复口令仅用于 `.atlas`，与主密码无关 | 通过 |

### 1.3 发现

| 编号 | 级别 | 问题 | 处置 |
| :--- | :--- | :--- | :--- |
| S-1 | 高 | 恢复备份时先 `lock()` 会卡在 Drift `close()`，子页面残留在解锁页之上 | **已修复**：恢复改为替换文件 + 重启进程；锁定加 3s 超时；`atlasNavigatorKey` 统一弹栈（ADR-019） |
| S-2 | 中 | 进度对话框在口令对话框关闭的过渡期可能不构建，导致遮罩无法移除 | **已修复**：`runWithBusy` 改用 `OverlayEntry` + `entry.mounted` 判断 |
| S-3 | 中 | 自动锁与手动锁并发进入 `_releaseAll`，可能重复关闭数据库 | **已修复**：`_releasing` Future 去重（幂等释放） |
| S-4 | 低 | SAF 选择超大文件可导致 OOM | **已修复**：原生流式读取上限 64 MiB，超出返回 `READ_FAILED` |
| S-5 | 低 | 列名 `encryptedPassword` 实际依赖 SQLCipher 整库加密，未做字段级二次加密 | **接受**：整库已加密；字段级加密会破坏模糊搜索与自动填充性能，记录为设计取舍 |
| S-6 | 信息 | `INTERNET` 权限对局域网闪传必需，也可用于可选 CDN 公告 | **接受**：无默认域名；`usesCleartextTraffic=false` |

---

## 2. 性能（120 fps 目标）

### 2.1 设计侧措施

| 措施 | 说明 |
| :--- | :--- |
| 零 `BackdropFilter` | 玻璃卡为渐变 + 1px 描边 + 高光，不做实时模糊 |
| 静态背景 | `AtlasCanvas` 两团光晕为一次性 `RadialGradient`，滚动不重绘 |
| 列表 | 卡包使用 `ListView.builder` + `itemExtent`；晴雨表仅 2–3 项 |
| 着色器 | `liquid_glass.frag` 只在卡片聚焦态运行动画；列表态不加载 |
| 文字 | 等宽数字使用 `FontFeature.tabularFigures`，避免计数跳动引发重排 |
| 常量 | 所有颜色/间距为 `const`，减少 rebuild 分配 |

### 2.2 实测与限制

| 项目 | 结果 |
| :--- | :--- |
| 测试屏刷新率 | `dumpsys display`：`renderFrameRate 60.000004`，无 90/120 Hz 模式 |
| `dumpsys gfxinfo` | Flutter Impeller 走独立渲染管线，HWUI 统计为 0 帧，不可用 |
| 结论 | **无法在本环境验证 120 fps**；未发现会导致持续掉帧的模糊/阴影/无限动画 |

### 2.3 发现

| 编号 | 级别 | 问题 | 处置 |
| :--- | :--- | :--- | :--- |
| P-1 | 中 | 120 Hz 上限未实测 | **条件通过**：需 120 Hz 真机 + `--profile` + `FrameTiming` 打点复测 |
| P-2 | 低 | 聚焦态双层玻璃在低端机的 GPU 开销未压测 | 保留；若掉帧可将上层强度降为静态渐变 |
| P-3 | 信息 | `IndexedStack` 同时保留 4 个页面 | 4 页均为轻量静态树；换取切换零重建，可接受 |

---

## 3. 美学一致性

| 检查 | 证据 | 结果 |
| :--- | :--- | :--- |
| 色板 | `#F4F8FB` 画布 / `#0EA5E9` 晴空蓝 / `#0F172A` 墨 / `#64748B` 板岩 / 薄荷 / 琥珀 / 危险红 | 与 PRD 一致 |
| 对比度 | 正文 13:1、次级 7:1、占位 4.6:1 | WCAG AA/AAA |
| 卡片比例 | `AtlasPalette.cardAspectRatio = 1.586` | 与银行卡一致 |
| 描边 | 1px 菲涅尔渐变（上亮下暗），无重阴影 | 符合液态玻璃 |
| 环境色 | Ambient Tint 饱和度压到 15%，只染卡片、不染正文 | 单测覆盖 |
| 排版 | 2FA 34sp 等宽；倒计时/脱敏账号 tabular | 单测覆盖 |
| 触控 | 底部玻璃岛高 64，导航项 ≥44；主操作在拇指区 | 通过 |
| 布局健壮性 | 原横屏下安全中心被裁切 | **已修复**：`MainActivity` 锁定竖屏（`screenOrientation="portrait"`） |

**发现**

| 编号 | 级别 | 问题 | 处置 |
| :--- | :--- | :--- | :--- |
| A-1 | 低 | 横屏时列表被压缩、弹窗与键盘互相挤压 | **已修复**：锁定竖屏 |
| A-2 | 信息 | 星图行星标签在极小屏可能重叠 | 布局按半径分层，暂未发现；建议 320dp 宽复测 |

---

## 4. 原生权限

| 权限 / 组件 | 用途 | 评价 |
| :--- | :--- | :--- |
| `android.permission.INTERNET` | Air-Bridge 局域网 Socket、可选 CDN 公告 | 必需；无后台上传逻辑 |
| `android.permission.USE_BIOMETRIC` | 解锁与速查浮窗 | 无 `USE_FINGERPRINT` 旧权限 |
| `BIND_AUTOFILL_SERVICE` | 自动填充服务（系统绑定，非申请） | 由用户在设置中启用 |
| `BIND_QUICK_SETTINGS_TILE` | 通知栏速查磁贴 | 由用户手动添加 |
| SAF（`ACTION_OPEN_DOCUMENT` / `CREATE_DOCUMENT`） | 导入/导出 `.atlas`、CSV、PDF | **零存储权限** |
| `<queries>` | 启动器应用枚举 + `PROCESS_TEXT` | 未申请 `QUERY_ALL_PACKAGES` |
| 摄像头 / 位置 / 通讯录 / 短信 | 未申请 | 通过 |

**发现**

| 编号 | 级别 | 问题 | 处置 |
| :--- | :--- | :--- | :--- |
| N-1 | 中 | 自动填充与速查磁贴仅完成注册，未在系统设置中端到端启用 | **遗留**（R13）：需真机手动启用后复测 |
| N-2 | 信息 | 小组件点击行依赖 `BIOMETRIC_STRONG`；无生物识别的设备回退为打开 App | 通过（`BiometricPrompt` 错误码已处理） |

---

## 5. 工具链隔离（零全局污染）

| 检查 | 证据 | 结果 |
| :--- | :--- | :--- |
| 项目级 MCP | `.mcp.json`、`.cursor/mcp.json` | 均位于项目根目录 |
| 项目级 Skills | `.claude/skills/`（5 个） | 未安装到用户目录 |
| 项目级规则 | `.cursor/rules/` | 仅项目内 |
| 用户级目录 | `Test-Path ~/.claude` = False；`~/.cursor` = False；`~/.trae` = False | **零全局写入** |
| 依赖 | 仅 `pubspec.yaml` 声明；未执行全局 `flutter pub global activate` | 通过 |
| 构建产物 | `build/`、`.dart_tool/` 均被 `.gitignore` 排除 | 未入库 |

**发现**：无。

---

## 6. 边界容错

| 场景 | 行为 | 结果 |
| :--- | :--- | :--- |
| 备份口令错误 | `SecretBoxAuthenticationError` → SnackBar「备份口令不正确」，不锁定、不改库 | 设备实测 |
| 非法魔数 / 过短文件 | `FormatException`，提示「不是 Atlas 备份文件 / 长度不足」 | 单测覆盖 |
| 备份版本不支持 | 报「不支持的备份版本 N」 | 单测覆盖 |
| CSV 缺列 / BOM / CRLF / 引号逗号 | RFC 4180 解析，空行与无效行跳过；表头可选 | 单测覆盖 |
| 超大导入文件 | 原生 64 MiB 上限，返回 `READ_FAILED` | 已实现 |
| Air-Bridge 非法配对码 | `FormatException` → 「配对码格式不正确」 | 单测 + 设备实测 |
| Air-Bridge 超时 | 5 分钟关闭 ServerSocket，提示「等待超时」 | 已实现 |
| 离线 / 未配置 CDN | `ATLAS_CDN_MANIFEST` 为空直接返回 null，不发起网络 | 逻辑保证 |
| 无生物识别设备 | `isBiometricAvailable=false`，隐藏/禁用入口，主密码可用 | 模拟器实测 |
| 没有任何应用可枚举 | 选择器提供手动输入路径 | 已实现 |
| 首次锁定前无快照 | 快照卡显示「首次锁定后会自动保存」 | 设备实测 |
| 进程被杀 | 丢失上次锁定后的改动；`.atlas` 为跨设备真源 | 设计裁决（R23） |
| 恢复后旧连接 | 替换文件 + 重启进程 | 设备实测（PID 变化） |
| 失败解锁次数 | 显示「已连续失败 N 次」，不锁定账号、不延迟 | **部分**：Argon2id 本身构成成本；未加指数退避 |

**发现**

| 编号 | 级别 | 问题 | 处置 |
| :--- | :--- | :--- | :--- |
| B-1 | 低 | 连续错密码无退避延迟 | 记录；KDF 单次约 0.5–1s，已形成天然限速 |
| B-2 | 中 | 恢复备份会重启进程，用户会看到一次闪退式重启 | **设计裁决**（ADR-019）；比残留句柄/密钥更安全 |
| B-3 | 信息 | 2FA 不支持摄像头扫码 | 遗留（R16）；手动 Base32 / `otpauth://` 可用 |

---

## 7. 本轮修复清单

| # | 修复 | 文件 |
| :--- | :--- | :--- |
| 1 | 锁定前不再对活动库 `VACUUM`；改为关闭后复制文件生成快照 | `lib/app/vault_controller.dart`、`lib/core/backup/vault_snapshot_service.dart` |
| 2 | `database.close()` 加 3s 超时，超时仍释放 DEK，避免锁死 | `lib/app/vault_controller.dart` |
| 3 | 恢复备份改为「替换文件 → `atlas/app.restart`」，不再依赖关闭连接 | `lib/features/elevation/application/restore_flow.dart`、`platform/AppBridge.kt` |
| 4 | 进度遮罩从 `showDialog` 改为 `OverlayEntry`，修复遮罩无法关闭 | `lib/features/elevation/application/restore_flow.dart` |
| 5 | 锁定后统一弹回根路由（`atlasNavigatorKey`），修复子页面盖住解锁页 | `lib/app/atlas_navigator.dart`、`vault_gate.dart` |
| 6 | `_releaseAll` 幂等化，避免自动锁/手动锁/恢复并发重复关闭 | `lib/app/vault_controller.dart` |
| 7 | SAF 读取限制 64 MiB | `files/FilesBridge.kt` |
| 8 | 锁定竖屏，修复横屏裁切 | `AndroidManifest.xml` |

---

## 8. 遗留偏差与复测清单

| 项 | 说明 | 建议 |
| :--- | :--- | :--- |
| 120 fps | 模拟器仅 60 Hz | 120 Hz 真机 + profile + FrameTiming |
| 生物识别 | 模拟器无 Class 3 | 真指纹设备验证绑定/解封/小组件 |
| 桌面小组件 | Provider 与 RemoteViews 已注册，未拖放验收 | 真机启动器添加 2×2 / 4×2 |
| 自动填充 / 磁贴 | 已注册，未在系统设置启用 | 手动启用后复测 |
| 2FA 扫码 | 未实现 | 后续引入相机或保持手动 |
| 伪装金库 | 单测覆盖双库路由，未真机建库 | 真机创建第二金库复测 |
| 应急卡 PDF | 英文字段 | 如需中文，引入字体子集并评估包体 |
| CDN 图标包 | 未实现 | 公告已可用；图标仍走 PackageManager |

---

## 9. 审计结论

- **安全**：核心链路（SQLCipher、Argon2id、DEK 信封、备份、截屏、剪贴板、自动锁）均有代码与真机证据，未发现可直接利用的高危问题；本轮修复了 3 个高/中危稳定性缺陷。
- **性能**：设计无持续重负载，但 120 fps 未在目标刷新率下量化，列为条件通过。
- **美学**：令牌与玻璃语言统一，已修复横屏布局缺陷。
- **权限**：最小权限集合，SAF 替代存储权限。
- **工具链**：严格项目级，零全局污染。
- **容错**：主要边界均有明确降级；剩余为已知设计取舍与需真机复测项。

**总评：Phase 6 通过，可交付 debug APK；120 Hz、生物识别与小组件列为真机复测项。**
