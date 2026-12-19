#!/usr/bin/env bash
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

catalog="$(curl -fsSL "https://executor.sh/browse/native-releases.json")"
entry="$(jq -c '
  .releases
  | map(. as $r | .artifacts[] | select(.target == "linux-x64") | { version: $r.version, url, sha256 })
  | first
' <<<"$catalog")"

version="$(jq -r .version <<<"$entry")"
rel_url="$(jq -r .url <<<"$entry")"
sha256="$(jq -r .sha256 <<<"$entry")"
hash="$(nix hash convert --to sri --hash-algo sha256 "$sha256")"

cat > "$dir/metadata.json" <<JSON
{
  "version": "$version",
  "url": "https://executor.sh/browse/releases/$version/executor-browse-linux.tar.gz",
  "hash": "$hash"
}
JSON

echo "executor-browse: $version"
