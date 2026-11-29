# Atlas · 디지털 아이덴티티 성도와 리퀴드 글래스 금고

<p align="center">
  <a href="README.md">简体中文</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <b>한국어</b> ·
  <a href="README.es.md">Español</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a> ·
  <a href="README.ru.md">Русский</a> ·
  <a href="README.ar.md">العربية</a>
</p>

> 완전한 로컬 오프라인, 클라우드 의존성이 없는 Android 계정 관리 앱입니다. **은행 카드 지갑**처럼 앱마다 여러 부계정을 관리하고, **혈연 성도**로 전화번호·이메일·소셜 로그인 뒤에 얽힌 모든 연결을 한눈에 봅니다.

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029)-3DDC84?logo=android&logoColor=white)](#요구-사항)
[![SQLCipher](https://img.shields.io/badge/SQLCipher-AES--256-0EA5E9)](#보안-설계)
[![Tests](https://img.shields.io/badge/tests-63%20passing-10B981)](#품질-게이트)
[![Offline](https://img.shields.io/badge/network-offline%20by%20default-8B5CF6)](#개인정보-보호)
[![License](https://img.shields.io/badge/license-MIT-0F172A)](LICENSE)

---

## 목차

- [Atlas를 만든 이유](#atlas를-만든-이유)
- [스크린샷](#스크린샷)
- [기능](#기능)
- [보안 설계](#보안-설계)
- [기술 스택](#기술-스택)
- [프로젝트 구조](#프로젝트-구조)
- [요구 사항](#요구-사항)
- [빠른 시작](#빠른-시작)
- [품질 게이트](#품질-게이트)
- [문서](#문서)
- [개인정보 보호](#개인정보-보호)
- [알려진 제한](#알려진-제한)
- [개발 도구](#개발-도구)
- [라이선스](#라이선스)

---

## Atlas를 만든 이유

계정 관리의 혼란에는 두 가지 근본 원인이 있습니다.

1. **앱의 폭발** —— 수십 개의 앱, 도저히 외울 수 없는 비밀번호, 결국 하나의 약한 비밀번호를 재사용하게 됩니다.
2. **얽힌 연결** —— 전화번호를 바꾸면 어떤 계정이 그 번호로 가입했는지, 어떤 계정이 아직 위챗 인증에 의존하는지, 어떤 계정이 이미 고아가 되었는지 알 수 없습니다.

Atlas는 이 문제를 두 가지 관점으로 나눕니다.

| 관점 | 해결하는 것 |
| :--- | :--- |
| **지갑** (은행 카드 비유) | 한 앱의 여러 계정(업무용·부계정·가족용)을 카드 한 장으로 접고, 좌우로 넘겨 전환하며, 길게 눌러 부채꼴로 펼쳐 비교 |
| **성도** (혈연 비유) | 전화번호·이메일·위챗에서 관련 계정을 역추적하고 "번호 변경/탈퇴 체크리스트"를 한 번에 생성 |

모든 데이터는 기기에만 존재하며 데이터베이스 전체가 SQLCipher로 암호화되고, 기본적으로 어떤 네트워크 요청도 보내지 않습니다.

---

## 스크린샷

<table>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase3-wallet.png" width="200"><br><sub>카드 지갑</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase3-card-back.png" width="200"><br><sub>3D 뒤집기 · 프라이빗 면</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-constellation.png" width="200"><br><sub>계정 성도</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-tools.png" width="200"><br><sub>2FA와 비밀번호 생성기</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase5-elevation.png" width="200"><br><sub>보안 날씨</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-security-center.png" width="200"><br><sub>보안 센터</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-airbridge.png" width="200"><br><sub>Air-Bridge 전송</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase2-unlock-glass.png" width="200"><br><sub>리퀴드 글래스 잠금 해제</sub></td>
  </tr>
</table>

---

## 기능

| ID | 모듈 | 제공 기능 |
| :--- | :--- | :--- |
| **F1** | 잠금 해제·복구 | 마스터 비밀번호/생체 인증, 일정 연산량의 이중 금고 라우팅, A4 비상 복구 카드(PDF) |
| **F2** | 지갑·로고 엔진 | 스택/포커스 모드, Y축 3D 뒤집기, 다중 계정 부채꼴 펼치기, 3단계 로고(설치된 앱 → 내장 아이콘 → 이니셜 글래스 배지) |
| **F3** | 성도·체크리스트 | 이중 링 구조, 포커스/배경 분리 강조, 2홉 영향 범위, 번호 변경 체크리스트, 고아 계정 감지 |
| **F4** | 도구 | 엔트로피 표시 비밀번호 생성기, 오프라인 TOTP(`otpauth://`), 강도·재사용 분석 |
| **F5** | 디지털 고도 | 로컬 보안 점수(날씨 카드), 개선 큐, `.atlas` 백업/복원, CSV 가져오기, 롤링 스냅샷, Air-Bridge 이전 |
| **F6** | 시스템 통합 | 자동 채우기 서비스, 빠른 설정 타일 + 반투명 오버레이, 2×2 / 4×2 홈 위젯 |

### F1 · 잠금 해제와 복구

- 첫 실행 시 마스터 비밀번호를 설정하며, 생체 인증과 **위장 비밀번호**는 선택 사항입니다.
- 잠금 화면에는 기하학적 "A"가 숨 쉬듯 표시되고, 생체 인증 실패 시 키보드로 자연스럽게 전환됩니다.
- **위장 금고**: 다른 비밀번호로 완전히 분리된 데이터베이스를 엽니다. UI, 파일 이름, 생체 인증 대화상자가 동일하여 어느 금고에 있는지 드러나지 않습니다.
- 비상 복구 카드: 복구 절차와 마스터 비밀번호 힌트란이 포함된 A4 PDF를 내보내 인쇄해 물리적으로 보관할 수 있습니다.

### F2 · 지갑과 3단계 로고 엔진

- 카드는 ISO/IEC 7810 ID-1 비율 **1.586:1**, 모서리 반경 24dp를 따릅니다.
- 스택 모드에서는 각 카드 상단 **28%**가 보이고, 탭하면 포커스 캐러셀로 들어가 좌우로 넘길 수 있습니다.
- 카드를 탭하면 **180° Y축 뒤집기**가 실행됩니다. 앞면은 마스킹된 계정과 인증 방식 배지, 뒷면은 전체 자격 증명, 30초 복사 카운트다운, 내장 2FA 코드를 보여 줍니다.
- 로고 우선순위: 설치된 앱의 `PackageManager` 아이콘 → 내장 벡터 아이콘 → 이름 첫 글자와 브랜드 색으로 만든 글래스 배지.

### F3 · 성도와 번호 변경 체크리스트

- 안쪽 링은 아이덴티티 항성(전화번호/이메일/위챗/Apple ID), 바깥 링은 앱 행성이며 베지어 곡선이 연결을 나타냅니다.
- 아이덴티티를 탭하면 관련 노드와 선이 강조되고 나머지는 20% 투명도로 물러납니다.
- **번호 변경/탈퇴 시뮬레이션**을 실행하면 영향받는 계정 목록이 열리고, 항목을 확인할 때마다 연결선이 앰버에서 민트로 바뀌며 0이 될 때까지 진행됩니다.
- 아이덴티티 연결도, 2FA, 복구 수단이 모두 없는 **고아 계정**을 자동으로 표시합니다.

### F4 · 비밀번호 생성기와 오프라인 2FA

- 길이 8~32, 문자 집합 선택, 혼동 문자(`0/O`, `1/l/I`) 제외, 실시간 엔트로피 바.
- TOTP는 RFC 6238을 따르며 `otpauth://totp/...` 또는 수동 Base32 입력을 지원합니다. `3+3` 등폭 그룹과 링 카운트다운으로 표시되고 마지막 5초에는 앰버로 변합니다.

### F5 · 디지털 고도와 재난 복구

- **보안 날씨 카드**는 비밀번호 재사용, 약한 비밀번호, 180일 초과 미변경, 고위험 단일 장애점, 고아 계정을 수치화해 0~100 점수와 날씨 문구(맑음/구름/흐림 …)를 제시하고 개선 큐를 만듭니다.
- **`.atlas` 백업**: 별도 백업 암호, Argon2id, AES-256-GCM을 사용하는 인증 암호화 컨테이너입니다.
- **로컬 스냅샷**: 잠글 때마다 닫힌 데이터베이스와 키 봉투를 복사해 최신 5개를 유지합니다.
- **CSV 가져오기**: Chrome/Edge 내보내기를 분석해 도메인을 설치된 앱과 연결합니다.
- **Air-Bridge**: X25519 기반 LAN 대면 전송. 수동 페어링 코드를 사용하며 탐색이나 브로드캐스트를 하지 않습니다.

### F6 · 시스템 통합

- **자동 채우기**: 시스템 자동 채우기 서비스로 등록되어 잠금 해제 상태에서 패키지명별 후보를 제공합니다.
- **빠른 타일**: 빠른 설정에서 반투명 오버레이를 열고 생체 인증 승인 후에만 복사합니다.
- **홈 위젯**: 2×2 단일 카드와 4×2 2열 레이아웃. 런처 표면은 **페이로드가 없어** 잠금 상태에서는 자리표시자만 보여 주고 비밀 정보를 `RemoteViews`에 기록하지 않습니다.

---

## 보안 설계

### 키 계층

```
마스터 / 위장 비밀번호
      │  Argon2id  (m = 64 MiB, t = 3, p = 2, len = 32)
      ▼
    KEK (32 B)
      │  AES-256-GCM 언랩
      ▼
    DEK (32 B)  ──►  PRAGMA key = "x'<hex>'"
      │
      ├─► SQLCipher 전체 데이터베이스 AES-256
      ├─► Android Keystore (선택적 생체 인증 바인딩)
      └─► 잠금 시 0으로 덮어쓰기, 프로세스 종료 시 소멸
```

- 솔트, GCM nonce, 래핑된 DEK는 데이터베이스 **외부**의 `atlas_vault.key` / `atlas_vault_2.key`에 저장되며 마스터 비밀번호는 **디스크에 기록되지 않습니다**.
- 복호화 실패는 항상 동일한 오류를 반환하고 두 금고 경로의 연산량이 같아(일정 작업량) 응답 시간으로 진짜와 위장을 구분할 수 없습니다.

### `.atlas` 컨테이너 형식

| 오프셋 | 길이 | 내용 |
| :--- | :--- | :--- |
| 0 | 4 | 매직 `ATLS` |
| 4 | 1 | 버전 `0x01` |
| 5 | 16 | 랜덤 솔트 |
| 21 | 12 | 랜덤 nonce |
| 33 | N | AES-256-GCM 암호문 + 16 B 인증 태그 |

AAD는 `magic ‖ version`을 바인딩해 헤더 변조와 다운그레이드를 막습니다. 페이로드에는 전체 데이터베이스와 키 봉투가 같은 암호로 보호되어 들어갑니다.

### 런타임 보호

| 조치 | 구현 |
| :--- | :--- |
| 화면 캡처·녹화 차단 | 전역 `FLAG_SECURE`, API 33+에서는 최근 작업 썸네일 비활성화 |
| 백그라운드 프라이버시 막 | 앱이 전면을 벗어나는 즉시 가우시안 블러(sigma 28), 재인증 전에는 해제하지 않음 |
| 자동 잠금 | 백그라운드 60초(설정 가능) → 클립보드 삭제 → 자동 채우기 캐시 삭제 → DB 종료 → 키 0화 → 루트 라우트로 복귀 |
| 클립보드 | 복사 시 `IS_SENSITIVE` 표시, 내용이 바뀌지 않은 경우에만 30초 후 삭제 |
| 백업 격리 | `allowBackup=false`, `dataExtractionRules`에서 금고 디렉터리 제외 |
| 파일 읽기 상한 | SAF 스트리밍 읽기는 64 MiB에서 강제 차단 |

### 위협 모델 경계

방어 대상: 분실한 기기를 들여다보는 상황, 데이터베이스 파일 유출, 다른 앱의 클립보드 탈취, 클라우드 백업 유출, 백업 파일 유출, 비밀번호를 요구하는 강압(위장 금고).

**방어하지 않음**: 루팅되어 커널 수준 모니터링을 하는 공격자, 하드웨어 부채널, 칩을 물리적으로 분리하는 공격.

> ⚠️ **마스터 비밀번호는 복구할 수 없습니다.** 어디에도 저장되지 않으므로 분실 시에는 내보낸 `.atlas` 백업이나 인쇄한 복구 카드만이 수단입니다. 첫 사용 직후 반드시 백업을 내보내세요.

---

## 기술 스택

| 계층 | 선택 | 비고 |
| :--- | :--- | :--- |
| UI | Flutter 3.50.1 / Dart 3.14.0 | `package:material_ui` (`flutter/material.dart`는 폐기됨) |
| 렌더링 | Impeller + GLSL `FragmentShader` | 포커스 상태의 물결과 자이로 광택 |
| 상태 | Riverpod 3.5 | 직접 작성한 `NotifierProvider`, 코드 생성 없음(ADR-013) |
| 저장소 | Drift 2.35 + `sqlite3` 3.9 build hooks | `source: sqlcipher`, 빌드 시 프리빌드 SQLCipher 내려받음 |
| 암호 | `cryptography` 2.9 | Argon2id / AES-256-GCM / X25519 |
| 생체 인증 | `local_auth` 3.0 + Android Keystore | `BIOMETRIC_STRONG`, 등록 변경 시 자동 무효화 |
| 네이티브 | Kotlin | 자동 채우기, 빠른 타일, 위젯, PackageManager, SAF |
| PDF | `pdf` 3.13 (순수 Dart) | 비상 복구 카드, 네이티브 의존성 없음 |

---

## 프로젝트 구조

```
atlas/
├── lib/
│   ├── app/                  # 라우팅, DI 구성, VaultController, VaultGate
│   ├── core/
│   │   ├── security/         # KEK/DEK, SecureBuffer, 이중 금고, TOTP, 생성기
│   │   ├── database/         # Drift 테이블 + SQLCipher 오픈 순서
│   │   ├── backup/           # .atlas 컨테이너, 스냅샷, CSV, Air-Bridge, PDF
│   │   ├── sync/             # 선택적 읽기 전용 CDN 매니페스트
│   │   ├── platform/         # 보안 / 생명주기 / 파일 / 앱 목록 브리지
│   │   └── theme/            # 팔레트, 타이포그래피, 모션, 앰비언트 틴트
│   ├── shared/
│   │   ├── glass/            # LiquidGlassCard, 캔버스, 노이즈, 프라이버시 막
│   │   └── brand/            # 로고, 브랜드 색, 대표 색 추출
│   └── features/
│       ├── unlock/           # 설정 마법사, 잠금 해제 화면
│       ├── wallet/           # 지갑, 포커스, 편집, 앱 선택
│       ├── constellation/    # 성도, 체크리스트, 아이덴티티 편집
│       ├── authenticator/    # 2FA, 비밀번호 생성기, 도구
│       └── elevation/        # 날씨 카드, 보안 센터, Air-Bridge
├── shaders/liquid_glass.frag # 리퀴드 글래스 프래그먼트 셰이더
├── android/app/src/main/kotlin/com/atlas/vault/
│   ├── security/             # SecurityBridge, BiometricKeyStore
│   ├── autofill/             # AutofillService, 캐시 브리지
│   ├── tile/                 # 빠른 타일, 반투명 오버레이
│   ├── widget/               # 2×2 / 4×2 위젯
│   ├── packages/             # 설치된 앱과 아이콘
│   ├── files/                # SAF 읽기/쓰기
│   └── platform/             # 생명주기, 프로세스 재시작
├── test/                     # 63개 단위 / 위젯 테스트
└── doc/                      # PRD, 빌드 원장, 감사 보고서, 프로젝트 위키
```

의존성 방향은 엄격히 단방향입니다: `core ← shared ← features ← app`. `features`끼리는 서로 import하지 않습니다.

---

## 요구 사항

| 항목 | 요구 |
| :--- | :--- |
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Android SDK | `minSdk 29` (Android 10), `applicationId = com.atlas.vault` |
| JDK | 17 |
| 기기 | Android 12 이상 권장, 생체 인증은 Class 3(`BIOMETRIC_STRONG`) 필요 |

> 첫 빌드에는 네트워크가 필요합니다. `sqlite3` build hook이 GitHub Releases에서 프리빌드 SQLCipher를 내려받습니다.
> 저장소는 읽기 전용 미러 `gh-proxy.com`을 사용하며, 내려받은 파일은 패키지 내장 sha256 목록으로 검증됩니다.

---

## 빠른 시작

```bash
# 1. 의존성 가져오기
flutter pub get

# 2. Drift 코드 생성 (첫 실행과 스키마 변경 후 필수)
dart run build_runner build --delete-conflicting-outputs

# 3. 기기 연결 후 실행
flutter devices
flutter run -d <device_id>
```

### APK 빌드

```bash
flutter build apk --debug      # 디버그 빌드
flutter build apk --profile    # 프로파일링 빌드(프레임 계측에 필요)
flutter build apk --release    # 릴리스 빌드
```

> `android/app/build.gradle.kts`는 현재 **debug 서명**을 사용해 로컬 설치가 가능합니다. 배포 전에는 자체 `signingConfigs`와 `keystore.properties`를 설정하고 `isMinifyEnabled = true`를 켜세요.

### 선택 사항: 빌드 시 CDN 매니페스트 주입

```bash
flutter build apk --release \
  --dart-define=ATLAS_CDN_MANIFEST=https://example.com/atlas/manifest.json
```

주입하지 않으면 공지와 아이콘 동기화 모듈이 렌더링되지 않으며 외부 요청도 발생하지 않습니다.

---

## 품질 게이트

커밋 전에 모두 통과해야 합니다.

```bash
dart format lib test
flutter analyze --fatal-infos
flutter test
```

현재 기준선:

| 명령 | 결과 |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **No issues found** |
| `flutter test` | **63 / 63 통과** |
| `flutter build apk --debug` | 성공(x86_64 + arm64, 심볼 포함) |
| `flutter build apk --profile` | 성공(약 97 MB) |

규칙:

- **스텁 금지** —— `TODO` / `FIXME` / `UnimplementedError`를 `main`에 남기지 않습니다.
- 테이블/컬럼/열거형 추가 → 먼저 `doc/wiki/01-domain-model.md`, 다음 Drift 정의 수정.
- 네이티브 메서드 추가 → 먼저 `doc/wiki/05-native-bridge.md`를 갱신하고 Dart 폴백 동작을 명시.
- PRD와 다른 구현 → `doc/wiki/06-decision-log.md`에 ADR 기록.

---

## 문서

| 문서 | 내용 |
| :--- | :--- |
| [제품 요구사항(SSOT)](doc/atlas.md) | 기능 명세, DDL, 인수 기준 |
| [빌드 원장](doc/BUILD_STATE.md) | 단계 진행, 확정된 계약, 리스크 등록 |
| [6차원 감사](doc/AUDIT_REPORT.md) | 보안 / 성능 / 미학 / 권한 / 툴체인 / 복원력 |
| [프로젝트 위키](doc/wiki/README.md) | 도메인 모델, 보안 모델, 디자인 시스템, 기능 맵, 네이티브 브리지, ADR |
| [툴체인 목록](doc/TOOLING_MANIFEST.md) | 환경 점검, MCP, 스킬, 품질 게이트 |

위키 페이지: [01 도메인 모델](doc/wiki/01-domain-model.md) · [02 보안 모델](doc/wiki/02-security-model.md) · [03 디자인 시스템](doc/wiki/03-design-system.md) · [04 기능 맵](doc/wiki/04-feature-map.md) · [05 네이티브 브리지](doc/wiki/05-native-bridge.md) · [06 의사결정 로그](doc/wiki/06-decision-log.md)

> 심층 문서는 현재 중국어로 작성되어 있습니다.

---

## 개인정보 보호

| 질문 | 답변 |
| :--- | :--- |
| 계정이 필요한가요? | 아닙니다. 백엔드도 사용자 체계도 없습니다. |
| 데이터가 업로드되나요? | 아닙니다. 데이터베이스, 아이콘, 백업 모두 기기에 남습니다. |
| 기기 식별자를 수집하나요? | 아닙니다. IMEI / OAID / 광고 ID를 읽는 코드가 없습니다. |
| 언제 네트워크를 쓰나요? | 두 경우뿐입니다. ① 사용자가 직접 시작하는 LAN Air-Bridge 이전, ② 빌드 시 `ATLAS_CDN_MANIFEST`를 주입한 경우의 읽기 전용 공지 조회. |
| 클라우드 동기화는요? | 설계상 없습니다. 기기 간 이동은 `.atlas` 백업이나 Air-Bridge로 합니다. |

---

## 알려진 제한

- **Android 전용**: iOS/데스크톱은 미구현입니다(`core` 계층은 플랫폼 비의존이지만 네이티브 브리지를 다시 작성해야 합니다).
- **120 fps 실기 미측정**: 감사 기기가 60 Hz 에뮬레이터여서 상한을 "조건부 통과"로 기록했으며, 120 Hz 실기 + `--profile` + `FrameTiming` 재측정이 필요합니다.
- **생체 인증**: 테스트 기기에 Class 3 생체 인증이 없어 해당 경로는 마스터 비밀번호로 검증했습니다.
- **홈 위젯**: Provider 등록은 `dumpsys`로 확인했지만 런처 내 드래그 앤 드롭 배치는 미검증입니다.
- **필드 단위 암호화**: 비밀번호 필드는 데이터베이스 전체 SQLCipher에 의존하며 2차 암호화는 하지 않습니다(감사 S-5로 기록).
- **CSV 가져오기**: Chrome/Edge 내보내기 형식만 지원합니다.
- **릴리스 서명**: 이 저장소의 release 빌드는 여전히 debug 인증서를 사용합니다.

---

## 개발 도구

이 프로젝트는 **전역 오염 제로**를 지킵니다. 모든 MCP, 스킬, 에디터 규칙은 저장소 안에만 존재합니다.

```
.mcp.json            # 공용 MCP 설정
.cursor/mcp.json     # Cursor 전용
.cursor/rules/*.mdc  # 프로젝트 규칙 5개
.claude/skills/*     # 프로젝트 스킬 5개
doc/TOOLING_MANIFEST.md
```

| 스킬 | 담당 범위 |
| :--- | :--- |
| `atlas-security-crypto` | 키 계층, 이중 금고, `.atlas` 컨테이너, 네트워크 제로 |
| `atlas-liquid-glass-ui` | 팔레트, 1.586:1, 프레넬 림, 목록에서 블러 금지 |
| `atlas-constellation-graph` | 이중 링 구조, 2홉 BFS, 고아 계정 |
| `atlas-android-native` | 채널 계약, `FLAG_SECURE`, 자동 채우기, 타일, 위젯 |
| `atlas-atomic-build` | 의존성 방향, `--fatal-infos` 게이트, 스텁 금지 |

---

## 라이선스

[MIT License](LICENSE)로 공개합니다.

```
Copyright (c) 2026 小馋猫 (GreedyCat-cat)
```

---

<sub>Atlas는 하늘을 떠받친 거인의 이름에서 왔습니다. 흩어진 아이덴티티를 마침내 볼 수 있는 하나의 지도로 모읍니다.</sub>
