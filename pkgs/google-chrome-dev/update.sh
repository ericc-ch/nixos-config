#!/usr/bin/env bash
# Chrome Dev is not on GitHub releases. Google's apt repository (named
# "stable", but it carries every channel) publishes an index with each deb's
# Filename and SHA256:
#
#   https://dl.google.com/linux/chrome/deb/dists/stable/main/binary-amd64/Packages
#
# So — like chatgpt and hokum — the bump reads the hash instead of downloading
# the deb to compute it. The versionhistory API is not needed either: the index
# only lists a version once its deb is actually published, and it carries the
# Debian revision the URL needs (`161.0.8198.0-1`).
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="https://dl.google.com/linux/chrome/deb"
index="$repo/dists/stable/main/binary-amd64/Packages"

packages="$(curl -fsSL "$index")"
stanza="$(awk '/^Package: google-chrome-unstable$/{ found = 1 } found && /^$/ { exit } found' <<<"$packages")"

apt_version="$(grep -m1 '^Version: ' <<<"$stanza" | cut -d' ' -f2)"
path="$(grep -m1 '^Filename: ' <<<"$stanza" | cut -d' ' -f2)"
sha256="$(grep -m1 '^SHA256: ' <<<"$stanza" | cut -d' ' -f2)"
if [ -z "$apt_version" ] || [ -z "$path" ] || [ -z "$sha256" ]; then
  echo "google-chrome-dev: could not parse the google-chrome-unstable stanza of $index" >&2
  exit 1
fi

# Drop the Debian revision (`-1`): metadata.json's version is the upstream one.
version="${apt_version%-*}"
url="$repo/$path"
hash="$(nix hash convert --to sri --hash-algo sha256 "$sha256")"

if [ "$version" = "$(jq -r .version "$dir/metadata.json")" ]; then
  echo "google-chrome-dev: $version (up to date)"
  exit 0
fi

cat > "$dir/metadata.json" <<EOF
{
  "version": "$version",
  "url": "$url",
  "hash": "$hash"
}
EOF

echo "google-chrome-dev: $version"
