#!/usr/bin/env bash
set -Eeuo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
configuration=${1:-onhandwsl}
case $configuration in
  onhandwsl | pancakewsl) ;;
  *) echo "usage: $0 [onhandwsl|pancakewsl]" >&2; exit 2 ;;
esac

# Compare derivation paths, not names or the invoking user's PATH. This checks
# the actual Home Manager profile on both architectures without activating it.
gh_package=$(FM_TEST_ROOT=$ROOT FM_TEST_HOST=$configuration nix build --impure --no-link --print-out-paths --expr '
  let
    flake = builtins.getFlake (builtins.getEnv "FM_TEST_ROOT");
    host = flake.nixosConfigurations.${builtins.getEnv "FM_TEST_HOST"};
    pkgs = host.pkgs;
    installed = map (p: p.drvPath) host.config.home-manager.users.ezhao.home.packages;
    required = with pkgs; {
      inherit git nodejs gh ripgrep curl jq tmux treehouse chromium;
      no-mistakes = noMistakes;
      herdr = llmAgents.herdr;
      inherit (firstmateTools) gh-axi chrome-devtools-axi chrome-devtools-mcp lavish-axi tasks-axi quota-axi;
    };
    missing = builtins.filter (name: !(builtins.elem required.${name}.drvPath installed)) (builtins.attrNames required);
  in if missing == [] then pkgs.gh else throw "Missing Firstmate profile packages: ${builtins.concatStringsSep ", " missing}"
')

"$gh_package/bin/gh" api --help | grep -E '^[[:space:]]+--slurp' >/dev/null
echo "Firstmate profile packages present and gh api --slurp available for $configuration"
