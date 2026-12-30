#!/bin/sh
# update: bump the pinned pkgs/* metadata and/or the flake inputs.
#   ./scripts/update.sh           pkgs/*, flake.lock, then `nixos-rebuild boot`
#   ./scripts/update.sh pkgs      pkgs/* metadata only — review `git diff`, then rebuild
#   ./scripts/update.sh flake     flake.lock only (nixpkgs, home-manager, hex)
#
# A second argument names the host to rebuild (default: this machine).
set -eu

cd "$(dirname "$0")/.."

# Apps this repo pins but does not install (commented out in home/shared.nix),
# so bumping them is wasted work: zcode's updater downloads ~140 MB to hash a
# release it then never builds. Nothing here affects the rebuild — packages
# that are not in the closure are never built — it only skips the bump. Delete
# a name when you install the app, then run this script once.
not_installed="zcode chatgpt opencode-desktop grok-bot zen-browser"

# Each pkgs/<name>/update.sh rewrites pkgs/<name>/metadata.json (version +
# SRI hash) from its upstream release API.
update_pkgs() {
    for update in pkgs/*/update.sh; do
        [ -x "$update" ] || continue
        name="$(basename "$(dirname "$update")")"
        case " $not_installed " in
        *" $name "*)
            echo "$name: skipped (not installed)"
            continue
            ;;
        esac
        "$update"
    done
}

what="${1:-all}"
host="${2:-$(hostname)}"

case "$what" in
pkgs)
    update_pkgs
    ;;
flake)
    # No sudo: it writes flake.lock inside this repo, and a root-owned
    # lockfile afterwards breaks plain `nix` and `git` writes.
    exec nix flake update
    ;;
all)
    update_pkgs
    nix flake update
    exec sudo nixos-rebuild boot --flake ".#$host" --print-build-logs
    ;;
*)
    echo "usage: $0 [pkgs|flake|all] [hostname]" >&2
    exit 2
    ;;
esac
