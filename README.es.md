# Atlas · Constelación de identidad digital y bóveda de vidrio líquido

<p align="center">
  <a href="README.md">简体中文</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md">한국어</a> ·
  <b>Español</b> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a> ·
  <a href="README.ru.md">Русский</a> ·
  <a href="README.ar.md">العربية</a>
</p>

> Un gestor de cuentas para Android totalmente local y sin nube: administra las cuentas alternativas de cada app como una **cartera de tarjetas bancarias** y observa todos los vínculos detrás de tus teléfonos, correos e inicios de sesión sociales como una **constelación de identidades**.

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029)-3DDC84?logo=android&logoColor=white)](#requisitos)
[![SQLCipher](https://img.shields.io/badge/SQLCipher-AES--256-0EA5E9)](#diseño-de-seguridad)
[![Tests](https://img.shields.io/badge/tests-63%20passing-10B981)](#puertas-de-calidad)
[![Offline](https://img.shields.io/badge/network-offline%20by%20default-8B5CF6)](#compromiso-de-privacidad)
[![License](https://img.shields.io/badge/license-MIT-0F172A)](LICENSE)

---

## Índice

- [Por qué Atlas](#por-qué-atlas)
- [Capturas de pantalla](#capturas-de-pantalla)
- [Funciones](#funciones)
- [Diseño de seguridad](#diseño-de-seguridad)
- [Stack tecnológico](#stack-tecnológico)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Requisitos](#requisitos)
- [Inicio rápido](#inicio-rápido)
- [Puertas de calidad](#puertas-de-calidad)
- [Documentación](#documentación)
- [Compromiso de privacidad](#compromiso-de-privacidad)
- [Limitaciones conocidas](#limitaciones-conocidas)
- [Herramientas](#herramientas)
- [Licencia](#licencia)

---

## Por qué Atlas

El caos de las cuentas tiene dos raíces:

1. **Explosión de apps** — decenas de aplicaciones, contraseñas imposibles de recordar y, al final, una única contraseña débil reutilizada en todas partes.
2. **Vínculos enredados** — al cambiar de número ya no sabes qué cuentas se registraron con él, cuáles siguen dependiendo de WeChat y cuáles quedaron huérfanas.

Atlas divide el problema en dos vistas:

| Vista | Qué resuelve |
| :--- | :--- |
| **Cartera** (metáfora de tarjeta bancaria) | Varias cuentas de una app (trabajo / alternativa / familiar) se pliegan en una sola tarjeta; desliza para cambiar y mantén pulsado para abrirlas en abanico |
| **Constelación** (metáfora de linaje) | Partiendo de una identidad (teléfono, correo, WeChat) rastrea todas las cuentas vinculadas y genera una "lista de migración / baja" con un toque |

Todos los datos permanecen en el dispositivo, la base de datos está cifrada con SQLCipher y, por defecto, no se realiza ninguna petición de red.

---

## Capturas de pantalla

<table>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase3-wallet.png" width="200"><br><sub>Cartera de tarjetas</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase3-card-back.png" width="200"><br><sub>Volteo 3D · cara privada</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-constellation.png" width="200"><br><sub>Constelación de cuentas</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-tools.png" width="200"><br><sub>2FA y generador</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase5-elevation.png" width="200"><br><sub>Clima de seguridad</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-security-center.png" width="200"><br><sub>Centro de seguridad</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-airbridge.png" width="200"><br><sub>Transferencia Air-Bridge</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase2-unlock-glass.png" width="200"><br><sub>Desbloqueo de vidrio líquido</sub></td>
  </tr>
</table>

---

## Funciones

| ID | Módulo | Capacidad |
| :--- | :--- | :--- |
| **F1** | Desbloqueo y recuperación | Contraseña maestra / biometría, enrutado de doble bóveda con trabajo constante, tarjeta de recuperación A4 (PDF) |
| **F2** | Cartera y logos | Modos apilado / enfocado, volteo 3D en eje Y, abanico de cuentas, logos en tres niveles (app instalada → icono incluido → insignia de vidrio con inicial) |
| **F3** | Constelación y lista | Topología de doble anillo, resaltado foco/fondo, radio de impacto de dos saltos, lista de migración, detección de huérfanas |
| **F4** | Herramientas | Generador con medidor de entropía, TOTP sin conexión (`otpauth://`), análisis de fuerza y reutilización |
| **F5** | Elevación | Puntuación local de seguridad (tarjeta de clima), cola de corrección, copia / restauración `.atlas`, importación CSV, instantáneas rotativas, migración Air-Bridge |
| **F6** | Integración con el sistema | Servicio de autocompletado, mosaico de ajustes rápidos con capa translúcida, widgets 2×2 / 4×2 |

### F1 · Desbloqueo y recuperación

- El primer arranque define una contraseña maestra, con biometría opcional y una **contraseña señuelo** opcional.
- La pantalla de desbloqueo muestra una "A" geométrica que respira; si falla la biometría, vuelve sin brusquedad al teclado.
- **Bóveda señuelo**: otra contraseña abre una base de datos completamente independiente. La interfaz, los nombres de archivo y los diálogos biométricos son idénticos, así que nunca se revela qué bóveda está activa.
- Tarjeta de emergencia: exporta un PDF A4 con instrucciones de recuperación y un espacio para la pista de la contraseña maestra, pensado para imprimir y guardar físicamente.

### F2 · Cartera y logos en tres niveles

- Las tarjetas respetan la proporción ISO/IEC 7810 ID-1 **1.586:1** con radio de 24 dp.
- El modo apilado deja ver el **28%** superior de cada tarjeta; al tocar se entra en un carrusel enfocado con deslizamiento horizontal.
- Tocar una tarjeta ejecuta un **volteo 3D de 180° en el eje Y**: el frente muestra la cuenta enmascarada y la insignia del método de acceso; el reverso, las credenciales completas, una cuenta atrás de 30 s para copiar y el código 2FA integrado.
- Prioridad de logos: icono de `PackageManager` de la app instalada → icono vectorial incluido → insignia de vidrio generada con la inicial y el color de marca.

### F3 · Constelación y lista de migración

- El anillo interior contiene identidades (teléfono / correo / WeChat / Apple ID); el exterior, los planetas de cada app, unidos por curvas Bézier que representan los vínculos.
- Al tocar una identidad se iluminan sus nodos y aristas, y el resto se atenúa al 20% de opacidad.
- **Simular migración / baja** abre una lista de cuentas afectadas; cada elemento marcado cambia su arista de ámbar a menta hasta llegar a cero.
- Marca automáticamente las **huérfanas**: cuentas sin identidad vinculada, sin 2FA y sin pregunta de recuperación.

### F4 · Generador y 2FA sin conexión

- Longitud 8–32, conjuntos de caracteres seleccionables, exclusión opcional de caracteres ambiguos (`0/O`, `1/l/I`) y barra de entropía en vivo.
- TOTP conforme a RFC 6238, acepta `otpauth://totp/...` o Base32 manual, se muestra en grupos `3+3` con tipografía monoespaciada y un anillo de cuenta atrás que se vuelve ámbar en los últimos 5 segundos.

### F5 · Elevación y recuperación ante desastres

- La **tarjeta de clima de seguridad** cuantifica contraseñas reutilizadas, débiles, con más de 180 días sin cambiar, puntos únicos de fallo de alto riesgo y huérfanas; produce una puntuación de 0 a 100 con una etiqueta meteorológica (despejado / nublado / cubierto…) y una cola de corrección.
- **Copia `.atlas`**: contenedor cifrado y autenticado con frase de respaldo independiente, Argon2id y AES-256-GCM.
- **Instantáneas locales**: tras cada bloqueo se copian la base de datos cerrada y su sobre de claves, conservando las 5 más recientes.
- **Importación CSV**: analiza exportaciones de Chrome / Edge y vincula dominios con apps instaladas.
- **Air-Bridge**: transferencia presencial por LAN con X25519 y código de emparejamiento manual; sin descubrimiento ni difusión.

### F6 · Integración con el sistema

- **Autocompletado**: se registra como servicio del sistema y ofrece candidatos por nombre de paquete mientras la bóveda está abierta.
- **Mosaico rápido**: una capa translúcida desde los ajustes rápidos que solo copia tras la aprobación biométrica.
- **Widgets**: 2×2 de una tarjeta y 4×2 de dos columnas. La superficie del lanzador **no contiene datos**: bloqueados muestran marcadores y nunca escriben secretos en `RemoteViews`.

---

## Diseño de seguridad

### Jerarquía de claves

```
contraseña maestra / señuelo
      │  Argon2id  (m = 64 MiB, t = 3, p = 2, len = 32)
      ▼
    KEK (32 B)
      │  desenvuelto con AES-256-GCM
      ▼
    DEK (32 B)  ──►  PRAGMA key = "x'<hex>'"
      │
      ├─► SQLCipher AES-256 para toda la base de datos
      ├─► Android Keystore (vinculación biométrica opcional)
      └─► se sobrescribe con ceros al bloquear y desaparece con el proceso
```

- La sal, el nonce GCM y la DEK envuelta viven **fuera** de la base de datos en `atlas_vault.key` / `atlas_vault_2.key`; la contraseña maestra **nunca se escribe en disco**.
- Todo fallo de descifrado devuelve el mismo error y ambas rutas cuestan lo mismo (trabajo constante), de modo que el tiempo de respuesta no distingue la bóveda real de la señuelo.

### Formato del contenedor `.atlas`

| Desplazamiento | Longitud | Contenido |
| :--- | :--- | :--- |
| 0 | 4 | mágico `ATLS` |
| 4 | 1 | versión `0x01` |
| 5 | 16 | sal aleatoria |
| 21 | 12 | nonce aleatorio |
| 33 | N | cifrado AES-256-GCM + etiqueta de 16 B |

El AAD vincula `magic ‖ version` para impedir manipulaciones y degradaciones de cabecera; la carga útil contiene la base de datos completa y el sobre de claves bajo la misma frase.

### Protecciones en ejecución

| Medida | Implementación |
| :--- | :--- |
| Bloqueo de capturas y grabación | `FLAG_SECURE` global; miniatura de recientes desactivada en API 33+ |
| Cortina de privacidad | Desenfoque gaussiano (sigma 28) al salir a segundo plano, retirado solo tras reautenticar |
| Bloqueo automático | 60 s en segundo plano (configurable) → purga del portapapeles → limpieza de caché de autocompletado → cierre de la base → borrado de claves → retorno a la raíz |
| Portapapeles | Copias marcadas como `IS_SENSITIVE`, borradas a los 30 s solo si el contenido no cambió |
| Aislamiento de copias | `allowBackup=false`; `dataExtractionRules` excluye el directorio de la bóveda |
| Límite de lectura | Lectura en streaming por SAF limitada a 64 MiB |

### Alcance del modelo de amenaza

Defiende contra: registro de un dispositivo perdido, extracción de los archivos de base de datos, lectura del portapapeles por otras apps, filtraciones por copia en la nube, filtraciones de archivos de respaldo y coacción para revelar la contraseña (bóveda señuelo).

**No defiende contra**: atacantes con root y monitorización a nivel de kernel, canales laterales de hardware ni extracción física del chip.

> ⚠️ **La contraseña maestra no se puede recuperar.** No se almacena en ningún sitio; si la olvidas, solo servirán una copia `.atlas` exportada o la tarjeta de recuperación impresa. Exporta una copia inmediatamente después del primer uso.

---

## Stack tecnológico

| Capa | Elección | Notas |
| :--- | :--- | :--- |
| UI | Flutter 3.50.1 / Dart 3.14.0 | `package:material_ui` (`flutter/material.dart` está obsoleto) |
| Render | Impeller + GLSL `FragmentShader` | Ondas y brillo por giroscopio en estados enfocados |
| Estado | Riverpod 3.5 | `NotifierProvider` escrito a mano, sin codegen (ADR-013) |
| Almacenamiento | Drift 2.35 + hooks de `sqlite3` 3.9 | `source: sqlcipher`, SQLCipher precompilado en el build |
| Criptografía | `cryptography` 2.9 | Argon2id / AES-256-GCM / X25519 |
| Biometría | `local_auth` 3.0 + Android Keystore | `BIOMETRIC_STRONG`, se invalida al cambiar el registro |
| Nativo | Kotlin | Autocompletado, mosaico, widget, PackageManager, SAF |
| PDF | `pdf` 3.13 (Dart puro) | Tarjeta de emergencia sin dependencias nativas |

---

## Estructura del proyecto

```
atlas/
├── lib/
│   ├── app/                  # rutas, inyección, VaultController, VaultGate
│   ├── core/
│   │   ├── security/         # KEK/DEK, SecureBuffer, doble bóveda, TOTP, generador
│   │   ├── database/         # tablas Drift + secuencia de apertura SQLCipher
│   │   ├── backup/           # contenedor .atlas, instantáneas, CSV, Air-Bridge, PDF
│   │   ├── sync/             # manifiesto CDN opcional de solo lectura
│   │   ├── platform/         # puentes de seguridad / ciclo de vida / archivos / apps
│   │   └── theme/            # paleta, tipografía, movimiento, tinte ambiental
│   ├── shared/
│   │   ├── glass/            # LiquidGlassCard, lienzo, ruido, cortina de privacidad
│   │   └── brand/            # logo, colores de marca, color dominante
│   └── features/
│       ├── unlock/           # asistente inicial, pantalla de desbloqueo
│       ├── wallet/           # cartera, foco, editor, selector de apps
│       ├── constellation/    # constelación, lista, editor de identidades
│       ├── authenticator/    # 2FA, generador, herramientas
│       └── elevation/        # clima de seguridad, centro, Air-Bridge
├── shaders/liquid_glass.frag # shader de fragmentos de vidrio líquido
├── android/app/src/main/kotlin/com/atlas/vault/
│   ├── security/             # SecurityBridge, BiometricKeyStore
│   ├── autofill/             # AutofillService, puente de caché
│   ├── tile/                 # mosaico rápido, capa translúcida
│   ├── widget/               # widgets 2×2 / 4×2
│   ├── packages/             # apps instaladas e iconos
│   ├── files/                # lectura/escritura SAF
│   └── platform/             # ciclo de vida, reinicio de proceso
├── test/                     # 63 pruebas unitarias / de widget
└── doc/                      # PRD, registro de build, auditoría, wiki
```

La dirección de dependencias es estrictamente unidireccional: `core ← shared ← features ← app`; las `features` nunca se importan entre sí.

---

## Requisitos

| Elemento | Requisito |
| :--- | :--- |
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Android SDK | `minSdk 29` (Android 10), `applicationId = com.atlas.vault` |
| JDK | 17 |
| Dispositivo | Android 12+ recomendado; la biometría requiere Class 3 (`BIOMETRIC_STRONG`) |

> La primera compilación necesita red: el hook de `sqlite3` descarga SQLCipher precompilado desde GitHub Releases.
> El repositorio ya apunta al espejo de solo lectura `gh-proxy.com`; las descargas se verifican con el manifiesto sha256 del paquete.

---

## Inicio rápido

```bash
# 1. Obtener dependencias
flutter pub get

# 2. Generar código Drift (obligatorio la primera vez y tras cambiar el esquema)
dart run build_runner build --delete-conflicting-outputs

# 3. Conectar un dispositivo y ejecutar
flutter devices
flutter run -d <device_id>
```

### Compilar APK

```bash
flutter build apk --debug      # compilación de depuración
flutter build apk --profile    # perfilado (necesario para medir fotogramas)
flutter build apk --release    # compilación de release
```

> `android/app/build.gradle.kts` usa actualmente la **firma de depuración** para poder instalar en local. Antes de distribuir, configura tus propios `signingConfigs` y `keystore.properties`, y activa `isMinifyEnabled = true`.

### Opcional: inyectar un manifiesto CDN en el build

```bash
flutter build apk --release \
  --dart-define=ATLAS_CDN_MANIFEST=https://example.com/atlas/manifest.json
```

Sin él, los módulos de anuncios y sincronización de iconos no se renderizan y la app no realiza peticiones externas.

---

## Puertas de calidad

Todo debe estar en verde antes de confirmar cambios:

```bash
dart format lib test
flutter analyze --fatal-infos
flutter test
```

Línea base actual:

| Comando | Resultado |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **No issues found** |
| `flutter test` | **63 / 63 correctas** |
| `flutter build apk --debug` | correcto (x86_64 + arm64 con símbolos) |
| `flutter build apk --profile` | correcto (~97 MB) |

Convenciones:

- **Cero stubs** — no se admite `TODO` / `FIXME` / `UnimplementedError` en `main`.
- Nuevas tablas / columnas / enumeraciones → actualizar primero `doc/wiki/01-domain-model.md` y después las definiciones Drift.
- Nuevos métodos nativos → actualizar primero `doc/wiki/05-native-bridge.md`, incluido el comportamiento de reserva en Dart.
- Cualquier desviación del PRD → registrar un ADR en `doc/wiki/06-decision-log.md`.

---

## Documentación

| Documento | Contenido |
| :--- | :--- |
| [Requisitos de producto (SSOT)](doc/atlas.md) | Especificaciones, DDL, criterios de aceptación |
| [Registro de build](doc/BUILD_STATE.md) | Progreso por fases, contratos, riesgos |
| [Auditoría de seis dimensiones](doc/AUDIT_REPORT.md) | Seguridad / rendimiento / estética / permisos / herramientas / resiliencia |
| [Wiki del proyecto](doc/wiki/README.md) | Modelo de dominio, seguridad, diseño, mapa de funciones, puente nativo, ADR |
| [Manifiesto de herramientas](doc/TOOLING_MANIFEST.md) | Entorno, MCP, skills, puertas de calidad |

Páginas de la wiki: [01 Modelo de dominio](doc/wiki/01-domain-model.md) · [02 Modelo de seguridad](doc/wiki/02-security-model.md) · [03 Sistema de diseño](doc/wiki/03-design-system.md) · [04 Mapa de funciones](doc/wiki/04-feature-map.md) · [05 Puente nativo](doc/wiki/05-native-bridge.md) · [06 Registro de decisiones](doc/wiki/06-decision-log.md)

> La documentación detallada está actualmente en chino.

---

## Compromiso de privacidad

| Pregunta | Respuesta |
| :--- | :--- |
| ¿Necesito una cuenta? | No. No hay backend ni sistema de usuarios. |
| ¿Se suben mis datos? | No. Base de datos, iconos y copias permanecen en el dispositivo. |
| ¿Se recogen identificadores? | No. No existe código que lea IMEI / OAID / identificadores publicitarios. |
| ¿Cuándo usa la red? | Solo dos casos: ① migración Air-Bridge por LAN que inicias manualmente; ② descarga de anuncios de solo lectura si `ATLAS_CDN_MANIFEST` se compila. |
| ¿Sincronización en la nube? | Ninguna por diseño. Cambia de dispositivo con copias `.atlas` o Air-Bridge. |

---

## Limitaciones conocidas

- **Solo Android**: iOS / escritorio no están implementados (la capa `core` es agnóstica, pero los puentes nativos habría que reescribirlos).
- **120 fps sin medir en hardware real**: el dispositivo de auditoría es un emulador de 60 Hz, así que el límite se registra como "aprobado condicionalmente" y requiere un equipo de 120 Hz con `--profile` + `FrameTiming`.
- **Biometría**: el equipo de pruebas no tiene biometría Class 3; esos flujos se validaron por la ruta de contraseña maestra.
- **Widgets**: los proveedores están confirmados por `dumpsys`, pero no se verificó la colocación arrastrando en un lanzador.
- **Cifrado por campo**: los campos de contraseña dependen del cifrado completo con SQLCipher, sin segunda capa (compromiso registrado como S-5).
- **Importación CSV**: solo cubre formatos de exportación de Chrome / Edge.
- **Firma de release**: la compilación release de este repositorio sigue usando el certificado de depuración.

---

## Herramientas

Este proyecto aplica **contaminación global cero**: cada servidor MCP, skill y regla de editor vive dentro del repositorio.

```
.mcp.json            # configuración MCP compartida
.cursor/mcp.json     # específica de Cursor
.cursor/rules/*.mdc  # 5 reglas de proyecto
.claude/skills/*     # 5 skills de proyecto
doc/TOOLING_MANIFEST.md
```

| Skill | Ámbito |
| :--- | :--- |
| `atlas-security-crypto` | jerarquía de claves, doble bóveda, contenedor `.atlas`, red cero |
| `atlas-liquid-glass-ui` | paleta, 1.586:1, borde Fresnel, sin desenfoque en listas |
| `atlas-constellation-graph` | topología de doble anillo, BFS de dos saltos, huérfanas |
| `atlas-android-native` | contratos de canales, `FLAG_SECURE`, autocompletado, mosaico, widgets |
| `atlas-atomic-build` | dirección de dependencias, puerta `--fatal-infos`, cero stubs |

---

## Licencia

Publicado bajo la [MIT License](LICENSE).

```
Copyright (c) 2026 小馋猫 (GreedyCat-cat)
```

---

<sub>Atlas toma su nombre del titán que sostenía el cielo: reunir identidades dispersas en un mapa que por fin se puede ver.</sub>
