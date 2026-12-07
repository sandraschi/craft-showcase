# 9. Testing Floors, Honesty Audits, and Headless Verification

A pretty screenshot means nothing if half the buttons are stubs or the CLI crashes on malformed input. Treat verification and honesty as first-class product features.

![RSICraft Evolutionary Studio](screenshots/09_testing_honesty_rsicraft.png)

## Release Test Floors

Every CraftApp must clear measurable gates before a non-pre-release tag:

- **Tier 1 (focused utility / single-domain tool)**: at least **20 passing workspace tests**, `cargo clippy --workspace --all-targets -- -D warnings` clean, `cargo fmt --all --check` clean.
- **Tier 2 (flagship workstation / multi-crate studio)**: at least **50 passing workspace tests**, real end-to-end persistence/dispatch coverage, and zero reachable `todo!()` or `unimplemented!()` macros from GUI, CLI, or MCP entry points.
- **Headless `--smoke` Mode**: Every desktop binary accepts `--smoke` (initialize theme, load fixture or empty DB, run one layout frame, exit `0`). That catches panic-on-startup regressions in CI in under two seconds.

## The Honest README Feature Matrix

Every root `README.md` includes a blunt Feature Matrix using only three labels:

- **Implemented**: Works end-to-end today, verified by tests or real runs.
- **Partial**: Core works, specific sub-features or edge cases remain open (name them explicitly).
- **Planned**: Designed or stubbed; calling it returns `not_implemented`.

`RSICraft` sets the bar for engineering honesty: its README states on line 5 exactly which rung of the Frontis-MA1 ladder works, which benchmark gate failed, and what measured numbers came out of live runs. Users trust software that tells the truth about its limits.

## Multi-Agent Hygiene

When multiple coding agents work across a fleet:
- Claim one repo per agent before editing (`devcraft_claim`).
- Work on single trunk (`main` or `master`); never leave orphaned agent branches.
- **Never verify your own work**: a different agent (or a clean CI/smoke pass) checks the exit gates.
- Leave a dated `HANDOVER_<YYYY-MM-DD>_<HHMM>_<agent>_<topic>.md` when pausing mid-feature so the next session resumes in thirty seconds without guessing.
