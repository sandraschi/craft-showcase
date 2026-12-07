# 10. Packaging, Naked-PC Installs, and Release Engineering

Shipping source code on GitHub is only half the job. A real user on a fresh Windows PC without Rust, Python, Git, or admin rights should be able to download and run your CraftApp in sixty seconds.

![VMCraft Multi-Hypervisor Workstation](screenshots/10_packaging_vmcraft.png)

## Release Asset Checklist

Attach these exact artifacts to every GitHub Release tag (`vX.Y.Z`):

1. **Plain executables** (`<app>.exe`, `<app>-mcp.exe` / `<app>-cli.exe`): Never ship zip-only releases. Power users and automated installers want direct binaries.
2. **Per-user NSIS installer** (`<app>-<version>-setup.exe`): Installs into `%LOCALAPPDATA%\Programs\<app>`, creates Start Menu shortcuts, adds the CLI to user `PATH`, and requires **zero administrator rights**.
3. **Anthropic `.mcpb` bundle** (`<app>-v<version>.mcpb`): One-click Claude Desktop extension package.
4. **Dual-format Owner's Manual** (`<app>-manual-v<version>.pdf` + `<app>-manual-v<version>.epub`).
5. **`SHA256SUMS.txt`**: Verified automatically by `install-from-release.ps1`.

## One-Command Naked-PC Install

Every CraftApp ships `scripts/install-craft.ps1` (and optionally `scripts/install-from-release.ps1`) so a user or coding agent can install the app, add it to `PATH`, and wire MCP into Cursor, Claude Desktop, Antigravity, or OpenCode in one command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\install-craft.ps1 -RegisterClients
```

## Windows Release Traps Worth Knowing Early

- **Running MCP Binary Locks**: If Antigravity or Claude Desktop currently holds `<app>-mcp.exe` open from `target\release\`, `cargo build --release` fails with `os error 5 (Access Denied)`. Build releases with a clean `$env:CARGO_TARGET_DIR = "<repo>\target-release"` and delete `target-release` right after uploading.
- **SmartScreen Honesty**: Unsigned executables trigger Windows SmartScreen on first run. State this plainly in your Install section instead of pretending it will not happen.
- **Stay Below `1.0.0`**: Keep versions at `0.x.y` until Tier 2 tests pass AND you have used the app yourself for a full week without hitting rough edges.
