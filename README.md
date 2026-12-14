# nix-config

NixOS-WSL configuration for two hosts, with Home Manager integrated:

- `onhandwsl` (aarch64-linux)
- `pancakewsl` (x86_64-linux)

## Install and rebuild

On a fresh machine, get Git and GitHub CLI first with `nix-shell -p git gh`, then:

```bash
git clone https://github.com/redmac135/nix-config.git
cd nix-config
bash scripts/rebuild switch --flake .#<host>
```

The wrapper runs the entire rebuild under sudo, using the invoking user's existing
GitHub CLI login for the private `firstmate-nix` input. Run `gh auth login` as
your normal user first if needed. It does not persist credentials in root's Git
configuration or the Nix store.

For staged updates to an existing host, follow the [host update runbook](docs/host-updates.md).
After the first switch, run `mise install` to install the runtimes in
`files/mise/config.toml`.

## Update dependencies

```bash
./scripts/update-dependencies   # nix-update for no-mistakes, then nix flake update
git diff
nix build -L --no-link '.#nixosConfigurations.<host>.config.system.build.toplevel'
```

The `Update no-mistakes and flake inputs` workflow runs this every Monday and
opens a PR against `dev`. CI builds both host closures and runs the tests in
`tests/` on native runners. See [docs/ci.md](docs/ci.md) for the private
`firstmate-nix` input and CI tokens.

## SSH over Tailscale

OpenSSH accepts keys or passwords; the Tailscale interface is trusted by the
firewall. If `sudo tailscale status` reports `NeedsLogin` after a switch, run
`sudo tailscale up`, then connect by MagicDNS name:

```bash
ssh ezhao@<host>
```

## Clean up

```bash
sudo nix profile wipe-history --older-than 30d
sudo nix-collect-garbage -d
```

If an interrupted rebuild leaves a transient unit loaded:

```bash
sudo systemctl stop nixos-rebuild-switch-to-configuration.service 2>/dev/null || true
sudo systemctl reset-failed nixos-rebuild-switch-to-configuration.service
sudo systemctl daemon-reload
```

## More docs

- [docs/windows.md](docs/windows.md): WezTerm and `.wslconfig` on the Windows side
- [docs/host-updates.md](docs/host-updates.md): preflight, staged updates, and verification
- [docs/neovim.md](docs/neovim.md): Copilot, Rust, and the Neovim test
- [docs/agents.md](docs/agents.md): shared agent instructions and Pi setup
- [docs/ci.md](docs/ci.md): CI secrets and the dependency updater
