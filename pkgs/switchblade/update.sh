#!/usr/bin/env bash
# Switchblade publishes a channel manifest that carries the sha256 of every
# artifact, so the bump reads the hash instead of downloading the deb.
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

manifest="$(curl -fsSL https://anoma.ly/release/switchblade/desktop/stable.json)"

version="$(jq -r '.release.version' <<<"$manifest")"
path="$(jq -r '.release.targets["linux-x64-deb"].url' <<<"$manifest")"
sha256="$(jq -r '.release.targets["linux-x64-deb"].sha256' <<<"$manifest")"
url="https://anoma.ly$path"
hash="$(nix hash convert --to sri --hash-algo sha256 "$sha256")"

if [ "$version" = "$(jq -r .version "$dir/metadata.json")" ]; then
  echo "switchblade: $version (up to date)"
  exit 0
fi

cat > "$dir/metadata.json" <<JSON
{
  "version": "$version",
  "url": "$url",
  "hash": "$hash"
}
JSON

echo "switchblade: $version"
