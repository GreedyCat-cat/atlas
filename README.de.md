# Atlas · Digitale Identitätskonstellation und Tresor aus flüssigem Glas

<p align="center">
  <a href="README.md">简体中文</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.es.md">Español</a> ·
  <a href="README.fr.md">Français</a> ·
  <b>Deutsch</b> ·
  <a href="README.pt.md">Português</a> ·
  <a href="README.ru.md">Русский</a> ·
  <a href="README.ar.md">العربية</a>
</p>

> Ein vollständig lokaler Android-Kontenmanager ohne Cloud: Verwalte die Nebenaccounts jeder App wie ein **Kartenetui aus Bankkarten** und betrachte alle Verknüpfungen hinter Telefonnummern, E-Mails und Social-Logins als eine **Konstellation der Identitäten**.

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029)-3DDC84?logo=android&logoColor=white)](#voraussetzungen)
[![SQLCipher](https://img.shields.io/badge/SQLCipher-AES--256-0EA5E9)](#sicherheitsdesign)
[![Tests](https://img.shields.io/badge/tests-63%20passing-10B981)](#qualitätsgates)
[![Offline](https://img.shields.io/badge/network-offline%20by%20default-8B5CF6)](#datenschutzversprechen)
[![License](https://img.shields.io/badge/license-MIT-0F172A)](LICENSE)

---

## Inhalt

- [Warum Atlas](#warum-atlas)
- [Screenshots](#screenshots)
- [Funktionen](#funktionen)
- [Sicherheitsdesign](#sicherheitsdesign)
- [Technologie-Stack](#technologie-stack)
- [Projektstruktur](#projektstruktur)
- [Voraussetzungen](#voraussetzungen)
- [Schnellstart](#schnellstart)
- [Qualitätsgates](#qualitätsgates)
- [Dokumentation](#dokumentation)
- [Datenschutzversprechen](#datenschutzversprechen)
- [Bekannte Einschränkungen](#bekannte-einschränkungen)
- [Werkzeuge](#werkzeuge)
- [Lizenz](#lizenz)

---

## Warum Atlas

Kontenchaos hat zwei Wurzeln:

1. **App-Explosion** — Dutzende Anwendungen, unmerkbare Passwörter, am Ende ein einziges schwaches Passwort überall.
2. **Verknotete Verknüpfungen** — nach einem Nummernwechsel weiß niemand mehr, welche Konten damit registriert wurden, welche noch an WeChat hängen und welche bereits verwaist sind.

Atlas teilt das Problem in zwei Sichten:

| Sicht | Was sie löst |
| :--- | :--- |
| **Kartenetui** (Bankkarten-Metapher) | Mehrere Konten einer App (Arbeit / Zweitaccount / Familie) fallen zu einer Karte zusammen; wischen zum Wechseln, lange drücken zum Auffächern |
| **Konstellation** (Abstammungs-Metapher) | Von einer Identität (Telefon, E-Mail, WeChat) alle verknüpften Konten zurückverfolgen und eine „Umzugs-/Löschliste“ mit einem Tipp erzeugen |

Alle Daten bleiben auf dem Gerät, die gesamte Datenbank ist mit SQLCipher verschlüsselt und standardmäßig wird keine Netzwerkanfrage gestellt.

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase3-wallet.png" width="200"><br><sub>Kartenetui</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase3-card-back.png" width="200"><br><sub>3D-Wende · private Seite</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-constellation.png" width="200"><br><sub>Kontenkonstellation</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-tools.png" width="200"><br><sub>2FA und Generator</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase5-elevation.png" width="200"><br><sub>Sicherheitswetter</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-security-center.png" width="200"><br><sub>Sicherheitszentrum</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-airbridge.png" width="200"><br><sub>Air-Bridge-Übertragung</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase2-unlock-glass.png" width="200"><br><sub>Entsperren aus flüssigem Glas</sub></td>
  </tr>
</table>

---

## Funktionen

| ID | Modul | Fähigkeit |
| :--- | :--- | :--- |
| **F1** | Entsperren und Wiederherstellung | Master-Passwort / Biometrie, Dual-Tresor-Routing mit konstanter Arbeit, A4-Notfallkarte (PDF) |
| **F2** | Kartenetui und Logo-Engine | Stapel- und Fokusmodus, 3D-Wende um die Y-Achse, Kontenfächer, dreistufige Logos (installierte App → mitgeliefertes Icon → Glas-Badge aus Initiale) |
| **F3** | Konstellation und Checkliste | Doppelring-Topologie, Fokus-/Hintergrund-Hervorhebung, Blast Radius über zwei Sprünge, Umzugscheckliste, Waisenerkennung |
| **F4** | Werkzeuge | Passwortgenerator mit Entropieanzeige, Offline-TOTP (`otpauth://`), Stärke- und Wiederverwendungsanalyse |
| **F5** | Elevation | Lokaler Sicherheitswert (Wetterkarte), Sanierungsqueue, `.atlas`-Sicherung / -Wiederherstellung, CSV-Import, rollierende Snapshots, Air-Bridge-Migration |
| **F6** | Systemintegration | Autofill-Dienst, Schnelleinstellungs-Kachel mit transparenter Überlagerung, 2×2 / 4×2 Homescreen-Widgets |

### F1 · Entsperren und Wiederherstellung

- Beim ersten Start wird ein Master-Passwort gesetzt, optional mit Biometrie und einem optionalen **Täuschungspasswort**.
- Der Entsperrbildschirm lässt ein geometrisches „A“ atmen; scheitert die Biometrie, geht es nahtlos zur Tastatur über.
- **Täuschungstresor**: ein zweites Passwort öffnet eine völlig eigenständige Datenbank. Oberfläche, Dateinamen und Biometrie-Dialoge sind identisch, sodass der aktive Tresor nie erkennbar ist.
- Notfallkarte: exportiert ein A4-PDF mit Wiederherstellungshinweisen und einem Feld für den Master-Passwort-Hinweis, gedacht zum Ausdrucken und physischen Aufbewahren.

### F2 · Kartenetui und dreistufige Logos

- Karten folgen dem ISO/IEC 7810 ID-1-Verhältnis **1,586:1** mit 24 dp Radius.
- Im Stapelmodus sind **28 %** des Kartenkopfs sichtbar; ein Tipp öffnet ein fokussiertes Karussell mit horizontalem Wischen.
- Ein Tipp löst eine **180°-Wende um die Y-Achse** aus: vorne maskiertes Konto und Anmelde-Badge, hinten vollständige Zugangsdaten, 30-Sekunden-Kopiercountdown und integrierter 2FA-Code.
- Logo-Priorität: `PackageManager`-Icon der installierten App → mitgeliefertes Vektor-Icon → Glas-Badge aus Initiale und Markenfarbe.

### F3 · Konstellation und Umzugscheckliste

- Der Innenring enthält Identitäten (Telefon / E-Mail / WeChat / Apple ID), der Außenring die App-Planeten, verbunden durch Bézierkurven für die Verknüpfungen.
- Ein Tipp auf eine Identität hebt Knoten und Kanten hervor und blendet alles andere auf 20 % Deckkraft ab.
- **Migration / Löschung simulieren** öffnet die Liste betroffener Konten; jeder abgehakte Eintrag färbt seine Kante von Amber zu Mint, bis der Zähler null erreicht.
- Markiert automatisch **Waisen**: Konten ohne Identitätsbindung, ohne 2FA und ohne Wiederherstellungsfrage.

### F4 · Passwortgenerator und Offline-2FA

- Länge 8–32, wählbare Zeichensätze, optionaler Ausschluss mehrdeutiger Zeichen (`0/O`, `1/l/I`), Live-Entropiebalken.
- TOTP nach RFC 6238, akzeptiert `otpauth://totp/...` oder manuelles Base32, Darstellung in `3+3`-Gruppen mit dicktengleicher Schrift und Ringcountdown, der in den letzten 5 Sekunden bernsteinfarben wird.

### F5 · Elevation und Notfallwiederherstellung

- Die **Sicherheitswetterkarte** quantifiziert wiederverwendete und schwache Passwörter, über 180 Tage unveränderte Zugangsdaten, riskante Single Points of Failure und Waisen, erzeugt einen Wert von 0–100 mit Wetterlabel (klar / bewölkt / bedeckt …) und eine Sanierungsqueue.
- **`.atlas`-Sicherung**: authentifizierter Container mit eigenem Sicherungspasswort, Argon2id und AES-256-GCM.
- **Lokale Snapshots**: nach jedem Sperren werden die geschlossene Datenbank und ihr Schlüsselumschlag kopiert, die letzten 5 bleiben erhalten.
- **CSV-Import**: liest Chrome-/Edge-Exporte und ordnet Domains installierten Apps zu.
- **Air-Bridge**: Übertragung im lokalen Netz via X25519 mit manuellem Kopplungscode – keine Erkennung, kein Broadcast.

### F6 · Systemintegration

- **Autofill**: registriert sich als Systemdienst und bietet im entsperrten Zustand Kandidaten je Paketname.
- **Schnellkachel**: eine transparente Überlagerung aus den Schnelleinstellungen, die erst nach biometrischer Freigabe kopiert.
- **Widgets**: 2×2 mit einer Karte und 4×2 mit zwei Spalten. Die Startbildschirm-Oberfläche ist **nutzlastfrei** – gesperrt erscheinen nur Platzhalter, niemals Geheimnisse in `RemoteViews`.

---

## Sicherheitsdesign

### Schlüsselhierarchie

```
Master- / Täuschungspasswort
      │  Argon2id  (m = 64 MiB, t = 3, p = 2, len = 32)
      ▼
    KEK (32 B)
      │  AES-256-GCM-Entpackung
      ▼
    DEK (32 B)  ──►  PRAGMA key = "x'<hex>'"
      │
      ├─► SQLCipher AES-256 für die gesamte Datenbank
      ├─► Android Keystore (optionale Biometrie-Bindung)
      └─► beim Sperren überschrieben, mit dem Prozess gelöscht
```

- Salt, GCM-Nonce und der verpackte DEK liegen **außerhalb** der Datenbank in `atlas_vault.key` / `atlas_vault_2.key`; das Master-Passwort wird **nie auf die Festplatte geschrieben**.
- Jeder Entschlüsselungsfehler liefert dieselbe Meldung, und beide Tresorpfade kosten gleich viel (konstante Arbeit), sodass die Antwortzeit echten und Täuschungstresor nicht unterscheidet.

### `.atlas`-Containerformat

| Offset | Länge | Inhalt |
| :--- | :--- | :--- |
| 0 | 4 | Magic `ATLS` |
| 4 | 1 | Version `0x01` |
| 5 | 16 | zufälliges Salt |
| 21 | 12 | zufälliger Nonce |
| 33 | N | AES-256-GCM-Chiffrat + 16 B Auth-Tag |

Die AAD bindet `magic ‖ version`, um Header-Manipulation und Downgrades zu verhindern; die Nutzlast enthält die vollständige Datenbank und den Schlüsselumschlag unter derselben Passphrase.

### Laufzeitschutz

| Maßnahme | Umsetzung |
| :--- | :--- |
| Screenshot-/Aufnahmesperre | Globales `FLAG_SECURE`; Vorschaubild der letzten Aufgaben ab API 33 deaktiviert |
| Datenschutzvorhang | Gaußscher Weichzeichner (Sigma 28) beim Verlassen des Vordergrunds, erst nach erneuter Authentifizierung entfernt |
| Automatische Sperre | 60 s im Hintergrund (konfigurierbar) → Zwischenablage leeren → Autofill-Cache leeren → Datenbank schließen → Schlüssel nullen → zurück zur Wurzelroute |
| Zwischenablage | Kopien mit `IS_SENSITIVE`, nach 30 s nur gelöscht, wenn der Inhalt unverändert ist |
| Sicherungsisolation | `allowBackup=false`; `dataExtractionRules` schließt das Tresorverzeichnis aus |
| Leselimit | SAF-Streaming-Lesen hart auf 64 MiB begrenzt |

### Grenzen des Bedrohungsmodells

Verteidigt gegen: neugierige Blicke auf ein verlorenes Gerät, Entwendung der Datenbankdateien, Auslesen der Zwischenablage durch andere Apps, Lecks über Cloud-Backups, Lecks von Sicherungsdateien und Zwang zur Passwortherausgabe (Täuschungstresor).

**Nicht verteidigt**: Angreifer mit Root und Kernel-Monitoring, Hardware-Seitenkanäle, physisches Chip-Auslesen.

> ⚠️ **Das Master-Passwort ist nicht wiederherstellbar.** Es wird nirgends gespeichert; bei Vergessen helfen nur eine exportierte `.atlas`-Sicherung oder die gedruckte Notfallkarte. Exportiere direkt nach der ersten Nutzung eine Sicherung.

---

## Technologie-Stack

| Schicht | Wahl | Hinweise |
| :--- | :--- | :--- |
| UI | Flutter 3.50.1 / Dart 3.14.0 | `package:material_ui` (`flutter/material.dart` ist veraltet) |
| Rendering | Impeller + GLSL `FragmentShader` | Glasz-Wellen und Gyroskop-Glanz im Fokuszustand |
| Zustand | Riverpod 3.5 | Handgeschriebener `NotifierProvider`, kein Codegen (ADR-013) |
| Speicher | Drift 2.35 + `sqlite3` 3.9 Build-Hooks | `source: sqlcipher`, vorkompiliertes SQLCipher beim Build |
| Kryptografie | `cryptography` 2.9 | Argon2id / AES-256-GCM / X25519 |
| Biometrie | `local_auth` 3.0 + Android Keystore | `BIOMETRIC_STRONG`, ungültig bei neuer Registrierung |
| Native | Kotlin | Autofill, Schnellkachel, Widgets, PackageManager, SAF |
| PDF | `pdf` 3.13 (reines Dart) | Notfallkarte ohne native Abhängigkeit |

---

## Projektstruktur

```
atlas/
├── lib/
│   ├── app/                  # Routing, DI-Verdrahtung, VaultController, VaultGate
│   ├── core/
│   │   ├── security/         # KEK/DEK, SecureBuffer, Dual-Tresor, TOTP, Generator
│   │   ├── database/         # Drift-Tabellen + SQLCipher-Öffnungssequenz
│   │   ├── backup/           # .atlas-Container, Snapshots, CSV, Air-Bridge, PDF
│   │   ├── sync/             # optionales CDN-Manifest im Nur-Lese-Modus
│   │   ├── platform/         # Sicherheits- / Lifecycle- / Datei- / App-Listen-Bridges
│   │   └── theme/            # Palette, Typografie, Motion, Ambient Tint
│   ├── shared/
│   │   ├── glass/            # LiquidGlassCard, Canvas, Noise, Datenschutzvorhang
│   │   └── brand/            # Logo, Markenfarben, Dominantfarben-Extraktion
│   └── features/
│       ├── unlock/           # Einrichtungsassistent, Entsperrbildschirm
│       ├── wallet/           # Kartenetui, Fokus, Editor, App-Auswahl
│       ├── constellation/    # Konstellation, Checkliste, Identitätseditor
│       ├── authenticator/    # 2FA, Passwortgenerator, Werkzeuge
│       └── elevation/        # Wetterkarte, Sicherheitszentrum, Air-Bridge
├── shaders/liquid_glass.frag # Fragment-Shader für flüssiges Glas
├── android/app/src/main/kotlin/com/atlas/vault/
│   ├── security/             # SecurityBridge, BiometricKeyStore
│   ├── autofill/             # AutofillService, Cache-Bridge
│   ├── tile/                 # Schnellkachel, transparente Überlagerung
│   ├── widget/               # 2×2 / 4×2 Widgets
│   ├── packages/             # installierte Apps und Icons
│   ├── files/                # SAF Lesen/Schreiben
│   └── platform/             # Lifecycle, Prozessneustart
├── test/                     # 63 Unit- / Widget-Tests
└── doc/                      # PRD, Build-Register, Audit, Wiki
```

Die Abhängigkeitsrichtung ist strikt einseitig: `core ← shared ← features ← app`; `features` importieren sich nie gegenseitig.

---

## Voraussetzungen

| Element | Anforderung |
| :--- | :--- |
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Android SDK | `minSdk 29` (Android 10), `applicationId = com.atlas.vault` |
| JDK | 17 |
| Gerät | Android 12+ empfohlen; Biometrie erfordert Class 3 (`BIOMETRIC_STRONG`) |

> Der erste Build benötigt Netzwerk: Der `sqlite3`-Build-Hook lädt vorkompiliertes SQLCipher von GitHub Releases.
> Das Repository nutzt bereits den Nur-Lese-Spiegel `gh-proxy.com`; Downloads werden weiterhin gegen das sha256-Manifest des Pakets geprüft.

---

## Schnellstart

```bash
# 1. Abhängigkeiten laden
flutter pub get

# 2. Drift-Code generieren (beim ersten Start und nach Schemaänderungen erforderlich)
dart run build_runner build --delete-conflicting-outputs

# 3. Gerät verbinden und starten
flutter devices
flutter run -d <device_id>
```

### APKs bauen

```bash
flutter build apk --debug      # Debug-Build
flutter build apk --profile    # Profiling-Build (für Frame-Messungen nötig)
flutter build apk --release    # Release-Build
```

> `android/app/build.gradle.kts` nutzt derzeit die **Debug-Signatur**, damit der Build lokal installierbar ist. Vor der Verteilung eigene `signingConfigs` und `keystore.properties` konfigurieren und `isMinifyEnabled = true` aktivieren.

### Optional: CDN-Manifest zur Build-Zeit injizieren

```bash
flutter build apk --release \
  --dart-define=ATLAS_CDN_MANIFEST=https://example.com/atlas/manifest.json
```

Ohne Injektion werden Ankündigungs- und Icon-Sync-Module nicht gerendert und es finden keine externen Anfragen statt.

---

## Qualitätsgates

Vor jedem Commit muss alles grün sein:

```bash
dart format lib test
flutter analyze --fatal-infos
flutter test
```

Aktuelle Basis:

| Befehl | Ergebnis |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **No issues found** |
| `flutter test` | **63 / 63 bestanden** |
| `flutter build apk --debug` | Erfolg (x86_64 + arm64 mit Symbolen) |
| `flutter build apk --profile` | Erfolg (~97 MB) |

Konventionen:

- **Keine Stubs** — kein `TODO` / `FIXME` / `UnimplementedError` auf `main`.
- Neue Tabellen / Spalten / Enums → zuerst `doc/wiki/01-domain-model.md`, dann die Drift-Definitionen.
- Neue native Methoden → zuerst `doc/wiki/05-native-bridge.md`, inklusive Dart-Fallback.
- Jede Abweichung vom PRD → ADR in `doc/wiki/06-decision-log.md` festhalten.

---

## Dokumentation

| Dokument | Inhalt |
| :--- | :--- |
| [Produktanforderungen (SSOT)](doc/atlas.md) | Funktionsspezifikation, DDL, Abnahmekriterien |
| [Build-Register](doc/BUILD_STATE.md) | Phasenfortschritt, Verträge, Risikoliste |
| [Sechs-Dimensionen-Audit](doc/AUDIT_REPORT.md) | Sicherheit / Performance / Ästhetik / Berechtigungen / Toolchain / Resilienz |
| [Projekt-Wiki](doc/wiki/README.md) | Domänenmodell, Sicherheitsmodell, Designsystem, Feature-Map, native Bridge, ADRs |
| [Tooling-Manifest](doc/TOOLING_MANIFEST.md) | Umgebungsprüfung, MCP, Skills, Qualitätsgates |

Wiki-Seiten: [01 Domänenmodell](doc/wiki/01-domain-model.md) · [02 Sicherheitsmodell](doc/wiki/02-security-model.md) · [03 Designsystem](doc/wiki/03-design-system.md) · [04 Feature-Map](doc/wiki/04-feature-map.md) · [05 Native Bridge](doc/wiki/05-native-bridge.md) · [06 Entscheidungslog](doc/wiki/06-decision-log.md)

> Die ausführliche Dokumentation ist derzeit auf Chinesisch verfasst.

---

## Datenschutzversprechen

| Frage | Antwort |
| :--- | :--- |
| Brauche ich ein Konto? | Nein. Kein Backend, kein Nutzersystem. |
| Werden Daten hochgeladen? | Nein. Datenbank, Icons und Sicherungen bleiben auf dem Gerät. |
| Werden Gerätekennungen erfasst? | Nein. Es gibt keinen Code, der IMEI / OAID / Werbe-IDs liest. |
| Wann wird das Netzwerk genutzt? | Nur in zwei Fällen: ① von dir gestartete Air-Bridge-Migration im LAN; ② Nur-Lese-Abruf von Ankündigungen, wenn `ATLAS_CDN_MANIFEST` einkompiliert ist. |
| Cloud-Synchronisierung? | Bewusst keine. Gerätewechsel über `.atlas`-Sicherungen oder Air-Bridge. |

---

## Bekannte Einschränkungen

- **Nur Android**: iOS / Desktop nicht umgesetzt (die `core`-Schicht ist plattformunabhängig, die nativen Bridges müssten jedoch neu geschrieben werden).
- **120 fps nicht auf echter Hardware gemessen**: Das Auditgerät ist ein 60-Hz-Emulator, daher gilt die Obergrenze als „bedingt bestanden“ und erfordert ein 120-Hz-Gerät mit `--profile` + `FrameTiming`.
- **Biometrie**: Das Testgerät hat keine Class-3-Biometrie, diese Pfade wurden über das Master-Passwort validiert.
- **Widgets**: Provider sind per `dumpsys` bestätigt, das Platzieren per Drag-and-drop im Launcher wurde nicht geprüft.
- **Feldweise Verschlüsselung**: Passwortfelder verlassen sich auf die vollständige SQLCipher-Verschlüsselung, ohne zweite Schicht (Kompromiss als S-5 dokumentiert).
- **CSV-Import**: nur Chrome-/Edge-Exportformate.
- **Release-Signatur**: Der Release-Build dieses Repositories nutzt weiterhin das Debug-Zertifikat.

---

## Werkzeuge

Dieses Projekt erzwingt **null globale Verschmutzung**: Jeder MCP-Server, Skill und jede Editor-Regel liegt im Repository.

```
.mcp.json            # gemeinsame MCP-Konfiguration
.cursor/mcp.json     # Cursor-spezifisch
.cursor/rules/*.mdc  # 5 Projektregeln
.claude/skills/*     # 5 Projekt-Skills
doc/TOOLING_MANIFEST.md
```

| Skill | Bereich |
| :--- | :--- |
| `atlas-security-crypto` | Schlüsselhierarchie, Dual-Tresor, `.atlas`-Container, null Netzwerk |
| `atlas-liquid-glass-ui` | Palette, 1,586:1, Fresnel-Kante, kein Weichzeichner in Listen |
| `atlas-constellation-graph` | Doppelring-Topologie, Zwei-Sprung-BFS, Waisen |
| `atlas-android-native` | Kanalverträge, `FLAG_SECURE`, Autofill, Kachel, Widgets |
| `atlas-atomic-build` | Abhängigkeitsrichtung, `--fatal-infos`-Gate, keine Stubs |

---

## Lizenz

Veröffentlicht unter der [MIT License](LICENSE).

```
Copyright (c) 2026 小馋猫 (GreedyCat-cat)
```

---

<sub>Atlas ist nach dem Titanen benannt, der den Himmel trug: verstreute Identitäten zu einer endlich sichtbaren Karte zusammenzuführen.</sub>
