# Atlas · Constelação de identidade digital e cofre de vidro líquido

<p align="center">
  <a href="README.md">简体中文</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.es.md">Español</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <b>Português</b> ·
  <a href="README.ru.md">Русский</a> ·
  <a href="README.ar.md">العربية</a>
</p>

> Um gerenciador de contas para Android totalmente local, sem nuvem: administre as contas alternativas de cada app como uma **carteira de cartões bancários** e enxergue todos os vínculos por trás de telefones, e-mails e logins sociais como uma **constelação de identidades**.

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029)-3DDC84?logo=android&logoColor=white)](#requisitos)
[![SQLCipher](https://img.shields.io/badge/SQLCipher-AES--256-0EA5E9)](#design-de-segurança)
[![Tests](https://img.shields.io/badge/tests-63%20passing-10B981)](#portões-de-qualidade)
[![Offline](https://img.shields.io/badge/network-offline%20by%20default-8B5CF6)](#compromisso-de-privacidade)
[![License](https://img.shields.io/badge/license-MIT-0F172A)](LICENSE)

---

## Índice

- [Por que o Atlas](#por-que-o-atlas)
- [Capturas de tela](#capturas-de-tela)
- [Recursos](#recursos)
- [Design de segurança](#design-de-segurança)
- [Stack de tecnologia](#stack-de-tecnologia)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Requisitos](#requisitos)
- [Início rápido](#início-rápido)
- [Portões de qualidade](#portões-de-qualidade)
- [Documentação](#documentação)
- [Compromisso de privacidade](#compromisso-de-privacidade)
- [Limitações conhecidas](#limitações-conhecidas)
- [Ferramentas](#ferramentas)
- [Licença](#licença)

---

## Por que o Atlas

O caos das contas tem duas raízes:

1. **Explosão de apps** — dezenas de aplicativos, senhas impossíveis de decorar e, no fim, uma única senha fraca reutilizada em tudo.
2. **Vínculos embaralhados** — ao trocar de número, ninguém sabe quais contas foram criadas com ele, quais ainda dependem do WeChat e quais já ficaram órfãs.

O Atlas divide o problema em duas visões:

| Visão | O que resolve |
| :--- | :--- |
| **Carteira** (metáfora de cartão bancário) | Várias contas de um app (trabalho / alternativa / família) se dobram em um único cartão; deslize para trocar e pressione para abrir em leque |
| **Constelação** (metáfora de linhagem) | A partir de uma identidade (telefone, e-mail, WeChat) rastreie todas as contas vinculadas e gere uma "lista de migração / exclusão" com um toque |

Todos os dados ficam no aparelho, o banco inteiro é criptografado com SQLCipher e, por padrão, nenhuma requisição de rede é feita.

---

## Capturas de tela

<table>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase3-wallet.png" width="200"><br><sub>Carteira de cartões</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase3-card-back.png" width="200"><br><sub>Virada 3D · face privada</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-constellation.png" width="200"><br><sub>Constelação de contas</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase4-tools.png" width="200"><br><sub>2FA e gerador</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/wiki/assets/phase5-elevation.png" width="200"><br><sub>Clima de segurança</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-security-center.png" width="200"><br><sub>Central de segurança</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase5-airbridge.png" width="200"><br><sub>Transferência Air-Bridge</sub></td>
    <td align="center"><img src="doc/wiki/assets/phase2-unlock-glass.png" width="200"><br><sub>Desbloqueio em vidro líquido</sub></td>
  </tr>
</table>

---

## Recursos

| ID | Módulo | Capacidade |
| :--- | :--- | :--- |
| **F1** | Desbloqueio e recuperação | Senha mestra / biometria, roteamento de cofre duplo com trabalho constante, cartão de emergência A4 (PDF) |
| **F2** | Carteira e logos | Modos empilhado / focado, virada 3D no eixo Y, leque de contas, logos em três níveis (app instalado → ícone incluído → selo de vidro com inicial) |
| **F3** | Constelação e checklist | Topologia de anel duplo, realce foco/fundo, raio de impacto de dois saltos, lista de migração, detecção de órfãs |
| **F4** | Ferramentas | Gerador com medidor de entropia, TOTP offline (`otpauth://`), análise de força e reutilização |
| **F5** | Elevação | Pontuação local de segurança (cartão de clima), fila de correções, backup / restauração `.atlas`, importação CSV, snapshots rotativos, migração Air-Bridge |
| **F6** | Integração com o sistema | Serviço de preenchimento automático, bloco de ajustes rápidos com camada translúcida, widgets 2×2 / 4×2 |

### F1 · Desbloqueio e recuperação

- A primeira execução define uma senha mestra, com biometria opcional e uma **senha chamariz** opcional.
- A tela de desbloqueio faz um "A" geométrico respirar; se a biometria falhar, o teclado assume suavemente.
- **Cofre chamariz**: outra senha abre um banco completamente independente. Interface, nomes de arquivo e diálogos biométricos são idênticos, então o cofre ativo nunca é revelado.
- Cartão de emergência: exporta um PDF A4 com instruções de recuperação e um campo para a dica da senha mestra, feito para imprimir e guardar fisicamente.

### F2 · Carteira e logos em três níveis

- Os cartões seguem a proporção ISO/IEC 7810 ID-1 **1,586:1** com raio de 24 dp.
- No modo empilhado, **28%** do topo de cada cartão fica visível; ao tocar, entra-se em um carrossel focado com deslizamento horizontal.
- Tocar no cartão executa uma **virada 3D de 180° no eixo Y**: a frente mostra a conta mascarada e o selo do método de acesso; o verso, as credenciais completas, a contagem de 30 s para copiar e o código 2FA integrado.
- Prioridade de logos: ícone do `PackageManager` do app instalado → ícone vetorial incluído → selo de vidro gerado com a inicial e a cor da marca.

### F3 · Constelação e lista de migração

- O anel interno traz identidades (telefone / e-mail / WeChat / Apple ID); o externo, os planetas de cada app, unidos por curvas Bézier que representam os vínculos.
- Tocar em uma identidade ilumina nós e arestas, e todo o resto recua para 20% de opacidade.
- **Simular migração / exclusão** abre a lista de contas afetadas; cada item marcado muda sua aresta de âmbar para menta até zerar.
- Marca automaticamente as **órfãs**: contas sem identidade vinculada, sem 2FA e sem pergunta de recuperação.

### F4 · Gerador e 2FA offline

- Comprimento 8–32, conjuntos de caracteres selecionáveis, exclusão opcional de caracteres ambíguos (`0/O`, `1/l/I`) e barra de entropia ao vivo.
- TOTP conforme a RFC 6238, aceita `otpauth://totp/...` ou Base32 manual, exibido em grupos `3+3` monoespaçados com contagem em anel que fica âmbar nos últimos 5 segundos.

### F5 · Elevação e recuperação de desastres

- O **cartão de clima de segurança** quantifica senhas reutilizadas, fracas, com mais de 180 dias sem troca, pontos únicos de falha de alto risco e órfãs; gera uma pontuação de 0 a 100 com rótulo meteorológico (claro / nublado / encoberto…) e uma fila de correções.
- **Backup `.atlas`**: contêiner autenticado com frase de backup separada, Argon2id e AES-256-GCM.
- **Snapshots locais**: a cada bloqueio, o banco fechado e seu envelope de chaves são copiados, mantendo os 5 mais recentes.
- **Importação CSV**: analisa exportações do Chrome / Edge e associa domínios a apps instalados.
- **Air-Bridge**: transferência presencial em LAN via X25519 com código de pareamento manual; sem descoberta nem broadcast.

### F6 · Integração com o sistema

- **Preenchimento automático**: registra-se como serviço do sistema e oferece candidatos por nome de pacote enquanto o cofre está aberto.
- **Bloco rápido**: uma camada translúcida nos ajustes rápidos que só copia após aprovação biométrica.
- **Widgets**: 2×2 de um cartão e 4×2 de duas colunas. A superfície do launcher é **sem carga**: bloqueados, exibem apenas marcadores e nunca gravam segredos em `RemoteViews`.

---

## Design de segurança

### Hierarquia de chaves

```
senha mestra / chamariz
      │  Argon2id  (m = 64 MiB, t = 3, p = 2, len = 32)
      ▼
    KEK (32 B)
      │  desencapsulamento AES-256-GCM
      ▼
    DEK (32 B)  ──►  PRAGMA key = "x'<hex>'"
      │
      ├─► SQLCipher AES-256 em todo o banco
      ├─► Android Keystore (vinculação biométrica opcional)
      └─► zerada ao bloquear, some com o processo
```

- Salt, nonce GCM e a DEK encapsulada ficam **fora** do banco em `atlas_vault.key` / `atlas_vault_2.key`; a senha mestra **nunca é gravada em disco**.
- Toda falha de decifração retorna o mesmo erro, e os dois caminhos custam o mesmo (trabalho constante), então o tempo de resposta não distingue o cofre real do chamariz.

### Formato do contêiner `.atlas`

| Deslocamento | Comprimento | Conteúdo |
| :--- | :--- | :--- |
| 0 | 4 | mágica `ATLS` |
| 4 | 1 | versão `0x01` |
| 5 | 16 | salt aleatório |
| 21 | 12 | nonce aleatório |
| 33 | N | cifra AES-256-GCM + tag de 16 B |

O AAD vincula `magic ‖ version` para impedir adulteração e downgrade do cabeçalho; a carga contém o banco completo e o envelope de chaves sob a mesma frase.

### Proteções em tempo de execução

| Medida | Implementação |
| :--- | :--- |
| Bloqueio de captura e gravação | `FLAG_SECURE` global; miniatura de recentes desativada na API 33+ |
| Cortina de privacidade | Desfoque gaussiano (sigma 28) ao sair do primeiro plano, removido só após reautenticação |
| Bloqueio automático | 60 s em segundo plano (configurável) → limpeza da área de transferência → limpeza do cache de preenchimento → fechamento do banco → zeragem das chaves → retorno à rota raiz |
| Área de transferência | Cópias marcadas como `IS_SENSITIVE`, apagadas após 30 s apenas se o conteúdo não mudou |
| Isolamento de backup | `allowBackup=false`; `dataExtractionRules` exclui o diretório do cofre |
| Limite de leitura | Leitura em streaming via SAF limitada a 64 MiB |

### Perímetro do modelo de ameaça

Defende contra: olhares em um aparelho perdido, exfiltração dos arquivos do banco, leitura da área de transferência por outros apps, vazamentos por backup em nuvem, vazamentos de arquivos de backup e coerção para revelar a senha (cofre chamariz).

**Não defende contra**: atacante com root e monitoramento em nível de kernel, canais laterais de hardware e extração física do chip.

> ⚠️ **A senha mestra não pode ser recuperada.** Ela não é armazenada em lugar algum; se esquecida, só um backup `.atlas` exportado ou o cartão impresso ajudam. Exporte um backup logo após o primeiro uso.

---

## Stack de tecnologia

| Camada | Escolha | Notas |
| :--- | :--- | :--- |
| UI | Flutter 3.50.1 / Dart 3.14.0 | `package:material_ui` (`flutter/material.dart` está obsoleto) |
| Renderização | Impeller + GLSL `FragmentShader` | Ondulação e brilho por giroscópio em estados focados |
| Estado | Riverpod 3.5 | `NotifierProvider` escrito à mão, sem codegen (ADR-013) |
| Armazenamento | Drift 2.35 + hooks do `sqlite3` 3.9 | `source: sqlcipher`, SQLCipher pré-compilado no build |
| Criptografia | `cryptography` 2.9 | Argon2id / AES-256-GCM / X25519 |
| Biometria | `local_auth` 3.0 + Android Keystore | `BIOMETRIC_STRONG`, invalidada ao mudar o cadastro |
| Nativo | Kotlin | Preenchimento automático, bloco rápido, widgets, PackageManager, SAF |
| PDF | `pdf` 3.13 (Dart puro) | Cartão de emergência sem dependência nativa |

---

## Estrutura do projeto

```
atlas/
├── lib/
│   ├── app/                  # rotas, injeção, VaultController, VaultGate
│   ├── core/
│   │   ├── security/         # KEK/DEK, SecureBuffer, cofre duplo, TOTP, gerador
│   │   ├── database/         # tabelas Drift + sequência de abertura SQLCipher
│   │   ├── backup/           # contêiner .atlas, snapshots, CSV, Air-Bridge, PDF
│   │   ├── sync/             # manifesto CDN opcional somente leitura
│   │   ├── platform/         # pontes de segurança / ciclo de vida / arquivos / apps
│   │   └── theme/            # paleta, tipografia, movimento, tinta ambiente
│   ├── shared/
│   │   ├── glass/            # LiquidGlassCard, tela, ruído, cortina de privacidade
│   │   └── brand/            # logo, cores de marca, cor dominante
│   └── features/
│       ├── unlock/           # assistente inicial, tela de desbloqueio
│       ├── wallet/           # carteira, foco, editor, seletor de apps
│       ├── constellation/    # constelação, checklist, editor de identidades
│       ├── authenticator/    # 2FA, gerador, ferramentas
│       └── elevation/        # clima de segurança, central, Air-Bridge
├── shaders/liquid_glass.frag # shader de fragmentos de vidro líquido
├── android/app/src/main/kotlin/com/atlas/vault/
│   ├── security/             # SecurityBridge, BiometricKeyStore
│   ├── autofill/             # AutofillService, ponte de cache
│   ├── tile/                 # bloco rápido, camada translúcida
│   ├── widget/               # widgets 2×2 / 4×2
│   ├── packages/             # apps instalados e ícones
│   ├── files/                # leitura/escrita SAF
│   └── platform/             # ciclo de vida, reinício de processo
├── test/                     # 63 testes unitários / de widget
└── doc/                      # PRD, registro de build, auditoria, wiki
```

A direção de dependências é estritamente unilateral: `core ← shared ← features ← app`; as `features` nunca se importam entre si.

---

## Requisitos

| Item | Requisito |
| :--- | :--- |
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Android SDK | `minSdk 29` (Android 10), `applicationId = com.atlas.vault` |
| JDK | 17 |
| Aparelho | Android 12+ recomendado; biometria exige Class 3 (`BIOMETRIC_STRONG`) |

> A primeira compilação exige rede: o hook do `sqlite3` baixa o SQLCipher pré-compilado do GitHub Releases.
> O repositório já aponta para o espelho somente leitura `gh-proxy.com`; os downloads continuam verificados pelo manifesto sha256 do pacote.

---

## Início rápido

```bash
# 1. Obter dependências
flutter pub get

# 2. Gerar o código Drift (obrigatório na primeira vez e após mudar o esquema)
dart run build_runner build --delete-conflicting-outputs

# 3. Conectar um aparelho e executar
flutter devices
flutter run -d <device_id>
```

### Compilar APKs

```bash
flutter build apk --debug      # compilação de depuração
flutter build apk --profile    # perfil (necessário para medir frames)
flutter build apk --release    # compilação de release
```

> O `android/app/build.gradle.kts` usa atualmente a **assinatura de depuração** para instalar localmente. Antes de distribuir, configure seus próprios `signingConfigs` e `keystore.properties`, e ative `isMinifyEnabled = true`.

### Opcional: injetar um manifesto CDN no build

```bash
flutter build apk --release \
  --dart-define=ATLAS_CDN_MANIFEST=https://example.com/atlas/manifest.json
```

Sem isso, os módulos de avisos e sincronização de ícones não são renderizados e o app não faz requisições externas.

---

## Portões de qualidade

Tudo precisa estar verde antes de confirmar:

```bash
dart format lib test
flutter analyze --fatal-infos
flutter test
```

Linha de base atual:

| Comando | Resultado |
| :--- | :--- |
| `flutter analyze --fatal-infos` | **No issues found** |
| `flutter test` | **63 / 63 aprovados** |
| `flutter build apk --debug` | sucesso (x86_64 + arm64 com símbolos) |
| `flutter build apk --profile` | sucesso (~97 MB) |

Convenções:

- **Zero stubs** — nada de `TODO` / `FIXME` / `UnimplementedError` na `main`.
- Novas tabelas / colunas / enums → atualizar `doc/wiki/01-domain-model.md` primeiro, depois as definições Drift.
- Novos métodos nativos → atualizar `doc/wiki/05-native-bridge.md` primeiro, incluindo o fallback em Dart.
- Qualquer desvio do PRD → registrar um ADR em `doc/wiki/06-decision-log.md`.

---

## Documentação

| Documento | Conteúdo |
| :--- | :--- |
| [Requisitos de produto (SSOT)](doc/atlas.md) | Especificações, DDL, critérios de aceite |
| [Registro de build](doc/BUILD_STATE.md) | Progresso por fases, contratos, riscos |
| [Auditoria de seis dimensões](doc/AUDIT_REPORT.md) | Segurança / desempenho / estética / permissões / ferramentas / resiliência |
| [Wiki do projeto](doc/wiki/README.md) | Modelo de domínio, segurança, design, mapa de recursos, ponte nativa, ADRs |
| [Manifesto de ferramentas](doc/TOOLING_MANIFEST.md) | Ambiente, MCP, skills, portões de qualidade |

Páginas da wiki: [01 Modelo de domínio](doc/wiki/01-domain-model.md) · [02 Modelo de segurança](doc/wiki/02-security-model.md) · [03 Sistema de design](doc/wiki/03-design-system.md) · [04 Mapa de recursos](doc/wiki/04-feature-map.md) · [05 Ponte nativa](doc/wiki/05-native-bridge.md) · [06 Registro de decisões](doc/wiki/06-decision-log.md)

> A documentação detalhada está atualmente escrita em chinês.

---

## Compromisso de privacidade

| Pergunta | Resposta |
| :--- | :--- |
| Preciso de conta? | Não. Não há backend nem sistema de usuários. |
| Meus dados são enviados? | Não. Banco, ícones e backups permanecem no aparelho. |
| Identificadores são coletados? | Não. Não existe código que leia IMEI / OAID / IDs de publicidade. |
| Quando usa a rede? | Apenas dois casos: ① migração Air-Bridge em LAN iniciada por você; ② busca de avisos somente leitura quando `ATLAS_CDN_MANIFEST` é compilado. |
| Sincronização na nuvem? | Nenhuma por design. Troque de aparelho com backups `.atlas` ou Air-Bridge. |

---

## Limitações conhecidas

- **Somente Android**: iOS / desktop não implementados (a camada `core` é agnóstica, mas as pontes nativas teriam de ser reescritas).
- **120 fps não medidos em hardware real**: o aparelho de auditoria é um emulador de 60 Hz, então o limite é registrado como "aprovado condicionalmente" e exige um aparelho de 120 Hz com `--profile` + `FrameTiming`.
- **Biometria**: o aparelho de teste não tem biometria Class 3; esses fluxos foram validados pela senha mestra.
- **Widgets**: os provedores estão confirmados via `dumpsys`, mas a colocação por arrastar no launcher não foi verificada.
- **Criptografia por campo**: os campos de senha dependem da criptografia total do SQLCipher, sem segunda camada (trade-off registrado como S-5).
- **Importação CSV**: cobre apenas formatos de exportação do Chrome / Edge.
- **Assinatura de release**: o build release deste repositório ainda usa o certificado de depuração.

---

## Ferramentas

Este projeto aplica **poluição global zero**: cada servidor MCP, skill e regra de editor vive dentro do repositório.

```
.mcp.json            # configuração MCP compartilhada
.cursor/mcp.json     # específica do Cursor
.cursor/rules/*.mdc  # 5 regras de projeto
.claude/skills/*     # 5 skills de projeto
doc/TOOLING_MANIFEST.md
```

| Skill | Escopo |
| :--- | :--- |
| `atlas-security-crypto` | hierarquia de chaves, cofre duplo, contêiner `.atlas`, rede zero |
| `atlas-liquid-glass-ui` | paleta, 1,586:1, borda Fresnel, sem desfoque em listas |
| `atlas-constellation-graph` | topologia de anel duplo, BFS de dois saltos, órfãs |
| `atlas-android-native` | contratos de canais, `FLAG_SECURE`, preenchimento automático, bloco, widgets |
| `atlas-atomic-build` | direção de dependências, portão `--fatal-infos`, zero stubs |

---

## Licença

Publicado sob a [MIT License](LICENSE).

```
Copyright (c) 2026 小馋猫 (GreedyCat-cat)
```

---

<sub>Atlas leva o nome do titã que sustentava o céu: reunir identidades dispersas em um mapa finalmente visível.</sub>
