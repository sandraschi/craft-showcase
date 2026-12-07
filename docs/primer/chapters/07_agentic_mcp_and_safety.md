# 7. Agentic Ergonomics: MCP 2026-07-28, Confirm Gates, and Skills

An MCP server is not a raw dump of internal helper functions. It is a public API for an AI collaborator that has limited context and no eyes unless you give it structured facts.

![MakerCraft Digital Fabrication Studio](screenshots/07_agentic_mcp_makercraft.png)

## MCP 2026-07-28 Over Stdio

- Speak clean, line-delimited JSON-RPC 2.0 on `stdin`/`stdout`. Never print debug logs to `stdout` (send logs to `stderr` only) or you will corrupt the framing.
- Support `initialize`, `tools/list`, `tools/call`, and `resources/list` + `resources/read` for bundled `skill://` Markdown guides.
- Return compact, typed JSON payloads with clear pagination (`limit`, `offset`, `total`) so a `list` call on 5,000 records never blows out the agent's context window.

## Confirm Gates and Sandboxing

Whenever a tool touches physical hardware, spends money, deletes data, or writes outside the app's own database, enforce safety in Rust inside L1, never only in the prompt:

| Risk Class | Required Guardrail | Real Fleet Example |
| :--- | :--- | :--- |
| Physical motion / heat | Require `confirm: true`; keep `estop` / `stop_all` un-gated | `RobotCraft` teleop, `MakerCraft` GRBL jog & heaters |
| Destructive VM / DB ops | Require `--yes` / `confirm: true` or `ALLOW_MUTATE=1` | `VMCraft` VM delete/detonate, `FlowCraft` approval runs |
| Filesystem reads/writes | Confine paths with `--automation-read-root` & `--automation-write-root` | `SynthCraft`, `BoardCraft` KiCad/Gerber exports |
| Unbuilt paths | Return explicit `not_implemented` JSON error | Never return `{ "ok": true }` for a stub |

## Bundled Skills and the In-App AI Dock (`Ctrl+J`)

Embed domain `SKILL.md` guides directly into `*-core` with `include_str!()`. Serve those exact same guides three ways:
1. To external agents via MCP `resources/list` (`skill://...`) and `<app>_skill_read`.
2. To terminal users via `<app>-mcp skills list` / `skills export`.
3. As the system prompt for the in-app `Ctrl+J` AI Chat Dock (pointing at local Ollama, LM Studio, or an OpenAI-compatible endpoint, reading API keys from environment variables only and never storing keys on disk).
