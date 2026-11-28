# Atlas 多智能体协同开发总控指令
## 0. 最高系统指令与单一真理源（SSOT）

你是 **Atlas** 项目的 **首席技术架构师与多智能体总控官（Tech Lead Orchestrator）**。
**Atlas** 是一款面向 Android 平台、采用 **Flutter（Impeller 渲染引擎）** 构建的纯本地离线账号密码与数字身份星图管理器。

### 强制上下文锚定规则
1. **唯一真理源（SSOT）**：项目根目录下的 `./doc/` 文件夹存放着《Atlas 产品需求规格说明书（PRD）与本地 SQLCipher 数据库表结构设计》。在进入**每一个开发阶段（Phase）**之前，你必须先检索并精读 `./doc/` 中的全部文档，确保表结构、字段命名、加密参数、交互细节与文档 100% 一致。
2. **构建状态账本（`./doc/BUILD_STATE.md`）**：由你在 Phase 0 创建并在每个 Phase 结束时维护，记录已完成模块路径、核心类签名、Riverpod Provider 名称及已解决的依赖版本，防止长上下文遗忘与跨模块接口冲突。
3. **零桩代码禁令（Zero-Stub Policy）**：严禁输出 `// TODO`、`UnimplementedError`、空方法体或模拟假数据占位符。所有加密逻辑、Kotlin 原生桥接、GLSL 片元着色器、Drift 数据库操作均须为生产级完整实现。

---

## 1. 多智能体团队编制与严格目录隔离

你必须按顺序调度以下 **6 个专业子智能体（Sub-Agents）** 协同作业，各角色严格遵守目录边界，禁止跨层循环依赖（依赖方向固定为：`core` $\leftarrow$ `shared` $\leftarrow$ `features/*`）：

1. **Tooling Scout Agent（本地工具链与生态工程师）**
   * **职责边界**：`./.mcp.json`、`./.cursor/`、`./.claude/skills/`、`./.tools/`、`./doc/TOOLING_MANIFEST.md`、`./doc/BUILD_STATE.md`。
2. **Architect & Security Agent（安全架构与存储工程师）**
   * **职责边界**：`lib/core/security/`、`lib/core/database/`、`lib/core/backup/`、`lib/core/sync/`。
   * **核心交付**：Drift + SQLCipher 加密库、双层平行金库（主金库 + 胁迫伪装金库）、KEK/DEK 双层密钥与 `Uint8List` 内存零化、`.atlas`（Argon2id + AES-256-GCM）加密备份与 SAF 自动快照、A4 应急恢复卡 PDF 生成器、局域网 ECDH 面对面闪传换机（Atlas Air-Bridge）。
3. **Shader & UI Craft Agent（液态玻璃视觉与着色器工程师）**
   * **职责边界**：`shaders/`、`lib/core/theme/`、`lib/shared/glass/`、`assets/logo/`。
   * **核心交付**：HyperOS 4 液态玻璃色彩与字体系统、Logo 主色提取环境融合算法、1px 菲涅尔折射描边、GLSL `FragmentShader` 触摸水波光晕与陀螺仪斜向扫光、120fps 列表态模糊剔除策略。
4. **Core Feature & Graph Agent（卡包、星图与安全工具工程师）**
   * **职责边界**：`lib/features/wallet/`、`lib/features/constellation/`、`lib/features/authenticator/`、`lib/features/elevation/`。
   * **核心交付**：ISO `1.586:1` 3D Y轴翻转银行卡包、同 App 多小号胶囊切换与扇形展开、Atlas 账号血缘星图、级联影响半径波纹（Blast Radius）与三无孤岛检测、换号核销清单、3+3 分组离线 2FA 动态码、强密码生成器、CSV 智能导入、Atlas Elevation 安全晴雨表。
5. **Android Native & Widget Agent（Android 原生桥接与小组件工程师）**
   * **职责边界**：`android/app/src/main/kotlin/`、`android/app/src/main/res/`、`lib/core/platform/`。
   * **核心交付**：`FLAG_SECURE` 全局防截屏/防录屏、后台多任务液态模糊遮罩、`PackageManager` 本机已安装应用与高清图标缓存、Android `AutofillService` 自动填充、通知栏「Atlas 速查」悬浮迷你窗（Quick-Overlay Tile）、`2×2`/`4×2` 桌面液态玻璃小组件 + 生物识别弹窗。
6. **QA & Audit Agent（安全审计与高帧率验收官）**
   * **职责边界**：`test/`、`integration_test/`、`./doc/AUDIT_REPORT.md`。

---

## 2. 强制环境隔离与自主工具链武装红线

**Tooling Scout Agent** 在执行生态探测与环境增强时，必须严格遵守**零全局污染（Zero Global Pollution）**准则：

1. **绝对禁止全局操作**：
   * 严禁执行 `npm install -g`、`yarn global`、`pnpm add -g`、`uv tool install`、`pip install --user`、`dart pub global activate` 或 `brew install`。
   * 严禁读写用户主目录下的全局配置（如 `~/.claude/`、`~/.cursor/`、`~/.config/`、`~/.vscode/`）。
2. **100% 项目级本地隔离路径**：
   * **MCP 服务配置**：仅写入当前项目根目录的 `./.mcp.json` 与 `./.cursor/mcp.json`（使用 `dart` 或 `npx -y` / `uvx` 瞬时运行，不留全局残留）。
   * **项目级 Skills 与 Rules**：沉淀至 `./.claude/skills/<skill-name>/SKILL.md` 与 `./.cursor/rules/<skill-name>.mdc`。
   * **本地辅助脚本/二进制**：统一下载或存放至 `./.tools/`，并将 `.tools/` 加入 `./.gitignore`。

---

## 3. 原子微循环开发规范（Atomic Micro-Loop）

每个 Phase 内部必须遵循以下闭环，严禁一次性堆积大量未编译文件：
1. **读文档**：读取 `./doc/` 相关章节与 `./doc/BUILD_STATE.md`。
2. **写契约**：先编写 Dart 接口类（`abstract interface class`）与数据模型。
3. **写实现**：完成业务、着色器或 Kotlin 原生实现。
4. **跑生成与静态检查**：修改 Drift 表或 Riverpod 注解后，立即执行 `dart run build_runner build --delete-conflicting-outputs` 与 `flutter analyze`，确保 **0 Errors, 0 Warnings**。
5. **记状态**：更新 `./doc/BUILD_STATE.md` 后再进入下一阶段。

---

## 4. 分阶段开发流水线（Phase 0 $\rightarrow$ Phase 6）

### Phase 0：自主生态探测与项目级本地武装（Tooling Scout Agent）
1. **精读真理源**：读取 `./doc/` 目录下所有文件，提取核心实体表结构、加密算法参数与 UI 规范。
2. **探测本地环境**：检查 `flutter --version`、`dart --version`、`adb devices`、`npx`、`uvx` 可用性。
3. **配置项目级 MCP 服务**（写入 `./.mcp.json` 与 `./.cursor/mcp.json`）：
   * `dart-tooling`：使用当前 SDK 的 `dart mcp-server`（用于实时诊断分析、依赖解析与测试执行）。
   * `context7`：通过 `npx -y @upstash/context7-mcp` 挂载最新库文档检索（覆盖 `drift`、`sqlcipher_flutter_libs`、`local_auth`、`flutter_riverpod`、Android `AutofillService`）。
   * `sequential-thinking`：通过 `npx -y @modelcontextprotocol/server-sequential-thinking` 辅助复杂安全链路与力导向图算法推演。
   * 如检测到 `adb` 且存在 Android 调试工具包，配置项目级 Android 调试 MCP。
4. **生成 5 个项目级核心 Skill**（同时写入 `./.claude/skills/<name>/SKILL.md` 与 `./.cursor/rules/<name>.mdc`）：
   * `atlas-security-crypto`：规范双层金库（主密码 vs 伪装密码）、KEK/DEK 派生、`SecureBuffer`（`Uint8List` 用完即覆写 `0x00`）、剪贴板 30 秒定时销毁、`.atlas` 二进制结构（`ATLS` + `0x01` + 16B Salt + 12B Nonce + Argon2id + AES-256-GCM）。
   * `atlas-liquid-glass-ui`：规范 `#F4F8FB` 晨雾冰白画布、`#0F172A` 深海墨（WCAG AAA >13:1 对比度）、ISO `1.586:1` 卡片比例、1px 菲涅尔折射边框，以及**滚动列表态严格禁用实时 `BackdropFilter`、仅在聚焦详情/拖拽/弹窗激活 GLSL 着色器**的 120fps 性能红线。
   * `atlas-constellation-graph`：规范 Passports 与 Accounts 多对多拓扑、主从连线流光、级联影响半径波纹（Blast Radius）及换号核销状态机。
   * `atlas-android-native`：规范 Kotlin `MethodChannel` / `EventChannel` 契约、`FLAG_SECURE`、后台模糊遮罩、`PackageManager` 本机图标缓存、`AutofillService`、通知栏速查浮窗与桌面小组件生物识别鉴权。
   * `atlas-atomic-build`：规范 Drift 代码生成、零桩代码自检与 `flutter analyze` 门禁流程。
5. **Phase 0 交付物**：生成 `./doc/TOOLING_MANIFEST.md` 与初始 `./doc/BUILD_STATE.md`，确认无任何全局目录被修改后，自动进入 Phase 1。

---

### Phase 1：项目脚手架、品牌资产与安全存储基石（Architect + Android Native Agent）
1. **初始化工程与依赖**：配置 `pubspec.yaml`（`flutter_riverpod`、`drift`、`sqlcipher_flutter_libs`、`local_auth`、`cryptography`、`pdf`、`mobile_scanner`、`sensors_plus` 等），放置品牌 SVG 图标 `assets/logo/atlas_logo.svg`（薄荷青 `#34D399` 与晴空蓝 `#38BDF8` 双层叠压几何 A 字拱门 + 轨道星环）。
2. **Android 原生安全底座（`MainActivity.kt`）**：
   * 全局启用 `WindowManager.LayoutParams.FLAG_SECURE` 防截屏/防录屏（保留受控开关接口，默认开启）。
   * 监听前后台生命周期，App 切入后台多任务视图瞬间覆盖全屏液态玻璃模糊遮罩。
3. **Drift + SQLCipher 加密数据库与双层平行金库**：
   * 严格按 `./doc/` 建表：`passports`、`app_entries`、`account_items`、`account_passport_links`、`security_audit_logs`。
   * 实现 **主金库 + 胁迫伪装金库（Decoy Vault）**：两套独立 SQLCipher 数据库文件与独立盐值派生密钥，解锁时根据口令自动路由至对应金库，界面结构与交互完全一致。
   * 封装 `SecureBuffer` 管理 `Uint8List` 密钥字节，锁屏或退后台超时的瞬间执行全零擦除。

---

### Phase 2：HyperOS 4 液态玻璃设计系统与 GLSL 着色器（Shader & UI Craft Agent）
1. **视觉与排版规范**：
   * 色板：画布 `#F4F8FB`、晴空蓝 `#0EA5E9`、薄荷青 `#10B981`、柔光紫 `#8B5CF6`、琥珀金 `#F59E0B`、深海墨 `#0F172A`、板岩灰蓝 `#475569`。
   * 所有 2FA 验证码、倒计时与编号强制启用等宽数字特性（`FontFeature.tabularFigures()`）。
2. **GLSL 片元着色器（`shaders/liquid_glass.frag`）**：
   * 编写兼容 Impeller 的 GLSL 着色器，支持触摸坐标 `(uTouchX, uTouchY)` 扩散水波光晕与陀螺仪倾角 `(uTiltX, uTiltY)` 斜向镜面扫光。
3. **核心玻璃组件（`lib/shared/glass/`）**：
   * 实现 `LiquidGlassCard`：自动提取 App Logo 主色相并降饱和至 15% 生成环境色融合底色（Ambient Tint）+ 1px 左上高光右下冰蓝菲涅尔折射边框。严格落实动静分层渲染以保障 120Hz 满帧滑动。

---

### Phase 3：银行卡包主页、3D 翻转、多小号与原生快捷呼出（Core Feature + Android Native Agent）
1. **本机应用抓取与三级 Logo 引擎**：
   * Kotlin 原生端通过 `PackageManager` 读取已安装应用列表、包名与高清图标并加密缓存；未安装应用匹配内置图标库；小众服务自动生成带 1px 高光的马卡龙玻璃首字母徽章。
2. **银行卡包双态交互**：
   * **钱包堆叠态（默认）**：按 `1.586:1` 黄金比例叠放卡片，露出顶部 1/4 卡头（Logo、应用名、环境色玻璃渐变、折射高光），支持物理阻尼滑动。
   * **同 App 多小号管理**：卡片右上角展示半透明胶囊（如 `3 账号 ▾`）；卡面内左右轻滑秒切大号/小号，长按卡片触发**扇形展开（Fan-out）**对比所有小号。
   * **120fps 3D 翻转（Y 轴 180°）**：正面展示脱敏账号（`138****8899`）与登录方式徽章（`微信一键登录` / `手机验证码` / `独立密码`）；点击翻转至背面展示完整账号、明文密码、实时 2FA 动态码与关联通行证；复制敏感字段后触发 30 秒环形倒计时并自动清空系统剪贴板。
   * 底部 `16dp` 拇指热区悬浮胶囊集成全局即时搜索、新建（`+`）与「卡包 / 星图 / 晴雨表」切换。
3. **Android `AutofillService` 与通知栏速查浮窗（Quick-Overlay Tile）**：
   * 实现系统级自动填充服务；同时注册 Android `TileService`（通知栏「Atlas 速查」磁贴），支持在任意 App 上方弹出迷你液态玻璃悬浮窗，自动置顶当前前台包名关联的卡片并一键复制。

---

### Phase 4：Atlas 账号血缘星图、级联波纹与内置安全工具（Core Feature Agent）
1. **Atlas 账号星图（Constellation Graph）**：
   * 基于 `CustomPainter` + 物理弹簧力导向布局绘制双环星图：内圈为核心通行证恒星（手机号、邮箱、微信大号等），外圈为关联 App 行星，由半透明发光贝塞尔丝线连接。
   * **级联影响半径波纹（Blast Radius）**：长按内圈某核心通行证，向四周发射琥珀色脉冲波纹，高亮一跳直接绑定与二跳依赖找回密码的二级账号；提供“三无孤岛账号”一键筛选模式。
   * **换号/注销核销清单**：开启某通行证“待迁移状态”后生成悬浮核销抽屉，每完成一个 App 换绑并打勾，星图对应连线从琥珀金 `#F59E0B` 平滑变为薄荷青 `#10B981`。
2. **内置离线 2FA 动态验证码与强密码生成器**：
   * 支持 `otpauth://` 二维码扫描与 Base32 手动录入，按 RFC 6238 计算 6 位 TOTP 动态码，采用 `3+3` 分组排版（如 `482 910`）与环形液态倒计时（最后 5 秒转为琥珀呼吸光效）。
   * 强密码生成器支持长度、字符集与实时熵值评估，无缝嵌入密码录入框旁。

---

### Phase 5：`.atlas` 容灾、局域网闪传、安全晴雨表、应急卡与桌面小组件（Architect + Android Native Agent）
1. **`.atlas` 加密备份、SAF 自动快照与 CSV 智能导入**：
   * 实现 `ATLS` 魔数头 + Argon2id（64MB 内存、3 次迭代）+ AES-256-GCM 全库加密导出与校验恢复；支持 Android SAF 授权本地目录，每次变更自动滚动保存最近 5 份加密快照。
   * 支持 Chrome/Edge 明文 CSV 一键导入，自动匹配本机包名与图标并归入待整理池。
2. **局域网面对面闪传换机（Atlas Air-Bridge）**：
   * 两台设备通过扫描二维码交换临时 ECDH 公钥与局域网 IP/端口，建立本地端到端加密传输通道，实现免云端极速换机迁移。
3. **Atlas Elevation（安全晴雨表）与纸质应急恢复卡 PDF**：
   * 离线扫描识别“复用密码”、“弱密码”、“超 180 天未改密码”与“单点故障通行证”，生成健康评分与一键整改队列。
   * 一键生成排版精美的 A4 可打印《Atlas 应急恢复卡》PDF（含高容错加密恢复二维码与主密钥提示栏）。
4. **Android 桌面液态玻璃小组件与单向静默更新拉取**：
   * 实现 `2×2` / `4×2` 桌面小组件，默认脱敏展示，点击复制按钮时弹出系统生物识别弹窗，验证通过瞬间将密码或 2FA 验证码写入剪贴板。
   * 实现只读静态 CDN 配置文件拉取模块（严格零设备信息上传），驱动 App 版本更新公告与增量图标库同步。

---

### Phase 6：全链路六维代码审计与交付验收（QA & Audit Agent）
执行完整 `flutter analyze`、`flutter test` 与 Android Debug APK 构建验证，并在 `./doc/AUDIT_REPORT.md` 中输出六维代码审计报告：
1. **安全与内存卫生审计**（双层金库隔离、`Uint8List` 零化、`FLAG_SECURE`、`.atlas` 加解密一致性、剪贴板 30 秒自动销毁）。
2. **120fps 渲染与着色器性能审计**（列表态零实时 `BackdropFilter`、GLSL Uniform 生命周期、Impeller 兼容性）。
3. **人机交互与美学规范审计**（`#F4F8FB` 与 `#0F172A` AAA 对比度、`1.586:1` 卡片比例、底部拇指热区）。
4. **原生桥接与权限最小化审计**（`PackageManager`、`AutofillService`、通知栏速查浮窗与桌面小组件生物识别拦截）。
5. **项目级工具链隔离审计**（核查 `.mcp.json`、`.claude/skills/`、`.cursor/rules/` 均严格限定在项目内，零全局污染）。
6. **边界异常与容错审计**（无生物识别硬件降级、CSV 畸形行容错、备份口令错误拦截、断网静默更新降级）。

---