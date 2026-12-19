#!/usr/bin/env bash
set -Eeuo pipefail

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
configuration=${1:-onhandwsl}
case $configuration in
  onhandwsl | pancakewsl) ;;
  *) echo "usage: $0 [onhandwsl|pancakewsl]" >&2; exit 2 ;;
esac

profile=$(nix build --no-link --print-out-paths \
  "$root#nixosConfigurations.${configuration}.config.home-manager.users.ezhao.home.path")
test -x "$profile/bin/openssl"
version=$("$profile/bin/openssl" version)
[[ $version == OpenSSL\ * ]]
printf 'OpenSSL profile command for %s: %s\n' "$configuration" "$version"
