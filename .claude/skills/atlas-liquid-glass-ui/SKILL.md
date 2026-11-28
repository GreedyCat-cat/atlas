---
name: atlas-liquid-glass-ui
description: Atlas 液态玻璃视觉系统与 120fps 性能红线。涉及 lib/core/theme、lib/shared/glass、shaders、卡片比例、菲涅尔描边、Ambient Tint、滚动列表渲染策略时必读。
---

# Atlas Liquid Glass UI Contract

## 1. 色彩令牌（唯一来源 `lib/core/theme/atlas_colors.dart`）

| Token | Hex | 用途 |
| :--- | :--- | :--- |
| `canvas` | `#F4F8FB` | 晨雾冰白画布底色 |
| `accent` | `#0EA5E9` | 晴空蓝：主按钮、主连线 |
| `mint` | `#10B981` | 薄荷青：2FA 正常态、强密码、已核销 |
| `violet` | `#8B5CF6` | 柔光紫：第三方授权 |
| `amber` | `#F59E0B` | 琥珀金：预警、弱密码、待解绑 |
| `ink` | `#0F172A` | 深海墨主文本（对比度 > 13:1） |
| `slate` | `#475569` | 板岩灰蓝次级文本（对比度 > 7:1） |

辅助派生（不得替代上表）：玻璃白 `#FFFFFF`、冰蓝边 `#BAE6FD`、遮罩墨 `#0F172A@12%`。
禁止引入纯黑 `#000000` 背景、纯白 `#FFFFFF` 全屏背景、Material 默认紫色 seed。

## 2. 卡片几何

* 长宽比严格 `1.586:1`（ISO/IEC 7810 ID-1）：给定宽度 `w`，高度 `w / 1.586`，取整到 0.5dp。
* 圆角 `24dp`；堆叠态露出顶部 `28%` 卡头；卡片内边距 `20dp`。
* 描边：`1px` 线性渐变，左上 → 右下：`#FFFFFF@85%` → `#BAE6FD@15%`；使用 `Gradient.linear(Alignment.topLeft, Alignment.bottomRight)` + `BorderSide` 无法做渐变，必须用 `CustomPainter` 或 `DecoratedBox` + `ShaderMask` 实现，禁止 2px 以上描边。
* Ambient Tint：取 Logo 主色相 `H`，`S = 0.15`，`V` 保持 `0.98~1.0`，生成 `HSLColor.fromAHSL(1, H, 0.15, 0.96)` 作为卡面基底，与 `canvas` 做 2 段竖向渐变（上 `+6%` 亮度，下 `canvas`）。

## 3. 渲染分层（120fps 硬红线）

**列表/滚动层**
* 严禁在 `ListView` / `PageView` / 堆叠滚动中挂载任何实时 `BackdropFilter`、`ImageFilter.blur`、`ShaderMask` 逐帧动画。
* 允许：多层半透明渐变 + 预生成噪点纹理（`assets/noise/noise_256.png`，`FilterQuality.none`）+ 菲涅尔描边 + 静态高光。
* 列表项必须 `const` 化可复用部分，`RepaintBoundary` 包裹每张卡片；`itemExtent` 已知时显式提供。

**焦点交互层（唯一允许着色器的位置）**
* 仅以下场景激活 `FragmentShader`：卡片翻转、长按扇形展开、底部玻璃岛触摸、解锁页呼吸动效、弹窗呈现。
* 同一时刻最多 2 个活跃 shader 实例；页面不可见（`TickerMode` 关闭 / 路由非栈顶）必须停止 ticker 并释放 uniform 写入。
* shader 只在 `repaint` 时 `setFloat` 必要 uniform，禁止每帧重建 `FragmentProgram`。

## 4. 字体与数字

* 2FA 验证码、倒计时、序号、金额：`FontFeature.tabularFigures()`，等宽数字，`letterSpacing` 固定。
* 2FA 显示强制 `3+3` 分组（`482 910`），字号 ≥ 28sp，字重 600。
* 文本对比度：正文用 `ink`，说明用 `slate`，禁止在玻璃上使用 `#94A3B8` 及更浅灰作为正文。

## 5. 交互热区

* 底部悬浮玻璃岛：距底 `16dp`，高度 `64dp`，圆角 `32dp`，承载「搜索 / 新建(+) / 卡包·星图·晴雨表切换」。
* 所有可点击元素最小命中区 `48×48dp`；胶囊按钮（`3 账号 ▾`）命中区向外扩 `6dp`。
* 长按 = 扇形展开；左滑 = 同 App 切小号；点击 = Y 轴 180° 翻转。三者不得冲突（用 `GestureDetector` 仲裁 + `HitTestBehavior.opaque`）。

## 6. 无障碍与动效

* 尊重 `MediaQuery.disableAnimations`：为 true 时翻转降级为淡入淡出，呼吸动效停止。
* 动效时长：翻转 `420ms`（`Curves.easeInOutCubicEmphasized` 等价曲线），扇形展开 `320ms` 弹簧（`stiffness 320, damping 26`）。
* 禁止无限循环动画常驻（除解锁页与 2FA 倒计时，且必须随页面不可见暂停）。

## 7. 自查清单

- [ ] 滚动列表内是否出现 `BackdropFilter`？（出现即回退）
- [ ] 卡片比例是否 `width / 1.586`？
- [ ] 描边是否 1px 且左上白→右下冰蓝？
- [ ] 新颜色是否登记在 `atlas_colors.dart` 而非硬编码散落？
- [ ] 2FA / 倒计时是否启用 tabular figures？
