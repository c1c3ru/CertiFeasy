# Política de Privacidade — CertiFeasy (RASCUNHO)

> **Rascunho, não publicado.** Precisa de uma URL pública (ex.: página no site do app) e da revisão do usuário antes de ir para a ficha da Play Store. Data do rascunho: 2026-12-16.

## Quem somos

O CertiFeasy é um aplicativo gerador de certificados em lote, desenvolvido por [PENDENTE: nome / responsável — ex.: Cícero José Sousa da Silva] e disponível para Android.

## Quais dados o aplicativo processa

O aplicativo processa os dados que **você** fornece ao importar uma lista de participantes (arquivo CSV, TSV ou Excel), para gerar os certificados:

- nome do participante;
- e-mail do participante;
- dados do evento/certificado (nome do evento, data, carga horária, orientador e nome do trabalho, quando presentes na planilha).

Você também envia a arte do certificado (frente e, se quiser, verso) e escreve o texto do certificado.

## Como os dados são usados

Os dados são usados **somente** para:

1. gerar os certificados (PDF e/ou imagens PNG) no seu aparelho;
2. enviar cada certificado por e-mail ao respectivo participante, quando você escolhe essa opção, usando a conta de e-mail que você conecta.

## Onde os dados ficam

- Os dados dos participantes são processados **no seu aparelho**. [PENDENTE — confirmar: não há envio desses dados para nenhum servidor próprio do desenvolvedor?]
- As configurações de e-mail são usadas **somente durante a sessão e não são salvas** no aparelho; ao abrir o aplicativo, preferências antigas de e-mail são apagadas.
- [PENDENTE — confirmar: o envio de e-mail é feito via Gmail API (login com Google) ou via SMTP? Descrever aqui o provedor e o que ele recebe.]
- Não vendemos, alugamos nem compartilhamos os dados dos participantes com terceiros para fins de publicidade.
- [PENDENTE — confirmar: há coleta de dados de falhas/uso (ex.: Firebase Crashlytics/Analytics)? Não há evidência disso no pubspec lido; se não houver, declarar aqui que não há.]

## Login com Google

Se você optar por conectar uma conta Google para enviar os e-mails, o aplicativo usa o login com Google somente para autenticar esse envio. [PENDENTE — confirmar escopos exatos do google_sign_in no código.]

## Retenção e exclusão

Os certificados gerados ficam no seu aparelho até você apagá-los. Para apagar os dados, basta remover os arquivos gerados e desinstalar o aplicativo. Não mantemos cópia dos seus dados em servidor próprio. [PENDENTE — confirmar.]

## Crianças

O aplicativo não é direcionado a crianças.

## Alterações nesta política

Esta política pode ser atualizada. A versão vigente será sempre a publicada nesta página.

## Contato

[PENDENTE: e-mail de contato do responsável — ex.: cicero.silva@ifce.edu.br — confirmar qual e-mail deve aparecer publicamente.]
