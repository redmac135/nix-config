# Coding agents

## Firstmate tools

Both hosts install the Firstmate universal tools (Node.js, Git, GitHub CLI,
no-mistakes, gh-axi, chrome-devtools-axi, tasks-axi and quota-axi), plus
ripgrep, Chromium, curl, jq, Treehouse, Herdr, tmux and the optional
lavish-axi and chrome-devtools-mcp. The tmux and Herdr backends are supplied;
other backends are not provisioned. In particular, cmux and Orca are macOS
applications, not Linux WSL packages. Firstmate itself and its runtime setup,
GitHub authentication, browser access and any feature-specific configuration
remain separate. Chromium's session variable does not guarantee that a
non-interactive worker inherits it; verify browser access in that environment.

The npm tools come from the pinned `firstmate-nix` input; see [CI](ci.md) for
updates. `tests/firstmate-tools.sh <host>` checks the evaluated home profile,
not actual runtime compatibility or authentication. Firstmate's own bootstrap
checks versions and capabilities when it starts. The Nix Node.js is available
without running `mise install`; an activated mise Node.js may take precedence.

## Antigravity CLI

`llmAgents.antigravity-cli` installs Google's [Antigravity CLI](https://antigravity.google/cli)
as `agy`, from the pinned `llm-agents.nix` input. That package wraps Google's
official release tarballs for x86_64 and aarch64 Linux, pinned by hash. The
binary is proprietary. Google's own `curl | bash` installer, which self-updates
a copy in `~/.local/bin`, is not used here: update through
`scripts/update-dependencies`, and remove any stray `~/.local/bin/agy` that
would shadow the Nix one.

Sign in is manual and not configured here: run `agy` and sign in with a Google
account, or use a Gemini API key (`modelProvider: "gemini"` and
`GEMINI_API_KEY`; personal accounts only). Google's [plans page](https://antigravity.google/docs/plans)
lists a $0 individual tier with a weekly-refreshed baseline quota and Gemini 4
Hydrogen only; Google AI Pro and Ultra add 5-hour quotas and more models.
Limits and terms can change, and Workspace and enterprise accounts follow
other terms.

## Shared instructions

`files/AGENTS.md` is installed as the global instructions for every agent:

| Agent | Global file | Notes |
| --- | --- | --- |
| Claude Code | `~/.claude/CLAUDE.md` imports `~/.AGENTS.md` | `configuration.nix` sets `claude-md-and-agents-md` so project `AGENTS.md` loads next to `CLAUDE.md` |
| Codex | `~/.codex/AGENTS.md` | |
| Pi | `~/.pi/agent/AGENTS.md` | |
| OpenCode | `~/.config/opencode/AGENTS.md` | |

Project `AGENTS.md` files still load through each tool's normal discovery. If
`CODEX_HOME` or `PI_CODING_AGENT_DIR` is customized, put the file there too.

## MCP servers

`mcpServers` at the top of `home.nix` lists the remote MCP servers shared by
Claude Code, Codex, and Pi: Cloudflare (API, bindings, builds, docs,
observability), Supabase, and [Resend](https://resend.com/docs/mcp-server).
Add a server there to give it to all three.

| Agent | Where the servers go | Sign in |
| --- | --- | --- |
| Claude Code | Home Manager personal plugin, listed as `plugin:hm:<name>` in `claude mcp list` | `/mcp` |
| Codex | Merged into `~/.codex/config.toml` on activation | `codex mcp login <name>` |
| Pi | Merged into `~/.pi/agent/mcp.json` on activation | `/mcp` or `pi mcp login <name>` |

Codex and Pi write to those files themselves, so activation merges instead of
replacing them: declared fields win, and anything else (the Codex model and
trusted projects, servers added with `pi mcp add`, servers turned off in Pi's
`/mcp`) is kept. Removing a server from `home.nix` does not remove it from
those two files.

Every server except `cloudflare-docs` uses OAuth, so no secrets live in the
repository. Resend's hosted MCP server is `https://mcp.resend.com/mcp`; sign in
with Resend when prompted by the client. The official integration also offers
optional [Resend agent skills](https://github.com/resend/resend-skills), which
are separate from this MCP server configuration.

## Pi

Home Manager activation (`home.activation.installAgentExtensions`) installs
Herdr's Pi integration and `npm:@ygncode/pi-web@beta` if they are missing,
using Nix-provided Node.js, curl, and Pi. MCP servers come from the shared list
above. Everything else in `~/.pi/agent/settings.json` is managed by hand.
