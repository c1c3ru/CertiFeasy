#!/usr/bin/env bash
set -euo pipefail
: "${PLAY_TOKEN:?}"
case "${OPERATION:-interno}" in
  interno) test -s app-release.aab ;;
  ficha) ;;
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
