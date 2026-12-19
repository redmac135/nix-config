#!/usr/bin/env bash
set -Eeuo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
configuration=${1:-onhandwsl}
case $configuration in
  onhandwsl | pancakewsl) ;;
  *) echo "usage: $0 [onhandwsl|pancakewsl]" >&2; exit 2 ;;
esac

# Both NixOS-WSL hosts use America/Toronto so local windows and clocks match
# Toronto time instead of falling back to UTC.
time_zone=$(nix eval --raw "$ROOT#nixosConfigurations.${configuration}.config.time.timeZone")
[[ $time_zone == "America/Toronto" ]]

localtime_source=$(nix eval --raw "$ROOT#nixosConfigurations.${configuration}.config.environment.etc.localtime.source")
[[ $localtime_source == */America/Toronto ]]

etc=$(nix build --no-link --print-out-paths "$ROOT#nixosConfigurations.${configuration}.config.system.build.etc")
coreutils=$(nix build --no-link --print-out-paths "$ROOT#nixosConfigurations.${configuration}.pkgs.coreutils")

test -L "$etc/etc/localtime"
target=$(readlink "$etc/etc/localtime")
if [[ $target == /etc/* ]]; then
  # NixOS points /etc/localtime at /etc/zoneinfo/<zone>, which only resolves
  # through the built etc tree on a non-NixOS test runner.
  zonefile="$etc$target"
else
  zonefile="$target"
fi
test -f "$zonefile"

winter=$(TZ=":$zonefile" "$coreutils/bin/date" -d '2026-12-19T04:30:00Z' '+%Y-%m-%d %H:%M %Z')
summer=$(TZ=":$zonefile" "$coreutils/bin/date" -d '2026-07-01T04:30:00Z' '+%Y-%m-%d %H:%M %Z')
[[ $winter == "2026-12-18 23:30 EST" ]]
[[ $summer == "2026-07-01 00:30 EDT" ]]

echo "Time zone configured as America/Toronto ($winter / $summer) for $configuration"
