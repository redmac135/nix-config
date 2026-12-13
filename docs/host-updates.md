# Host updates

| Host | Platform | Configuration |
| --- | --- | --- |
| `pear` | Raspberry Pi OS, arm64 | Fruit Market Ansible inventory, `pear` |
| `blueberry` | Raspberry Pi OS, arm64 | Fruit Market Ansible inventory, `blueberry` |
| `pancakewsl` | NixOS-WSL, x86_64 | `nixosConfigurations.pancakewsl` |
| `onhandwsl` | NixOS-WSL, aarch64 | `nixosConfigurations.onhandwsl` |

Use a separate session for each target. From the controller, check Tailscale
reachability and connect by the exact host name with SSH host-key verification.
On the target, check `hostname`, `uname -m`, `/etc/os-release`, and the installed
CLI path and version. Record unreachable hosts individually and leave their
updates pending. Keep a recovery console available for changes that could
interrupt SSH, Tailscale, or WSL networking.

## GitHub CLI

The locked nixpkgs revision provides GitHub CLI 2.106.0 on both WSL
architectures. The official 2.106.0 Linux arm64 release accepts
`gh api --paginate --slurp` and returns one JSON array containing a value per
page. Debian's 2.46.0 build rejects the flag. Pipe to `jq` separately for
filtering slurped output. [GitHub CLI 2.106.0](https://github.com/cli/cli/releases/tag/v2.106.0) · [gh api manual](https://cli.github.com/manual/gh_api)

## Raspberry Pi updates

Use the reviewed Fruit Market inventory. Coordinate with the active deployment
owner for the target before applying any changes, especially on pear. Run the
controller locally on the matching Pi or over SSH as the inventory user. A
controller without Ansible can install the reviewed revision's
`requirements.txt` in a Python virtual environment. Check inventory and SSH
target selection before using sudo.

For a full configuration or deployment, review the exact playbook and roles
against the running host first. Confirm the controller user owns and can read
the vault password file with mode `0600`, and that it unlocks the intended
encrypted inventory. Check file metadata and decryption success without
printing values. Fruit Market's `configure` includes package, Docker, tooling,
and tunnel changes, plus Wake-on-LAN setup on blueberry.

For a GitHub CLI-only update, use a dedicated Ansible play limited to one Pi.
Use the official `gh_2.106.0_linux_arm64.tar.gz` release asset with SHA-256
`5e8a0c51e1a8345f36bd0b8bb88604b6a5388df16f3ab3e3b9b6d794fa223a67`.
Verify the archive and extract `gh_2.106.0_linux_arm64/bin/gh` on the controller.
The play should assert the selected hostname and arm64 architecture, check
`/usr/local/bin/gh` without following links, and copy the verified binary
atomically as `root:root` with mode `0755`. A missing destination or an exact
match is safe for this initial rollout. Coordinate ownership before replacing
an existing different binary or symlink. Use the managed Fruit Market task
for future upgrades once the release pin is recorded there.

Run the dedicated play in syntax and check modes first, then apply it with the
same host limit.

```bash
ansible-playbook -i "$inventory" "$play" --limit "$host" --syntax-check
ansible-playbook -i "$inventory" "$play" --limit "$host" --check
ansible-playbook -i "$inventory" "$play" --limit "$host"
```

Its only installed file is `/usr/local/bin/gh`, so the Debian
package remains available at `/usr/bin/gh`. This narrow play needs no vault.
Confirm that a fresh login resolves `/usr/local/bin/gh`, reports the reviewed
version, and lists `--slurp` in `gh api --help`. Verify a two-page read returns
an outer JSON array with two entries. Check that SSH and Tailscale are still
active, and rerun in check mode to confirm zero changes.

## NixOS-WSL switches

Use an exact reviewed commit that includes `flake.lock`. On the matching WSL
host, run the preflight as the usual user with access to the private flake
input. Export the commit into a temporary directory to preserve local changes,
untracked files, and the branch checked out on the host.

```bash
set -euo pipefail
repo=/absolute/path/to/nix-config
revision=REPLACE_WITH_REVIEWED_FULL_COMMIT_SHA
host=$(hostname -s)
case "$host:$(uname -m)" in
  pancakewsl:x86_64|onhandwsl:aarch64) ;;
  *) echo "Unexpected target or architecture" >&2; exit 1 ;;
esac
test -x /run/current-system/bin/switch-to-configuration
previous=$(readlink -f /run/current-system)
profile_before=$(readlink -f /nix/var/nix/profiles/system)
printf 'host=%s current=%s profile=%s\n' "$host" "$previous" "$profile_before"
test "$previous" = "$profile_before"
systemctl is-active sshd.service tailscaled.service

stage=$(mktemp -d)
mkdir "$stage/source"
git -C "$repo" archive "$revision" | tar -x -C "$stage/source"
nix build -L --no-update-lock-file --out-link "$stage/candidate" \
  "path:$stage/source#nixosConfigurations.$host.config.system.build.toplevel"
candidate=$(readlink -f "$stage/candidate")
nix store diff-closures "$previous" "$candidate"
sudo "$candidate/bin/switch-to-configuration" dry-activate
```

Review the package changes and dry activation output, including service
restarts. Pause if the change could interrupt the only recovery path, touch
application data, or collide with another activation. Once the reviewed
candidate is safe to activate, use its exact store path in the same session.
This avoids rebuilding as root or forwarding credentials.

```bash
test "$(readlink -f /run/current-system)" = "$previous"
test "$(readlink -f /nix/var/nix/profiles/system)" = "$profile_before"
sudo nix-env --profile /nix/var/nix/profiles/system --set "$candidate"
sudo "$candidate/bin/switch-to-configuration" switch
test "$(readlink -f /run/current-system)" = "$candidate"
systemctl is-active sshd.service tailscaled.service home-manager-ezhao.service
```

Open a second SSH session before closing the first. Confirm the hostname,
active store path, and credentials-free CLI checks in the new login.

```bash
hostname -s
readlink -f /run/current-system
command -v gh
gh --version
gh api --help | grep -E '^[[:space:]]+--slurp'
```

Record the commit, old and new system paths, switch exit status, service
states, and reconnect result for that host. Keep the previous generation and
its recovery console available. If activation fails, inspect the running and
profile paths before using the console to restore the recorded generation.
[NixOS rebuild mechanics](https://wiki.nixos.org/wiki/Nixos-rebuild)
