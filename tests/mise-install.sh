#!/usr/bin/env bash
set -Eeuo pipefail

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
configuration=${1:-onhandwsl}
case $configuration in
  onhandwsl|pancakewsl) ;;
  *) echo "usage: $0 [onhandwsl|pancakewsl]" >&2; exit 2 ;;
esac

# mise's source fallbacks need these from the Home Manager profile.
profile=$(nix build --no-link --print-out-paths \
  ".#nixosConfigurations.${configuration}.config.home-manager.users.ezhao.home.path")
test -x "$profile/bin/python"
test -f "$profile/include/zlib.h"
test -f "$profile/include/openssl/opensslv.h"
test -x "$profile/bin/gpg"
test -x "$profile/bin/gcc"
test -x "$profile/bin/make"
test -x "$profile/bin/pkg-config"

mise=$(nix build --no-link --print-out-paths ".#nixosConfigurations.${configuration}.pkgs.mise")
tmp=$(mktemp -d "${TMPDIR:-/tmp}/mise-install.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
cp files/mise/config.toml "$tmp/config.toml"
real_home=$(getent passwd "$(id -u)" | cut -d: -f6)
export HOME="$real_home"
export MISE_GLOBAL_CONFIG_FILE="$tmp/config.toml"
export MISE_DATA_DIR="$tmp/data"
export MISE_CACHE_DIR="$tmp/cache"
export RUSTUP_HOME="$tmp/rustup"
export CARGO_HOME="$tmp/cargo"
export MISE_NODE_GPG_VERIFY=false
export PATH="$profile/bin:$mise/bin:$PATH"
cd "$tmp"
nixos_stub=0
for loader in /lib/ld-linux*; do
  [[ $(readlink -f "$loader") == *stub-ld* ]] && nixos_stub=1
done
if ((nixos_stub)) && [[ ! -e /run/current-system/sw/share/nix-ld/lib/ld.so ]]; then
  echo 'mise runtime install skipped: nix-ld is not active in this host generation'
else
  timeout --foreground --kill-after=10s 10m "$mise/bin/mise" install --yes
  node_version=$("$mise/bin/mise" exec -- node --version)
  python_version=$("$mise/bin/mise" exec -- python --version)
  [[ $node_version == v24.* ]]
  [[ $python_version == "Python 3.12."* ]]
  "$mise/bin/mise" exec -- npm --version >/dev/null
fi

echo 'mise manual-install regression test passed'
