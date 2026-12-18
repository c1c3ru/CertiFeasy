# Versão Android e teste interno

## Requisito e critério de aceite

Quem testa deve instalar o mesmo AAB assinado que acompanha o APK da release do GitHub. Por exemplo, se a release tem código 18 e a faixa tem 17, enviar o arquivo da release e confirmar 18 na faixa interna.

## Fluxo e limites

O workflow de release define o nome e o código no build. Aguarde a publicação da tag no commit atual da branch padrão. Execute Google Play - Android com a operação `interno`. O workflow confere commit, SHA-256 e certificado antes de obter o token OIDC. A Play informa o código gravado no AAB. O script mantém a faixa de produção fora da atualização.

Uma tag de outro commit, mais de um AAB ou uma assinatura divergente devem interromper o envio. Para consultar a ficha sem publicar, use `ficha`. Essa operação abre e descarta uma edição temporária. Evite executá-la durante uma edição concorrente. Revise as declarações no Console antes da promoção.
