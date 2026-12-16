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

- Os certificados são gerados **no seu aparelho**; os dados da planilha não saem dele para isso.
- Quando você escolhe **enviar por e-mail**, o destinatário, o assunto, o texto e o PDF anexado passam por uma função de servidor própria do desenvolvedor (hospedada na Vercel, em `/api/email`) antes de seguir para o provedor de e-mail. [PENDENTE — confirmar com o usuário a política de retenção de logs dessa função na Vercel: por quanto tempo o conteúdo das requisições fica acessível nos logs da plataforma.]
- As configurações de e-mail são usadas **somente durante a sessão e não são salvas** no aparelho; ao abrir o aplicativo, preferências antigas de e-mail são apagadas.
- O envio de e-mail é feito via **SMTP** (biblioteca `nodemailer`, conta e senha de aplicativo do Gmail configuradas como variáveis de ambiente no servidor), não via Gmail API. O servidor recebe apenas o necessário para montar e enviar essa mensagem (destinatário, assunto, texto e anexo).
- Não vendemos, alugamos nem compartilhamos os dados dos participantes com terceiros para fins de publicidade.
- Não há coleta de dados de falhas/uso: o aplicativo não usa Firebase, Crashlytics nem Analytics.

## Login com Google

Na versão Web, se você optar por conectar uma conta Google para enviar os e-mails, o aplicativo usa o login apenas para obter sua identidade (token de identificação) e confirmar que o envio parte de uma conta autorizada; nenhum escopo adicional (como acesso ao Gmail ou aos contatos) é solicitado. Fora da Web (versão Android), esse login com Google ainda não está disponível; o envio usa o código de acesso configurado pelo responsável.

## Retenção e exclusão

Os certificados gerados ficam no seu aparelho até você apagá-los. Para apagar os dados, basta remover os arquivos gerados e desinstalar o aplicativo. O desenvolvedor não guarda cópia permanente dos dados dos participantes; o conteúdo de um envio de e-mail passa pelo servidor descrito acima só durante o processamento daquela requisição. [PENDENTE — confirmar política de retenção de logs na Vercel, como acima.]

## Crianças

O aplicativo não é direcionado a crianças.

## Alterações nesta política

Esta política pode ser atualizada. A versão vigente será sempre a publicada nesta página.

## Contato

[PENDENTE: e-mail de contato do responsável — ex.: cicero.silva@ifce.edu.br — confirmar qual e-mail deve aparecer publicamente.]
