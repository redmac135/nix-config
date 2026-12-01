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

## Pi

Home Manager activation (`home.activation.installAgentExtensions`) installs
Herdr's Pi integration and `npm:@ygncode/pi-web@beta` if they are missing,
using Nix-provided Node.js, curl, and Pi. Everything else in
`~/.pi/agent/settings.json` and `~/.pi/agent/mcp.json` is managed by hand.

To add the Supabase MCP server, run `pi install npm:pi-mcp-adapter` if needed,
merge this into `mcpServers` in `~/.pi/agent/mcp.json`, restart Pi, and run
`/mcp-auth supabase`:

```json
{
  "mcpServers": {
    "supabase": { "url": "https://mcp.supabase.com/mcp", "auth": "oauth" }
  }
}
```
