---
name: atlas-atomic-build
description: Atlas 原子微循环构建纪律：Drift/build_runner 生成、零桩代码自检、flutter analyze 0 error 0 warning 门禁、目录依赖方向、状态账本更新。任何写代码的任务都适用。
---

# Atlas Atomic Build Contract

## 1. 依赖方向（硬约束）

```
lib/core/**        （无 Flutter UI 依赖，只允许 dart:* 与纯 Dart 包）
      ▲
lib/shared/**      （可依赖 core，可依赖 flutter/widgets）
      ▲
lib/features/**    （可依赖 core 与 shared，禁止 features 之间互相 import）
      ▲
lib/app/**         （路由、装配、DI：唯一允许同时 import 多个 feature 的位置）
```

* 违反方向即返工。`features/wallet` 不得 import `features/constellation`；共享逻辑下沉到 `shared`。
* `core` 内禁止 `import 'package:flutter/material.dart'`（`flutter/services.dart` 仅限 `core/platform`）。

## 2. 原子微循环（每个工作单元）

1. **读**：`doc/atlas.md` 相关章节 + `doc/BUILD_STATE.md`。
2. **契约**：先写 `abstract interface class` + 不可变数据模型（`final class` + `const` 构造）。
3. **实现**：完成生产逻辑。
4. **生成与门禁**：
   ```powershell
   dart run build_runner build --delete-conflicting-outputs
   flutter analyze --fatal-infos
   flutter test
   ```
   必须 **0 error / 0 warning**；info 级 lint 也须清零（`--fatal-infos`）。
5. **记账**：更新 `doc/BUILD_STATE.md`（模块路径、类签名、Provider 名、依赖版本）与 `doc/wiki/` 对应页。

## 3. 零桩代码（Zero-Stub）

禁止出现：
* `// TODO` / `// FIXME` / `// 待实现`（`lib/`、`shaders/`、`android/app/src/main/kotlin/`）。
* `throw UnimplementedError()`、空方法体 `void foo() {}`（除明确的空回调占位，但需有注释说明为何安全）。
* 返回硬编码假数据的“演示实现”（`return [MockAccount(...)]`）。
* `assert(false)` 作为未实现分支。

`./.tools/atlas_gate.ps1` 会对上述模式做机器扫描，命中即失败。

## 4. Drift 约定

* 表定义使用 Dart 表类（`@DataClassName`），字段名与 `doc/atlas.md` DDL **完全一致**（snake_case 列名由 `@JsonKey`/列名注解保证）。
* 每张表必须有 `IntColumn get ...` 时间戳（毫秒，UTC）；`created_at` / `updated_at` 由 `VaultDatabase` 统一写入，禁止 UI 传。
* 枚举列存储为 `TEXT`（与 DDL 注释一致），Dart 侧用 `TextColumn` + `enum.name` 映射，禁止存 index。
* 迁移：`schemaVersion` 从 1 起，新增列走 `MigrationStrategy.onUpgrade` 并补 `test/database/migration_test.dart`。
* 所有查询必须显式 `limit` 或流式 `watch()`；禁止在 `build()` 中 `get()`。

## 5. Riverpod 约定（3.x）

* 会话类控制器使用手写 `NotifierProvider`（如 `vaultControllerProvider`），不引入 `riverpod_generator`（ADR-013）。
* 若后续出现大量 `family` / `AsyncNotifier`，再评估加入代码生成并在 ADR 中补记。
* 金库作用域 Provider 必须 `keepAlive: false` + 显式 `ref.onDispose` 销毁 `SecureBuffer`。
* 依赖注入通过 `ProviderScope(overrides: [...])` 完成；禁止全局单例可变状态。
* 异步读取一律 `AsyncValue` + `when`，禁止 `!` 强解包。
* UI 文件若使用 `ConsumerWidget` / `ConsumerState`，必须直接 `import 'package:flutter_riverpod/flutter_riverpod.dart';`——不要指望通过其它文件间接获得这些符号。

## 6. 原生构建约定

* `sqlite3` 的 SQLCipher 由 build hooks 下载预编译库，`pubspec.yaml` 已配置 `url_pattern` 镜像；若 CI/新机器离线，需预热 `.dart_tool/hooks_runner/`。
* Windows 上保留 `android/gradle.properties` 的 `kotlin.incremental=false`，否则插件模块偶发增量缓存文件锁。
* 任何 Android 构建失败先看 `flutter build apk --debug` 的原生错误，不要用 `flutter clean` 掩盖问题。

## 7. 生成文件与版本控制

* `*.g.dart`、`*.freezed.dart` 保留在仓库（不 gitignore），保证 checkout 后 `flutter analyze` 直接通过。
* `build_runner` 生成的 `lib/core/database/database.g.dart` 与表定义必须同一次提交。

## 8. 设备验证

* 真机 `192.168.10.10:34057`（SM G9900 / Android 15）可用：
  ```powershell
  flutter run -d 192.168.10.10:34057 --profile
  ```
* 性能断言需 `--profile` 模式采集 `FrameTiming`；debug 模式的帧耗时不得作为验收依据。

## 9. 自查清单

- [ ] `flutter analyze --fatal-infos` 是否 0 输出？
- [ ] 是否引入跨 feature import？
- [ ] 新增表/列是否与 DDL 同名同类型？
- [ ] 是否有 TODO / UnimplementedError / 假数据？
- [ ] `BUILD_STATE.md` 与 wiki 是否已更新？
