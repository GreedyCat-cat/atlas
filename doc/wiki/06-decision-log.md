# 06 · 决策日志（ADR）

> 只记录“为什么这样选”。每条决策一旦落地，后续 Phase 不得静默推翻；要改必须新增一条并标注取代关系。

---

## ADR-001 · 表名以 PRD DDL 为准

**背景**：总控指令 Phase 1 写作 `passports` / `app_entries` / `account_items`，PRD §5.2 写作 `identity_passports` / `app_groups` / `account_entries`。
**决策**：采用 PRD DDL 名。理由：SSOT 规则要求表结构 100% 一致，且 PRD 附带完整列定义与索引。
**影响**：Drift 表类名 `IdentityPassports`、`AppGroups`、`AccountEntries`、`AccountPassportLinks`；列名与 DDL 完全同名。

---

## ADR-002 · KEK/DEK 双层，密钥材料放库外信封

**背景**：PRD 写“主密码经 Argon2id 直接派生 DEK”，总控指令要求 KEK/DEK 双层。
**决策**：随机 DEK + 口令派生 KEK 封装 DEK。盐与封装结果写入库外文件 `<support>/vault/atlas_vault.key`（伪装库 `atlas_vault_2.key`），JSON 结构见 `VaultKeyEnvelope`；`vault_meta.kdf_salt` 仅记录同一盐用于诊断。
**原因**：`vault_meta` 在加密库内部，解锁前无法读取，信封必须独立于库。
**收益**：改主密码仅重封 DEK；生物识别可用 Keystore 单独封装同一 DEK。
**代价**：多一次 GCM 解封（<1ms）；备份时必须把信封一并纳入 `.atlas` 载荷（Phase 5 落实）。

---

## ADR-003 · SQLCipher 走 `sqlite3` build hooks（GitHub 镜像）

**背景**：`sqlcipher_flutter_libs 0.7.0+eol` 与 `sqlite3_flutter_libs 0.6.0+eol` 均已 EOL，官方指示升级到 `sqlite3` 3.x。本机直连 GitHub Releases 下载 `.so` 超时（实测 `HttpException: 信号灯超时`）。
**决策**：`sqlite3: ^3.9.2` + `hooks.user_defines.sqlite3.source: sqlcipher`，并设置
`url_pattern: https://gh-proxy.com/https://github.com/simolus3/sqlite3.dart/releases/download/$RELEASE_TAG/$FILENAME`。
**安全性**：sqlite3 包内置 sha256 清单校验下载内容，镜像无法篡改二进制。
**降级链**：`sqlcipher` → `sqlite3mc` → `source: source`（本地编译 `sqlite3.c`）。
**验证**：Windows 单元测试与 Android debug APK 均成功加载 SQLCipher（错误密钥触发 hmac check failed）。

---

## ADR-004 · UI 层统一 `package:material_ui/material_ui.dart`

**背景**：Flutter 3.50 将 `package:flutter/material.dart` 标记 `@Deprecated`，官方模板已切换到 `material_ui: ^1.11.1`。
**决策**：全项目禁止 import 旧入口。`material.dart` 仅出现在生成代码或第三方包内部。
**影响**：`MaterialApp`、`ThemeData`、`Colors` 等来自 `material_ui`；Cupertino 组件来自 `cupertino_ui`。

---

## ADR-005 · 用 Drift 而非裸 `sqflite_sqlcipher`

**背景**：PRD 技术栈写 `sqflite_sqlcipher`，总控指令要求 Drift + SQLCipher。
**决策**：Drift 负责类型安全查询与迁移，底层用 `NativeDatabase` 打开 SQLCipher 库（raw key）。
**理由**：星图聚合查询与迁移测试需要编译期校验；`sqflite_sqlcipher` 与 Drift 组合已非主流路径。
**兼容**：仍满足“SQLCipher AES-256 全库加密”的实质要求。

---

## ADR-006 · 解锁恒定工作量

**背景**：先试主库、失败再试伪装库，会让攻击者通过耗时判断“该口令是否命中主库”。
**决策**：无条件对两库各执行一次完整 Argon2id + GCM 尝试，再决定路由。
**代价**：解锁耗时 ×2（约 2×0.6s，isolate 中执行）。
**取舍**：安全 > 0.6s 体感；NFR 只约束“到生物识别弹窗 <600ms”，Argon2 在弹窗之后执行。

---

## ADR-007 · 列表态禁用实时模糊

**背景**：`BackdropFilter` 在 Android 上每帧触发离屏渲染，100 卡滑动必然掉帧。
**决策**：列表/堆叠层用「多层渐变 + 噪点纹理 + 1px 描边 + 静态高光」模拟玻璃；只有焦点层（翻转、扇形、玻璃岛、解锁）启用 shader/blur。
**验证**：Phase 6 用 `--profile` 采集 `FrameTiming`，掉帧率 < 1%。

---

## ADR-008 · 新增 `security_audit_logs` 表

**背景**：PRD 要求“安全中心”和审计能力，但 DDL 未提供审计表。
**决策**：追加 `security_audit_logs(id, event_type, subject_id, detail, severity, created_at)`，只存事件元数据。
**约束**：不得写入明文账号、密码、TOTP secret；`detail` 仅允许枚举化描述。

---

## ADR-009 · 生成文件入库

**决策**：`*.g.dart` 提交到仓库。
**理由**：保证 checkout 后 `flutter analyze` 直接可过；CI 仍会重跑 `build_runner` 校验漂移。

---

## ADR-010 · 2FA 自实现 RFC 6238

**决策**：用 `crypto` 的 HMAC-SHA1 + 自写 Base32 解码，不引入 OTP 第三方包。
**理由**：依赖面最小、可审计、可精确控制 3+3 排版与倒计时；算法仅 ~60 行。
**测试**：用 RFC 6238 附录 B 的测试向量做单测。

---

## ADR-011 · 应用 ID 与包名

**决策**：`applicationId = "com.atlas.vault"`，Kotlin 包 `com.atlas.vault`（模板的 `com.example.atlas` 全部迁移）。
**理由**：`com.example.*` 不可上架，且部分 ROM 对 example 包有额外限制。

---

## ADR-012 · 未初始化 Git 不擅自 init

**决策**：当前工作区不是 git 仓库；在用户明确要求前不执行 `git init` / 不创建提交。
**影响**：回滚依赖文件级备份；`BUILD_STATE.md` 成为唯一进度真相。

---

## ADR-013 · 会话控制器手写 Notifier，不用代码生成

**背景**：Riverpod 3.5 的 `riverpod_generator` 与 `Notifier` 生成形态存在版本差异，Phase 1 不宜引入生成链路风险。
**决策**：`vaultControllerProvider = NotifierProvider<VaultController, VaultUiState>` 手写；仅 Drift 使用 `build_runner`。
**后续**：若 Phase 3 出现大量 `family` / `AsyncNotifier`，再评估加入生成器，并在此补记。

---

## ADR-014 · 伪装金库文件名与文案中立化

**背景**：若伪装库文件名为 `atlas_decoy.db`、生物识别弹窗提示“解锁备用金库”，等于向拿到设备的人直接暴露伪装机制。
**决策**：主库 `atlas_vault.db` / `atlas_vault.key`，伪装库 `atlas_vault_2.db` / `atlas_vault_2.key`；界面与系统弹窗统一显示「Atlas 金库」。
**局限**：文件系统仍可见两份库文件；更强的可否认性（单一容器内隐藏分区）留待 Phase 5 评估。

---

## ADR-015 · Windows 构建关闭 Kotlin 增量编译

**背景**：`local_auth_android:compileDebugKotlin` 在 Windows 上偶发 `Could not close incremental caches`（文件被占用）。
**决策**：`android/gradle.properties` 增加 `kotlin.incremental=false`。
**代价**：插件模块全量编译，首次构建变慢；对本项目（插件数量少）可接受。
