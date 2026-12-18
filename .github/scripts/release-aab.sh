#!/usr/bin/env bash
set -euo pipefail
: "${GITHUB_REPOSITORY:?}" "${GITHUB_SHA:?}" "${GH_TOKEN:?}"
release=$(gh api "repos/$GITHUB_REPOSITORY/releases/latest")
tag=$(jq -er '.tag_name | select(test("^v[0-9][0-9a-zA-Z.+-]*$"))' <<< "$release")
commit=$(gh api "repos/$GITHUB_REPOSITORY/commits/$tag" --jq .sha)
if [[ "$commit" != "$GITHUB_SHA" ]]; then
  echo "::error::A release $tag não corresponde ao commit atual. Aguarde a release desse commit."
  exit 1
fi
asset=$(jq -ce '[.assets[] | select(.name|endswith(".aab"))] | select(length == 1) | first' <<< "$release")
id=$(jq -er '.id | numbers' <<< "$asset")
hash=$(jq -er '.digest | capture("^sha256:(?<hash>[0-9a-f]{64})$").hash' <<< "$asset")
gh api -H 'Accept: application/octet-stream' "repos/$GITHUB_REPOSITORY/releases/assets/$id" > app-release.aab
printf '%s  app-release.aab\n' "$hash" | sha256sum -c -
echo "Release $tag • $commit • SHA-256 $hash"
