# 4. The Storytold Harness and Shared Fleet Crates

Building one CraftApp is straightforward. Building twenty without drowning in copy-pasted boilerplate requires a disciplined harness and a tight set of shared libraries.

![BoardCraft KiCad and BetterSPICE Gate Studio](screenshots/04_harness_boardcraft.png)

## What the Storytold Harness Gives You

Every CraftApp inherits a consistent operational contract:

- **One entry script (`start.ps1` / `start.bat`)**: Builds or launches the GUI, supports `-Smoke` for headless verification, `-Cli <args>` for quick terminal calls, and `-Mcp` for stdio inspection.
- **Deterministic headless artifacts**: Smoke tests and batch runs write structured JSON (`run.json` or stdout JSON) and optional rendered previews so CI can verify real output without clicking pixels.
- **Standardized release & floor checks (`scripts/craft-common.ps1`, `craft-floor.ps1`, `release.ps1`)**: One release pipeline checks `cargo fmt`, `cargo clippy`, `cargo test`, builds release EXEs, generates `SHA256SUMS.txt`, builds the per-user NSIS installer, and packages `.mcpb`.

## Shared Fleet Crates: Share Narrowly, Never Couple Domains

The temptation in a multi-app fleet is to build one giant `common-everything` crate. Resist it. Keep shared crates tiny, boring, and domain-neutral:

| Shared Crate | Responsibility | What Must Stay Out |
| :--- | :--- | :--- |
| `craft-ai-core` | Local/cloud OpenAI-compatible chat client, Ollama/LM Studio discovery, `Ctrl+J` dock widget | App-specific prompts or write tools |
| `craft-biz` | Cross-app SQLite inbox/outbox event bus (`shop.order.paid`, `adr.accepted`, `hire.completed`) | App-specific table schemas |
| `craft-biz-ui` | Shared WCAG 7:1 color tokens, KPI badge helpers, standard status pills | Business logic or database queries |

## Case Study: Wrapping External Toolchains Cleanly

`BoardCraft` shows how to wrap heavy external tools (**KiCad CLI** and **BetterSPICE**) inside the Storytold harness without turning the app into a fragile shell script:

1. Probe toolchains explicitly (`kicad-cli`, `bspice`), including default Windows install paths, and report exact versions.
2. Make every gate **fail-closed**: a missing report or non-zero exit code is always `FAIL`, never a silent warning.
3. Hash inputs with SHA-256 so stale gate results are flagged automatically when a schematic or netlist changes.
4. Keep the UI and MCP server talking to the same SQLite project store and gate engine.
