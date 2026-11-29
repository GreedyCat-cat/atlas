# Atlas · Constellation d'identité numérique et coffre en verre liquide

<p align="center">
  <a href="README.md">简体中文</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.es.md">Español</a> ·
  <b>Français</b> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a> ·
  <a href="README.ru.md">Русский</a> ·
  <a href="README.ar.md">العربية</a>
</p>

> Un gestionnaire de comptes Android entièrement local et hors ligne : gérez les comptes secondaires de chaque application comme un **portefeuille de cartes bancaires** et visualisez tous les liens derrière vos numéros, e-mails et connexions sociales comme une **constellation d'identités**.

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029)-3DDC84?logo=android&logoColor=white)](#prérequis)
[![SQLCipher](https://img.shields.io/badge/SQLCipher-AES--256-0EA5E9)](#conception-de-sécurité)
[![Tests](https://img.shields.io/badge/tests-63%20passing-10B981)](#contrôles-qualité)
[![Offline](https://img.shields.io/badge/network-offline%20by%20default-8B5CF6)](#engagement-de-confidentialité)
[![License](https://img.shields.io/badge/license-MIT-0F172A)](LICENSE)

---

## Sommaire

- [Pourquoi Atlas](#pourquoi-atlas)
- [Captures d'écran](#captures-décran)
- [Fonctionnalités](#fonctionnalités)
- [Conception de sécurité](#conception-de-sécurité)
- [Pile technique](#pile-technique)
- [Structure du projet](#structure-du-projet)
- [Prérequis](#prérequis)
- [Démarrage rapide](#démarrage-rapide)
- [Contrôles qualité](#contrôles-qualité)
- [Documentation](#documentation)
- [Engagement de confidentialité](#engagement-de-confidentialité)
- [Limites connues](#limites-connues)
- [Outillage](#outillage)
- [Licence](#licence)

---

## Pourquoi Atlas

Le chaos des comptes a deux racines :

1. **L'explosion des applications** — des dizaines d'apps, des mots de passe impossibles à retenir, et au final un seul mot de passe faible réutilisé partout.
2. **Des liens embrouillés** — changez de numéro et vous ne savez plus quels comptes ont été créés avec, lesquels dépendent encore de WeChat et lesquels sont déjà orphelins.

Atlas sépare le problème en deux vues :

| Vue | Ce qu'elle résout |
| :--- | :--- |
| **Portefeuille** (métaphore de la carte bancaire) | Les multiples comptes d'une app (travail / secondaire / famille) se replient en une seule carte ; balayez pour changer, appuyez longuement pour les déployer en éventail |
| **Constellation** (métaphore de lignage) | Partez d'une identité (téléphone, e-mail, WeChat) pour retrouver tous les comptes liés et générer une « liste de migration / suppression » en un geste |

Les données restent sur l'appareil, la base entière est chiffrée par SQLCipher et aucune requête réseau n'est émise par défaut.

---

## Captures d'écran

<table>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase3-wallet.png" width="200"><br><sub>Portefeuille de cartes</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase3-card-back.png" width="200"><br><sub>Retournement 3D · face privée</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-constellation.png" width="200"><br><sub>Constellation de comptes</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-tools.png" width="200"><br><sub>2FA et générateur</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase5-elevation.png" width="200"><br><sub>Météo de sécurité</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-security-center.png" width="200"><br><sub>Centre de sécurité</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-airbridge.png" width="200"><br><sub>Transfert Air-Bridge</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase2-unlock-glass.png" width="200"><br><sub>Déverrouillage en verre liquide</sub></td>
  </tr>
</table>

---

## Fonctionnalités

| ID | Module | Capacité |
| :--- | :--- | :--- |
| **F1** | Déverrouillage et récupération | Mot de passe maître / biométrie, routage à double coffre à travail constant, carte de récupération A4 (PDF) |
| **F2** | Portefeuille et logos | Modes empilé / focalisé, retournement 3D sur l'axe Y, éventail de comptes, logos à trois niveaux (app installée → icône intégrée → badge en verre avec initiale) |
| **F3** | Constellation et liste | Topologie à double anneau, mise en avant focus/fond, rayon d'impact à deux sauts, liste de migration, détection des orphelins |
| **F4** | Outils | Générateur avec jauge d'entropie, TOTP hors ligne (`otpauth://`), analyse de robustesse et de réutilisation |
| **F5** | Élévation | Score de sécurité local (carte météo), file de correction, sauvegarde / restauration `.atlas`, import CSV, instantanés glissants, migration Air-Bridge |
| **F6** | Intégration système | Service de saisie automatique, tuile de réglages rapides avec surcouche translucide, widgets 2×2 / 4×2 |

### F1 · Déverrouillage et récupération

- Le premier lancement définit un mot de passe maître, avec biométrie et **mot de passe leurre** facultatifs.
- L'écran de déverrouillage fait respirer un « A » géométrique ; en cas d'échec biométrique, le clavier reprend en douceur.
- **Coffre leurre** : un second mot de passe ouvre une base totalement indépendante. Interface, noms de fichiers et invites biométriques sont identiques, si bien que le coffre actif n'est jamais révélé.
- Carte d'urgence : exporte un PDF A4 avec les instructions de récupération et une zone d'indice pour le mot de passe maître, à imprimer et conserver physiquement.

### F2 · Portefeuille et logos à trois niveaux

- Les cartes respectent le ratio ISO/IEC 7810 ID-1 **1,586:1** avec un rayon de 24 dp.
- Le mode empilé laisse voir **28 %** de l'en-tête de chaque carte ; un appui ouvre un carrousel focalisé avec balayage horizontal.
- Un appui déclenche un **retournement 3D de 180° sur l'axe Y** : le recto affiche le compte masqué et le badge du mode de connexion, le verso les identifiants complets, un compte à rebours de 30 s pour la copie et le code 2FA intégré.
- Priorité des logos : icône `PackageManager` de l'app installée → icône vectorielle intégrée → badge en verre généré à partir de l'initiale et de la couleur de marque.

### F3 · Constellation et liste de migration

- L'anneau intérieur porte les identités (téléphone / e-mail / WeChat / Apple ID), l'anneau extérieur les planètes applicatives, reliées par des courbes de Bézier représentant les liens.
- Un appui sur une identité illumine ses nœuds et arêtes, le reste s'efface à 20 % d'opacité.
- **Simuler une migration / suppression** ouvre la liste des comptes concernés ; chaque élément coché fait passer son arête de l'ambre au menthe jusqu'à zéro.
- Signale automatiquement les **orphelins** : comptes sans identité liée, sans 2FA et sans question de récupération.

### F4 · Générateur et 2FA hors ligne

- Longueur 8–32, jeux de caractères sélectionnables, exclusion facultative des caractères ambigus (`0/O`, `1/l/I`), jauge d'entropie en direct.
- TOTP conforme à la RFC 6238, accepte `otpauth://totp/...` ou une saisie Base32 manuelle, affiché en groupes `3+3` monospacés avec un anneau de compte à rebours qui passe à l'ambre sur les 5 dernières secondes.

### F5 · Élévation et reprise après sinistre

- La **carte météo de sécurité** quantifie les mots de passe réutilisés, faibles, inchangés depuis plus de 180 jours, les points de défaillance uniques à haut risque et les orphelins ; elle produit un score de 0 à 100 avec un libellé météo (ensoleillé / nuageux / couvert…) et une file de correction.
- **Sauvegarde `.atlas`** : conteneur chiffré et authentifié avec une phrase de sauvegarde distincte, Argon2id et AES-256-GCM.
- **Instantanés locaux** : à chaque verrouillage, la base fermée et son enveloppe de clés sont copiées, avec conservation des 5 plus récents.
- **Import CSV** : analyse les exports Chrome / Edge et associe les domaines aux applications installées.
- **Air-Bridge** : transfert en face à face sur le réseau local via X25519, avec un code d'appairage manuel ; ni découverte ni diffusion.

### F6 · Intégration système

- **Saisie automatique** : s'enregistre comme service système et propose des candidats par nom de paquet lorsque le coffre est déverrouillé.
- **Tuile rapide** : une surcouche translucide depuis les réglages rapides, qui ne copie qu'après validation biométrique.
- **Widgets** : 2×2 une carte et 4×2 deux colonnes. La surface du lanceur est **sans données** : verrouillés, ils n'affichent que des espaces réservés et n'écrivent jamais de secret dans `RemoteViews`.

---

## Conception de sécurité

### Hiérarchie des clés

```
mot de passe maître / leurre
      │  Argon2id  (m = 64 MiB, t = 3, p = 2, len = 32)
      ▼
    KEK (32 B)
      │  désencapsulation AES-256-GCM
      ▼
    DEK (32 B)  ──►  PRAGMA key = "x'<hex>'"
      │
      ├─► SQLCipher AES-256 sur toute la base
      ├─► Android Keystore (liaison biométrique facultative)
      └─► remise à zéro au verrouillage, disparition à la fin du processus
```

- Le sel, le nonce GCM et la DEK encapsulée résident **hors** de la base dans `atlas_vault.key` / `atlas_vault_2.key` ; le mot de passe maître n'est **jamais écrit sur disque**.
- Toute erreur de déchiffrement renvoie le même message et les deux chemins coûtent autant (travail constant) : le temps de réponse ne distingue pas le vrai coffre du leurre.

### Format du conteneur `.atlas`

| Décalage | Longueur | Contenu |
| :--- | :--- | :--- |
| 0 | 4 | magie `ATLS` |
| 4 | 1 | version `0x01` |
| 5 | 16 | sel aléatoire |
| 21 | 12 | nonce aléatoire |
| 33 | N | chiffré AES-256-GCM + étiquette de 16 B |

L'AAD lie `magic ‖ version` pour empêcher toute altération ou rétrogradation d'en-tête ; la charge utile contient la base complète et l'enveloppe de clés sous la même phrase.

### Protections à l'exécution

| Mesure | Implémentation |
| :--- | :--- |
| Blocage captures et enregistrement | `FLAG_SECURE` global ; vignette des tâches récentes désactivée sur API 33+ |
| Rideau de confidentialité | Flou gaussien (sigma 28) dès la sortie du premier plan, retiré après réauthentification |
| Verrouillage automatique | 60 s en arrière-plan (configurable) → purge du presse-papiers → vidage du cache de saisie → fermeture de la base → effacement des clés → retour à la racine |
| Presse-papiers | Copies marquées `IS_SENSITIVE`, effacées après 30 s seulement si le contenu n'a pas changé |
| Isolation des sauvegardes | `allowBackup=false` ; `dataExtractionRules` exclut le répertoire du coffre |
| Plafond de lecture | Lecture en flux via SAF limitée à 64 MiB |

### Périmètre du modèle de menace

Défend contre : l'inspection d'un appareil perdu, l'exfiltration des fichiers de base, la lecture du presse-papiers par d'autres apps, les fuites via sauvegarde cloud, les fuites de fichiers de sauvegarde et la contrainte à révéler le mot de passe (coffre leurre).

**Ne défend pas contre** : un attaquant rooté avec surveillance au niveau du noyau, les canaux auxiliaires matériels, l'extraction physique de la puce.

> ⚠️ **Le mot de passe maître est irrécupérable.** Il n'est stocké nulle part ; en cas d'oubli, seuls une sauvegarde `.atlas` exportée ou la carte de récupération imprimée peuvent aider. Exportez une sauvegarde dès la première utilisation.

---

## Pile technique

| Couche | Choix | Remarques |
| :--- | :--- | :--- |
| UI | Flutter 3.50.1 / Dart 3.14.0 | `package:material_ui` (`flutter/material.dart` est déprécié) |
| Rendu | Impeller + GLSL `FragmentShader` | Ondulation et reflet gyroscopique en état focalisé |
| État | Riverpod 3.5 | `NotifierProvider` écrit à la main, sans codegen (ADR-013) |
| Stockage | Drift 2.35 + hooks `sqlite3` 3.9 | `source: sqlcipher`, SQLCipher précompilé récupéré au build |
| Cryptographie | `cryptography` 2.9 | Argon2id / AES-256-GCM / X25519 |
| Biométrie | `local_auth` 3.0 + Android Keystore | `BIOMETRIC_STRONG`, invalidée si l'enrôlement change |
| Natif | Kotlin | Saisie automatique, tuile, widget, PackageManager, SAF |
| PDF | `pdf` 3.13 (Dart pur) | Carte d'urgence sans dépendance native |

---

## Structure du projet

```
atlas/
├── lib/
│   ├── app/                  # routes, injection, VaultController, VaultGate
│   ├── core/
│   │   ├── security/         # KEK/DEK, SecureBuffer, double coffre, TOTP, générateur
│   │   ├── database/         # tables Drift + séquence d'ouverture SQLCipher
│   │   ├── backup/           # conteneur .atlas, instantanés, CSV, Air-Bridge, PDF
│   │   ├── sync/             # manifeste CDN en lecture seule, facultatif
│   │   ├── platform/         # ponts sécurité / cycle de vie / fichiers / apps
│   │   └── theme/            # palette, typographie, mouvement, teinte ambiante
│   ├── shared/
│   │   ├── glass/            # LiquidGlassCard, canevas, bruit, rideau de confidentialité
│   │   └── brand/            # logo, couleurs de marque, couleur dominante
│   └── features/
│       ├── unlock/           # assistant initial, écran de déverrouillage
│       ├── wallet/           # portefeuille, focus, éditeur, sélecteur d'apps
│       ├── constellation/    # constellation, liste, éditeur d'identités
│       ├── authenticator/    # 2FA, générateur, outils
│       └── elevation/        # météo de sécurité, centre, Air-Bridge
├── shaders/liquid_glass.frag # shader de fragments verre liquide
├── android/app/src/main/kotlin/com/atlas/vault/
│   ├── security/             # SecurityBridge, BiometricKeyStore
│   ├── autofill/             # AutofillService, pont de cache
│   ├── tile/                 # tuile rapide, surcouche translucide
│   ├── widget/               # widgets 2×2 / 4×2
│   ├── packages/             # applications installées et icônes
│   ├── files/                # lecture/écriture SAF
│   └── platform/             # cycle de vie, redémarrage du processus
├── test/                     # 63 tests unitaires / de widgets
└── doc/                      # PRD, registre de build, audit, wiki
```

La direction des dépendances est strictement unidirectionnelle : `core ← shared ← features ← app` ; les `features` ne s'importent jamais entre elles.

---

## Prérequis

| Élément | Exigence |
| :--- | :--- |
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Android SDK | `minSdk 29` (Android 10), `applicationId = com.atlas.vault` |
| JDK | 17 |
| Appareil | Android 12+ recommandé ; la biométrie exige Class 3 (`BIOMETRIC_STRONG`) |

> Le premier build nécessite un accès réseau : le hook `sqlite3` télécharge SQLCipher précompilé depuis GitHub Releases.
> Le dépôt pointe déjà vers le miroir en lecture seule `gh-proxy.com` ; les téléchargements restent vérifiés par le manifeste sha256 du paquet.

---

## Démarrage rapide

```bash
# 1. Récupérer les dépendances
flutter pub get

# 2. Générer le code Drift (obligatoire au premier lancement et après un changement de schéma)
dart run build_runner build --delete-conflicting-outputs

# 3. Connecter un appareil et lancer
flutter devices
flutter run -d <device_id>
```

### Compiler des APK

```bash
flutter build apk --debug      # build de débogage
flutter build apk --profile    # build de profilage (requis pour mesurer les frames)
flutter build apk --release    # build de release
```

> `android/app/build.gradle.kts` utilise actuellement la **signature de débogage** pour permettre l'installation locale. Avant diffusion, configurez vos propres `signingConfigs` et `keystore.properties`, et activez `isMinifyEnabled = true`.

### Optionnel : injecter un manifeste CDN au build

```bash
flutter build apk --release \
  --dart-define=ATLAS_CDN_MANIFEST=https://example.com/atlas/manifest.json
```

Sans cela, les modules d'annonces et de synchronisation d'icônes ne s'affichent pas et l'app n'émet aucune requête externe.

---

## Contrôles qualité

Tout doit être au vert avant de valider :

```bash
dart format lib test
flutter analyze --fatal-infos
flutter test
```

Référence actuelle :

| Commande | Résultat |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **No issues found** |
| `flutter test` | **63 / 63 réussis** |
| `flutter build apk --debug` | succès (x86_64 + arm64 avec symboles) |
| `flutter build apk --profile` | succès (~97 Mo) |

Conventions :

- **Zéro stub** — aucun `TODO` / `FIXME` / `UnimplementedError` ne doit atterrir sur `main`.
- Nouvelle table / colonne / énumération → mettre à jour `doc/wiki/01-domain-model.md` d'abord, puis les définitions Drift.
- Nouvelle méthode native → mettre à jour `doc/wiki/05-native-bridge.md` d'abord, avec le comportement de repli côté Dart.
- Tout écart avec le PRD → consigner un ADR dans `doc/wiki/06-decision-log.md`.

---

## Documentation

| Document | Contenu |
| :--- | :--- |
| [Exigences produit (SSOT)](doc/atlas.md) | Spécifications, DDL, critères d'acceptation |
| [Registre de build](doc/BUILD_STATE.md) | Avancement par phases, contrats, risques |
| [Audit six dimensions](doc/AUDIT_REPORT.md) | Sécurité / performance / esthétique / permissions / outillage / résilience |
| [Wiki du projet](doc/wiki/README.md) | Modèle de domaine, sécurité, design, carte des fonctions, pont natif, ADR |
| [Manifeste d'outillage](doc/TOOLING_MANIFEST.md) | Environnement, MCP, skills, contrôles qualité |

Pages du wiki : [01 Modèle de domaine](doc/wiki/01-domain-model.md) · [02 Modèle de sécurité](doc/wiki/02-security-model.md) · [03 Système de design](doc/wiki/03-design-system.md) · [04 Carte des fonctions](doc/wiki/04-feature-map.md) · [05 Pont natif](doc/wiki/05-native-bridge.md) · [06 Journal des décisions](doc/wiki/06-decision-log.md)

> La documentation détaillée est actuellement rédigée en chinois.

---

## Engagement de confidentialité

| Question | Réponse |
| :--- | :--- |
| Faut-il un compte ? | Non. Aucun backend, aucun système d'utilisateurs. |
| Mes données sont-elles envoyées ? | Non. Base, icônes et sauvegardes restent sur l'appareil. |
| Des identifiants sont-ils collectés ? | Non. Aucun code ne lit IMEI / OAID / identifiants publicitaires. |
| Quand le réseau est-il utilisé ? | Deux cas seulement : ① migration Air-Bridge sur le LAN que vous lancez ; ② récupération d'annonces en lecture seule si `ATLAS_CDN_MANIFEST` est compilé. |
| Synchronisation cloud ? | Aucune par conception. Changez d'appareil via une sauvegarde `.atlas` ou Air-Bridge. |

---

## Limites connues

- **Android uniquement** : iOS / bureau non implémentés (la couche `core` est agnostique, mais les ponts natifs seraient à réécrire).
- **120 fps non mesurés sur matériel réel** : l'appareil d'audit est un émulateur 60 Hz, le plafond est donc consigné comme « validé sous condition » et nécessite un appareil 120 Hz avec `--profile` + `FrameTiming`.
- **Biométrie** : l'appareil de test n'a pas de biométrie Class 3 ; ces parcours ont été validés via le mot de passe maître.
- **Widgets** : les fournisseurs sont confirmés par `dumpsys`, mais le placement par glisser-déposer dans un lanceur n'a pas été vérifié.
- **Chiffrement par champ** : les champs de mot de passe reposent sur le chiffrement global SQLCipher, sans seconde couche (compromis consigné en S-5).
- **Import CSV** : couvre uniquement les formats d'export Chrome / Edge.
- **Signature de release** : le build release de ce dépôt utilise encore le certificat de débogage.

---

## Outillage

Ce projet applique **zéro pollution globale** : chaque serveur MCP, skill et règle d'éditeur vit dans le dépôt.

```
.mcp.json            # configuration MCP partagée
.cursor/mcp.json     # spécifique à Cursor
.cursor/rules/*.mdc  # 5 règles de projet
.claude/skills/*     # 5 skills de projet
doc/TOOLING_MANIFEST.md
```

| Skill | Périmètre |
| :--- | :--- |
| `atlas-security-crypto` | hiérarchie des clés, double coffre, conteneur `.atlas`, zéro réseau |
| `atlas-liquid-glass-ui` | palette, 1,586:1, liseré de Fresnel, pas de flou dans les listes |
| `atlas-constellation-graph` | topologie à double anneau, BFS à deux sauts, orphelins |
| `atlas-android-native` | contrats de canaux, `FLAG_SECURE`, saisie automatique, tuile, widgets |
| `atlas-atomic-build` | direction des dépendances, contrôle `--fatal-infos`, zéro stub |

---

## Licence

Publié sous [MIT License](LICENSE).

```
Copyright (c) 2026 小馋猫 (GreedyCat-cat)
```

---

<sub>Atlas doit son nom au Titan qui portait le ciel : rassembler des identités dispersées en une carte enfin lisible.</sub>
