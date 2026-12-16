# TASK-SDD — CertiFeasy — publicação 1.0.0 na Google Play

> Documento de especificação (SDD spec-first) da task de publicação do
> CertiFeasy na Google Play. **Nada neste documento é resultado de build ou
> teste executado**: nenhum `flutter build`, `flutter analyze` ou `flutter
> test` foi rodado para esta task. Resultados de testes e builds só entram
> aqui quando forem executados e lidos.

- **Repo:** `c1c3ru/CertiFeasy` (público), branch base `master`
- **Branch da task:** `play-store/certifeasy`
- **PR draft:** #23 (branch `play-store/certifeasy`, base `master`)
- **Versão alvo:** 1.0.0+1 (versionCode 1, versionName 1.0.0)
- **Data:** 2026-12-16
- **Status:** especificação — aguardando decisões do usuário (ver §7)

## 1. Contexto

O CertiFeasy é um app Flutter gerador de certificados em lote (CSV/TSV/Excel,
frente/verso, PDF por participante, ZIP de PNGs, envio por e-mail com PDF
anexo). A versão web está ativa em `certifeasy.vercel.app`. Auditoria de
readiness concluída em 2026-12-16 (ver `readiness.md` nesta pasta local;
versão resumida no repo em `docs/play-store/`).

Estado verificado pela auditoria (leitura de arquivos via API, sem build):

- `pubspec.yaml`: `name: certifeasy`, `version: 1.0.0+1`,
  `publish_to: "none"`, Dart `^3.12.0`. Deps relevantes:
  `flutter_modular ^6.4.1`, `flutter_bloc ^9.1.1`, `csv`, `excel_plus
  2.29.2`, `archive`, `file_picker ^10.3.10`, `path_provider`, `share_plus
  ^12.0.1`, `google_fonts ^8.0.2`, `http`, `desktop_drop`, `pdf`, `image`,
  `printing`, `shared_preferences`, `google_sign_in ^7.2.0`,
  `google_sign_in_web ^1.1.3`.
- `android/app/build.gradle.kts`: `namespace` e `applicationId` =
  `com.example.certifeasy` (placeholder, com `TODO: Specify your own
  unique Application ID`). `compileSdk`/`minSdk`/`targetSdk` delegados ao
  Flutter. Assinatura de release só via variáveis de ambiente
  (`ANDROID_KEYSTORE_FILE`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
  `ANDROID_KEY_PASSWORD`) num `signingConfig` `ciRelease`; sem elas, o
  release cai para a chave `debug`.
- `android/settings.gradle.kts`: AGP 8.11.1, Kotlin 2.2.20, plugin
  `dev.flutter.flutter-plugin-loader 1.0.0`.
- `android/app/src/main/AndroidManifest.xml`: `android:label="certifeasy"`
  (minúsculo), ícone `@mipmap/launcher_icon`, `MainActivity` exportada,
  `launchMode singleTop`, `flutterEmbedding 2`. Nenhum `<uses-permission>`
  declarado. Nenhum `android:allowBackup`, `supportsRtl` ou
  `usesCleartextTraffic` explícito.
- `android/app/src/main/kotlin/com/example/certifeasy/MainActivity.kt`:
  `package com.example.certifeasy`, `FlutterActivity()` simples.
- `lib/main.dart` / `lib/app_widget.dart` / `lib/app_module.dart`: app
  Modular, `MaterialApp.router`, título `CertiFeasy`, tema escuro
  (`#111322`, primária `#7A78FF`), `GoogleFonts.plusJakartaSansTextTheme`,
  rota `/` → `GeneratorModule()`.
- `README.md`: lote via CSV/TSV/Excel, frente/verso, PDF por participante,
  ZIP de PNGs, envio por e-mail (limite 3 MB/anexo), configurações de e-mail
  **só na sessão, não salvas**; preferências antigas de e-mail apagadas ao
  abrir o app.
- `.github/workflows/`: existem 2 arquivos — `android-apk.yml` e
  `flutter-ci.yml` — **conteúdo NÃO VERIFICADO** (a API do GitHub devolveu
  HTTP 429 durante a auditoria e as leituras foram interrompidas por regra).
- Releases no GitHub: **NÃO VERIFICADO (429)** — não afirmar que existe
  AAB/APK publicado.
- Nenhum segredo commitado nos arquivos lidos. Nenhum keystore no repo.

Arquivos já subidos ao repo no PR draft #23 (branch
`play-store/certifeasy`, commit `5e5b7084`, base `master` head `6b963a53`):

- `android/app/src/main/AndroidManifest.xml` (versão preparada:
  `android:label="CertiFeasy"`, `INTERNET` declarada explicitamente)
- `docs/play-store/politica-de-privacidade.md` (rascunho em PT-BR)
- `docs/play-store/ficha-da-loja.md` (título, descrições, checklist)

Retido (não subido): `android/app/build.gradle.kts` preparado, com
placeholder `__APPLICATION_ID__` — só sobe quando o applicationId final
estiver decidido.

## 2. Objetivo

Publicar o CertiFeasy 1.0.0+1 na Google Play (primeira submissão, AAB
assinado com chave de upload própria, ficha da loja completa em PT-BR,
política de privacidade pública e Data Safety preenchido), passando por
teste interno e, se a conta exigir, teste fechado de 14 dias com 12
testadores, antes da produção.

## 3. Escopo

1. Definir o applicationId final e aplicá-lo nos 3 lugares
   (`build.gradle.kts`: `namespace` + `applicationId`; mover
   `MainActivity.kt` para o novo pacote).
2. Criar o keystore de upload (uma única vez, fora do repo, com backup
   seguro) e gerar o AAB assinado com
   `flutter build appbundle --release`.
3. Confirmar o `targetSdk` efetivo (exigência vigente para apps novos:
   35 — confirmar no Play Console no momento da submissão) e as
   permissões efetivas empacotadas no AAB.
4. Resolver o Google Sign-In no Android (OAuth client Android com SHA-1
   da chave de upload + applicationId final) **ou** decidir
   explicitamente que o login com Google não é anunciado nem usado no
   Android, conforme o uso real no código.
5. Publicar a política de privacidade numa URL pública e preencher o
   Data Safety com base nas respostas do usuário (§7).
6. Produzir os assets da loja: ícone 512×512 PNG, imagem de destaque
   1024×500, 2–8 capturas de tela de telefone.
7. Criar o app no Play Console, subir o AAB em **Teste interno**,
   preencher classificação de conteúdo e ficha da loja, e seguir o fluxo
   de teste fechado/produção conforme a conta exigir.
8. Manter CI verde: `flutter analyze`, `flutter test` e build de AAB
   executados e com resultado registrado (não inventado).

## 4. Não-escopo

- Nenhuma mudança de funcionalidade do app (geração de certificados,
  envio de e-mail, UI) além do estritamente necessário à publicação
  (applicationId, label, permissões declaradas com evidência).
- Nenhuma migração de backend, analytics ou crash reporting — a menos que
  a resposta à pergunta 5 do §7 revele que já existe algum.
- Nenhuma publicação na Apple App Store.
- Nenhuma alteração de versão (`versionCode`/`versionName`) além do
  necessário para novos uploads de correção.

## 5. Requisitos

### Funcionais

- RF1. O AAB de release é gerado a partir de `master` (ou da branch da
  task, após merge autorizado) com `flutter build appbundle --release` e
  assinatura de upload válida (não `debug`).
- RF2. O applicationId final é único, não é `com.example.*`, e está
  aplicado em `namespace`, `applicationId` e no pacote Kotlin da
  `MainActivity`.
- RF3. O app abre e gera certificados no Android a partir do AAB
  instalado (smoke test no dispositivo/emulador, registrado).
- RF4. Se o Google Sign-In for usado no Android, o login funciona com o
  OAuth client Android criado com o SHA-1 da chave de upload e o
  applicationId final; se não for usado, a ficha da loja não anuncia
  login com Google.
- RF5. A política de privacidade está publicada numa URL pública e
  acessível, referenciada na ficha da loja.

### Não-funcionais

- RNF1. `targetSdk` efetivo do AAB = exigência vigente da Play (35 no
  momento desta especificação; confirmar no Play Console).
- RNF2. Nenhuma credencial, keystore, senha ou `key.properties` no repo,
  em nenhum commit da branch.
- RNF3. UI em português simples, sem jargão técnico para o usuário final
  (padrão standing do usuário).
- RNF4. Permissões efetivas do AAB conferidas (`bundletool dump manifest`
  ou `aapt2 dump badging`); nenhuma permissão de armazenamento declarada
  sem evidência de necessidade.
- RNF5. Ficha da loja em PT-BR: título "CertiFeasy — Gerador de
  Certificados" (a confirmar), descrição curta/longa, categoria a
  confirmar (Produtividade ou Educação), e-mail de contato público.

### Segurança (Security by Design)

- SEG1. Keystore de upload criado uma única vez, guardado fora do repo
  com backup seguro; senhas num cofre de senhas.
- SEG2. Assinatura de release via variáveis de ambiente ou
  `key.properties` **local, fora do Git** — confirmar que o `.gitignore`
  cobre `android/key.properties` e `*.keystore`/`*.jks`.
- SEG3. Play App Signing recomendado (chave de upload separada da chave
  de assinatura do Google).
- SEG4. Dados pessoais de terceiros (nomes, e-mails de participantes)
  processados localmente e enviados apenas pelo e-mail do próprio usuário
  — confirmar (pergunta 5 do §7) e declarar exatamente isso no Data Safety.
- SEG5. Perder a chave de upload impede atualizar o app sem chamado de
  redefinição no Google — registrar onde o backup está.

## 6. Critérios de aceitação (verificáveis)

- CA1. `flutter analyze` sem erros (saída registrada).
- CA2. `flutter test` executado; resultado registrado (pass/fail e contagem
  — sem inventar; se não houver testes, registrar "sem testes").
- CA3. `flutter build appbundle --release` gera
  `build/app/outputs/bundle/release/app-release.aab` assinado com a chave
  de upload (não `debug`).
- CA4. `bundletool dump manifest` (ou equivalente) mostra
  `targetSdkVersion` = exigência vigente e `applicationId` = ID final.
- CA5. Permissões efetivas do AAB listadas e compatíveis com o Data Safety
  preenchido.
- CA6. AAB instalado num dispositivo/emulador Android: app abre, gera um
  certificado de teste a partir de CSV e exporta PDF (smoke test registrado).
- CA7. Login com Google no Android funciona **ou** decisão documentada de
  não usá-lo/anunciá-lo, com o código correspondente verificado.
- CA8. URL pública da política de privacidade acessível (HTTP 200) e
  referenciada na ficha.
- CA9. Data Safety preenchido conforme as respostas do §7 (coleta: nome e
  e-mail dos participantes; finalidade: gerar e enviar certificados; não
  vendidos; não usados para publicidade; retenção só no aparelho).
- CA10. Assets da loja entregues: ícone 512×512, destaque 1024×500, ≥ 2
  capturas de tela.
- CA11. AAB subido em Teste interno no Play Console sem erro de validação.
- CA12. Nenhum segredo no histórico da branch (verificação por
  `git log` + varredura de `*.keystore`, `key.properties`, senhas).

## 7. Riscos e pendências — perguntas ao usuário

As perguntas abaixo são as exatas de `pendencias-do-usuario.md` (pasta
local `~/workspace/play-store/certifeasy/`). **Nenhum dos bloqueadores
§7.1–§7.3 pode ser resolvido sem as respostas.**

### 7.1 Bloqueadores

1. **Qual o applicationId final?** O atual é `com.example.certifeasy` e
   a Play Store rejeita `com.example.*`. Sugestão a confirmar: um ID sob
   um domínio que você controle (ex.: `br.com.cicerosilva.certifeasy`).
   Qual você quer usar? Depois de publicado, não pode mudar.
2. **Você já tem um keystore de upload?** Se sim, onde está guardado
   (caminho) e qual o alias? Se não, crio o passo a passo para gerar um
   novo — e onde você vai guardar o backup?
3. **O login com Google no Android é usado para quê, exatamente?** Só
   para enviar e-mail via Gmail API, ou há outro uso? Quais escopos o
   código pede? E qual conta/projeto Google Cloud deve ser usada para
   criar o OAuth client Android?
4. **O envio de e-mail é via Gmail API ou via SMTP (senha de app)?**
   Isso decide o que declarar no Data Safety e na política de
   privacidade.
5. **Os dados dos participantes saem do aparelho para algum servidor
   seu, Firebase, Analytics ou Crashlytics?** Pelo README, o
   processamento é local e o e-mail é enviado pela conta do usuário.
   Confirma que não há backend, analytics nem crash reporting?
6. **Qual e-mail de contato deve aparecer publicamente** na ficha da
   loja e na política de privacidade? (Ex.: o seu e-mail do IFCE, ou
   outro?)
7. **Qual URL pública vai hospedar a política de privacidade?** (Ex.:
   página no `certifeasy.vercel.app`, ou outra?)
8. **Você tem o ícone em 512×512 e as capturas de tela?** O
   `assets/icon.png` existe no repo — confirma que ele tem pelo menos
   512×512 e fundo adequado? E consegue gerar 2–8 prints do app no
   celular?
9. **A conta do Play Console já está criada e verificada?** Se for conta
   pessoal nova, lembra que o Google pode exigir teste fechado de 14
   dias com 12 testadores antes da produção.
10. **O nome na loja fica "CertiFeasy — Gerador de Certificados"?** E a
    categoria, Produtividade ou Educação?

### 7.2 Riscos

- **R1 — Trio irreversível (alto).** ApplicationId + chave de assinatura
  + SHA-1 do Google Sign-In não podem ser refeitos sem custo: AAB com
  `com.example.certifeasy`, chave `debug` ou SHA-1 errado exige novo
  applicationId (perde a ficha), nova chave de upload (chamado no Google)
  ou login quebrado no Android.
- **R2 — targetSdk (alto).** O projeto delega `targetSdk` ao Flutter; o
  valor efetivo depende da versão do Flutter usada no build. Se o
  Flutter do CI for antigo, atualizar Flutter (e, se necessário,
  AGP/Kotlin) antes de gerar o AAB.
- **R3 — google_sign_in não verificado (médio).** Uso no código NÃO
  VERIFICADO (429 na auditoria): onde é chamado, quais escopos, se existe
  `google-services.json`. Sem o SHA-1 correto, o login falha no Android
  com erro de desenvolvedor.
- **R4 — Data Safety / política (médio).** Declaração errada sobre dados
  de terceiros pode gerar rejeição ou remoção da ficha. Depende das
  respostas 4 e 5.
- **R5 — Cronograma de conta nova (médio).** Teste fechado de 14 dias /
  12 testadores pode ser exigido para conta pessoal nova — planejar.
- **R6 — Taxa (baixo, esclarecer).** A taxa do Google Play é única
  (US$ 25), não anual. Se foi paga uma assinatura anual, confirmar se
  foi outra loja/conta — não assumir.
- **R7 — Permissões (baixo).** O Manifest não declara permissões; o
  Flutter adiciona `INTERNET` automaticamente. Não declarar permissões
  de armazenamento sem evidência.

### 7.3 Itens não verificados (limite da auditoria)

- Conteúdo de `.github/workflows/android-apk.yml` e `flutter-ci.yml`
  (429).
- Releases existentes no GitHub (429).
- Onde `google_sign_in` é chamado no código e quais escopos (429).
- Dimensões/existência de `assets/icon.png` (429).
- Versão do Flutter no CI e `targetSdk` efetivo (sem build).

## 8. Plano em loops (loop engineering)

Cada loop termina com revisão e reflexão registradas antes do próximo.

- **Loop 0 — Especificação (este documento).** Escrever a TASK-SDD,
  subir à branch `play-store/certifeasy`, abrir/atualizar a issue de
  acompanhamento. Reflexão: a especificação cobre todos os bloqueadores
  da auditoria? As perguntas ao usuário estão exatas e completas?
- **Loop 1 — Decisões do usuário.** Obter as respostas do §7.1
  (applicationId, keystore, Google Sign-In/SMTP, backend/analytics, URL
  da política, e-mail de contato, ícone/prints, conta Play Console,
  nome/categoria). Reflexão: alguma resposta muda o escopo (§4) ou os
  requisitos (§5)?
- **Loop 2 — Código Android.** Aplicar o applicationId nos 3 lugares
  (incluindo mover `MainActivity.kt`), revisar o `build.gradle.kts`
  preparado (substituir `__APPLICATION_ID__`), confirmar `.gitignore`
  para keystore/`key.properties`. Testes: `flutter analyze`.
  Reflexão: o diff é mínimo e reversível?
- **Loop 3 — Assinatura e build.** Criar o keystore de upload (com o
  usuário, fora do repo), gerar o AAB com
  `flutter build appbundle --release`, conferir `targetSdk` e permissões
  com `bundletool`/`aapt2`. Testes: CA3, CA4, CA5. Reflexão: a assinatura
  é a de upload (não `debug`)? O `targetSdk` confere?
- **Loop 4 — Google Sign-In / e-mail.** Verificar o uso de
  `google_sign_in` no código, criar o OAuth client Android com SHA-1 da
  chave de upload, testar o login no Android (ou documentar a decisão de
  não usar). Testes: CA7. Reflexão: o fluxo de envio de e-mail continua
  íntegro?
- **Loop 5 — Loja.** Publicar a política de privacidade na URL decidida,
  preencher Data Safety, classificação de conteúdo e ficha da loja;
  produzir ícone 512×512, destaque 1024×500 e capturas. Testes: CA8,
  CA9, CA10. Reflexão: o Data Safety é consistente com o código e com as
  respostas do usuário?
- **Loop 6 — Submissão.** Subir o AAB em Teste interno, corrigir
  eventuais erros de validação do Play Console, smoke test (CA6), teste
  fechado (se exigido) e produção. Reflexão final: o que deu errado, o
  que repetir nas próximas publicações (aprendizado registrado aqui).

## 9. Testes a rodar (sem inventar resultados)

Executar nesta ordem, registrando a saída real de cada um (data, comando,
resultado). **Nenhum resultado abaixo foi obtido — a lista é o plano, não
o relatório.**

```bash
flutter --version
flutter pub get
flutter analyze
flutter test          # se houver testes; registrar o resultado
flutter build appbundle --release
bundletool dump manifest --bundle build/app/outputs/bundle/release/app-release.aab
# ou: aapt2 dump badging sobre o APK gerado a partir do bundle
```

Smoke test (dispositivo/emulador Android, AAB instalado): abrir o app,
importar CSV de teste, gerar certificado, exportar PDF. Registrar
dispositivo, versão do Android e resultado.

## 10. O que NÃO fazer

- Não commitar keystore (`.keystore`/`.jks`), `key.properties` com senhas,
  nem senhas em texto claro — em nenhum commit, em nenhuma branch.
- Não subir AAB com `applicationId` `com.example.certifeasy` nem com a
  chave `debug`.
- Não prometer login com Google funcionando no Android sem o OAuth client
  com o SHA-1 da chave de upload e o applicationId final.
- Não declarar permissões de armazenamento sem evidência.
- Não inventar resultado de build, teste ou análise — registrar a saída
  real ou "não executado".
- Não mergear esta branch em `master` sem autorização do usuário.
- Não criar tag de release nem publicar na Play Store sem autorização do
  usuário.
- Não alterar outros arquivos do repo além dos previstos no escopo (§3).

## 11. Referências

- Auditoria de readiness: `readiness.md` (pasta local
  `~/workspace/play-store/certifeasy/`)
- Perguntas ao usuário: `pendencias-do-usuario.md` (mesma pasta)
- Arquivos preparados (locais, não enviados): `build.gradle.kts`
  (placeholder `__APPLICATION_ID__`), `AndroidManifest.xml`,
  `politica-de-privacidade.md`, `ficha-da-loja.md`
- No repo (PR draft #23): `docs/play-store/politica-de-privacidade.md`,
  `docs/play-store/ficha-da-loja.md`
