# Google Play com GitHub Actions e OIDC

O [workflow Android](../../.github/workflows/deploy-android.yml) é manual. Tags, merges e pushes não enviam versões ao Google Play. O único canal disponível é o de testes internos.

## Identidade autorizada

| Item | Configuração |
|---|---|
| Repositório | `c1c3ru/CertiFeasy` (ID `1321930809`, proprietário `35180539`) |
| App Android | `io.github.c1c3ru.certifeasy` |
| Projeto | `certifeasy` (número `606807905397`) |
| Conta de serviço | `play-publisher@certifeasy.iam.gserviceaccount.com` |
| Provedor | `projects/606807905397/locations/global/workloadIdentityPools/github-actions/providers/github-oidc` |
| Flutter | `3.47.6` em `.` |

O GitHub emite uma identidade OIDC para o job `play`. O provedor aceita somente o evento `workflow_dispatch` da branch `master` deste repositório no arquivo `.github/workflows/deploy-android.yml`. A condição também confere os IDs numéricos do repositório e do proprietário. Proteja a master e revise alterações no workflow e no script de envio.

O emissor é `https://token.actions.githubusercontent.com`. Os atributos são `google.subject=assertion.sub` e `attribute.repository_id=assertion.repository_id`. Apenas o conjunto do repositório com ID `1321930809` recebe `roles/iam.workloadIdentityUser` nesta conta. O job pede um token temporário com escopo `https://www.googleapis.com/auth/androidpublisher`. As APIs usadas são IAM, IAM Service Account Credentials, Security Token Service e Google Play Android Developer.

## Validação sem publicação

Em Actions → Google Play - Android → Run workflow, escolha `master` e mantenha `validar`. Pela CLI autenticada do GitHub, execute o comando abaixo.

```sh
gh workflow run deploy-android.yml --repo c1c3ru/CertiFeasy --ref master -f operation=validar
```

O job de build deve ser ignorado e o job `play` deve confirmar a emissão do token. Em seguida, o job consulta a [API de configurações de dispositivos](https://developers.google.com/android-publisher/api-ref/rest/v3/applications.deviceTierConfigs/list) do pacote. HTTP 200 indica uma resposta JSON e HTTP 204 indica que a consulta foi aceita sem conteúdo. A operação não cria edições nem versões e não testa assinatura ou permissão para publicar. Em caso de HTTP 404, confira o pacote e o cadastro do app na Play.

## Antes do primeiro envio

1. Em [Play Console](https://play.google.com/console/) → Usuários e permissões, convide `play-publisher@certifeasy.iam.gserviceaccount.com`. Limite o acesso a `io.github.c1c3ru.certifeasy` e conceda a permissão de lançar em faixas de teste. Mantenha a produção desabilitada.
2. Confirme o cadastro do aplicativo e a configuração inicial da assinatura no Console. Confira se a chave de upload corresponde à registrada para o app.
3. Em Settings → Secrets and variables → Actions, confira `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD` e `ANDROID_KEY_ALIAS`. Eles assinam o AAB. A autenticação com Google Cloud dispensa chaves JSON. Mantenha chaves e senhas fora do Git.
4. Confira o número de versão em [pubspec.yaml](../.././pubspec.yaml). O número após `+` precisa estar disponível na Play. Revise as notas em `distribution/whatsnew/whatsnew-pt-BR` se o arquivo existir.

Para um app sem pacote vinculado, faça a primeira carga do AAB pelo Play Console. Se o envio pela API falhar, o artefato assinado fica disponível no job de build por sete dias. [Limitações da API](https://developers.google.com/android-publisher/edits).

## Envio intencional

Somente com autorização de lançamento, selecione `interno` na execução manual da main. O build gera o AAB assinado. O [script](../../.github/scripts/play-internal.sh) envia o pacote e confirma uma edição na faixa `internal` com status `completed`. Isso pode disponibilizar a versão aos testadores. Confira o resultado no Console antes de repetir um envio interrompido.

## Diagnóstico e suspensão

- Falha no OIDC indica que é preciso conferir evento, branch, caminho do workflow, IDs e vínculo IAM. Mudanças no provedor podem demorar alguns minutos para propagar.
- Se o token for emitido e a Play responder 403, confira a API ativada e o convite para o app correto.
- Para interromper novos envios, desative o workflow em Actions. Para bloquear novas autenticações, desative o provedor `github-oidc` deste projeto. Tokens já emitidos podem continuar válidos até expirar.

[Guia de federação do Google](https://cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines) · [Google Play Developer API](https://developers.google.com/android-publisher/getting_started)
