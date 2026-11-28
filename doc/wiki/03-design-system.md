# 03 · 设计系统

> 权威来源：`doc/atlas.md` §3。实现约束详见 `.claude/skills/atlas-liquid-glass-ui/SKILL.md`。

## 1. 色彩

| Token | Hex | 语义 | 对比度 |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F4F8FB` | 晨雾冰白画布 | — |
| `accent` | `#0EA5E9` | 晴空蓝：主按钮、主连线 | 白底 3.0:1（大字号/图形） |
| `mint` | `#10B981` | 薄荷青：正常态、已核销 | — |
| `violet` | `#8B5CF6` | 柔光紫：第三方授权 | — |
| `amber` | `#F59E0B` | 琥珀金：预警、待解绑 | — |
| `ink` | `#0F172A` | 深海墨主文本 | > 13:1（AAA） |
| `slate` | `#475569` | 板岩灰蓝次级文本 | > 7:1 |

派生：`glassWhite #FFFFFF@85%`、`rimIce #BAE6FD@15%`、`scrim #0F172A@12%`。
禁用：纯黑背景、纯白全屏、Material 默认紫 seed、`#94A3B8` 及更浅作正文。

## 2. 字体

* 字族：系统默认（Android: Roboto / MiSans 自动回退），不引入网络字体。
* 数字：2FA、倒计时、编号强制 `FontFeature.tabularFigures()`。
* 层级：H1 28/600、H2 22/600、Card Title 18/600、Body 14/400、Caption 12/500 + `slate`。
* 2FA 码 34sp/600，`3+3` 分组（`482 910`）。

## 3. 玻璃配方（三层）

```
Layer 1 底色：Ambient Tint 渐变（Logo 色相 H，S=0.15，上 96% 亮 → canvas）
Layer 2 玻璃：白色 85%→45% 斜向渐变 + 噪点纹理（noise_256.png, opacity 0.04）
Layer 3 描边：1px 线性渐变 左上 #FFFFFF@85% → 右下 #BAE6FD@15%
           + 顶部内阴影 0 1px 0 #FFFFFF@60%（高光脊线）
```

* 圆角 `24dp`，卡片宽高比 `1.586:1`。
* 堆叠态露出顶部 `28%`。
* 焦点态额外一层径向高光（shader 或 `RadialGradient`），仅 1 个实例。

## 4. 性能分层（120fps）

| 层级 | 场景 | 允许 | 禁止 |
| :--- | :--- | :--- | :--- |
| 静态层 | 列表滚动、卡包堆叠 | 渐变、噪点、描边、`RepaintBoundary` | `BackdropFilter`、逐帧 `ShaderMask`、实时 blur |
| 焦点层 | 翻转、扇形展开、玻璃岛触摸、解锁呼吸 | `FragmentShader`、`AnimatedBuilder`、弹簧 | 同屏 >2 个 shader |
| 遮罩层 | 后台隐私遮罩 | 单次 `ImageFilter.blur(28)` | 与列表同时活跃 |

* 每次 `paint` 前检查 `TickerMode.of(context)`；离屏即停。
* 帧预算：UI ≤ 8.33ms，Raster ≤ 8.33ms（120Hz）。

## 5. 几何与热区

* 卡片：`w / 1.586`，圆角 24，内边距 20。
* 底部玻璃岛：距底 16dp、高 64dp、圆角 32dp；含搜索、`+`、三视图切换。
* 最小命中 48×48dp；胶囊 `3 账号 ▾` 向外扩 6dp。
* 星图：恒星 28–40dp，行星 16dp，最小间距 72dp。

## 6. 动效

| 交互 | 时长 | 曲线 |
| :--- | :--- | :--- |
| 3D 翻转 | 420ms | easeInOutCubic |
| 扇形展开 | 320ms | spring(stiffness 320, damping 26) |
| 焦点高亮 | 180ms | easeOut |
| 核销变色 | 280ms | linear |
| 星图脉冲 | 900ms ×3 圈 | easeOut |
| 解锁呼吸 | 2400ms 循环 | sine |

`MediaQuery.disableAnimations` 为真时：翻转→淡入淡出，循环动画停止。

## 7. 图标与品牌

* 品牌：`assets/logo/atlas_logo.svg`，双层叠压 A 字拱门 + 轨道星环，薄荷青 `#34D399` 与晴空蓝 `#38BDF8`。
* 三级 Logo 引擎：`INSTALLED_APP`（原生取高清）→ `BUILTIN_PACK`（内置 SVG 包，CDN 增量）→ `MONOGRAM`（首字母 + 品牌色玻璃徽章，1px 高光）。
* 徽章：取名称首字符（中文取首字，英文取首字母大写），背景 `HSL(H, 0.35, 0.92)`，文字 `HSL(H, 0.55, 0.32)`。

## 8. 交互仲裁

* 点击 = 翻转；左滑 = 切小号；长按 = 扇形展开。
* 用 `RawGestureDetector` 仲裁：水平位移 > 12dp 判滑动；按下 > 380ms 未移动判长按；其余判点击。
* 列表滚动优先于卡内横滑（垂直位移 > 水平位移 1.5 倍时交还滚动）。

## 9. 实现落点（Phase 2 已落地）

| 主题 | 文件 |
| :--- | :--- |
| 色板令牌 | `lib/core/theme/atlas_palette.dart` |
| 排版（含等宽数字） | `lib/core/theme/atlas_typography.dart` |
| 动效令牌 | `lib/core/theme/atlas_motion.dart` |
| Ambient Tint | `lib/core/theme/ambient_tint.dart` |
| GLSL | `shaders/liquid_glass.frag` |
| 静态玻璃层 | `lib/shared/glass/glass_surface_painter.dart` |
| 焦点玻璃层 | `lib/shared/glass/liquid_glass_focus_painter.dart` |
| 卡片 | `lib/shared/glass/liquid_glass_card.dart` |
| 画布 | `lib/shared/glass/atlas_canvas.dart` |

### 9.1 Shader Uniform 契约

| 下标 | Uniform | 说明 |
| :--- | :--- | :--- |
| 0,1 | `uSize` | 卡片像素尺寸 |
| 2 | `uTime` | 秒（动画控制器 12s 周期） |
| 3,4 | `uTouch` | 手指归一化坐标；抬手后置为 `(0.5, -0.4)` 使水波离场 |
| 5,6 | `uTilt` | 加速度计换算的倾角（-1..1） |
| 7,8,9 | `uTint` | 环境色 RGB |
| 10 | `uIntensity` | 下层 1.0 / 上层 0.28 |

### 9.2 双层焦点策略

* 内容之下：完整强度（透过输入框边缘的可视区域渗出玻璃感）；
* 内容之上：0.28 强度（掠过按钮与输入框的镜面反射）；
* 两层共用同一 `ValueNotifier`（touch/tilt）与动画时钟，`CustomPainter.repaint` 驱动，不重建 Widget；
* 抬手后水波中心移出卡片，表面回到静态玻璃，只保留陀螺仪扫光。

### 9.3 QA 截图开关

```powershell
flutter build apk --debug --dart-define=ATLAS_ALLOW_SCREENSHOTS=true
```

* 仅在 `kDebugMode` 且显式传入该 define 时调用 `setFlagSecure(false)`；
* 原生侧**不持久化**关闭状态，进程重启即恢复防截屏（ADR-018）。

### 9.4 真机视觉参考

![Phase 2 解锁页：晨雾画布 + 玻璃面板 + 触摸水波](assets/phase2-unlock-glass.png)

> SM G9900 / Android 15，QA 构建（截图开关仅当次生效）。触摸面板上沿时可见局部冰蓝水波光晕。
