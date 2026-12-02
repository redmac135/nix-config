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

`programs.mcp.servers` in `home.nix` declares the remote MCP servers shared by
Claude Code and Codex: Cloudflare (API, bindings, builds, docs, observability)
and Supabase. Add a server there to give it to both agents.

- Claude Code loads them from a Home Manager personal plugin, so they show up as
  `plugin:hm:<name>` in `claude mcp list`. Run `/mcp` in Claude Code and pick a
  server to sign in.
- Codex gets them merged into `~/.codex/config.toml` on activation; settings
  Codex writes itself, such as the model and trusted projects, are kept. Sign in
  with `codex mcp login <name>`.

Every server except `cloudflare-docs` uses OAuth, so no secrets live in the
repository.

## Pi

Home Manager activation (`home.activation.installAgentExtensions`) installs
Herdr's Pi integration and `npm:@ygncode/pi-web@beta` if they are missing,
using Nix-provided Node.js, curl, and Pi. Everything else in
`~/.pi/agent/settings.json` and `~/.pi/agent/mcp.json` is managed by hand.

To add an MCP server to Pi, run `pi install npm:pi-mcp-adapter` if needed,
merge it into `mcpServers` in `~/.pi/agent/mcp.json`, restart Pi, and run
`/mcp-auth <name>`. For example, Supabase:

```json
{
  "mcpServers": {
    "supabase": { "url": "https://mcp.supabase.com/mcp", "auth": "oauth" }
  }
}
```
