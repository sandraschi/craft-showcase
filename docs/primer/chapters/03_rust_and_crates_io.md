# 3. Pure Rust and the crates.io Standard Stack

Choosing Rust `1.90+` for desktop tools is not about hype. It is about shipping a single binary that starts in half a second, never corrupts a user's SQLite file, never leaks 2 GB of RAM overnight, and compiles on Windows, Linux, and macOS from one lockfile.

![CelCraft Animation Studio](screenshots/03_rust_crates_celcraft.png)

## Workspace Safety Defaults

Put strict compiler lints in the root `Cargo.toml` so sloppy shortcuts fail immediately during `cargo clippy`:

```toml
[workspace.lints.rust]
unsafe_code = "forbid"

[workspace.lints.clippy]
unwrap_used = "deny"
expect_used = "warn"
```

Every error returns a typed `Result<T, AppError>`. When a single crate genuinely needs FFI (for example a CLAP `1.2.2` DAW plugin or a C++ VCV Rack 2 bridge), isolate `unsafe` inside that one leaf crate (`*-clap` or `*-ffi`) and keep `#![forbid(unsafe_code)]` across `*-core`, `*-mcp`, and `*-app`.

## Curated crates.io Stack by Layer

| Layer | Recommended Crates | Why We Picked Them |
| :--- | :--- | :--- |
| Desktop UI | `eframe`, `egui` (`0.37`), `egui_extras` | Immediate-mode GPU UI, zero DOM overhead, easy skinning |
| Storage | `rusqlite` (`0.43`, `bundled`, `fts5`) | Zero-dependency SQLite WAL + full-text search in one file |
| CLI & Serialization | `clap` (`derive`), `serde`, `serde_json` | Typed flags, automatic `--help`, deterministic JSON output |
| Async / Background | `std::sync::mpsc`, `rayon`, `tokio` (only if needed) | Keep UI thread non-blocking; avoid `tokio` unless doing real async I/O |
| Audio & MIDI | `cpal`, `midir`, `hound`, `symphonia` | Real-time low-latency audio/MIDI with zero C++ build pain |
| Graphics / Video | `wgpu`, `image`, `resvg` | Hardware shaders, 2.5D normal maps, crisp PNG/SVG rendering |
| Crypto & Net | `ed25519-dalek`, `blake3`, `quinn`, `ureq` | Cryptographic contract seals, fast hashing, QUIC transport, sync HTTP |

## Compile Times and Disk Hygiene

- Keep workspace crates small and cleanly separated so editing a UI panel in `*-app` never recompiles `*-core` or `rusqlite`.
- Never commit `target/`, `dist/`, `*.exe`, `*.pdb`, or `*.mcpb` (not even inside `refs/wip/*`).
- During multi-repo checks, run `cargo check` instead of `cargo build` across dozens of repos, or you will fill a 2 TB drive with `target/` folders in ten minutes.
- Split any `.rs` file before it crosses 600-800 lines. Small modules compile faster and stay readable for both humans and AI agents.
