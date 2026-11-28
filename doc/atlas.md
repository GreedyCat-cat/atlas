# Atlas（阿特拉斯）产品需求规格说明书（PRD）与本地数据库架构设计

* **文档版本：** v1.0（MVP 个人深度打磨版 + 大众化扩展底座）
* **产品名称：** Atlas（阿特拉斯——数字身份星图与液态玻璃金库）
* **目标平台：** Android 首发（Android 10 / API 29 及以上，架构预留跨端拓展性）
* **核心技术栈：** Flutter (Dart 3+, Impeller 渲染引擎, GLSL FragmentShader) + SQLCipher (`sqflite_sqlcipher`) + Android Native Kotlin

---

## 1. 产品定位与核心价值

### 1.1 产品愿景
解决现代移动互联网时代**“App 数量爆炸导致密码遗忘”**以及**“账号注册来源与绑定关系混乱（分不清是手机号验证码、微信授权还是邮箱密码登录）”**的两大核心痛点。Atlas 将**银行卡包的实体质感**与**账号血缘星图关系网**融为一体，在纯本地离线、零云端依赖的前提下，为用户提供兼具极致安全与 120fps 液态玻璃美学的数字身份管理体验。

### 1.2 核心差异化支柱
1. **双视角管理（卡包视角 × 星图视角）：** 既能像翻阅银行卡一样优雅地管理单个 App 的多个小号，也能切换至“Atlas 账号星图”从底层通行证（手机号、邮箱、微信）俯瞰所有关联应用，并支持一键生成“换号/注销核销清单”。
2. **明确区分认证方式：** 摒弃传统密码管理器“万物皆密码”的僵化表单，原生支持**独立密码、手机验证码、第三方快捷授权（微信/Apple/QQ/Google）、Passkey 生物识别**四类认证模式。
3. **HyperOS 4 启发之液态玻璃美学：** 晨雾清新高明度配色、卡片环境色感知融合（Ambient Tint）、1px 菲涅尔折射高光描边，以及基于片元着色器（FragmentShader）的指尖扩散光晕。
4. **物理隔离的零信任隐私架构：** 无需注册账号、无用户数据上云，支持 `.atlas` 强加密备份与纸质 A4 应急恢复卡；仅通过单向只读静态 CDN 拉取版本公告与增量品牌图标库。

---

## 2. 系统架构与安全容灾设计

### 2.1 零信任纯本地离线架构
* **本地主密钥派生：** 用户首次启动设置主密码（Master Password）并绑定生物识别（指纹/面容）。主密码绝不落盘，仅在内存中通过 **Argon2id** 算法派生 256 位数据加密密钥（DEK）用于解锁 SQLCipher 数据库。
* **内存密钥生命周期管理：** 解锁后的密钥以 `Uint8List` 驻留内存；当 App 退入后台超过设定阈值（默认 60 秒）或用户主动锁定时，立即执行全零覆写（Zero-fill）并释放内存，强制下次进入重新验证。
* **系统级防窥与防截屏：**
  * 全局注入 Android 原生 `WindowManager.LayoutParams.FLAG_SECURE`，彻底拦截系统截屏与第三方录屏软件。
  * 监听生命周期 `onPause` / `AppLifecycleState.inactive`，切入系统多任务卡片视图时，界面瞬间覆盖一层液态玻璃高斯模糊隐私遮罩。
  * 复制密码或 2FA 验证码后，启动 30 秒倒计时，到期自动清空系统剪贴板。

### 2.2 单向只读静默更新机制（无用户账号推送）
为兼顾大众化产品的版本触达与绝对隐私承诺，App 仅在联网时向静态 CDN 请求一个轻量的只读配置文件（`manifest.json`），**请求头不携带任何设备唯一识别码（IMEI/OAID）或金库数据**：
* **App 版本更新与官方公告：** 检测版本号比对，若有新版本或安全公告，在主页右上角以一枚柔和呼吸的冰蓝胶囊提示。
* **品牌图标与主题色增量库：** 定期同步新增主流 App 图标映射与推荐玻璃渐变色值。
* **解绑/注销指引知识库：** 更新各大主流 App 更换手机号或注销账号的路径提示文案。

### 2.3 专有加密备份规范（`.atlas` 格式）与容灾
* **文件结构：** `[4B 魔数 "ATLS"] + [1B 版本号 0x01] + [16B 随机 Salt] + [12B 随机 Nonce] + [AES-256-GCM 密文载荷 + 16B AuthTag]`。
* **加密参数：** 用户导出时输入独立备份口令，采用 **Argon2id**（内存开销 $64\text{ MB}$，迭代次数 $3$，并行度 $2$）派生密钥，结合 **AES-256-GCM** 对完整的 SQLite 数据库及自定义图标资源进行认证加密。
* **双轨容灾机制：**
  1. **无感自动本地快照：** 通过 Android 存储访问框架（SAF）授权用户指定的本地文件夹（如 `Documents/Atlas_Backups`），每次新增、修改或删除账号后静默生成一份加密 `.atlas` 文件，滚动保留最近 5 份。
  2. **智能 CSV 导入：** 支持导入 Chrome / Edge 导出的密码 CSV 文件，自动解析域名并匹配本机已安装 App 的包名与图标，批量归入“待整理通行证”池。

---

## 3. 视觉系统与人机交互（HCI）规范

### 3.1 「晨雾空气感」色彩系统
告别刺眼纯白与沉闷暗黑，采用低饱和度冷调清新色阶，确保文字对比度严格满足无障碍标准：

| 色彩角色 | 色值 | 透明度/渐变规则 | 心理学与交互语义 |
| :--- | :--- | :--- | :--- |
| **画布主背景** | `#F4F8FB` | 晨雾冰白（底色） | 降低 OLED 屏幕蓝光眩光，衬托上层玻璃通透感。 |
| **主交互强调色** | `#0EA5E9` | 晴空蓝 | 传达秩序、清透与信任，用于核心按钮与主连线。 |
| **安全与通行态** | `#10B981` | 薄荷青 | 赋予呼吸感，用于 2FA 正常态、强密码、换号已核销。 |
| **第三方授权色** | `#8B5CF6` | 柔光紫 | 区分微信/Apple 等第三方授权登录与独立密码登录。 |
| **预警与待办色** | `#F59E0B` | 琥珀金 | 提示超期未改密码、弱密码及“换号待解绑清单”。 |
| **主文本色** | `#0F172A` | 深海墨（对比度 $> 13:1$） | 满足 WCAG AAA 级标准，保障毛玻璃上的文字锐利度。 |
| **次级文本色** | `#475569` | 板岩灰蓝（对比度 $> 7:1$） | 用于脱敏账号、绑定关系说明与时间戳。 |

### 3.2 液态玻璃材质与 120fps 性能分级规范
* **环境色感知融合（Ambient Tint）：** 自动提取 App Logo 的主色相（Hue），将饱和度降至 $15\%$ 后融入对应银行卡的玻璃基底渐变中，使每张卡片自带温和的品牌光晕。
* **菲涅尔折射描边（Fresnel Rim Light）：** 每张卡片边缘绘制 $1\text{ px}$ 渐变高光边框——左上受光面为 `85%` 不透明纯白 `#FFFFFF`，右下背光面过渡为 `15%` 冰蓝 `#BAE6FD`。
* **动静分层渲染策略（保 120Hz 满帧）：**
  * **列表滑动层：** 严禁在滚动列表中同时挂载多个实时 `BackdropFilter`，改用多层半透明渐变叠加噪点纹理与菲涅尔描边，确保 120fps 零掉帧。
  * **焦点交互层：** 仅在用户点击展开卡片、长按扇形摊开或触摸底部悬浮导航栏时，激活 Flutter `FragmentShader`（GLSL 片元着色器），渲染指尖水波扩散光晕与随陀螺仪倾角流动的镜面高光。

### 3.3 人因工程学（HCI）核心交互法则
* **黄金比例实体隐喻：** 账号卡片严格遵循国际银行卡长宽比 **$1.586:1$**（ISO/IEC 7810 ID-1），圆角 `24dp`，强化“数字资产金库”的心理秩序感。
* **米勒定律（Miller's Law）控制视觉熵：** 同一 App 的多个小号默认折叠为单张主卡，右上角悬浮磨砂胶囊（如 `3 账号 ▾`）。卡面左右轻滑秒切大小号；长按触发**扇形展开（Fan-out）**同时对比所有小号。
* **菲茨定律（Fitts's Law）单手热区：** 搜索触发器、快速新建（`+`）及视图切换器全部收敛于屏幕底部 `16dp` 悬浮玻璃岛，单手拇指无需大幅移动即可完成 90% 高频操作。

---

## 4. 功能需求规格（Functional Requirements）

### 4.1 金库解锁与纸质应急恢复卡（F1）
* **F1.1 生物识别与主密码解锁：** 启动页展示几何 A 字玻璃呼吸动效，自动唤起 Android `BiometricPrompt`；验证失败或超过安全周期时平滑降级为主密码键盘。
* **F1.2 纸质《Atlas 应急恢复卡》生成器：** 初始化向导及安全中心支持一键导出排版精美的 A4 PDF 文件，内含加密恢复二维码、主密码提示栏及安全保管指引，供用户打印后物理锁存。

### 4.2 银行卡包主页与三层 Logo 引擎（F2）
* **F2.1 双浏览模式切换：**
  * **钱包堆叠模式（默认）：** 卡片纵向叠放，露出顶部 $28\%$ 卡头（显示高清 Logo、App 名称、主色调渐变及顶部折射高光），上下滑动带物理阻尼弹簧反馈。
  * **聚焦轮播模式：** 点击任一卡片平滑放大居中，支持左右横滑浏览相邻卡片。
* **F2.2 银行卡 3D 翻转与防窥：**
  * **正面（安全展示态）：** 展示 App Logo、应用名、账号备注（如“工作号”）、认证方式彩色徽章（如 `微信一键登录`）、脱敏账号（如 `138****8899`）。
  * **背面（隐私详情态）：** 点击卡片执行 $180^\circ$ Y 轴 3D 翻转（伴随流光扫过），展示完整账号、明文密码（带一键复制按钮与 30 秒倒计时光环）、内置 2FA 动态验证码、关联通行证标签及自定义备注。
* **F2.3 三层 App Logo 自动获取引擎：**
  1. **本机已安装应用直读（首选）：** 通过 Android `PackageManager` 扫描用户手机已安装应用，点选即可直接提取高清原版图标、应用名及包名。
  2. **内置图标包 + 静态 CDN 增量包（补充）：** 内置 Top 300 高频应用与网站矢量图标，并通过静默更新扩充。
  3. **液态玻璃首字母徽章（兜底）：** 未匹配到的服务自动提取名称首字符，结合品牌色相生成带高光描边的玻璃圆角徽章。

### 4.3 Atlas 账号星图与换号核销系统（F3）
* **F3.1 双环发光拓扑图谱：**
  * **内圈恒星节点：** 用户的核心通行证（如“主用手机号”、“备用手机号”、“常用邮箱”、“微信大号”）。
  * **外圈行星节点：** 所有录入的 App 卡片，通过半透明发光贝塞尔曲线与内圈通行证相连。
* **F3.2 焦点-背景分离高亮：** 点击内圈任一通行证，与其关联的所有 App 节点瞬间点亮、连线流光加速流动，其余无关节点自动退隐至 $20\%$ 透明度。
* **F3.3 「换号/注销核销清单」：** 点击任一通行证右上角“模拟换号/注销”，星图底部弹出悬浮核销抽屉，列出所有受影响的 App；用户每前往对应 App 完成解绑并勾选，星图上的连线即从琥珀金（`#F59E0B`）转为薄荷绿（`#10B981`），直至全部核销归零。

### 4.4 集成式密码生成器与离线 2FA 令牌（F4）
* **F4.1 随机强密码生成器：** 嵌入编辑页与独立工具抽屉，支持调节长度（$8 \sim 32$ 位）、字符集（大小写字母、数字、特殊符号）、排除易混淆字符（`0/O`, `1/l/I`），实时展示熵值强度条。
* **F4.2 离线 2FA 动态验证码（TOTP）：** 支持扫描标准 `otpauth://totp/...` 二维码或手动输入 Base32 密钥；生成 6 位验证码采用 `$3+3$` 分组排版（如 `482 910`）与等宽数字字体，右侧配有液态环形倒计时，最后 5 秒转为琥珀色温和呼吸提示。

### 4.5 数字海拔 / 安全晴雨表（F5）
在“安全中心”顶部以动态气象卡片呈现纯本地安全审计结果：
* 扫描并量化**密码复用率**（多个不同 App 使用相同密码）、**弱密码条目**、**超 180 天未更换密码**以及**高风险单点通行证**（例如 40 个以上核心账号全绑定在未开启二次验证的单一邮箱上），提供一键直达修改的整改队列。

### 4.6 Android 桌面液态玻璃小组件（F6）
* 提供 `$2\times 2$`（单卡快捷复制）与 `$4\times 2$`（高频账号/2FA 令牌双列）桌面小组件。
* 桌面态仅显示应用图标与脱敏账号；点击“复制密码”或“复制验证码”时，唤起无背景透明生物识别验证弹窗，指纹通过瞬间将内容写入剪贴板并启动 30 秒自动清空计时。

---

## 5. 本地 SQLCipher 数据库表结构设计

数据库文件名：`atlas_vault.db`（全库通过 SQLCipher AES-256 加密，开启外键约束 `PRAGMA foreign_keys = ON;`）。

### 5.1 实体关系概览（ER 逻辑）
* `identity_passports`（通行证）与 `account_entries`（具体账号/小号）通过 `account_passport_links` 建立**多对多关联**（例如：某游戏账号既通过“微信大号”快捷登录，又在账号安全中心绑定了“备用手机号”）。
* `app_groups`（应用卡片主表）与 `account_entries` 为**一对多关联**，实现“一卡折叠多小号”。

### 5.2 完整 DDL 建表语句

```sql
-- 1. 金库元数据与全局配置表
CREATE TABLE vault_meta (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    schema_version INTEGER NOT NULL DEFAULT 1,
    kdf_salt TEXT NOT NULL,                     -- Base64 编码的 16 字节随机盐
    biometric_enabled INTEGER NOT NULL DEFAULT 1,
    auto_lock_seconds INTEGER NOT NULL DEFAULT 60,
    clipboard_clear_seconds INTEGER NOT NULL DEFAULT 30,
    auto_backup_uri TEXT,                       -- Android SAF 授权备份目录 URI
    last_cdn_manifest_etag TEXT,                -- 静态更新清单缓存标识
    last_cdn_version_notified TEXT,             -- 已提醒过的最新版本号
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);

-- 2. 核心身份通行证表（星图内圈节点：手机号、邮箱、微信、Apple ID 等）
CREATE TABLE identity_passports (
    id TEXT PRIMARY KEY,                        -- UUID v4
    passport_type TEXT NOT NULL,                -- 枚举: PHONE, EMAIL, WECHAT, APPLE_ID, GOOGLE, QQ, OTHER
    display_name TEXT NOT NULL,                 -- 如 "主用手机号 (138****8899)"、"主力工作邮箱"
    identifier_value TEXT NOT NULL,             -- 完整号码/邮箱地址/微信号
    accent_color_hex TEXT NOT NULL,             -- 星图节点光晕主色
    is_2fa_protected INTEGER NOT NULL DEFAULT 0,-- 该通行证自身是否已开启二次验证 (0/1)
    migration_status TEXT NOT NULL DEFAULT 'ACTIVE', -- 枚举: ACTIVE(正常), MIGRATING(待换号核销), ARCHIVED(已注销)
    notes TEXT,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);

-- 3. 应用卡片主表（银行卡包视图的每一张物理卡片）
CREATE TABLE app_groups (
    id TEXT PRIMARY KEY,                        -- UUID v4
    app_name TEXT NOT NULL,                     -- 应用名称，如 "哔哩哔哩"
    package_name TEXT,                          -- Android 包名，如 "tv.danmaku.bili"（用于提取本机图标与后续自动填充）
    website_url TEXT,                           -- 关联网址，如 "https://www.bilibili.com"
    icon_source_type TEXT NOT NULL DEFAULT 'MONOGRAM', -- 枚举: INSTALLED_APP, BUILTIN_PACK, MONOGRAM
    icon_ref TEXT,                              -- 内置图标Key 或 缓存图标相对路径
    dominant_color_hex TEXT NOT NULL DEFAULT '#0EA5E9', -- 提取的主色相（用于生成玻璃环境色渐变）
    is_pinned INTEGER NOT NULL DEFAULT 0,       -- 是否置顶 (0/1)
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);

-- 4. 账号与小号明细表（支持同一 App 挂载多个小号）
CREATE TABLE account_entries (
    id TEXT PRIMARY KEY,                        -- UUID v4
    app_group_id TEXT NOT NULL,                 -- 外键关联 app_groups.id
    account_alias TEXT NOT NULL DEFAULT '默认账号', -- 小号标签，如 "大号"、"游戏小号"、"公司账号"
    auth_method TEXT NOT NULL,                  -- 枚举: PASSWORD, SMS_CODE, OAUTH_WECHAT, OAUTH_APPLE, OAUTH_OTHER, PASSKEY
    username_or_account TEXT,                   -- 登录账号/用户名（第三方授权登录时可为空）
    encrypted_password TEXT,                    -- 密码正文（已受 SQLCipher 整库加密）
    password_strength_score INTEGER DEFAULT 0,  -- 密码强度评分 (0-100)
    password_hash_fingerprint TEXT,             -- 加盐局部哈希指纹（仅用于本地安全晴雨表检测密码复用）
    totp_secret TEXT,                           -- 离线 2FA Base32 密钥（可选）
    totp_digits INTEGER NOT NULL DEFAULT 6,
    totp_period INTEGER NOT NULL DEFAULT 30,
    security_questions_json TEXT,               -- 密保问题与恢复码 JSON 数组
    expire_at INTEGER,                          -- 会员到期或密码计划轮换时间戳（可选）
    notes TEXT,
    password_updated_at INTEGER NOT NULL,       -- 上次修改密码时间（用于计算超 180 天未改）
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (app_group_id) REFERENCES app_groups(id) ON DELETE CASCADE
);

-- 5. 账号与通行证血缘关联边表（驱动 Atlas 星图与换号核销清单）
CREATE TABLE account_passport_links (
    id TEXT PRIMARY KEY,                        -- UUID v4
    account_entry_id TEXT NOT NULL,             -- 外键关联 account_entries.id
    passport_id TEXT NOT NULL,                  -- 外键关联 identity_passports.id
    relation_type TEXT NOT NULL DEFAULT 'PRIMARY_LOGIN', -- 枚举: PRIMARY_LOGIN(主登录方式), RECOVERY_BINDING(密保/换绑手机), OAUTH_GRANT(第三方授权)
    is_unlinked INTEGER NOT NULL DEFAULT 0,     -- 换号核销状态: 0=仍绑定(琥珀金), 1=已解绑核销(薄荷绿)
    unlinked_at INTEGER,
    created_at INTEGER NOT NULL,
    UNIQUE(account_entry_id, passport_id, relation_type),
    FOREIGN KEY (account_entry_id) REFERENCES account_entries(id) ON DELETE CASCADE,
    FOREIGN KEY (passport_id) REFERENCES identity_passports(id) ON DELETE CASCADE
);

-- 6. 索引优化（保障千级账号下 120fps 检索与星图秒开）
CREATE INDEX idx_app_groups_pinned_sort ON app_groups(is_pinned DESC, sort_order ASC);
CREATE INDEX idx_account_entries_group ON account_entries(app_group_id);
CREATE INDEX idx_account_entries_fingerprint ON account_entries(password_hash_fingerprint);
CREATE INDEX idx_links_passport ON account_passport_links(passport_id);
CREATE INDEX idx_links_account ON account_passport_links(account_entry_id);
```

---

## 6. 非功能性需求与验收标准（NFRs）

1. **渲染性能：** 在支持高刷的 Android 真机上，卡包页面容纳 $100$ 张应用卡片快速滑动时，UI 线程与 Raster 线程帧耗时均须稳定在 $8.33\text{ ms}$（$120\text{ fps}$）以内，掉帧率 $< 1\%$。
2. **启动与解锁响应：** 冷启动至生物识别弹窗弹出耗时 $< 600\text{ ms}$；生物识别验证通过至卡包首屏渲染完成耗时 $< 300\text{ ms}$。
3. **安全合规与零网络泄露：** 除主动触发静态更新检查或手动点击外部帮助链接外，抓包工具监控全生命周期网络请求数必须严格等于 $0$；任何截屏操作均须输出全黑画面或被系统拦截。