# Atlas · 数字身份星图与液态玻璃金库

<p align="center">
  <b>简体中文</b> ·
  <a href="README.en.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.es.md">Español</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a> ·
  <a href="README.ru.md">Русский</a> ·
  <a href="README.ar.md">العربية</a>
</p>

> 一款纯本地离线、零云端依赖的 Android 账号管理器：用**银行卡包**管理每个 App 的多个小号，用**血缘星图**俯瞰手机号 / 邮箱 / 第三方授权背后的全部绑定关系。

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029)-3DDC84?logo=android&logoColor=white)](#环境要求)
[![SQLCipher](https://img.shields.io/badge/SQLCipher-AES--256-0EA5E9)](#安全设计)
[![Tests](https://img.shields.io/badge/tests-63%20passing-10B981)](#质量门禁)
[![Offline](https://img.shields.io/badge/network-offline%20by%20default-8B5CF6)](#隐私承诺)
[![License](https://img.shields.io/badge/license-MIT-0F172A)](LICENSE)

---

## 目录

- [为什么做 Atlas](#为什么做-atlas)
- [界面预览](#界面预览)
- [功能特性](#功能特性)
- [安全设计](#安全设计)
- [技术栈](#技术栈)
- [项目结构](#项目结构)
- [环境要求](#环境要求)
- [快速开始](#快速开始)
- [质量门禁](#质量门禁)
- [文档](#文档)
- [隐私承诺](#隐私承诺)
- [已知限制](#已知限制)
- [开发工具链](#开发工具链)
- [许可证](#许可证)

---

## 为什么做 Atlas

现代人的账号困境有两个源头：

1. **App 数量爆炸** —— 几十上百个应用，密码记不住，最后到处复用同一个弱密码。
2. **绑定关系混乱** —— 换个手机号，根本说不清哪些账号是用它注册的、哪些还挂着微信授权、哪些早已是"三无孤岛"。

Atlas 把这两件事拆成两个视角：

| 视角 | 解决的问题 |
| :--- | :--- |
| **卡包**（银行卡隐喻） | 单个 App 下的多个小号（工作号 / 小号 / 家人号）折叠成一张主卡，左右滑动切换，长按扇形摊开对比 |
| **星图**（血缘隐喻） | 从底层通行证（手机号、邮箱、微信）倒查所有关联账号，一键生成"换号 / 注销核销清单" |

所有数据只存在于设备本地，全库 SQLCipher 加密，默认不发起任何网络请求。

---

## 界面预览

<table>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase3-wallet.png" width="200"><br><sub>卡包堆叠</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase3-card-back.png" width="200"><br><sub>3D 翻转 · 隐私面</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-constellation.png" width="200"><br><sub>账号星图</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-tools.png" width="200"><br><sub>2FA 与密码生成</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase5-elevation.png" width="200"><br><sub>安全晴雨表</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-security-center.png" width="200"><br><sub>安全中心</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-airbridge.png" width="200"><br><sub>Air-Bridge 闪传</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase2-unlock-glass.png" width="200"><br><sub>液态玻璃解锁</sub></td>
  </tr>
</table>

---

## 功能特性

| 编号 | 模块 | 能力 |
| :--- | :--- | :--- |
| **F1** | 解锁与容灾 | 主密码 / 生物识别解锁、恒定工作量双金库路由、A4《应急恢复卡》PDF |
| **F2** | 卡包与 Logo 引擎 | 堆叠 / 聚焦双模式、Y 轴 3D 翻转、多小号扇形展开、三层 Logo（本机应用 → 内置图标 → 首字母玻璃徽章） |
| **F3** | 星图与核销 | 双环拓扑、焦点-背景分离高亮、二跳 Blast Radius、换号核销清单、三无孤岛识别 |
| **F4** | 工具 | 熵值可视的密码生成器、离线 TOTP（`otpauth://`）、密码强度与复用检测 |
| **F5** | 数字海拔 | 本地安全评分（晴雨表）、整改队列、`.atlas` 备份 / 恢复、CSV 导入、滚动快照、Air-Bridge 换机 |
| **F6** | 系统集成 | Autofill 服务、速查磁贴 + 透明浮窗、2×2 / 4×2 桌面小组件 |

### F1 · 解锁与容灾

- 首次启动设置主密码（可选绑定生物识别，可选设置**伪装密码**）。
- 解锁页为几何 A 字玻璃呼吸动效；生物识别失败平滑降级为键盘。
- **伪装金库**：用另一个口令进入完全独立的数据库，界面、文件名、生物识别弹窗文案完全一致，不暴露当前所在金库。
- 应急恢复卡：导出 A4 PDF，含恢复说明与主密码提示栏，供打印后物理锁存。

### F2 · 卡包与三层 Logo 引擎

- 卡片严格遵循 ISO/IEC 7810 ID-1 比例 **1.586:1**，圆角 24dp。
- 堆叠模式露出 **28%** 卡头；点击进入聚焦轮播，左右横滑切卡。
- 点击卡片执行 **180° Y 轴 3D 翻转**：正面展示脱敏账号与认证方式徽章，背面展示完整凭据、30 秒倒计时复制、内嵌 2FA 验证码。
- Logo 获取优先级：`PackageManager` 读取本机已装应用图标 → 内置矢量图标 → 按名称首字与品牌色生成的玻璃徽章。

### F3 · 账号星图与换号核销

- 内圈为通行证恒星（手机号 / 邮箱 / 微信 / Apple ID），外圈为 App 行星，贝塞尔曲线连接表示绑定关系。
- 点击通行证：相关节点与连线高亮，其余节点退隐至 20% 透明度。
- **模拟换号 / 注销** → 弹出核销抽屉，列出全部受影响账号；逐项勾选后连线由琥珀金转为薄荷绿，直到归零。
- 自动标记**三无孤岛**：无通行证绑定、无 2FA、无密保的账号。

### F4 · 密码生成器与离线 2FA

- 长度 8–32 位，可调字符集、可排除易混淆字符（`0/O`、`1/l/I`），实时熵值强度条。
- TOTP 遵循 RFC 6238，支持 `otpauth://totp/...` 与手动 Base32 输入，`3+3` 分组等宽排版 + 环形倒计时，最后 5 秒转琥珀色呼吸。

### F5 · 数字海拔与容灾

- **安全晴雨表**：量化密码复用、弱密码、超 180 天未更换、高风险单点通行证、三无孤岛，给出 0–100 评分与天气文案（晴朗 / 多云 / 阴天 …），并生成可逐项核销的整改队列。
- **`.atlas` 备份**：独立备份口令 + Argon2id + AES-256-GCM 的认证加密容器。
- **本地快照**：每次锁定后复制已关闭的主库与密钥信封，滚动保留最近 5 份。
- **CSV 导入**：解析 Chrome / Edge 导出文件，按域名匹配本机应用。
- **Air-Bridge**：局域网 X25519 面对面闪传，手动配对码，无服务发现、无广播。

### F6 · 系统集成

- **Autofill**：注册为系统自动填充服务，解锁态下按包名提供账号候选。
- **速查磁贴**：下拉快捷设置唤起透明浮窗，指纹通过后复制。
- **桌面小组件**：2×2 单卡与 4×2 双列两种尺寸。桌面**零载荷** —— 未解锁时只显示占位，绝不把密钥材料写进 `RemoteViews`。

---

## 安全设计

### 密钥层级

```
主密码 / 伪装密码
      │  Argon2id  (m = 64 MiB, t = 3, p = 2, len = 32)
      ▼
    KEK (32B)
      │  AES-256-GCM 解封
      ▼
    DEK (32B)  ──►  PRAGMA key = "x'<hex>'"
      │
      ├─► SQLCipher 全库 AES-256
      ├─► Android Keystore（生物识别绑定，可选）
      └─► 锁定即零化，进程退出即消失
```

- 盐、GCM nonce、封装后的 DEK 存放在**库外**密钥信封 `atlas_vault.key` / `atlas_vault_2.key`；主密码**永不落盘**。
- 解密失败一律返回同一错误，且两条金库路径耗时一致（恒定工作量），无法通过响应时间区分真假库。

### `.atlas` 容器格式

| 偏移 | 长度 | 内容 |
| :--- | :--- | :--- |
| 0 | 4 | 魔数 `ATLS` |
| 4 | 1 | 版本 `0x01` |
| 5 | 16 | 随机 Salt |
| 21 | 12 | 随机 Nonce |
| 33 | N | AES-256-GCM 密文 + 16 B AuthTag |

AAD 绑定 `magic ‖ version`，防止头部篡改与降级；载荷内是完整数据库与密钥信封，同样受口令保护。

### 运行时防护

| 措施 | 实现 |
| :--- | :--- |
| 防截屏 / 防录屏 | 全局 `FLAG_SECURE`；API 33+ 关闭最近任务缩略图 |
| 后台隐私遮罩 | 切后台立即覆盖高斯模糊（sigma 28），重新鉴权后移除 |
| 自动锁定 | 后台超过 60 s（可配置）→ 清剪贴板 → 清 Autofill 缓存 → 关闭数据库 → 零化密钥 → 弹回根路由 |
| 剪贴板 | 复制打上 `IS_SENSITIVE` 标记，30 s 后仅当内容未被替换才清空 |
| 备份隔离 | `allowBackup=false`，`dataExtractionRules` 排除金库目录 |
| 文件读取上限 | SAF 流式读取硬上限 64 MiB，超限直接拒绝 |

### 威胁模型边界

防御：设备丢失被翻看、数据库文件被拖走、剪贴板被其他应用读取、云备份泄露、备份文件泄露、他人索要密码（伪装金库）。

**不防御**：已 root 且具备内核级监控的攻击者、硬件级侧信道、物理拆机读取。

> ⚠️ **主密码不可找回。** 主密码不以任何形式存储，遗忘后只能依靠已导出的 `.atlas` 备份或应急恢复卡。请务必在首次使用后立即导出一份备份。

---

## 技术栈

| 层 | 选型 | 说明 |
| :--- | :--- | :--- |
| UI | Flutter 3.50.1 / Dart 3.14.0 | `package:material_ui`（`flutter/material.dart` 已废弃） |
| 渲染 | Impeller + GLSL `FragmentShader` | 液态玻璃聚焦态水波与陀螺仪扫光 |
| 状态 | Riverpod 3.5 | 手写 `NotifierProvider`，不依赖 codegen（ADR-013） |
| 存储 | Drift 2.35 + `sqlite3` 3.9 build hooks | `source: sqlcipher`，编译期拉取预编译 SQLCipher |
| 密码学 | `cryptography` 2.9 | Argon2id / AES-256-GCM / X25519 |
| 生物识别 | `local_auth` 3.0 + Android Keystore | `BIOMETRIC_STRONG`，改指纹自动失效 |
| 原生 | Kotlin | Autofill、Quick Tile、AppWidget、PackageManager、SAF |
| PDF | `pdf` 3.13（纯 Dart） | 应急恢复卡，无原生依赖 |

---

## 项目结构

```
atlas/
├── lib/
│   ├── app/                  # 路由、DI 装配、VaultController、VaultGate
│   ├── core/
│   │   ├── security/         # KEK/DEK、SecureBuffer、双金库、TOTP、密码生成
│   │   ├── database/         # Drift 表定义 + SQLCipher 打开序列
│   │   ├── backup/           # .atlas 容器、快照、CSV 导入、Air-Bridge、PDF
│   │   ├── sync/             # 可选只读 CDN manifest
│   │   ├── platform/         # 安全 / 生命周期 / 文件 / 应用列表桥
│   │   └── theme/            # 色板、排版、动效、Ambient Tint
│   ├── shared/
│   │   ├── glass/            # LiquidGlassCard、画布、噪点纹理、隐私遮罩
│   │   └── brand/            # Logo、品牌色、主色提取
│   └── features/
│       ├── unlock/           # 初始化向导、解锁页
│       ├── wallet/           # 卡包、聚焦页、编辑页、应用选择器
│       ├── constellation/    # 星图、核销清单、通行证编辑
│       ├── authenticator/    # 2FA、密码生成器、工具页
│       └── elevation/        # 晴雨表、安全中心、Air-Bridge
├── shaders/liquid_glass.frag # 液态玻璃片元着色器
├── android/app/src/main/kotlin/com/atlas/vault/
│   ├── security/             # SecurityBridge、BiometricKeyStore
│   ├── autofill/             # AutofillService、缓存桥
│   ├── tile/                 # 速查磁贴、透明浮窗
│   ├── widget/               # 2×2 / 4×2 AppWidget
│   ├── packages/             # 已安装应用与图标
│   ├── files/                # SAF 读写
│   └── platform/             # 生命周期、进程重启
├── test/                     # 63 个单元 / Widget 测试
└── doc/                      # PRD、构建账本、审计报告、项目 Wiki
```

依赖方向严格单向：`core ← shared ← features ← app`，`features` 之间禁止互相 import。

---

## 环境要求

| 项 | 要求 |
| :--- | :--- |
| Flutter | 3.50.1（stable） |
| Dart | 3.14.0 |
| Android SDK | `minSdk 29`（Android 10），`applicationId = com.atlas.vault` |
| JDK | 17 |
| 设备 | 建议 Android 12+；生物识别需 Class 3（`BIOMETRIC_STRONG`） |

> 首次构建需要联网：`sqlite3` 的 build hook 会从 GitHub Releases 下载预编译 SQLCipher。
> 仓库已在 `pubspec.yaml` 中配置只读镜像 `gh-proxy.com`，下载内容仍由包内置的 sha256 清单校验。

---

## 快速开始

```bash
# 1. 拉取依赖
flutter pub get

# 2. 生成 Drift 代码（首次运行与修改表结构后必须执行）
dart run build_runner build --delete-conflicting-outputs

# 3. 连接设备并运行
flutter devices
flutter run -d <device_id>
```

### 构建安装包

```bash
flutter build apk --debug      # 调试包
flutter build apk --profile    # 性能分析包（帧耗时采集必须用这个）
flutter build apk --release    # 发布包
```

> `android/app/build.gradle.kts` 当前使用 **debug 签名** 以便本地安装。正式分发前请自行配置 `signingConfigs` 与 `keystore.properties`，并开启 `isMinifyEnabled = true`。

### 可选：编译期注入 CDN manifest

```bash
flutter build apk --release \
  --dart-define=ATLAS_CDN_MANIFEST=https://example.com/atlas/manifest.json
```

未注入时，公告与图标增量模块完全不渲染，应用不会发起任何外部请求。

---

## 质量门禁

提交前必须全绿：

```bash
dart format lib test
flutter analyze --fatal-infos
flutter test
```

当前基线：

| 命令 | 结果 |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **No issues found** |
| `flutter test` | **63 / 63 通过** |
| `flutter build apk --debug` | 成功（含 x86_64 + arm64 与符号） |
| `flutter build apk --profile` | 成功（约 97 MB） |

代码规范：

- **零桩代码** —— 禁止 `TODO` / `FIXME` / `UnimplementedError` 入库。
- 新增表 / 列 / 枚举 → 先更新 `doc/wiki/01-domain-model.md`，再改 Drift 定义。
- 新增原生方法 → 先更新 `doc/wiki/05-native-bridge.md`，并写明 Dart 侧降级行为。
- 任何与 PRD 不一致的实现 → 必须在 `doc/wiki/06-decision-log.md` 记一条 ADR。

---

## 文档

| 文档 | 内容 |
| :--- | :--- |
| [产品需求（SSOT）](doc/atlas.md) | 功能规格、DDL、验收标准 |
| [构建状态账本](doc/BUILD_STATE.md) | 阶段进度、已落地契约、风险登记 |
| [六维审计报告](doc/AUDIT_REPORT.md) | 安全 / 性能 / 美学 / 权限 / 工具链 / 容错 |
| [项目 Wiki](doc/wiki/README.md) | 领域模型、安全模型、设计系统、功能地图、原生桥接、ADR |
| [工具链清单](doc/TOOLING_MANIFEST.md) | 环境探测、MCP、Skill、质量门禁 |

Wiki 页面：[01 领域模型](doc/wiki/01-domain-model.md) · [02 安全模型](doc/wiki/02-security-model.md) · [03 设计系统](doc/wiki/03-design-system.md) · [04 功能地图](doc/wiki/04-feature-map.md) · [05 原生桥接](doc/wiki/05-native-bridge.md) · [06 决策日志](doc/wiki/06-decision-log.md)

---

## 隐私承诺

| 问题 | 回答 |
| :--- | :--- |
| 需要注册账号吗？ | 不需要。没有服务端，没有用户体系。 |
| 数据会上传吗？ | 不会。数据库、图标、备份全部留在本机。 |
| 会采集设备标识吗？ | 不会。没有 IMEI / OAID / 广告 ID 的读取代码。 |
| 什么时候会联网？ | 只有两种：① 局域网 Air-Bridge 换机（用户主动发起）；② 编译期注入了 `ATLAS_CDN_MANIFEST` 时的只读公告拉取。 |
| 云端同步？ | 设计上不做。跨设备靠 `.atlas` 备份文件或 Air-Bridge。 |

---

## 已知限制

- **仅 Android**：iOS / 桌面端未实现（架构上 `core` 层未绑定平台，但原生桥需重写）。
- **120 fps 未在真机量化**：审计设备为 60 Hz 模拟器，帧率上限记为"条件通过"，需 120 Hz 真机 + `--profile` + `FrameTiming` 复测。
- **生物识别**：测试设备无 Class 3 生物识别，相关链路以主密码路径验证。
- **桌面小组件**：已在 `dumpsys` 中确认 Provider 注册，尚未完成启动器内拖放验收。
- **字段级加密**：密码字段依赖 SQLCipher 整库加密，未做二次字段加密（取舍见审计报告 S-5）。
- **CSV 导入**：仅覆盖 Chrome / Edge 导出格式。
- **发布签名**：仓库内的 release 构建仍使用 debug 签名。

---

## 开发工具链

本项目坚持**零全局污染**：所有 MCP、Skill、编辑器规则都只存在于仓库内。

```
.mcp.json            # 通用 MCP 配置
.cursor/mcp.json     # Cursor 专用
.cursor/rules/*.mdc  # 5 条项目级规则
.claude/skills/*     # 5 个项目级 Skill
doc/TOOLING_MANIFEST.md
```

| Skill | 约束域 |
| :--- | :--- |
| `atlas-security-crypto` | 密钥链路、双金库、`.atlas` 容器、零网络 |
| `atlas-liquid-glass-ui` | 色板、1.586:1、菲涅尔描边、列表禁模糊 |
| `atlas-constellation-graph` | 双环拓扑、二跳 BFS、三无孤岛 |
| `atlas-android-native` | 通道契约、`FLAG_SECURE`、Autofill、Tile、小组件 |
| `atlas-atomic-build` | 依赖方向、`--fatal-infos` 门禁、零桩代码 |

---

## 许可证

本项目采用 [MIT License](LICENSE) 开源。

```
Copyright (c) 2026 小馋猫 (GreedyCat-cat)
```

---

<sub>Atlas 取意于希腊神话中扛起天空的泰坦——把散落各处的身份，收拢成一张可被看清的图。</sub>
