# 12. Field-Tested Pitfalls and the CraftApp Launch Checklist

Every rule in this primer came from a real bug we hit and fixed across fifteen shipped CraftApps. Keep this short list nearby when reviewing a PR or cutting a release.

![WikiCraft Knowledge Base Studio](screenshots/12_checklist_wikicraft.png)

## Eight Pitfalls We Already Paid For

1. **Red or dark-amber text on dark backgrounds**: Looks dramatic in a color picker, fails readability instantly on a cover or laptop screen. Stick to white (`#FFFFFF`) and light slate (`#F1F5F9`) on dark slate (`#101622`).
2. **Silent fake success on offline peers**: Returning HTTP 200 or empty arrays when a hardware bridge or database is down hides bugs for weeks. Return explicit `live: false`, `source: studio-fixture`, or `not_implemented`.
3. **Monolith 2,500-line `main.rs` files**: Slow to compile, painful to review, and expensive for AI agents to read. Split into submodules (`ui/`, `pages/`, `store/`, `commands/`) before any file crosses 600-800 lines.
4. **Zip-only GitHub Releases**: Forces users and install scripts through extra unpacking steps. Always upload plain `.exe` files alongside your NSIS installer, `.mcpb`, `.pdf`, and `.epub`.
5. **Private-repo 404 leaks**: Copying internal docs paths into public READMEs or PDF back covers gives external readers dead links. Vendor self-contained scripts into public repos.
6. **Capturing `MainWindowHandle` on `winit`/`egui`**: Often grabs a 0x0 helper window on Windows. Enumerate visible top-level windows with `width > 300` and capture with `PW_RENDERFULLCONTENT`.
7. **Unverified release gates**: A build script that exits `0` without running `--smoke` and `cargo test --workspace` will eventually ship a broken binary.
8. **Blind multi-repo sweeps**: Never modify more than 10 files in a single batch without per-repo verification and backups.

## One-Page New CraftApp Launch Checklist

- [ ] Passed the 5-part Admission Gate (not a duplicate mode; scope and non-goals written).
- [ ] Workspace split into L1 (`*-core`), L2 (`*-mcp`), L3 (`*-app`) with `#![forbid(unsafe_code)]`.
- [ ] SQLite WAL + `foreign_keys = ON` + `busy_timeout = 5000`; zero cloud lock-in.
- [ ] Universal 8-menu bar, 5-item Help Suite (`Ctrl+K`, `F1`), `Ctrl+Wheel` zoom, WCAG 2+ light/dark themes.
- [ ] MCP `2026-07-28` stdio clean on stdout, confirm gates on mutating/physical ops, bundled `SKILL.md` resources.
- [ ] `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, `cargo test --workspace` (>= 20 T1 / >= 50 T2), and `--smoke` green.
- [ ] Friendly ~90-line root `README.md` with honest Feature Matrix + modular `docs/` sub-READMEs + real UI screenshots.
- [ ] Vendored `scripts/build_booklet.py` + `epub_booklet_builder.py`; generated and visually QA'd A5 PDF + EPUB 3.
- [ ] GitHub Release with plain `.exe`s, per-user NSIS installer, `.mcpb`, `.pdf`, `.epub`, and `SHA256SUMS.txt`.
