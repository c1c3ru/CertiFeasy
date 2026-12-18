#!/usr/bin/env bash
set -euo pipefail
: "${PLAY_TOKEN:?}"
case "${OPERATION:-interno}" in
  interno) test -s app-release.aab ;;
  ficha) ;;
  publicar-ficha) ;;
  *) exit 2 ;;
esac
host=https://androidpublisher.googleapis.com
path=/androidpublisher/v3/applications/io.github.c1c3ru.certifeasy/edits
api() {
  curl --fail-with-body -sS --max-time 600 -H "Authorization: Bearer $PLAY_TOKEN" "$@"
}
json() {
  api -H 'Content-Type: application/json' "$@"
}
response=$(json -d '{}' "$host$path") || {
  echo "Google Play recusou a criação da edição para $path:" >&2
  jq -r '.error.message // .' <<< "$response" >&2 || true
  exit 1
}
edit=$(echo "$response" | jq -er '.id | select(length > 0)')
trap 'api -X DELETE "$host$path/$edit" >/dev/null || true' EXIT
if [[ "${OPERATION:-interno}" == ficha ]]; then
  for section in tracks listings; do
    data=$(api "$host$path/$edit/$section") || {
      jq -r '.error.message' <<< "$data" >&2
      exit 1
    }
    if [[ "$section" == tracks ]]; then
      jq -c '.tracks[] | {track, releases:[.releases[]? | {versionCodes,status}]}' <<< "$data"
    else
      jq -c '[.listings[]? | {language,title,shortDescription,fullDescription}]' <<< "$data"
      for kind in icon featureGraphic phoneScreenshots; do
        images=$(api "$host$path/$edit/listings/pt-BR/$kind") || {
          jq -r '.error.message' <<< "$images" >&2
          exit 1
        }
        jq -r --arg kind "$kind" '"pt-BR \($kind): \(.images // [] | length)"' <<< "$images"
      done
    fi
  done
  exit 0
fi

if [[ "${OPERATION:-interno}" == publicar-ficha ]]; then
  ficha=docs/play-store/ficha.json
  [[ -s "$ficha" ]] || { echo "Ficha não encontrada: $ficha" >&2; exit 1; }
  title=$(jq -er '.title' "$ficha")
  short=$(jq -er '.shortDescription' "$ficha")
  full=$(jq -er '.fullDescription' "$ficha")
  title_len=$(jq -r '.title | length' "$ficha")
  short_len=$(jq -r '.shortDescription | length' "$ficha")
  full_len=$(jq -r '.fullDescription | length' "$ficha")
  (( title_len <= 30 )) || { echo "Título com $title_len caracteres (máx. 30)" >&2; exit 1; }
  (( short_len <= 80 )) || { echo "Descrição curta com $short_len caracteres (máx. 80)" >&2; exit 1; }
  (( full_len <= 4000 )) || { echo "Descrição completa com $full_len caracteres (máx. 4000)" >&2; exit 1; }
  payload=$(jq -nc --arg t "$title" --arg s "$short" --arg f "$full" \
    '{language:"pt-BR", title:$t, shortDescription:$s, fullDescription:$f}')
  if ! response=$(json -X PUT -d "$payload" "$host$path/$edit/listings/pt-BR"); then
    echo "Google Play recusou a atualização da ficha pt-BR:" >&2
    jq -r '.error.message // .' <<< "$response" >&2 || true
    exit 1
  fi
  echo "Ficha pt-BR enviada (título: $title)."
  upload_image() { # $1=tipo da imagem, $2=arquivo no repo
    local kind="$1" file="$2"
    if [[ ! -s "$file" ]]; then
      echo "SKIP $kind: arquivo ausente ($file) — subir pela web UI e rodar novamente."
      return 0
    fi
    if ! response=$(api -H 'Content-Type: image/png' --data-binary "@$file" \
        "$host/upload$path/$edit/listings/pt-BR/$kind?uploadType=media"); then
      echo "Google Play recusou a imagem $kind ($file):" >&2
      jq -r '.error.message // .' <<< "$response" >&2 || true
      exit 1
    fi
    echo "$kind enviada: $file"
  }
  upload_image icon docs/play-store/assets/icon-512.png
  upload_image featureGraphic docs/play-store/assets/feature-graphic-1024x500.png
  shopt -s nullglob
  for shot in docs/play-store/assets/screenshots/*.png; do
    upload_image phoneScreenshots "$shot"
  done
  shopt -u nullglob
  if ! response=$(json -d '{}' "$host$path/$edit:commit"); then
    echo "Google Play recusou a confirmação da edição:" >&2
    jq -r '.error.message // .' <<< "$response" >&2 || true
    exit 1
  fi
  trap - EXIT
  echo "Ficha publicada na Play (edição $edit confirmada)."
  exit 0
fi
upload_response=$(api -H 'Content-Type: application/octet-stream' --data-binary @app-release.aab \
  "$host/upload$path/$edit/bundles?uploadType=media") || {
  echo "Google Play recusou o AAB no endpoint de upload para $path:" >&2
  jq -r '.error.message // .' <<< "$upload_response" >&2 || true
  exit 1
}
version=$(jq -er '.versionCode | numbers | tostring' <<< "$upload_response")
notes=distribution/whatsnew/whatsnew-pt-BR
message=''
if [[ -s "$notes" ]]; then
  message=$(cat "$notes")
fi
payload=$(jq -nc --arg code "$version" --arg note "$message" '
  {track:"internal", releases:[({versionCodes:[$code],status:"completed",inAppUpdatePriority:2}
    + if $note == "" then {} else {releaseNotes:[{language:"pt-BR",text:$note}]} end)]}')
if ! response=$(json -X PUT -d "$payload" "$host$path/$edit/tracks/internal"); then
  echo "Google Play recusou a atualização da faixa interna:" >&2
  jq -r '.error.message // .' <<< "$response" >&2 || true
  exit 1
fi
if ! response=$(json -d '{}' "$host$path/$edit:commit"); then
  echo "Google Play recusou a confirmação da edição:" >&2
  jq -r '.error.message // .' <<< "$response" >&2 || true
  exit 1
fi
trap - EXIT
echo "Versão $version enviada para testes internos."
