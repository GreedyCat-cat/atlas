# 01 · 领域模型

> 权威来源：`doc/atlas.md` §5。本页只做索引与解读，冲突时以 PRD 为准。

## 1. 实体关系

```
app_groups (1) ──< (N) account_entries (N) >──< (N) identity_passports
                              │
                              └──< account_passport_links >──┘
vault_meta（单行，CHECK id = 1）
security_audit_logs（增量扩展表，仅审计事件）
```

* 一张银行卡 = 一个 `app_groups` 行，其下 N 个小号。
* 一条小号可同时绑定多张通行证：微信授权登录 + 密保绑定备用手机号（多对多）。
* 删除主卡级联删除小号与边（`ON DELETE CASCADE`）。

## 2. 表：`vault_meta`（单行）

| 列 | 类型 | 语义 |
| :--- | :--- | :--- |
| `id` | INTEGER PK `CHECK(id=1)` | 恒定 1 |
| `schema_version` | INTEGER | Drift schema 版本，起始 1 |
| `kdf_salt` | TEXT | Base64(16B) Argon2id 盐 |
| `biometric_enabled` | INTEGER | 0/1 |
| `auto_lock_seconds` | INTEGER | 默认 60 |
| `clipboard_clear_seconds` | INTEGER | 默认 30 |
| `auto_backup_uri` | TEXT | SAF 目录 URI |
| `last_cdn_manifest_etag` | TEXT | 只读清单缓存 |
| `last_cdn_version_notified` | TEXT | 已提醒版本 |
| `created_at` / `updated_at` | INTEGER | 毫秒 UTC |

> 实现补充：盐与「被封装的 DEK」存放在库外的密钥信封 `atlas_vault.key`（因解锁前无法读取加密库内部），
> `kdf_salt` 仅作诊断留存，见 ADR-002 与 `lib/core/security/key_envelope.dart`。

## 3. 表：`identity_passports`

| 列 | 取值 |
| :--- | :--- |
| `passport_type` | `PHONE` / `EMAIL` / `WECHAT` / `APPLE_ID` / `GOOGLE` / `QQ` / `OTHER` |
| `display_name` | 如「主用手机号 (138\*\*\*\*8899)」 |
| `identifier_value` | 完整号码 / 邮箱 / 微信号 |
| `accent_color_hex` | 星图节点光晕色 |
| `is_2fa_protected` | 0/1，该通行证自身是否开启 2FA |
| `migration_status` | `ACTIVE` / `MIGRATING` / `ARCHIVED` |
| `sort_order` | 内圈排列顺序 |

## 4. 表：`app_groups`

| 列 | 取值 |
| :--- | :--- |
| `app_name` | 显示名，如「哔哩哔哩」 |
| `package_name` | `tv.danmaku.bili`，用于图标与自动填充匹配 |
| `website_url` | CSV 导入与网页匹配 |
| `icon_source_type` | `INSTALLED_APP` / `BUILTIN_PACK` / `MONOGRAM` |
| `icon_ref` | 内置图标 Key 或缓存相对路径 |
| `dominant_color_hex` | 提取的主色相（Ambient Tint 输入），默认 `#0EA5E9` |
| `is_pinned` / `sort_order` | 置顶与排序 |

## 5. 表：`account_entries`

| 列 | 取值 |
| :--- | :--- |
| `auth_method` | `PASSWORD` / `SMS_CODE` / `OAUTH_WECHAT` / `OAUTH_APPLE` / `OAUTH_OTHER` / `PASSKEY` |
| `account_alias` | 「默认账号」「大号」「游戏小号」 |
| `username_or_account` | 第三方授权时可为空 |
| `encrypted_password` | 整库加密下的密码正文（应用层不做二次加密） |
| `password_strength_score` | 0–100，由本地评估器写入 |
| `password_hash_fingerprint` | 加盐局部哈希，仅用于复用检测（不可逆） |
| `totp_secret` | Base32，可空 |
| `totp_digits` / `totp_period` | 默认 6 / 30 |
| `security_questions_json` | 密保问题与恢复码数组 |
| `password_updated_at` | 超 180 天未改的判定依据 |

## 6. 表：`account_passport_links`

| 列 | 取值 |
| :--- | :--- |
| `relation_type` | `PRIMARY_LOGIN`（主登录）/ `RECOVERY_BINDING`（密保换绑）/ `OAUTH_GRANT`（第三方授权） |
| `is_unlinked` | 0 = 仍绑定（琥珀金）/ 1 = 已核销（薄荷青） |
| `unlinked_at` | 核销时间戳，取消核销需清空 |

唯一约束：`UNIQUE(account_entry_id, passport_id, relation_type)`。

## 7. 索引（性能契约）

* `idx_app_groups_pinned_sort (is_pinned DESC, sort_order ASC)` → 卡包首屏
* `idx_account_entries_group (app_group_id)` → 小号折叠
* `idx_account_entries_fingerprint (password_hash_fingerprint)` → 复用检测
* `idx_links_passport (passport_id)` / `idx_links_account (account_entry_id)` → 星图双向遍历

## 8. 派生指标（不落库，查询即算）

| 指标 | 定义 |
| :--- | :--- |
| 复用密码 | 同一 `password_hash_fingerprint` 出现在 ≥2 个不同 `app_group_id` |
| 弱密码 | `password_strength_score < 50` |
| 超期未改 | `now - password_updated_at > 180d` |
| 单点故障通行证 | 一个 `is_2fa_protected = 0` 的通行证关联 ≥40 个账号 |
| 三无孤岛 | 无 link、无 `totp_secret`、无 `security_questions_json` |
| 健康分 | 100 − 加权扣分（复用 ×3、弱密码 ×2、超期 ×1、单点 ×5，封顶 100） |
