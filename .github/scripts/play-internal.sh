#!/usr/bin/env bash
set -euo pipefail
: "${PLAY_TOKEN:?}"
test -s app-release.aab
host=https://androidpublisher.googleapis.com
path=/androidpublisher/v3/applications/io.github.c1c3ru.certifeasy/edits
api() {
  curl --fail-with-body -sS --max-time 600 -H "Authorization: Bearer $PLAY_TOKEN" "$@"
}
json() {
  api -H 'Content-Type: application/json' "$@"
}
response=$(json -d '{}' "$host$path") || {
  jq -r '.error.message // "Falha ao abrir edição na Play"' <<< "$response" >&2
  exit 1
}
edit=$(echo "$response" | jq -er '.id | select(length > 0)')
trap 'api -X DELETE "$host$path/$edit" >/dev/null || true' EXIT
version=$(api -H 'Content-Type: application/octet-stream' --data-binary @app-release.aab \
  "$host/upload$path/$edit/bundles?uploadType=media" | jq -er '.versionCode | numbers | tostring')
notes=distribution/whatsnew/whatsnew-pt-BR
message=''
if [[ -s "$notes" ]]; then
  message=$(cat "$notes")
fi
payload=$(jq -nc --arg code "$version" --arg note "$message" '
  {track:"internal", releases:[({versionCodes:[$code],status:"completed",inAppUpdatePriority:2}
    + if $note == "" then {} else {releaseNotes:[{language:"pt-BR",text:$note}]} end)]}')
json -X PUT -d "$payload" "$host$path/$edit/tracks/internal" >/dev/null
json -d '{}' "$host$path/$edit:commit" >/dev/null
trap - EXIT
echo "Versão $version enviada para testes internos."
