# 1. The CraftApp Idea and Storytold Lineage

A CraftApp is a local-first desktop application written in pure Rust that serves three users from one codebase: a human at the desktop window, a power user in the terminal, and an AI coding agent over MCP stdio.

The pattern comes from Storytold ArtCraft (`storytold/artcraft`, "the IDE for artists"). Storytold proved that a creative tool does not need Electron, a cloud login, a background web server, or a separate automation wrapper. You compile one native binary (or a small pair of binaries sharing the same core library) that opens a fast GPU window when double-clicked, prints structured JSON when called from a script, and speaks Model Context Protocol (`MCP 2026-07-28`) on stdin/stdout when driven by Claude, Cursor, Antigravity, or OpenCode.

![SynthCraft Eurorack Studio](screenshots/01_philosophy_synthcraft.png)

## Why Local-First Native Rust

Most modern tools ship a 300 MB browser runtime wrapped around a remote API. That breaks down the moment you work offline, handle private financial records, drive local audio/MIDI hardware, or want deterministic sub-millisecond UI response.

| Property | Typical Electron / SaaS App | Pure-Rust CraftApp |
| :--- | :--- | :--- |
| Binary size | 200-400 MB + Node runtime | 15-40 MB native `.exe` |
| Idle RAM | 400 MB - 1.5 GB | 25-90 MB |
| Cloud dependency | Required login + telemetry | Zero cloud, local SQLite WAL |
| Agent automation | Fragile DOM scraping or REST tokens | Native typed `Command::dispatch` over MCP stdio |
| Offline startup | Fails or degrades | Instant (< 1 second) |

## Three Rules That Define Every CraftApp

1. **Headless-first**: Every meaningful operation works without opening a window. If you cannot run it from the CLI and assert on the JSON output in a unit test, the core is not finished.
2. **One command bus**: The GUI buttons, the CLI subcommands, and the MCP tool handlers all call the exact same `Command::dispatch` function in the L1 core crate. Nobody maintains two parallel implementations.
3. **Honest boundaries**: Local hardware stays local. Unbuilt features return an explicit `not_implemented` error instead of faking success. Offline peers report `source: studio-fixture` instead of pretending to be live telemetry.

## Proof Across Domains

The same architecture scales from 4-deck live DJ performance (`DJCraft`) and a 15-workbench modular synthesizer + cathedral pipe organ (`SynthCraft`) to a 16-app small-business ERP (`SMBCraft`), a KiCad/BetterSPICE PCB gate runner (`BoardCraft`), a clean-room GIS workbench (`GISCraft`), and a digital cel-animation studio (`CelCraft`).
