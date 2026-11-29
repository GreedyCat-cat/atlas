# Atlas · デジタルアイデンティティ星図とリキッドグラス金庫

<p align="center">
  <a href="README.md">简体中文</a> ·
  <a href="README.en.md">English</a> ·
  <b>日本語</b> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.es.md">Español</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a> ·
  <a href="README.ru.md">Русский</a> ·
  <a href="README.ar.md">العربية</a>
</p>

> 完全ローカル・オフライン、クラウド依存ゼロの Android アカウント管理アプリ。**銀行カードのようなウォレット**で各アプリの複数アカウントを管理し、**血縁の星図**で電話番号・メール・SNS 連携の裏側にある結び付きを一望できます。

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029)-3DDC84?logo=android&logoColor=white)](#動作環境)
[![SQLCipher](https://img.shields.io/badge/SQLCipher-AES--256-0EA5E9)](#セキュリティ設計)
[![Tests](https://img.shields.io/badge/tests-63%20passing-10B981)](#品質ゲート)
[![Offline](https://img.shields.io/badge/network-offline%20by%20default-8B5CF6)](#プライバシーへの約束)
[![License](https://img.shields.io/badge/license-MIT-0F172A)](LICENSE)

---

## 目次

- [Atlas を選ぶ理由](#atlas-を選ぶ理由)
- [スクリーンショット](#スクリーンショット)
- [機能](#機能)
- [セキュリティ設計](#セキュリティ設計)
- [技術スタック](#技術スタック)
- [プロジェクト構成](#プロジェクト構成)
- [動作環境](#動作環境)
- [クイックスタート](#クイックスタート)
- [品質ゲート](#品質ゲート)
- [ドキュメント](#ドキュメント)
- [プライバシーへの約束](#プライバシーへの約束)
- [既知の制限](#既知の制限)
- [開発ツール](#開発ツール)
- [ライセンス](#ライセンス)

---

## Atlas を選ぶ理由

アカウント管理の混乱には二つの根本原因があります。

1. **アプリの爆発** —— 何十ものアプリ、パスワードは覚えられず、結局ひとつの弱いパスワードを使い回してしまう。
2. **結び付きの混迷** —— 電話番号を変えたとき、どのアカウントがその番号で登録され、どれが WeChat 連携のままで、どれがすでに孤立しているのか分からなくなる。

Atlas はこれを二つの視点に分解します。

| 視点 | 解決すること |
| :--- | :--- |
| **ウォレット**（銀行カードの比喩） | 同一アプリの複数アカウント（仕事用・サブ・家族用）を 1 枚のカードに畳み、左右スワイプで切替、長押しで扇状に展開して比較 |
| **星図**（血縁の比喩） | 電話番号・メール・WeChat から関連アカウントを逆引きし、「乗り換え／退会チェックリスト」を一括生成 |

データは端末内だけに存在し、データベース全体を SQLCipher で暗号化、既定ではネットワーク通信を一切行いません。

---

## スクリーンショット

<table>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase3-wallet.png" width="200"><br><sub>カードウォレット</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase3-card-back.png" width="200"><br><sub>3D 反転・プライベート面</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-constellation.png" width="200"><br><sub>アカウント星図</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-tools.png" width="200"><br><sub>2FA とパスワード生成</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase5-elevation.png" width="200"><br><sub>セキュリティ天気</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-security-center.png" width="200"><br><sub>セキュリティセンター</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-airbridge.png" width="200"><br><sub>Air-Bridge 転送</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase2-unlock-glass.png" width="200"><br><sub>リキッドグラス解錠</sub></td>
  </tr>
</table>

---

## 機能

| ID | モジュール | できること |
| :--- | :--- | :--- |
| **F1** | 解錠と復旧 | マスターパスワード／生体認証、恒定作業量の二重金庫ルーティング、A4 緊急復旧カード（PDF） |
| **F2** | ウォレットとロゴ | スタック／フォーカス表示、Y 軸 3D 反転、複数アカウントの扇状展開、三段階ロゴ（端末アプリ → 同梱アイコン → 頭文字グラスバッジ） |
| **F3** | 星図とチェックリスト | 二重リング構成、フォーカス／背景の分離、2 ホップの影響範囲、乗り換えチェックリスト、孤立アカウント検出 |
| **F4** | ツール | エントロピー表示付きパスワード生成、オフライン TOTP（`otpauth://`）、強度と再利用の分析 |
| **F5** | デジタル標高 | ローカル安全スコア（天気カード）、改善キュー、`.atlas` バックアップ／復元、CSV インポート、ローリングスナップショット、Air-Bridge 移行 |
| **F6** | システム連携 | 自動入力サービス、クイック設定タイル＋半透明オーバーレイ、2×2 / 4×2 ホームウィジェット |

### F1 · 解錠と復旧

- 初回起動でマスターパスワードを設定。生体認証と**偽装パスワード**は任意。
- 解錠画面では幾何学的な「A」が呼吸するように表示され、生体認証に失敗するとキーボードへ滑らかに移行します。
- **偽装金庫**：別のパスワードで完全に独立したデータベースを開きます。UI・ファイル名・生体認証ダイアログは同一で、どちらの金庫にいるかは分かりません。
- 緊急復旧カード：復旧手順とマスターパスワードのヒント欄を含む A4 PDF を書き出し、印刷して物理的に保管できます。

### F2 · ウォレットと三段階ロゴ

- カードは ISO/IEC 7810 ID-1 の比率 **1.586:1**、角丸 24 dp。
- スタック表示では各カードの上部 **28%** が見え、タップでフォーカスカルーセルに入り左右スワイプで切替。
- カードをタップすると **180° の Y 軸反転**。表面はマスク済みアカウントと認証方式バッジ、裏面は完全な認証情報・30 秒コピーカウントダウン・2FA コードを表示します。
- ロゴの優先順位：インストール済みアプリの `PackageManager` アイコン → 同梱ベクターアイコン → 名前の頭文字とブランド色から生成するグラスバッジ。

### F3 · 星図と乗り換えチェックリスト

- 内輪はアイデンティティ星（電話番号／メール／WeChat／Apple ID）、外輪はアプリ惑星で、ベジェ曲線が結び付きを表します。
- アイデンティティをタップすると関連ノードと線が強調され、それ以外は 20% の透明度まで退きます。
- **乗り換え／退会をシミュレート**すると影響アカウントのチェックリストが開き、完了した項目の線はアンバーからミントへ変わり、ゼロになるまで続きます。
- **孤立アカウント**（アイデンティティ未紐付け・2FA なし・復旧先なし）を自動で検出します。

### F4 · パスワード生成とオフライン 2FA

- 長さ 8〜32、文字種の選択、紛らわしい文字（`0/O`、`1/l/I`）の除外、リアルタイムのエントロピーバー。
- TOTP は RFC 6238 準拠。`otpauth://totp/...` または手入力の Base32 に対応し、`3+3` の等幅グループとリング状カウントダウン（残り 5 秒でアンバー）で表示します。

### F5 · デジタル標高と災害復旧

- **セキュリティ天気カード**は、パスワードの再利用・弱いパスワード・180 日超の未変更・高リスクな単一障害点・孤立アカウントを数値化し、0〜100 のスコアと天気表現（快晴／曇り／雨 …）を提示、改善キューを生成します。
- **`.atlas` バックアップ**：専用のバックアップパスフレーズ、Argon2id、AES-256-GCM による認証付き暗号コンテナ。
- **ローカルスナップショット**：ロックのたびに閉じたデータベースと鍵エンベロープを複製し、最新 5 件を保持。
- **CSV インポート**：Chrome／Edge のエクスポートを解析し、ドメインから端末内アプリを照合。
- **Air-Bridge**：X25519 による LAN での対面転送。手動のペアリングコードを使い、探索もブロードキャストも行いません。

### F6 · システム連携

- **自動入力**：システムの自動入力サービスとして登録し、解錠中はパッケージ名ごとに候補を提示。
- **クイックタイル**：クイック設定から半透明オーバーレイを開き、生体認証の承認後のみコピー。
- **ホームウィジェット**：2×2 と 4×2 の 2 種類。ランチャー側は**ペイロードを持たず**、ロック中はプレースホルダのみを表示し、秘密情報を `RemoteViews` に書き込みません。

---

## セキュリティ設計

### 鍵の階層

```
マスター / 偽装パスワード
      │  Argon2id  (m = 64 MiB, t = 3, p = 2, len = 32)
      ▼
    KEK (32 B)
      │  AES-256-GCM で解封
      ▼
    DEK (32 B)  ──►  PRAGMA key = "x'<hex>'"
      │
      ├─► SQLCipher によるデータベース全体の AES-256
      ├─► Android Keystore（任意の生体認証バインド）
      └─► ロックでゼロ化、プロセス終了で消滅
```

- ソルト、GCM nonce、封装済み DEK はデータベースの**外**にある `atlas_vault.key` / `atlas_vault_2.key` に保存され、マスターパスワードは**一切ディスクに書き込まれません**。
- 復号失敗は常に同一のエラーを返し、両方の金庫経路は同じ計算量です（恒定作業量）。応答時間から本物と偽装を見分けることはできません。

### `.atlas` コンテナ形式

| オフセット | 長さ | 内容 |
| :--- | :--- | :--- |
| 0 | 4 | マジック `ATLS` |
| 4 | 1 | バージョン `0x01` |
| 5 | 16 | ランダムソルト |
| 21 | 12 | ランダム nonce |
| 33 | N | AES-256-GCM 暗号文 + 16 B 認証タグ |

AAD は `magic ‖ version` をバインドし、ヘッダ改ざんとダウングレードを防ぎます。ペイロードにはデータベース全体と鍵エンベロープが同じパスフレーズで保護されて入ります。

### 実行時の保護

| 対策 | 実装 |
| :--- | :--- |
| スクリーンショット／録画の阻止 | グローバル `FLAG_SECURE`、API 33+ では最近タスクのサムネイルを無効化 |
| バックグラウンドのプライバシー幕 | 前面を離れた瞬間にガウスぼかし（sigma 28）。再認証まで解除しない |
| 自動ロック | バックグラウンド 60 秒（設定可）→ クリップボード消去 → 自動入力キャッシュ消去 → DB クローズ → 鍵ゼロ化 → ルートまで戻る |
| クリップボード | コピーに `IS_SENSITIVE` を付与し、内容が変わっていない場合のみ 30 秒後に消去 |
| バックアップ分離 | `allowBackup=false`、`dataExtractionRules` で金庫ディレクトリを除外 |
| 読み込み上限 | SAF のストリーム読み込みは 64 MiB でハードリミット |

### 脅威モデルの境界

防御するもの：紛失した端末を覗き見される、データベースファイルを持ち出される、他アプリにクリップボードを読まれる、クラウドバックアップからの漏洩、バックアップファイルの漏洩、パスワードを聞き出そうとする強要（偽装金庫）。

**防御しないもの**：root 取得済みでカーネルレベルの監視を行う攻撃者、ハードウェア側のサイドチャネル、チップを物理的に取り外す攻撃。

> ⚠️ **マスターパスワードは復元できません。** どこにも保存されないため、忘れた場合は書き出した `.atlas` バックアップか印刷した復旧カードだけが頼りです。初回利用後すぐにバックアップを書き出してください。

---

## 技術スタック

| 層 | 採用技術 | 補足 |
| :--- | :--- | :--- |
| UI | Flutter 3.50.1 / Dart 3.14.0 | `package:material_ui`（`flutter/material.dart` は非推奨） |
| 描画 | Impeller + GLSL `FragmentShader` | フォーカス時の波紋とジャイロ連動の光沢 |
| 状態管理 | Riverpod 3.5 | 手書きの `NotifierProvider`、コード生成なし（ADR-013） |
| ストレージ | Drift 2.35 + `sqlite3` 3.9 build hooks | `source: sqlcipher`、ビルド時にプリビルドを取得 |
| 暗号 | `cryptography` 2.9 | Argon2id / AES-256-GCM / X25519 |
| 生体認証 | `local_auth` 3.0 + Android Keystore | `BIOMETRIC_STRONG`、登録変更で自動失効 |
| ネイティブ | Kotlin | 自動入力、クイックタイル、ウィジェット、PackageManager、SAF |
| PDF | `pdf` 3.13（純 Dart） | 緊急復旧カード、ネイティブ依存なし |

---

## プロジェクト構成

```
atlas/
├── lib/
│   ├── app/                  # ルーティング、DI 配線、VaultController、VaultGate
│   ├── core/
│   │   ├── security/         # KEK/DEK、SecureBuffer、二重金庫、TOTP、生成器
│   │   ├── database/         # Drift テーブル + SQLCipher のオープン順序
│   │   ├── backup/           # .atlas コンテナ、スナップショット、CSV、Air-Bridge、PDF
│   │   ├── sync/             # 任意の読み取り専用 CDN マニフェスト
│   │   ├── platform/         # セキュリティ / ライフサイクル / ファイル / アプリ一覧ブリッジ
│   │   └── theme/            # パレット、タイポグラフィ、モーション、アンビエントティント
│   ├── shared/
│   │   ├── glass/            # LiquidGlassCard、キャンバス、ノイズ、プライバシー幕
│   │   └── brand/            # ロゴ、ブランド色、主要色の抽出
│   └── features/
│       ├── unlock/           # セットアップ、解錠画面
│       ├── wallet/           # ウォレット、フォーカス、編集、アプリ選択
│       ├── constellation/    # 星図、チェックリスト、アイデンティティ編集
│       ├── authenticator/    # 2FA、パスワード生成、ツール
│       └── elevation/        # 天気カード、セキュリティセンター、Air-Bridge
├── shaders/liquid_glass.frag # リキッドグラスのフラグメントシェーダ
├── android/app/src/main/kotlin/com/atlas/vault/
│   ├── security/             # SecurityBridge、BiometricKeyStore
│   ├── autofill/             # AutofillService、キャッシュブリッジ
│   ├── tile/                 # クイックタイル、半透明オーバーレイ
│   ├── widget/               # 2×2 / 4×2 ウィジェット
│   ├── packages/             # インストール済みアプリとアイコン
│   ├── files/                # SAF 読み書き
│   └── platform/             # ライフサイクル、プロセス再起動
├── test/                     # 63 件のユニット / ウィジェットテスト
└── doc/                      # PRD、ビルド台帳、監査レポート、プロジェクト Wiki
```

依存の方向は厳密に一方向です：`core ← shared ← features ← app`。`features` 同士は相互 import しません。

---

## 動作環境

| 項目 | 要件 |
| :--- | :--- |
| Flutter | 3.50.1（stable） |
| Dart | 3.14.0 |
| Android SDK | `minSdk 29`（Android 10）、`applicationId = com.atlas.vault` |
| JDK | 17 |
| 端末 | Android 12 以上を推奨。生体認証は Class 3（`BIOMETRIC_STRONG`）が必要 |

> 初回ビルドにはネットワークが必要です。`sqlite3` の build hook が GitHub Releases からプリビルドの SQLCipher を取得します。
> リポジトリは読み取り専用ミラー `gh-proxy.com` を指しており、ダウンロードはパッケージ内の sha256 マニフェストで検証されます。

---

## クイックスタート

```bash
# 1. 依存関係を取得
flutter pub get

# 2. Drift コードを生成（初回とスキーマ変更後に必須）
dart run build_runner build --delete-conflicting-outputs

# 3. 端末を接続して実行
flutter devices
flutter run -d <device_id>
```

### APK のビルド

```bash
flutter build apk --debug      # デバッグビルド
flutter build apk --profile    # プロファイリング用（フレーム計測に必須）
flutter build apk --release    # リリースビルド
```

> `android/app/build.gradle.kts` は現在 **debug 署名**を使っているため、ローカルにインストールできます。配布前に独自の `signingConfigs` と `keystore.properties` を設定し、`isMinifyEnabled = true` を有効にしてください。

### 任意：ビルド時に CDN マニフェストを注入

```bash
flutter build apk --release \
  --dart-define=ATLAS_CDN_MANIFEST=https://example.com/atlas/manifest.json
```

注入しない場合、お知らせとアイコン同期のモジュールは描画されず、外部リクエストも発生しません。

---

## 品質ゲート

コミット前にすべてグリーンであることが必須です。

```bash
dart format lib test
flutter analyze --fatal-infos
flutter test
```

現在のベースライン：

| コマンド | 結果 |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **No issues found** |
| `flutter test` | **63 / 63 成功** |
| `flutter build apk --debug` | 成功（x86_64 + arm64、シンボル付き） |
| `flutter build apk --profile` | 成功（約 97 MB） |

規約：

- **スタブ禁止** —— `TODO` / `FIXME` / `UnimplementedError` を `main` に入れない。
- テーブル／カラム／列挙の追加 → 先に `doc/wiki/01-domain-model.md`、次に Drift 定義を更新。
- ネイティブメソッドの追加 → 先に `doc/wiki/05-native-bridge.md` を更新し、Dart 側のフォールバックも明記。
- PRD との差異 → `doc/wiki/06-decision-log.md` に ADR を記録。

---

## ドキュメント

| ドキュメント | 内容 |
| :--- | :--- |
| [製品要件（SSOT）](doc/atlas.md) | 機能仕様、DDL、受け入れ基準 |
| [ビルド台帳](doc/BUILD_STATE.md) | フェーズ進捗、確定した契約、リスク登録 |
| [六次元監査](doc/AUDIT_REPORT.md) | セキュリティ / 性能 / 美観 / 権限 / ツールチェーン / 耐障害性 |
| [プロジェクト Wiki](doc/wiki/README.md) | ドメインモデル、セキュリティモデル、デザインシステム、機能マップ、ネイティブブリッジ、ADR |
| [ツールチェーン一覧](doc/TOOLING_MANIFEST.md) | 環境調査、MCP、スキル、品質ゲート |

Wiki ページ：[01 ドメインモデル](doc/wiki/01-domain-model.md) · [02 セキュリティモデル](doc/wiki/02-security-model.md) · [03 デザインシステム](doc/wiki/03-design-system.md) · [04 機能マップ](doc/wiki/04-feature-map.md) · [05 ネイティブブリッジ](doc/wiki/05-native-bridge.md) · [06 意思決定ログ](doc/wiki/06-decision-log.md)

> 詳細ドキュメントは現在中国語で書かれています。

---

## プライバシーへの約束

| 質問 | 回答 |
| :--- | :--- |
| アカウント登録は必要？ | 不要。バックエンドもユーザー体系もありません。 |
| データはアップロードされる？ | されません。データベース、アイコン、バックアップはすべて端末内に留まります。 |
| 端末識別子を収集する？ | しません。IMEI / OAID / 広告 ID を読むコードはありません。 |
| いつ通信する？ | 次の 2 場合のみ：① 手動で開始する LAN の Air-Bridge 移行、② `ATLAS_CDN_MANIFEST` をビルド時に注入した場合の読み取り専用お知らせ取得。 |
| クラウド同期は？ | 設計上ありません。端末間の移動は `.atlas` バックアップか Air-Bridge で行います。 |

---

## 既知の制限

- **Android のみ**：iOS / デスクトップは未実装（`core` 層はプラットフォーム非依存ですが、ネイティブブリッジの書き直しが必要）。
- **120 fps は実機で未計測**：監査端末が 60 Hz のエミュレータのため、上限は「条件付き合格」として記録され、120 Hz 実機 + `--profile` + `FrameTiming` での再計測が必要です。
- **生体認証**：テスト端末に Class 3 の生体認証がないため、該当経路はマスターパスワードで検証しました。
- **ホームウィジェット**：Provider の登録は `dumpsys` で確認済みですが、ランチャー上へのドラッグ＆ドロップ配置は未検証です。
- **フィールド単位の暗号化**：パスワード項目はデータベース全体の SQLCipher に依存し、二重暗号化は行っていません（監査の S-5 として記録）。
- **CSV インポート**：Chrome / Edge のエクスポート形式のみ対応。
- **リリース署名**：このリポジトリの release ビルドは依然として debug 証明書を使用しています。

---

## 開発ツール

本プロジェクトは**グローバル汚染ゼロ**を徹底しています。MCP、スキル、エディタ規則はすべてリポジトリ内にあります。

```
.mcp.json            # 共通 MCP 設定
.cursor/mcp.json     # Cursor 専用
.cursor/rules/*.mdc  # プロジェクト規則 5 件
.claude/skills/*     # プロジェクトスキル 5 件
doc/TOOLING_MANIFEST.md
```

| スキル | 対象範囲 |
| :--- | :--- |
| `atlas-security-crypto` | 鍵階層、二重金庫、`.atlas` コンテナ、ネットワークゼロ |
| `atlas-liquid-glass-ui` | パレット、1.586:1、フレネルリム、リストでブラー禁止 |
| `atlas-constellation-graph` | 二重リング、2 ホップ BFS、孤立アカウント |
| `atlas-android-native` | チャネル契約、`FLAG_SECURE`、自動入力、タイル、ウィジェット |
| `atlas-atomic-build` | 依存方向、`--fatal-infos` ゲート、スタブ禁止 |

---

## ライセンス

[MIT License](LICENSE) で公開しています。

```
Copyright (c) 2026 小馋猫 (GreedyCat-cat)
```

---

<sub>Atlas は天空を支えた巨人の名に由来します。散らばったアイデンティティを、ようやく見渡せる一枚の地図へ。</sub>
