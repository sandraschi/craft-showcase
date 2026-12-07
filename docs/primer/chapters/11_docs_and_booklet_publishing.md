# 11. Documentation Stacks and Automated PDF + EPUB 3 Manuals

Nobody wants to wade through a 900-line README leporello, and almost nobody reads fifteen separate Markdown files in a GitHub browser tab. Giving every nontrivial CraftApp a crisp root README plus an automatically built **A5 PDF** and **reflowable EPUB 3** turns documentation into a real product differentiator.

![GISCraft Clean-Room Desktop GIS](screenshots/11_booklets_giscraft.png)

## The Two-Layer README Stack

- **Root `README.md` (~70-130 lines)**: Friendly one-paragraph pitch, prominent **EPUB 3 + A5 PDF** download callout at the top, 2-4 real screenshots, 3-line Quick Start, honest Feature Matrix, and a clean link table to focused sub-guides under `docs/`.
- **Modular `docs/` Sub-READMEs**: One focused Markdown file per domain or workbench (`docs/01_...md` through `docs/08_...md`, or `docs/workbenches/01..15`), each illustrated with its matching UI screenshot.

## Automated Window Screenshots + Native DesignCraft Layout

1. **Live Screenshot Capture**: Use Windows `EnumWindows` (filtering for `IsWindowVisible` and width > 300 to skip hidden helper windows) + `PrintWindow(hwnd, hdc, PW_RENDERFULLCONTENT)` to capture hardware-accelerated `egui` windows cleanly in three seconds.
2. **DesignCraft A5 PDF**: `scripts/build_booklet.py` compiles the Markdown stack and matched inline screenshots into a native Storytold DesignCraft `.designcraft` project and print-ready A5 PDF in ~3 seconds, enforcing WCAG AAA cover contrast (`#F1F5F9` on `#101622`) and `caret: true` + `edit.selectAll` before styling multi-paragraph frames.
3. **Parallel Reflowable EPUB 3**: `scripts/epub_booklet_builder.py` uses pure Python stdlib (`zipfile`, `html`, `xml.etree.ElementTree`) -- zero `pandoc` or `calibre` needed -- to emit a validated EPUB 3 with Apple Books display options, light/dark CSS, embedded DesignCraft cover, full Markdown tables/code blocks, and inline chapter screenshots.

## Author Centrally, Vendor Into Public Repos

Keep your canonical builder in one place so improvements propagate cleanly, and sync vendored copies (`scripts/build_booklet.py` + `scripts/epub_booklet_builder.py`) into each public repo. Never embed links to private repositories inside public READMEs, scripts, or PDF back covers.
