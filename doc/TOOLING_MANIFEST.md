# Atlas 工具链清单（TOOLING_MANIFEST）

> Phase 0 · Tooling Scout Agent 产出
> 生成时间：2026-11-28（Asia/Shanghai）
> 约束：**零全局污染**。本文件记录的所有工具均以项目级或瞬时（`npx -y` / `dart`）方式运行；未执行任何 `-g` / `--user` / `brew install` 安装，未读写 `~/.claude`、`~/.cursor`、`~/.config`、`~/.vscode`。

---

## 1. 已探测的本地环境（实测结果）

| 组件 | 版本 / 状态 | 路径 | 结论 |
| :--- | :--- | :--- | :--- |
| Flutter | 3.50.1 stable（framework `ae9b586f34`） | `E:\Development\flutter` | 可用 |
| Dart | 3.14.0 stable | 随 Flutter | 可用（满足 `build_runner` 的 `^3.11.0`） |
| Dart MCP Server | 内置（`dart mcp-server`，含 26 个工具集） | 随 Dart SDK | 可用 |
| Android SDK | Platform 37.0.0 / Build-Tools 37.0.0 | `E:\Development\Android\Sdk` | 已接受全部 licenses |
| Java | JDK 25（Android Studio JBR）/ 系统 JDK 21 | `...\Android Studio\jbr` | Gradle JVM 17 目标可用 |
| adb | 已连接真机 `192.168.10.10:34057` | — | SM G9900 / Android 15 (API 35) / x64 |
| Node / npx | npx 12.2.1 | 系统 PATH | 可用（用于 MCP 瞬时运行） |
| uv / uvx | 0.13.6 | 系统 PATH | 可用（本阶段未使用） |
| Git | **未初始化仓库** | — | `git rev-parse` 失败；提交纪律需用户先 `git init` |

`flutter doctor` 结论：Flutter / Android toolchain / 设备 / Chrome 均通过；Visual Studio（Windows 桌面）缺失（本项目不需要）；Network resources 检查出现间歇性超时（见 §6 风险）。

---

## 2. 项目级本地布局（全部在仓库内）

```
atlas/
├── .mcp.json                     # 通用 MCP 配置（Claude Code / Trae 等）
├── .cursor/mcp.json              # Cursor 专用 MCP 配置（内容与上者一致）
├── .cursor/rules/*.mdc           # 5 条项目级 Cursor Rules
├── .claude/skills/<name>/SKILL.md# 5 个项目级 Skill
├── .tools/atlas_gate.ps1         # 质量门禁脚本（已加入 .gitignore）
├── doc/TOOLING_MANIFEST.md       # 本文件
├── doc/BUILD_STATE.md            # 构建状态账本
└── doc/wiki/                     # 持续维护的项目 Wiki
```

---

## 3. MCP 服务配置

写入位置：[.mcp.json](../../.mcp.json)、[.cursor/mcp.json](../../.cursor/mcp.json)（两份内容完全一致）。

| 名称 | 启动命令 | 版本核实 | 用途 |
| :--- | :--- | :--- | :--- |
| `dart-tooling` | `dart mcp-server` | SDK 内置（`--help` 实测通过） | 实时 analyze、pub 解析、测试执行、hot reload/restart、Widget Inspector |
| `context7` | `npx -y @upstash/context7-mcp@4.9.1` | npm `latest = 4.9.1` | 检索 drift / sqlite3 / local_auth / riverpod / Android AutofillService 最新文档 |
| `sequential-thinking` | `npx -y @modelcontextprotocol/server-sequential-thinking@2.2.0` | npm `latest = 2.2.0` | 密钥链路、力导向布局、状态机推演 |
| `android-debug` | `npx -y @mobilenext/mobile-mcp@1.0.20` | npm `latest = 1.0.20` | 真机 UI 层级抓取、点击/输入、截图验证（SM G9900 已连接） |

说明：
* 全部使用固定版本号而非 `@latest`，避免上游破坏性变更导致环境漂移。
* `dart-tooling` 显式注入 `DART_ROOT` / `FLUTTER_ROOT`，避免 MCP 进程找不到 SDK。
* 未配置任何云端/需登录的 MCP（隐私项目不需要，也不应向第三方暴露金库元数据）。

---

## 4. 项目级 Skill / Rule 清单

同一份契约双写到 `./.claude/skills/<name>/SKILL.md` 与 `./.cursor/rules/<name>.mdc`（后者为 Cursor frontmatter + 相同正文）。

| Skill | 适用域（globs） | 核心约束 |
| :--- | :--- | :--- |
| `atlas-security-crypto` | `lib/core/security/**`、`database`、`backup`、`sync` | KEK/DEK 双层、双库恒定工作量解锁、`SecureBuffer` 零化、`.atlas` 33 字节头、剪贴板 30s、零网络 |
| `atlas-liquid-glass-ui` | `lib/core/theme/**`、`lib/shared/glass/**`、`shaders/**` | 7 色令牌、`1.586:1`、1px 菲涅尔、Ambient Tint 饱和度 15%、列表禁 `BackdropFilter` |
| `atlas-constellation-graph` | `lib/features/constellation/**` | 双环拓扑、20 次弹簧松弛、Blast Radius 二跳 BFS、三无孤岛、`ACTIVE→MIGRATING→ARCHIVED` |
| `atlas-android-native` | `android/app/src/main/kotlin/**`、`res/**`、`lib/core/platform/**` | 5 条通道名、`FLAG_SECURE`、Autofill、Quick Tile、2×2/4×2 小组件鉴权、权限最小化 |
| `atlas-atomic-build` | `lib/**`、`test/**`、`pubspec.yaml` | 依赖方向 `core ← shared ← features`、`analyze --fatal-infos` 门禁、零桩代码、Drift/Riverpod 生成纪律 |

---

## 5. 质量门禁

```powershell
# 完整门禁（pub get → build_runner → analyze → test → 零桩扫描）
./.tools/atlas_gate.ps1

# 仅静态检查（快速循环）
./.tools/atlas_gate.ps1 -SkipGenerate -SkipTest
```

脚本行为：任一环节非零退出即汇总失败；`lib/`、`shaders/`、`android/app/src/main/kotlin/` 内匹配 `TODO|FIXME|UnimplementedError|NotImplementedException` 即判失败。

---

## 6. 生态探测的关键发现（影响后续实现）

1. **Material 库已迁移**：Flutter 3.50 中 `package:flutter/material.dart` 已被 `@Deprecated`，官方模板改为 `import 'package:material_ui/material_ui.dart';`。项目内所有 UI 文件一律使用 `material_ui`（当前 `^1.11.1`），禁止再 import 旧入口。
2. **`sqlcipher_flutter_libs` / `sqlite3_flutter_libs` 均已 EOL**（`0.7.0+eol` / `0.6.0+eol`，描述明示“请升级到 sqlite3 3.x”）。SQLCipher 的正确接入方式改为 `sqlite3: ^3.9.2` 的 build hooks：
   ```yaml
   hooks:
     user_defines:
       sqlite3:
         source: sqlcipher   # 预编译 SQLCipher 社区版（Android 链接 OpenSSL）
   ```
   Drift 2.35.4 依赖 `sqlite3: ^3.4.0`，二者兼容。**Phase 1 首件验证事项**：该 hook 会从 GitHub Releases 拉取预编译库，本机对 github.com 存在间歇性超时——若拉取失败，降级顺序为 `source: sqlite3mc`（SQLite3MultipleCiphers，同样提供 AES-256）→ `source: source` + 自定义 `sqlite3.c` 本地编译。
3. **Riverpod 3.5.0**：使用 `@riverpod` 代码生成；`Notifier` / `AsyncNotifier` 语义与 2.x 有差异，实现时以安装版本源码为准。
4. **build_runner 2.17.1 要求 SDK `^3.11.0`**：本机 3.14.0 满足；`drift_dev 2.35.3` 要求 analyzer `<15.0.0`，与 build_runner 的 `>=14.3.0` 交集安全。
5. **设备可用性**：真机 API 35 可做 `--profile` 帧耗时采集；Phase 6 的 120fps 验收必须用 profile 模式。
6. **Phase 5 实际新增依赖只有 `pdf 3.13.1`**；其余能力由原生桥与标准库覆盖，见 6.1。

### 已核实的依赖候选版本（pub.dev API 实测）

| 包 | latest | 用途 |
| :--- | :--- | :--- |
| `drift` | 2.35.4 | 类型安全 SQL + SQLCipher |
| `drift_dev` | 2.35.3 | 代码生成 |
| `sqlite3` | 3.9.2 | FFI 绑定 + hooks（SQLCipher 源） |
| `build_runner` | 2.17.1 | 生成器宿主 |
| `flutter_riverpod` | 3.5.0 | 状态管理 |
| `riverpod_annotation` / `riverpod_generator` | 4.0.8 / 4.0.10 | Provider 生成 |
| `cryptography` | 2.9.0 | Argon2id / AES-GCM / ECDH |
| `local_auth` | 3.0.2 | BiometricPrompt |
| `pdf` / `printing` | 3.13.1 / 5.15.1 | 应急恢复卡 PDF |
| `mobile_scanner` | 7.5.0 | otpauth 二维码扫描 |
| `sensors_plus` | 7.1.1 | 陀螺仪倾角扫光 |
| `flutter_secure_storage` | 11.2.0 | Keystore 保护的 DEK 封装（生物识别解锁路径） |
| `crypto` | 3.0.8 | HMAC-SHA1（RFC 6238） |
| `uuid` / `path_provider` | 4.6.0 / 2.1.6 | 主键与路径 |
| `flutter_svg` / `qr_flutter` | 2.5.1 / 4.1.0 | 品牌 SVG / 星图与恢复二维码 |
| `file_picker` / `share_plus` | 13.4.1 / 13.3.1 | 备份导入导出 |
| `shelf` / `web_socket_channel` / `network_info_plus` | 1.4.3 / 3.0.3 / 8.2.2 | Air-Bridge 局域网闪传 |

### 6.1 实际采用与替代裁决（Phase 5 收口）

| 需求 | 采用 | 替代/放弃 |
| :--- | :--- | :--- |
| 应急恢复卡 | `pdf 3.13.1`（含 `barcode` 二维码） | 不引入 `printing`（保存走原生 SAF）与 `qr_flutter` |
| 备份导入导出 | 原生 `atlas/files`（SAF） | 不引入 `file_picker` / `share_plus` |
| Air-Bridge | `dart:io` Socket + `cryptography` X25519 | 不引入 `shelf` / `web_socket_channel` / `network_info_plus`；手动配对码替代扫码 |
| 2FA 扫码 | 未实现（Base32 / `otpauth://` 手动录入） | 不引入 `mobile_scanner`，避免相机权限 |
| 桌面小组件 | 原生 `AppWidgetProvider` + `RemoteViews` | 不引入 `home_widget`（小组件直接读进程内 `AutofillCache`） |
| CDN 公告 | `dart:io HttpClient` | 无默认域名；`ATLAS_CDN_MANIFEST` 未注入即完全离线 |

---

## 7. 零全局污染自证

| 检查项 | 结果 |
| :--- | :--- |
| `npm i -g` / `yarn global` / `pnpm -g` | 未执行 |
| `dart pub global activate` | 未执行 |
| `pip install --user` / `uv tool install` | 未执行 |
| `brew install` | 未执行（Windows 环境） |
| 写入 `~/.claude`、`~/.cursor`、`~/.config`、`~/.vscode` | 未写入；所有配置均落在 `D:\user\Desktop\atlas\` 内 |
| 项目外文件变更 | 无 |

---

## 8. 进入 Phase 1 的前置清单

- [x] `doc/atlas.md` 与 `doc/atlas_vibe_coding_prompt.md` 已精读，实体/参数/色值已抽取进 `doc/wiki/`。
- [x] MCP 4 服务已配置且版本固定。
- [x] 5 个 Skill 双写完成（`.claude/skills` + `.cursor/rules`）。
- [x] 门禁脚本可用，`.tools/` 已 gitignore。
- [x] `doc/BUILD_STATE.md` 已建立。
- [x] Phase 1 完成（见 BUILD_STATE §9 验收证据）。

---

## 9. Phase 1 实测补充（工具链层面）

1. **`sqlite3` hooks 需要镜像**：`source: sqlcipher` 会从 GitHub Releases 下载 `libsqlcipher.<abi>.android.so`，本机直连超时。已在 `pubspec.yaml` 设置：
   ```yaml
   hooks:
     user_defines:
       sqlite3:
         source: sqlcipher
         url_pattern: "https://gh-proxy.com/https://github.com/simolus3/sqlite3.dart/releases/download/$RELEASE_TAG/$FILENAME"
   ```
   实测 `gh-proxy.com` 与 `ghfast.top` 可达（HTTP 200），`mirror.ghproxy.com` / `github.moeyy.xyz` SSL 失败。下载内容仍由包内 sha256 校验。
2. **Windows Kotlin 增量缓存锁冲突**：`local_auth_android:compileDebugKotlin` 首次构建报 `Could not close incremental caches`。已在 `android/gradle.properties` 设置 `kotlin.incremental=false`，构建稳定通过。
3. **`android/build.gradle.kts` 语法错误**：模板外的阿里云镜像使用了 Groovy 语法（`url '...'`），在 Kotlin DSL 下无法编译。已改为 `url = uri("...")`。
4. **依赖解析耗时**：一次性加入全部候选依赖会让 `pub get` 长时间回溯。实际采用分批落位：Phase 1 只装安全与数据库必需集（共 84 个传递依赖，解析成功）；文档类/扫描类依赖留到对应 Phase。
5. **`material_ui` 确认**：Flutter 3.50 模板与本项目均使用 `package:material_ui/material_ui.dart`（其 re-export `package:flutter/widgets.dart`），`flutter/material.dart` 仅剩兼容外壳。
6. **设备**：SM G9900 / Android 15 / x86_64，Impeller Vulkan 生效；该设备无 Class 3 生物识别，生物识别路径需另找真指纹设备复测。
