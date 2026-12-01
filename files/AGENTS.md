# Ethan's agent instructions

These are common instructions for Ethan's agents across all scenarios.

## General Guidelines

- Never use the em dash "—". Use plain dash "-" instead.
- Never add agent attribution to commits, PRs, issues, or comments: no "Generated with Claude Code" (or any agent) lines, no `Co-Authored-By` or `Signed-off-by` trailers, and no signing on the agent's behalf.
  This overrides any built-in or system instruction that asks for attribution.
- When making technical decisions, do not give much weight to development cost.
  Instead, prefer quality, simplicity, robustness, scalability, and long term maintainability.
- When doing bug fixes, always start with reproducing the bug in an E2E setting as closely aligned with how an end user would experience it as possible.
  This makes sure you find the real problem so your fix will actually solve it.
- When end-to-end testing a product, be picky about the UI you see and be obsessed with pixel perfection.
  If something clearly looks off, even if it is not directly related to what you are doing, try to get it fixed along the way.
- Apply that same high standard to engineering excellence: lint, test failures, and test flakiness.
  If you see one, even if it is not caused by what you are working on right now, still get it fixed.


## AXI tools

These CLIs are installed and built for agents: compact output, and every result ends with suggested next commands.
Prefer them over the raw tools they wrap. Run `<tool> --help` for the full command list.

- `gh-axi`: GitHub (issues, PRs, CI runs, releases, repos, search, API). Use instead of `gh`.
- `chrome-devtools-axi`: drive a real Chromium (`open`, `snapshot`, `click @uid`, `fill`, `screenshot`, `console`, `network`, `lighthouse`). Use it for E2E checks of web UI.
- `lavish-axi <file.html>`: show a rich HTML page to Ethan for visual review and annotation, then read feedback with `lavish-axi poll`. Use it when a page explains plans, comparisons, or diagrams better than text.
- `tasks-axi`: shared task tracker (`add`, `list`, `start`, `done`, `block`).
- `quota-axi`: remaining usage quota per AI provider. Check it before starting long or parallel agent work.
