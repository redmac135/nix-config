# CI

`.github/workflows/evaluate.yml` builds each host closure on its native runner
(`pancakewsl` on x86_64, `onhandwsl` on arm) and runs `tests/`.
`.github/workflows/update-dependencies.yml` runs `scripts/update-dependencies`
weekly and opens or updates a PR against `dev`.

## Private firstmate-nix input

The Firstmate npm tools (`pkgs.firstmateTools`) come from the private
`redmac135/firstmate-nix` repository. Update their pins there, then
`nix flake update firstmate-nix` here.

CI reads it with `FIRSTMATE_NIX_READ_TOKEN`, a fine-grained token with
read-only Contents access to that one repository. `scripts/firstmate-nix-ci-auth`
scopes the credential to that URL and is sourced only in steps that need it.
Only run these workflows on trusted branches, since workflow code can read
its secrets; fork PRs do not get them.

## Updater

The updater calls the GitHub releases API for no-mistakes. CI passes
`GITHUB_TOKEN` for it. Locally, set `GITHUB_TOKEN` to raise the rate limit
(`nix-update` may prefer `~/.netrc` credentials for github.com).
