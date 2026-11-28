# 02 · 安全模型

> 权威来源：`doc/atlas.md` §2。实现约束详见 `.claude/skills/atlas-security-crypto/SKILL.md`。

## 1. 威胁模型

| 威胁 | 缓解 |
| :--- | :--- |
| 设备丢失后被翻看 | 生物识别 + 主密码；`FLAG_SECURE` 防截屏；后台模糊遮罩 |
| 数据库文件被拖走 | SQLCipher AES-256 全库加密，密钥仅内存 |
| 被强制解锁 | 伪装金库：另一口令进入另一套数据，界面完全一致 |
| 剪贴板被其他 App 读取 | 30s 自动清空 + `EXTRA_IS_SENSITIVE` |
| 云备份 / ADB 备份泄露 | `allowBackup=false`、`dataExtractionRules` 排除金库 |
| 网络侧写 | 全生命周期仅 1 类可选 GET（静态 manifest），零设备标识 |
| 内存转储 | `SecureBuffer` 全零覆写；敏感中间值不长期驻留 |
| 备份文件泄露 | `.atlas` Argon2id(64MiB/3/2) + AES-256-GCM，口令独立于主密码 |

**非目标**：不防御已 root 且具备内核级监控的攻击者；不防御硬件级侧信道。

## 2. 密钥层级

```
口令（主/伪装） ──Argon2id(salt 16B, m=64MiB, t=3, p=2)──► KEK(32B)
                                                              │ AES-256-GCM 解封
                                                              ▼
                                                       DEK(32B) ──► PRAGMA key = "x'<hex>'"
```

* DEK 随机生成（`Random.secure()`），改口令只需重封 DEK。
* 生物识别解锁：DEK 另用 Android Keystore 中受 `setUserAuthenticationRequired` 保护的密钥封装一份，指纹通过即可解封；失效（改指纹/锁屏变更）时自动回退主密码。
* 盐、GCM nonce、封装后的 DEK 存放于库外密钥信封 `<support>/vault/atlas_vault.key`（伪装库为 `atlas_vault_2.key`），
  因为 `vault_meta` 位于加密库内部、解锁前不可读；主密码本身**永不落盘**。
* 信封 JSON：`{version, vault, kdf, salt(b64), nonce(b64), wrappedDek(b64 = CT32||Tag16)}`，
  AAD 绑定 `atlas.kek.v1|<vault>`，跨库替换信封必然解密失败。

## 3. 双金库路由

```
unlock(input):
  k1 = Argon2id(input, salt_primary, params)
  ok1 = gcmOpen(wrapped_primary, k1)      # 无论 ok1 结果都执行
  k2 = Argon2id(input, salt_decoy, params)
  ok2 = gcmOpen(wrapped_decoy, k2)        # 二者耗时一致，防区分
  if ok1 -> VaultSession(primary, DEK1)
  elif ok2 -> VaultSession(decoy, DEK2)
  else -> UnlockFailure
```

* 两库文件、盐、DEK、图标缓存目录全部隔离；文件名中和化为 `atlas_vault.db` / `atlas_vault_2.db`，
  界面与生物识别弹窗统一显示「Atlas 金库」，不暴露当前所在金库。
* 伪装金库写入同样触发快照；备份文件名随机，不含 `decoy` 字样。

## 4. 内存卫生

* `SecureBuffer`：持有 `Uint8List`，`destroy()` 执行 `fillRange(0, len, 0)` 并置空引用；`use<T>()` 保证异常路径也销毁。
* 锁定条件：退后台超过 `auto_lock_seconds`（60s）、手动锁定、连续 5 次解锁失败、系统时间大幅回拨。
* 锁定动作顺序：停剪贴板计时 → 清原生剪贴板/自动填充缓存 → 关闭 Drift executor（3s 超时兜底）→ 销毁 SecureBuffer/DEK → 弹回根路由 → 解锁页。
* 锁定后复制已关闭的主库与密钥信封到私有快照目录，滚动保留 5 份。
* 恢复备份：替换数据库与信封文件后经 `atlas/app.restart` 重启进程，确保旧句柄与内存密钥彻底消失。
* 禁止：`print` 密钥、把明文密码放进 `Map<String, dynamic>`、用 `String` 拼接密钥、把 DEK 写进日志或异常。

## 5. `.atlas` 容器

| 偏移 | 长度 | 内容 |
| :--- | :--- | :--- |
| 0 | 4 | `ATLS` |
| 4 | 1 | `0x01` |
| 5 | 16 | Salt（随机） |
| 21 | 12 | Nonce（随机） |
| 33 | N | AES-256-GCM 密文 + 16B AuthTag |

* AAD = `magic || version`（防头部篡改/降级）。
* 载荷为 JSON 容器：`format/schema/kind/db(base64)/envelope(base64)/icons/createdAt`。
* 整体加解密（单文件上限 64 MiB，SAF 读取时强制）；数据库先 `VACUUM INTO` 临时库，再读入载荷。
* 解密失败统一报「口令错误或文件损坏」；错误口令不会改动现库。

## 6. 剪贴板与防窥

* 复制 → 标记敏感 → 30s 后仅当内容未被替换才清空。
* `FLAG_SECURE` 全局开启；切后台立即显示高斯模糊遮罩（`sigma 28`），直到重新鉴权。
* API 33+ 关闭最近任务截图。

## 7. 本地快照

* 每次**锁定后**把已关闭的 `atlas_vault*.db` 与对应 `atlas_vault*.key` 复制到 `files/vault/snapshots/atlas_<时间戳>.db(.key)`，滚动保留 5 份。
* 快照仍是 SQLCipher 密文 + 被 KEK 封装的 DEK，与在线库同等保护；恢复需主密码。
* 不在解锁时对活动库执行 `VACUUM`（Drift 流订阅活跃时可能导致 close 挂起）；关闭超时则跳过本次快照。
* 进程被直接杀死会丢失上次锁定后的改动；跨设备真源仍是手动 `.atlas` 备份。

## 8. Air-Bridge

* 接收方展示一次性配对码：`{v, ip, port, pub}` Base64Url；发送方粘贴后连接。
* 双方临时 X25519 → `SHA-256(sharedSecret)` → AES-256-GCM；帧格式为 4B 大端长度 + 载荷。
* 不广播设备信息、不做服务发现；5 分钟无连接自动关闭。

## 9. 审计事件（`security_audit_logs`）

`UNLOCK_SUCCESS`、`UNLOCK_FAILURE`、`VAULT_LOCK`、`COPY_SECRET`、`BACKUP_EXPORT`、`BACKUP_RESTORE`、`CSV_IMPORT`、`LINK_UNLINKED`、`SCREENSHOT_BLOCKED`。仅存事件类型与主体 id，不存明文。
