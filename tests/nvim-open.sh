#!/usr/bin/env bash
set -Eeuo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
configuration=${1:-onhandwsl}
case $configuration in
  onhandwsl | pancakewsl) ;;
  *) echo "usage: $0 [onhandwsl|pancakewsl]" >&2; exit 2 ;;
esac

nvim=$(nix build --no-link --print-out-paths "$ROOT#nixosConfigurations.${configuration}.config.home-manager.users.ezhao.programs.neovim.finalPackage")/bin/nvim
# The LSP root resolver runs cargo metadata before starting rust-analyzer.
# Use the flake's real toolchain, not a host rustup shim with unknown defaults.
cargo=$(nix build --no-link --print-out-paths "$ROOT#nixosConfigurations.${configuration}.pkgs.cargo")
rustc=$(nix build --no-link --print-out-paths "$ROOT#nixosConfigurations.${configuration}.pkgs.rustc")
rustfmt=$(nix build --no-link --print-out-paths "$ROOT#nixosConfigurations.${configuration}.pkgs.rustfmt")
pack_attr="$ROOT#nixosConfigurations.${configuration}.config.home-manager.users.ezhao.xdg.dataFile.\"nvim/site/pack/hm\".source"
pack=$(nix eval --raw "$pack_attr")
pack_drv=$(nix eval --raw "$pack_attr" --apply 'x: builtins.head (builtins.attrNames (builtins.getContext x))')
nix-store --realise "$pack_drv" >/dev/null
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" XDG_CONFIG_HOME="$tmp/config" XDG_STATE_HOME="$tmp/state" XDG_DATA_HOME="$tmp/data" XDG_CACHE_HOME="$tmp/cache"
export CARGO_HOME="$tmp/cargo" CARGO_TARGET_DIR="$tmp/target" CARGO_NET_OFFLINE=true RUSTUP_HOME="$tmp/rustup"
unset RUSTUP_TOOLCHAIN RUSTC RUSTC_WRAPPER RUSTC_WORKSPACE_WRAPPER
mkdir -p "$HOME" "$XDG_CONFIG_HOME" "$tmp/project/src" "$tmp/bin"
ln -s "$ROOT/nvim" "$XDG_CONFIG_HOME/nvim"
mkdir -p "$XDG_DATA_HOME/nvim/site/pack"
ln -s "$pack" "$XDG_DATA_HOME/nvim/site/pack/hm"
printf '[package]\nname = "nvim-open-test"\nversion = "0.1.0"\nedition = "2021"\n' > "$tmp/project/Cargo.toml"
printf 'struct Ray { origin: i32 }\nfn main() {\n    let ray = Ray { origin: 3 };\n    ray\n}\n' > "$tmp/project/src/main.rs"
printf 'local value = 42\n' > "$tmp/project/example.lua"
# A broken PATH shim must not shadow the Nix-managed server.
printf '#!/bin/sh\necho shim-invoked > "$HOME/shim-invoked"\nexit 1\n' > "$tmp/bin/rust-analyzer"
chmod +x "$tmp/bin/rust-analyzer"
export PATH="$tmp/bin:$cargo/bin:$rustc/bin:$rustfmt/bin:$PATH" NVIM_TEST_PROJECT="$tmp/project" NVIM_TEST_ERROR="$tmp/error.log"
# A real terminal is needed for TextChangedI and the completion popup to behave
# as they do interactively. script(1) supplies a disposable pseudo-terminal.
( cd "$tmp/project" && printf -v command '%q ' "$nvim" --cmd 'set background=dark' -i NONE -n src/main.rs -c "luafile $ROOT/tests/nvim-open.lua" && TERM=xterm-256color script -q -e -c "$command" /dev/null > "$tmp/terminal.log" ) || {
  # The terminal log is raw screen output; show it only if Lua left no error.
  if [[ -s $tmp/error.log ]]; then cat "$tmp/error.log" >&2; else tr '\r' '\n' < "$tmp/terminal.log" >&2; fi
  tail -n 40 "$XDG_STATE_HOME/nvim/lsp.log" >&2 2>/dev/null || true
  exit 1
}
[[ ! -e "$HOME/shim-invoked" ]]
echo 'Neovim representative file-opening tests passed'
