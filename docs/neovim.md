# Neovim

Plugins and language servers come from Nix (`programs.neovim` in `home.nix`);
the Lua config is `nvim/`, loaded in the order set by `nvim/init.lua`.

## Copilot

Run `:Copilot auth` once after rebuilding. Insert-mode keys:

- `Alt-l`: accept the inline suggestion, or the selected Copilot menu item
- `Alt-]` / `Alt-[`: next / previous suggestion
- `Ctrl-]`: dismiss

Inline suggestions are hidden while the completion menu is open. `Alt-l` does
not accept non-Copilot menu items.

## Rust

rust-analyzer comes from Nix (`NVIM_RUST_ANALYZER`), so mise/rustup shims
cannot shadow it. It uses the project's Cargo toolchain from `PATH`; install
it with `mise install` and add components with
`rustup component add rust-src rustfmt clippy`. Debug with
`:checkhealth vim.lsp` and `cargo metadata`.

Completion appears while typing or with `Ctrl-Space`; `Tab` accepts.
`<leader>fm` formats.

## Test

```bash
./tests/nvim-open.sh <host>
```

Runs the real Neovim build in a pseudo-terminal with an isolated home, checks
rust-analyzer completion and rustfmt against an offline Cargo fixture, and
checks the Copilot keys with a synthetic source.
