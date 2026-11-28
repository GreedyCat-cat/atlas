---
name: atlas-security-crypto
description: Atlas 金库安全与密码学不变量。涉及 lib/core/security、lib/core/database、lib/core/backup、密钥派生、双层金库路由、SecureBuffer 零化、剪贴板销毁、.atlas 容器格式时必读。
---

# Atlas Security & Crypto Contract

所有安全实现必须与 `doc/atlas.md` 第 2 章逐字对齐。本文件是硬约束，不是建议。

## 1. 密钥层级（KEK / DEK 双层）

```
MasterPassword / DecoyPassword  (仅内存, 永不落盘)
        │ Argon2id(salt=16B random, m=64MiB, t=3, p=2, out=32B)
        ▼
       KEK (32B, SecureBuffer)
        │ AES-256-GCM 解封 (nonce=12B)
        ▼
       DEK (32B, SecureBuffer)  ──► SQLCipher raw key: PRAGMA key = "x'<64 hex>'"
```

* DEK 为随机生成（`Random.secure()`），不直接由口令派生：改主密码只需重封 DEK，无需重加密整库。
* 盐与「被封装的 DEK」写入**库外密钥信封** `<support>/vault/atlas_vault.key`（伪装库 `atlas_vault_2.key`）：
  `{version:1, vault, kdf, salt(b64), nonce(b64), wrappedDek(b64=CT32||Tag16)}`。
  原因：`vault_meta` 在加密库内部，解锁前无法读取。`vault_meta.kdf_salt` 仅作诊断留存。
* 信封 AAD 必须绑定 `atlas.kek.v1|<vault>`，防止把伪装库信封替换成主库信封。
* 禁止把 DEK/KEK 写入 SharedPreferences、文件、日志或任何平台通道返回值。
* SQLCipher 必须以 raw key 方式打开（`x'hex'`），禁止把口令交给 SQLCipher 自身 KDF，避免二次 KDF 与参数不可控。

## 2. 双层平行金库（主金库 / 胁迫伪装金库）

| 项目 | 主金库 | 伪装金库 |
| :--- | :--- | :--- |
| 文件 | `atlas_vault.db` | `atlas_decoy.db` |
| 盐 | 独立 16B | 独立 16B |
| DEK | 独立随机 | 独立随机 |
| 口令 | 用户主密码 | 用户预设的伪装密码 |
| 界面 | 完全一致 | 完全一致 |

* **解锁路由（必须恒定工作量）**：对两个金库都执行完整 Argon2id + GCM 解封尝试，禁止“先试主库，失败再试伪装库”的短路逻辑，避免通过耗时侧信道区分金库存在性。仅当两者皆失败才报错。
* 两个金库不得共享任何行、任何图标缓存键、任何备份文件。备份导出带 vault kind 标识但**不在文件名中体现**。
* 伪装金库内的数据同样真实可用（可增删改），并在写入后触发同样的加密快照节奏。

## 3. SecureBuffer 内存卫生

```dart
final class SecureBuffer {
  SecureBuffer(int length);              // 内部 Uint8List，禁止对外暴露可写视图
  Uint8List get view;                    // 只读用途，调用方不得长期持有
  void destroy();                        // fillRange(0, length, 0) 后置空
  bool get isDestroyed;
  T use<T>(T Function(Uint8List bytes) body); // try/finally 保证异常路径也 destroy
}
```

* 所有密钥、明文密码、TOTP secret 的中间字节必须走 `SecureBuffer`。
* 禁止 `String` 保存密钥；口令输入框的 `TextEditingController` 在提交后立即 `clear()`。
* 退后台超过 `auto_lock_seconds`（默认 60s）或用户主动锁定：销毁全部 SecureBuffer → 关闭 Drift executor → 清空 Riverpod 金库作用域 → 跳转解锁页。
* 禁止在 `toString()`、日志、异常 message、Crashlytics、`debugPrint` 中出现密钥或明文。

## 4. 剪贴板

* 复制密码/2FA 后调用原生 `copySensitive(text)` 写入（Android 13+ 带 `IS_SENSITIVE`，不展示预览），并启动 `clipboard_clear_seconds`（默认 30s）计时。
* 到期调用 `clearClipboardIfMatches(text)`：仅当剪贴板内容仍等于 Atlas 写入的值才清空，避免误删用户后来复制的内容。
* 页面销毁、锁定、退后台超时都必须取消计时器并立即清空。

## 5. `.atlas` 容器（必须逐字节一致）

```
offset 0  : 4B   magic  "ATLS" (0x41 0x54 0x4C 0x53)
offset 4  : 1B   version 0x01
offset 5  : 16B  salt      (Random.secure)
offset 21 : 12B  nonce     (Random.secure)
offset 33 : NB   ciphertext(AES-256-GCM) || 16B authTag
```

* 备份密钥：`Argon2id(backupPassphrase, salt, m=64MiB, t=3, p=2) → 32B`；AAD 使用 `magic||version`（绑定头部，防降级篡改）。
* 明文载荷为自描述容器：`{"format":"atlas.vault","schema":1,"kind":"primary|decoy","db":<sqlite bytes>,"icons":{...},"createdAt":<ms>}`，再整体加密。
* 解密必须先校验 magic/version，再 GCM 校验；`SecretBoxAuthenticationError` 一律映射为用户可读的“口令错误或文件损坏”，不泄露哪一步失败。
* 采用流式分块（每块 64KiB，nonce 由基 nonce + 块序号派生并校验）以支持大库，禁止把整库读成单个巨型 Uint8List 后长期驻留。

## 6. 零信任网络红线

* 仅 `lib/core/sync/` 允许发起请求，且只允许 GET 静态 `manifest.json`。
* 请求头禁止携带 IMEI/OAID/Android ID/已安装应用列表/金库数据；UA 只允许 `Atlas/<version>`。
* 全局禁止埋点、崩溃上报、广告 SDK。抓包全生命周期请求数必须为 0（除用户主动检查更新）。

## 7. 自查清单（每次提交前）

- [ ] 新增字段是否落在 `vault_meta` / 对应表，且未新增明文敏感列？
- [ ] 是否出现 `print` / `debugPrint` / `log` 输出敏感值？
- [ ] 所有 `Uint8List` 密钥路径是否有 `finally { destroy(); }`？
- [ ] 剪贴板写入是否登记了 30s 清理？
- [ ] `.atlas` 头部长度是否为 33 字节且 AAD 绑定 magic+version？
- [ ] 解锁是否恒定工作量（双库都尝试）？
