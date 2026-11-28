---
name: atlas-constellation-graph
description: Atlas 账号血缘星图、级联影响半径（Blast Radius）、三无孤岛检测与换号核销状态机。涉及 lib/features/constellation 与 account_passport_links 读写时必读。
---

# Atlas Constellation Graph Contract

## 1. 拓扑模型（来自 `doc/atlas.md` 5.1 / 5.2）

* 内圈恒星 = `identity_passports`（PHONE / EMAIL / WECHAT / APPLE_ID / GOOGLE / QQ / OTHER）
* 外圈行星 = `app_groups` 聚合节点，其下挂 `account_entries` 小号
* 边 = `account_passport_links(relation_type, is_unlinked)`
  * `PRIMARY_LOGIN`：主登录方式（实线，晴空蓝）
  * `RECOVERY_BINDING`：密保/换绑手机（虚线，板岩灰蓝）
  * `OAUTH_GRANT`：第三方授权（柔光紫半透明）

节点半径：恒星 `28dp + 关联数*0.6`（上限 40dp）；行星 `16dp`；节点间距最小 `72dp`，重叠时按半径方向外推。

## 2. 布局算法

* 内圈：极坐标等分，半径 = `min(size.shortestSide * 0.24, 110)`；角度从 `-π/2` 起顺时针，按 `sort_order` 排序保证稳定。
* 外圈：按「主导通行证」分扇区（`2π / 恒星数`），扇区内均分；再跑 **20 次** 弹簧松弛消除重叠：
  `f = k * (minDist - d)` 仅排斥同环节点，恒星固定不参与位移。
* 布局结果按 `(passportSetHash, viewportSize)` 记忆化；数据变更才重算。禁止在 `paint()` 内跑松弛迭代。

## 3. 渲染

* `CustomPainter` 单层绘制：边（`Path` 贝塞尔，控制点取中点沿法线偏移 `0.18*length`）→ 节点 → 文本。
* 发光用 `MaskFilter.blur(BlurStyle.normal, 8)` 的 `Paint` 只绘制一次到离屏层，禁止逐节点重建 blur。
* 流光：仅对 `is_unlinked = 0` 且处于高亮态的边做 `dashOffset` 动画，`AnimationController` 必须 `TickerMode` 感知。
* 焦点-背景分离：选中通行证 → 关联边 `opacity 1.0`，其余 `opacity 0.2`；过渡 `180ms`。
* `shouldRepaint` 必须比较：选中节点 id、边集合 hash、迁移状态、动画值；禁止 `=> true`。

## 4. 级联影响半径（Blast Radius）

* 一跳：与该通行证直连的 `account_entries`（主登录 + 密保 + 授权）。
* 二跳：这些账号所属 `app_groups` 下、**通过其他通行证做 RECOVERY_BINDING** 的兄弟账号（即“找回密码也依赖同一生态”的账号）。
* 传播用 BFS，深度上限 2，去重集合必须包含 `(accountEntryId, hop)`。
* 视觉：长按恒星 → 琥珀 `#F59E0B` 脉冲环 `3` 圈（`900ms`，`easeOut`），命中节点描边加粗至 `2dp`，并在底部抽屉列出受影响清单（按 hop 分组）。

## 5. 三无孤岛检测（Orphan）

判定为孤岛需同时满足：
1. `account_passport_links` 中无任何记录（无归属通行证）；
2. `totp_secret` 为空（无二次验证）；
3. `security_questions_json` 为空（无密保）。

三者全中 → 标记 `ORPHAN`，在星图上方提供“只看孤岛”筛选 Chip；筛选态下非孤岛节点 `opacity 0.15`。

## 6. 迁移 / 核销状态机

```
passport.migration_status:
  ACTIVE ──(用户点击“模拟换号/注销”)──► MIGRATING
  MIGRATING ──(该通行证下所有 link.is_unlinked = 1)──► ARCHIVED
  MIGRATING ──(用户取消)──► ACTIVE

link.is_unlinked: 0 (琥珀 #F59E0B) ──► 1 (薄荷 #10B981, 写入 unlinked_at)
```

* 取消核销（1 → 0）必须清空 `unlinked_at`。
* 状态变更统一走 `ConstellationRepository.setLinkUnlinked()`，禁止 UI 直接写库。
* 视觉过渡：边颜色 `Color.lerp(amber, mint, t)`，`t` 用 `280ms` 动画；全部核销后星图顶部弹出“迁移完成”玻璃提示，并允许将通行证归档。

## 7. 数据访问规则

* 一次星图加载只允许 **1 条** 聚合查询（passports + groups + entries + links JOIN），禁止 N+1。
* 派生模型 `ConstellationGraph` 必须为不可变值对象，供 Riverpod `Provider` 暴露；写操作后 `ref.invalidate`。
* 查询结果为空时返回空图（含 4 个默认通行证槽位提示），不得抛异常。

## 8. 自查清单

- [ ] `paint()` 内是否无 IO / 无布局计算 / 无 `Path` 重建循环中的 blur？
- [ ] 是否使用 `(accountEntryId, hop)` 去重？
- [ ] 核销勾选是否走 Repository？
- [ ] 颜色是否严格 `#F59E0B → #10B981`？
