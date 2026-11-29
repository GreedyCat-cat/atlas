# Atlas · Digital Identity Constellation & Liquid Glass Vault

<p align="center">
  <a href="README.md">简体中文</a> ·
  <b>English</b> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.es.md">Español</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a> ·
  <a href="README.ru.md">Русский</a> ·
  <a href="README.ar.md">العربية</a>
</p>

> A fully offline, zero-cloud Android account manager. Keep each app's alternate accounts in a **wallet of bank cards**, and see every binding behind your phone numbers, emails and social logins as a **constellation of identities**.

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029)-3DDC84?logo=android&logoColor=white)](#requirements)
[![SQLCipher](https://img.shields.io/badge/SQLCipher-AES--256-0EA5E9)](#security-design)
[![Tests](https://img.shields.io/badge/tests-63%20passing-10B981)](#quality-gates)
[![Offline](https://img.shields.io/badge/network-offline%20by%20default-8B5CF6)](#privacy-commitment)
[![License](https://img.shields.io/badge/license-MIT-0F172A)](LICENSE)

---

## Table of Contents

- [Why Atlas](#why-atlas)
- [Screenshots](#screenshots)
- [Features](#features)
- [Security Design](#security-design)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Requirements](#requirements)
- [Getting Started](#getting-started)
- [Quality Gates](#quality-gates)
- [Documentation](#documentation)
- [Privacy Commitment](#privacy-commitment)
- [Known Limitations](#known-limitations)
- [Toolchain](#toolchain)
- [License](#license)

---

## Why Atlas

Account chaos has two root causes:

1. **App explosion** — dozens of apps, passwords you cannot remember, so everything ends up sharing one weak password.
2. **Tangled bindings** — change a phone number and you can no longer tell which accounts were registered with it, which still rely on WeChat authorization, and which are already orphaned.

Atlas splits the problem into two views:

| View | What it solves |
| :--- | :--- |
| **Wallet** (bank-card metaphor) | Multiple accounts under one app (work / alt / family) collapse into a single card; swipe to switch, long-press to fan out and compare |
| **Constellation** (lineage metaphor) | Start from an identity (phone, email, WeChat) and trace every linked account; generate a "migrate / delete checklist" in one tap |

All data stays on the device, the entire database is SQLCipher-encrypted, and no network request is made by default.

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase3-wallet.png" width="200"><br><sub>Card wallet</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase3-card-back.png" width="200"><br><sub>3D flip · private side</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-constellation.png" width="200"><br><sub>Identity constellation</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-tools.png" width="200"><br><sub>2FA & password generator</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase5-elevation.png" width="200"><br><sub>Security weather</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-security-center.png" width="200"><br><sub>Security center</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-airbridge.png" width="200"><br><sub>Air-Bridge transfer</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase2-unlock-glass.png" width="200"><br><sub>Liquid-glass unlock</sub></td>
  </tr>
</table>

---

## Features

| ID | Module | Capability |
| :--- | :--- | :--- |
| **F1** | Unlock & recovery | Master password / biometrics, constant-work dual-vault routing, A4 emergency recovery card (PDF) |
| **F2** | Wallet & logo engine | Stacked / focused modes, Y-axis 3D flip, multi-account fan-out, three-tier logos (installed app → bundled icon → letter glass badge) |
| **F3** | Constellation & checklist | Dual-ring topology, focus/background highlighting, two-hop blast radius, migration checklist, orphan detection |
| **F4** | Tools | Password generator with entropy meter, offline TOTP (`otpauth://`), strength and reuse analysis |
| **F5** | Elevation | Local security score (weather card), remediation queue, `.atlas` backup / restore, CSV import, rolling snapshots, Air-Bridge migration |
| **F6** | System integration | Autofill service, quick-settings tile with translucent overlay, 2×2 / 4×2 home widgets |

### F1 · Unlock & Recovery

- First launch sets a master password, with optional biometrics and an optional **decoy password**.
- The unlock page breathes a geometric "A"; biometric failure falls back smoothly to the keyboard.
- **Decoy vault**: a second password opens a completely separate database. UI, file names and biometric prompts are identical, so the active vault is never revealed.
- Emergency card: exports an A4 PDF with recovery instructions and a master-password hint area, meant to be printed and stored physically.

### F2 · Wallet & Three-Tier Logo Engine

- Cards follow ISO/IEC 7810 ID-1 ratio **1.586:1** with a 24 dp corner radius.
- Stacked mode reveals **28%** of each card header; tapping enters a focused carousel with horizontal swiping.
- Tapping a card performs a **180° Y-axis flip**: the front shows a masked account and auth-method badge, the back shows full credentials, a 30-second copy countdown and an inline 2FA code.
- Logo priority: `PackageManager` icon of an installed app → bundled vector icon → glass badge generated from the name's initial and brand color.

### F3 · Constellation & Migration Checklist

- Inner ring holds identity stars (phone / email / WeChat / Apple ID); outer ring holds app planets, connected by Bézier curves representing bindings.
- Tapping an identity highlights its nodes and edges while dimming everything else to 20% opacity.
- **Simulate migration / deletion** opens a checklist of affected accounts; each ticked item turns its edge from amber to mint until the count reaches zero.
- Automatically flags **orphans**: accounts with no identity binding, no 2FA and no recovery question.

### F4 · Password Generator & Offline 2FA

- Length 8–32, selectable character sets, optional exclusion of ambiguous characters (`0/O`, `1/l/I`), live entropy bar.
- TOTP follows RFC 6238, accepts `otpauth://totp/...` or manual Base32, renders in `3+3` monospaced grouping with a ring countdown that turns amber for the last 5 seconds.

### F5 · Elevation & Disaster Recovery

- **Security weather card** quantifies reused passwords, weak passwords, credentials older than 180 days, high-risk single points of failure and orphans, produces a 0–100 score with a weather label (clear / cloudy / overcast …), and generates a remediation queue.
- **`.atlas` backup**: an authenticated container using a separate backup passphrase, Argon2id and AES-256-GCM.
- **Local snapshots**: after every lock, the closed database and its key envelope are copied, keeping the latest 5 rolling copies.
- **CSV import**: parses Chrome / Edge exports and matches domains against installed apps.
- **Air-Bridge**: face-to-face LAN transfer via X25519 with a manual pairing code — no discovery, no broadcast.

### F6 · System Integration

- **Autofill**: registers as the system autofill service and offers account candidates by package name while unlocked.
- **Quick tile**: a translucent overlay from the quick settings panel, copying only after biometric approval.
- **Home widgets**: 2×2 single card and 4×2 two-column layouts. The launcher surface is **payload-free** — locked widgets show placeholders and never write secret material into `RemoteViews`.

---

## Security Design

### Key hierarchy

```
master / decoy password
      │  Argon2id  (m = 64 MiB, t = 3, p = 2, len = 32)
      ▼
    KEK (32 B)
      │  AES-256-GCM unwrap
      ▼
    DEK (32 B)  ──►  PRAGMA key = "x'<hex>'"
      │
      ├─► SQLCipher full-database AES-256
      ├─► Android Keystore (optional biometric binding)
      └─► zeroized on lock, gone when the process exits
```

- Salt, GCM nonce and the wrapped DEK live **outside** the database in `atlas_vault.key` / `atlas_vault_2.key`; the master password is **never written to disk**.
- Every decryption failure returns the same error, and both vault paths cost the same (constant work), so timing cannot distinguish a real vault from a decoy.

### `.atlas` container format

| Offset | Length | Content |
| :--- | :--- | :--- |
| 0 | 4 | magic `ATLS` |
| 4 | 1 | version `0x01` |
| 5 | 16 | random salt |
| 21 | 12 | random nonce |
| 33 | N | AES-256-GCM ciphertext + 16 B auth tag |

AAD binds `magic ‖ version` to prevent header tampering and downgrade attacks; the payload carries the full database and key envelope under the same passphrase.

### Runtime protections

| Measure | Implementation |
| :--- | :--- |
| Screenshot / recording block | Global `FLAG_SECURE`; recents thumbnail disabled on API 33+ |
| Background privacy curtain | Gaussian blur (sigma 28) as soon as the app leaves the foreground, removed only after re-authentication |
| Auto-lock | 60 s in background (configurable) → clipboard purge → autofill cache clear → database close → key zeroization → pop to root route |
| Clipboard | Copies marked `IS_SENSITIVE`, cleared after 30 s only if the content is unchanged |
| Backup isolation | `allowBackup=false`; `dataExtractionRules` excludes the vault directory |
| File read cap | SAF streaming reads hard-capped at 64 MiB |

### Threat model boundary

Defends against: a lost device being browsed, database files being exfiltrated, clipboard scraping by other apps, cloud-backup leakage, backup-file leakage, and coercion to reveal a password (decoy vault).

**Not defended**: a rooted attacker with kernel-level monitoring, hardware side channels, physical chip-off attacks.

> ⚠️ **The master password cannot be recovered.** It is never stored anywhere; if forgotten, only an exported `.atlas` backup or the printed recovery card can help. Export a backup immediately after first use.

---

## Tech Stack

| Layer | Choice | Notes |
| :--- | :--- | :--- |
| UI | Flutter 3.50.1 / Dart 3.14.0 | `package:material_ui` (`flutter/material.dart` is deprecated) |
| Rendering | Impeller + GLSL `FragmentShader` | Liquid-glass ripple and gyroscope sheen in focused states |
| State | Riverpod 3.5 | Hand-written `NotifierProvider`, no codegen (ADR-013) |
| Storage | Drift 2.35 + `sqlite3` 3.9 build hooks | `source: sqlcipher`, prebuilt SQLCipher fetched at build time |
| Cryptography | `cryptography` 2.9 | Argon2id / AES-256-GCM / X25519 |
| Biometrics | `local_auth` 3.0 + Android Keystore | `BIOMETRIC_STRONG`, invalidated when enrollment changes |
| Native | Kotlin | Autofill, quick tile, app widget, PackageManager, SAF |
| PDF | `pdf` 3.13 (pure Dart) | Emergency recovery card, no native dependency |

---

## Project Structure

```
atlas/
├── lib/
│   ├── app/                  # routing, DI wiring, VaultController, VaultGate
│   ├── core/
│   │   ├── security/         # KEK/DEK, SecureBuffer, dual vault, TOTP, generator
│   │   ├── database/         # Drift tables + SQLCipher open sequence
│   │   ├── backup/           # .atlas container, snapshots, CSV, Air-Bridge, PDF
│   │   ├── sync/             # optional read-only CDN manifest
│   │   ├── platform/         # security / lifecycle / files / app-list bridges
│   │   └── theme/            # palette, typography, motion, ambient tint
│   ├── shared/
│   │   ├── glass/            # LiquidGlassCard, canvas, noise, privacy curtain
│   │   └── brand/            # logo, brand colors, dominant-color extraction
│   └── features/
│       ├── unlock/           # setup wizard, unlock page
│       ├── wallet/           # wallet, focus page, editor, app picker
│       ├── constellation/    # graph, checklist, identity editor
│       ├── authenticator/    # 2FA, password generator, tools
│       └── elevation/        # weather card, security center, Air-Bridge
├── shaders/liquid_glass.frag # liquid-glass fragment shader
├── android/app/src/main/kotlin/com/atlas/vault/
│   ├── security/             # SecurityBridge, BiometricKeyStore
│   ├── autofill/             # AutofillService, cache bridge
│   ├── tile/                 # quick tile, translucent overlay
│   ├── widget/               # 2×2 / 4×2 app widgets
│   ├── packages/             # installed apps and icons
│   ├── files/                # SAF read/write
│   └── platform/             # lifecycle, process restart
├── test/                     # 63 unit / widget tests
└── doc/                      # PRD, build ledger, audit report, project wiki
```

Dependency direction is strictly one-way: `core ← shared ← features ← app`; `features` never import each other.

---

## Requirements

| Item | Requirement |
| :--- | :--- |
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Android SDK | `minSdk 29` (Android 10), `applicationId = com.atlas.vault` |
| JDK | 17 |
| Device | Android 12+ recommended; biometrics require Class 3 (`BIOMETRIC_STRONG`) |

> The first build needs network access: the `sqlite3` build hook downloads prebuilt SQLCipher from GitHub Releases.
> The repo already points at the read-only `gh-proxy.com` mirror; downloads are still verified against the package's sha256 manifest.

---

## Getting Started

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Generate Drift code (required on first run and after schema changes)
dart run build_runner build --delete-conflicting-outputs

# 3. Connect a device and run
flutter devices
flutter run -d <device_id>
```

### Building APKs

```bash
flutter build apk --debug      # debug build
flutter build apk --profile    # profiling build (required for frame timing)
flutter build apk --release    # release build
```

> `android/app/build.gradle.kts` currently uses the **debug signing config** so the build installs locally. Before distributing, configure your own `signingConfigs` and `keystore.properties`, and enable `isMinifyEnabled = true`.

### Optional: inject a CDN manifest at build time

```bash
flutter build apk --release \
  --dart-define=ATLAS_CDN_MANIFEST=https://example.com/atlas/manifest.json
```

Without it, the announcement and icon-sync modules never render and the app performs no external requests.

---

## Quality Gates

All must be green before committing:

```bash
dart format lib test
flutter analyze --fatal-infos
flutter test
```

Current baseline:

| Command | Result |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **No issues found** |
| `flutter test` | **63 / 63 passing** |
| `flutter build apk --debug` | success (x86_64 + arm64 with symbols) |
| `flutter build apk --profile` | success (~97 MB) |

Conventions:

- **Zero stubs** — no `TODO` / `FIXME` / `UnimplementedError` may land on `main`.
- New tables / columns / enums → update `doc/wiki/01-domain-model.md` first, then the Drift definitions.
- New native methods → update `doc/wiki/05-native-bridge.md` first, including the Dart fallback behavior.
- Any deviation from the PRD → record an ADR in `doc/wiki/06-decision-log.md`.

---

## Documentation

| Document | Content |
| :--- | :--- |
| [Product requirements (SSOT)](doc/atlas.md) | Feature specs, DDL, acceptance criteria |
| [Build ledger](doc/BUILD_STATE.md) | Phase progress, landed contracts, risk register |
| [Six-dimension audit](doc/AUDIT_REPORT.md) | Security / performance / aesthetics / permissions / toolchain / resilience |
| [Project wiki](doc/wiki/README.md) | Domain model, security model, design system, feature map, native bridge, ADRs |
| [Tooling manifest](doc/TOOLING_MANIFEST.md) | Environment probe, MCP, skills, quality gates |

Wiki pages: [01 Domain model](doc/wiki/01-domain-model.md) · [02 Security model](doc/wiki/02-security-model.md) · [03 Design system](doc/wiki/03-design-system.md) · [04 Feature map](doc/wiki/04-feature-map.md) · [05 Native bridge](doc/wiki/05-native-bridge.md) · [06 Decision log](doc/wiki/06-decision-log.md)

> The in-depth documentation is currently written in Chinese.

---

## Privacy Commitment

| Question | Answer |
| :--- | :--- |
| Do I need an account? | No. There is no backend and no user system. |
| Is my data uploaded? | No. Database, icons and backups stay on the device. |
| Are device identifiers collected? | No. There is no code that reads IMEI / OAID / advertising IDs. |
| When does it use the network? | Only two cases: ① LAN Air-Bridge migration you start manually; ② read-only announcement fetching when `ATLAS_CDN_MANIFEST` is compiled in. |
| Cloud sync? | Intentionally none. Move devices with `.atlas` backups or Air-Bridge. |

---

## Known Limitations

- **Android only**: iOS / desktop are not implemented (the `core` layer is platform-agnostic, but native bridges would need rewriting).
- **120 fps not measured on real hardware**: the audit device is a 60 Hz emulator, so the frame-rate ceiling is recorded as "conditionally passing" and needs a 120 Hz device with `--profile` + `FrameTiming`.
- **Biometrics**: the test device has no Class 3 biometrics, so those flows were validated through the master-password path.
- **Home widgets**: providers are confirmed via `dumpsys`, but drag-and-drop placement in a launcher has not been verified.
- **Field-level encryption**: password fields rely on full-database SQLCipher, with no second layer (trade-off recorded as S-5 in the audit).
- **CSV import**: covers Chrome / Edge export formats only.
- **Release signing**: the release build in this repo still uses the debug certificate.

---

## Toolchain

This project enforces **zero global pollution**: every MCP server, skill and editor rule lives inside the repository.

```
.mcp.json            # shared MCP configuration
.cursor/mcp.json     # Cursor-specific
.cursor/rules/*.mdc  # 5 project-level rules
.claude/skills/*     # 5 project-level skills
doc/TOOLING_MANIFEST.md
```

| Skill | Scope |
| :--- | :--- |
| `atlas-security-crypto` | key hierarchy, dual vault, `.atlas` container, zero network |
| `atlas-liquid-glass-ui` | palette, 1.586:1, Fresnel rim, no blur in lists |
| `atlas-constellation-graph` | dual-ring topology, two-hop BFS, orphans |
| `atlas-android-native` | channel contracts, `FLAG_SECURE`, Autofill, tile, widgets |
| `atlas-atomic-build` | dependency direction, `--fatal-infos` gate, zero stubs |

---

## License

Released under the [MIT License](LICENSE).

```
Copyright (c) 2026 小馋猫 (GreedyCat-cat)
```

---

<sub>Atlas is named after the Titan who held up the sky — gathering scattered identities into a map you can finally see.</sub>
