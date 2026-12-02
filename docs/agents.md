# Coding agents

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
observability) and Supabase. Add a server there to give it to all three.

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
repository.

## Pi

Home Manager activation (`home.activation.installAgentExtensions`) installs
Herdr's Pi integration and `npm:@ygncode/pi-web@beta` if they are missing,
using Nix-provided Node.js, curl, and Pi. MCP servers come from the shared list
above. Everything else in `~/.pi/agent/settings.json` is managed by hand.
