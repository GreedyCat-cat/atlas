# Atlas 项目 Wiki

> 与代码同步演进的项目知识库。**每个 Phase 结束时必须更新对应页面**；任何跨模块契约变更先改这里，再改代码。

## 页面索引

| 页面 | 内容 | 主要负责人 | 最近更新 |
| :--- | :--- | :--- | :--- |
| [01 领域模型](01-domain-model.md) | 表结构、枚举、实体关系、派生指标 | Architect | Phase 4 |
| [02 安全模型](02-security-model.md) | 威胁模型、密钥层级、双金库、`.atlas`、内存卫生 | Architect | Phase 5 |
| [03 设计系统](03-design-system.md) | 色板、字体、玻璃配方、几何、动效、性能分层 | Shader & UI | Phase 2 |
| [04 功能地图](04-feature-map.md) | F1–F6 → 页面 / 路由 / Provider / 状态 | Orchestrator | Phase 5 |
| [05 原生桥接](05-native-bridge.md) | 通道契约、Kotlin 组件、权限 | Android Native | Phase 5 |
| [06 决策日志](06-decision-log.md) | ADR：为什么这样选 | Orchestrator | Phase 5 |

## 相关文档

* [产品需求（SSOT）](../atlas.md) — 表结构与参数以此为准
* [总控指令](../atlas_vibe_coding_prompt.md) — 阶段划分与 Agent 边界
* [工具链清单](../TOOLING_MANIFEST.md) — 环境、MCP、Skill
* [构建状态账本](../BUILD_STATE.md) — 当前进度与已落地契约
* [六维审计报告](../AUDIT_REPORT.md) — Phase 6 安全 / 性能 / 美学 / 权限 / 工具链 / 容错

## 术语表

| 术语 | 含义 |
| :--- | :--- |
| Passport / 通行证 | 底层身份（手机号、邮箱、微信、Apple ID），星图内圈恒星 |
| App Group / 主卡 | 一个应用在卡包中的一张银行卡，可折叠多个小号 |
| Account Entry / 小号 | 某应用下的具体账号记录（登录方式 + 凭据） |
| Link / 血缘边 | 小号与通行证的绑定关系（主登录 / 密保 / 授权） |
| Decoy Vault / 伪装金库 | 用另一套口令进入的平行金库，界面一致、数据独立 |
| Blast Radius / 级联影响半径 | 某通行证失效时受影响的账号范围（二跳） |
| Orphan / 三无孤岛 | 无通行证绑定、无 2FA、无密保的账号 |
| Elevation / 数字海拔 | 本地安全健康评分与整改队列 |
| Air-Bridge | 局域网 ECDH 面对面闪传换机 |

## 维护约定

1. 新增表 / 列 / 枚举值 → 先改 `01-domain-model.md`，再改 Drift 定义。
2. 新增颜色 / 圆角 / 比例 / 动效曲线 → 先改 `03-design-system.md` 与 `lib/core/theme/`。
3. 新增原生方法或事件 → 先改 `05-native-bridge.md`（含 Dart 降级行为）。
4. 任何“与 PRD 不同”的实现 → 必须在 `06-decision-log.md` 记一条 ADR，说明原因与影响。
5. 页面内不写“待办清单”，进度统一放 `BUILD_STATE.md`。
