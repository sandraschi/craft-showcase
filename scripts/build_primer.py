#!/usr/bin/env python3
"""Build 'CraftApp Making: An Illustrated Primer' (28-page DesignCraft A5 PDF + EPUB 3).

Usage:
  uv run python scripts/build_primer.py
  uv run python scripts/build_primer.py --epub-only
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from epub_booklet_builder import build_epub

DC_CLI = Path(r"C:\Program Files\DesignCraft\designcraft-cli.exe")
REPO = Path(__file__).resolve().parent.parent
PRIMER_DIR = REPO / "docs" / "primer"
CHAPTERS_DIR = PRIMER_DIR / "chapters"
SHOTS_DIR = PRIMER_DIR / "screenshots"
OUT_DIR = PRIMER_DIR / "booklet"
WEB_DL_DIR = REPO / "web" / "downloads"

W = 420.0  # A5 width in pt
H = 595.0  # A5 height in pt
M = 28.0  # Margin in pt

TITLE = "CraftApp Making: An Illustrated Primer"
SHORT_TITLE = "CRAFTAPP MAKING"
SUBTITLE = "AN ILLUSTRATED PRIMER"
VERSION = "1.0"
TAGLINE = (
    "Concentrated field notes on building fast, local-first, pure-Rust desktop apps "
    "with egui, SQLite WAL, MCP 2026-07-28, and the Storytold ArtCraft harness."
)


def clean_md(text: str) -> str:
    text = re.sub(r"!\[[^\]]*\]\([^)]+\)", "", text)
    text = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", text)
    text = re.sub(r"`([^`]+)`", r"\1", text)
    text = re.sub(r"\*\*([^*]+)\*\*", r"\1", text)
    text = re.sub(r"(?<!\*)\*([^*]+)\*(?!\*)", r"\1", text)
    text = text.replace("**", "")
    return re.sub(r"\s+", " ", text).strip()


def trim_lines(text: str, limit: int) -> str:
    if len(text) <= limit:
        return text
    cut = text[:limit]
    nl = cut.rfind("\n")
    if nl >= limit // 2:
        return cut[:nl].rstrip()
    dot = cut.rfind(". ")
    if dot >= limit // 2:
        return cut[: dot + 1].rstrip()
    sp = cut.rfind(" ")
    return (cut[:sp] if sp > 20 else cut).rstrip(" ,;-|/")


def parse_chapter(md_path: Path, shot: Path | None) -> dict:
    raw = md_path.read_text(encoding="utf-8")
    title = md_path.stem
    sections: list[tuple[str, list[str]]] = []
    intro: list[str] = []
    code_blocks: list[str] = []
    bullets: list[str] = []
    cur_sec: str | None = None
    cur_lines: list[str] = []
    in_code = False
    cur_code: list[str] = []

    for line in raw.splitlines():
        s = line.strip()
        if s.startswith("```"):
            if in_code:
                code_blocks.append("\n".join(cur_code))
                cur_code = []
                in_code = False
            else:
                in_code = True
            continue
        if in_code:
            cur_code.append(line)
            continue
        if not s or s.startswith("!["):
            continue
        if s.startswith("# "):
            title = clean_md(s[2:])
            continue
        if s.startswith("## "):
            if cur_sec is not None:
                sections.append((cur_sec, cur_lines))
            cur_sec = clean_md(s[3:])
            cur_lines = []
            continue
        if s.startswith("|"):
            if not re.match(r"^\|[\s:|-]+\|?$", s):
                cells = [clean_md(c) for c in s.strip("|").split("|")]
                cur_lines.append(" | ".join(cells))
            continue
        c = clean_md(s)
        if not c:
            continue
        if s.startswith(("- ", "* ")) or re.match(r"^\d+\.\s+", s):
            b_clean = re.sub(r"^([-*]|\d+\.)\s+", "", c)
            bullets.append(b_clean)
            cur_lines.append(f"- {b_clean}")
        elif cur_sec is None:
            intro.append(c)
        else:
            cur_lines.append(c)

    if cur_sec is not None:
        sections.append((cur_sec, cur_lines))

    return {
        "title": title,
        "file": md_path.name,
        "raw_md": raw,
        "shot": shot,
        "intro": "\n\n".join(intro),
        "sections": sections,
        "code": code_blocks[0] if code_blocks else "",
        "bullets": bullets,
    }


def add_rect(steps: list, spread: int, rect: list[float], swatch: str) -> None:
    steps.append({"command": "frame.create", "params": {"spread": spread, "rect": rect, "content": "unassigned"}})
    steps.append({"command": "object.fill", "params": {"swatch": swatch}})


def add_text(steps: list, spread: int, rect: list[float], text: str, style_name: str) -> None:
    steps.append(
        {
            "command": "frame.create",
            "params": {"spread": spread, "rect": rect, "content": "text", "text": text, "caret": True},
        }
    )
    steps.append({"command": "edit.selectAll", "params": {}})
    steps.append({"command": "style.paragraph.apply", "params": {"name": style_name, "clearOverrides": True}})


def add_image(steps: list, spread: int, rect: list[float], img_path: Path | None) -> None:
    if img_path is None or not img_path.exists():
        return
    steps.append({"command": "place.load", "params": {"path": str(img_path), "embed": True}})
    steps.append({"command": "place.drop", "params": {"spread": spread, "x": rect[0], "y": rect[1], "rect": rect}})


def build_designcraft_steps(chapters: list[dict], cover_img: Path, shots: list[Path]) -> list[dict]:
    # Cover + TOC + Visual Fleet Tour + 2 pages per chapter (24) + Back Cover = 28 pages
    total_pages = 3 + (len(chapters) * 2) + 1
    steps: list[dict] = [
        {
            "command": "file.new",
            "params": {
                "intent": "print",
                "units": "points",
                "width": W,
                "height": H,
                "pages": total_pages,
                "facingPages": False,
                "margins": M,
                "title": TITLE,
            },
        },
        {"command": "swatch.create", "params": {"name": "Obsidian", "color": "#101622"}},
        {"command": "swatch.create", "params": {"name": "WarmAmber", "color": "#F59E0B"}},
        {"command": "swatch.create", "params": {"name": "CoverCream", "color": "#F1F5F9"}},
        {"command": "swatch.create", "params": {"name": "SoftCream", "color": "#F5F2EA"}},
        {"command": "swatch.create", "params": {"name": "TintCyan", "color": "#EBF5FB"}},
        {"command": "swatch.create", "params": {"name": "InkDark", "color": "#141A26"}},
        {"command": "swatch.create", "params": {"name": "MutedSlate", "color": "#4B5563"}},
        {
            "command": "style.paragraph.create",
            "params": {
                "name": "CoverTitle",
                "chars": {
                    "fontFamily": "Segoe UI",
                    "fontStyle": "Bold",
                    "size": 24,
                    "leading": {"kind": "points", "value": 28},
                    "fill": "[Paper]",
                },
            },
        },
        {
            "command": "style.paragraph.create",
            "params": {
                "name": "CoverSub",
                "chars": {
                    "fontFamily": "Segoe UI",
                    "size": 10.2,
                    "leading": {"kind": "points", "value": 14.5},
                    "fill": "CoverCream",
                },
            },
        },
        {
            "command": "style.paragraph.create",
            "params": {
                "name": "PageHeader",
                "chars": {
                    "fontFamily": "Segoe UI",
                    "fontStyle": "Bold",
                    "size": 12.2,
                    "leading": {"kind": "points", "value": 15.5},
                    "fill": "[Paper]",
                },
            },
        },
        {
            "command": "style.paragraph.create",
            "params": {
                "name": "BodyText",
                "chars": {
                    "fontFamily": "Segoe UI",
                    "size": 8.6,
                    "leading": {"kind": "points", "value": 12.2},
                    "fill": "InkDark",
                },
            },
        },
        {
            "command": "style.paragraph.create",
            "params": {
                "name": "CodeText",
                "chars": {
                    "fontFamily": "Consolas",
                    "size": 7.4,
                    "leading": {"kind": "points", "value": 10.2},
                    "fill": "InkDark",
                },
            },
        },
        {
            "command": "style.paragraph.create",
            "params": {
                "name": "CalloutText",
                "chars": {
                    "fontFamily": "Segoe UI",
                    "size": 8.0,
                    "leading": {"kind": "points", "value": 11.2},
                    "fill": "InkDark",
                },
            },
        },
        {
            "command": "style.paragraph.create",
            "params": {
                "name": "FooterText",
                "chars": {
                    "fontFamily": "Segoe UI",
                    "size": 7.4,
                    "leading": {"kind": "points", "value": 9.8},
                    "fill": "MutedSlate",
                },
            },
        },
    ]

    # Page 1: Cover
    add_rect(steps, 0, [0, 0, W, 200], "Obsidian")
    add_rect(steps, 0, [0, 200, W, 206], "WarmAmber")
    add_text(steps, 0, [M, 32, W - M, 102], f"{SHORT_TITLE}\n{SUBTITLE}", "CoverTitle")
    add_text(steps, 0, [M, 112, W - M, 188], TAGLINE, "CoverSub")
    add_image(steps, 0, [M, 222, W - M, 488], cover_img)
    add_text(
        steps,
        0,
        [M, 512, W - M, 566],
        f"Edition {VERSION}  |  github.com/sandraschi/craft-showcase\n"
        "Typeset natively with Storytold DesignCraft  |  Parallel EPUB 3 edition available",
        "FooterText",
    )

    # Page 2: Table of Contents
    add_rect(steps, 1, [0, 0, W, 52], "Obsidian")
    add_rect(steps, 1, [0, 52, W, 56], "WarmAmber")
    add_text(steps, 1, [M, 15, W - M, 44], "TABLE OF CONTENTS", "PageHeader")
    toc = ["1. Cover", "2. Table of Contents", "3. Fleet Visual Tour"]
    for idx, ch in enumerate(chapters):
        pnum = 4 + idx * 2
        toc.append(f"{pnum:2d}. {ch['title']}")
    toc.append(f"{4 + len(chapters) * 2}. Back Cover & Resources")
    add_text(steps, 1, [M, 70, W - M, 405], "\n".join(toc), "BodyText")
    add_rect(steps, 1, [M, 420, W - M, 542], "SoftCream")
    add_text(
        steps,
        1,
        [M + 10, 430, W - M - 10, 534],
        "ABOUT THIS PRIMER\n"
        "Written from the trenches of building and shipping 15+ pure-Rust CraftApps "
        "(SynthCraft, DJCraft, SMBCraft, CelCraft, BoardCraft, GISCraft, MagpieCraft, "
        "MakerCraft, RobotCraft, VMCraft, DatabaseCraft, WikiCraft, DevCraft, RSICraft, OrganCraft).\n"
        "Every pattern here is running in production code today.",
        "CalloutText",
    )
    add_text(steps, 1, [M, 560, W - M, 580], f"{TITLE}  |  Page 2", "FooterText")

    # Page 3: Fleet Visual Tour (4 flagship screenshots)
    add_rect(steps, 2, [0, 0, W, 52], "Obsidian")
    add_rect(steps, 2, [0, 52, W, 56], "WarmAmber")
    add_text(steps, 2, [M, 15, W - M, 44], "FLEET VISUAL TOUR", "PageHeader")
    boxes = [
        ([M, 74, 202, 244], [M, 248, 202, 268]),
        ([218, 74, W - M, 244], [218, 248, W - M, 268]),
        ([M, 290, 202, 460], [M, 464, 202, 484]),
        ([218, 290, W - M, 460], [218, 464, W - M, 484]),
    ]
    tour_shots = [shots[0], shots[1], shots[5], shots[2]] if len(shots) >= 6 else shots[:4]
    tour_caps = ["SynthCraft (Eurorack + Organ)", "SMBCraft (16-App Backoffice)", "DJCraft (LCARS Skin)", "CelCraft (Animation Studio)"]
    for shot, cap, (irect, crect) in zip(tour_shots, tour_caps, boxes, strict=False):
        add_image(steps, 2, irect, shot)
        add_text(steps, 2, crect, cap, "FooterText")
    add_text(steps, 2, [M, 560, W - M, 580], f"{TITLE}  |  Page 3", "FooterText")

    # Chapters: 2 full A5 pages per chapter
    sp = 3
    for ch in chapters:
        # Page A: Illustrated Chapter Opener
        add_rect(steps, sp, [0, 0, W, 52], "Obsidian")
        add_rect(steps, sp, [0, 52, W, 56], "WarmAmber")
        add_text(steps, sp, [M, 14, W - M, 46], ch["title"].upper()[:58], "PageHeader")
        add_image(steps, sp, [M, 66, W - M, 242], ch["shot"])
        if ch["shot"] is not None:
            cap = f"Figure: {ch['shot'].stem.replace('_', ' ').title()}"
            add_text(steps, sp, [M, 246, W - M, 260], cap, "FooterText")

        sec0_text = ""
        if ch["sections"]:
            s_title, s_lines = ch["sections"][0]
            sec0_text = f"\n\n{s_title.upper()}\n" + "\n".join(s_lines[:6])
        page_a_body = trim_lines(ch["intro"] + sec0_text, 1020)
        add_text(steps, sp, [M, 266, W - M, 548], page_a_body, "BodyText")
        add_text(steps, sp, [M, 560, W - M, 580], f"{TITLE}  |  Page {sp + 1}", "FooterText")
        sp += 1

        # Page B: Deep Technical Patterns + Code/Table + Key Takeaways
        add_rect(steps, sp, [0, 0, W, 42], "Obsidian")
        add_rect(steps, sp, [0, 42, W, 45], "WarmAmber")
        add_text(steps, sp, [M, 12, W - M, 36], f"{ch['title'].upper()[:48]} (CONT.)", "PageHeader")

        rem_parts: list[str] = []
        for s_title, s_lines in ch["sections"][1:]:
            rem_parts.append(f"{s_title.upper()}\n" + "\n".join(s_lines[:7]))
        rem_body = "\n\n".join(rem_parts)

        if ch["code"]:
            add_text(steps, sp, [M, 58, W - M, 285], trim_lines(rem_body, 820), "BodyText")
            add_rect(steps, sp, [M, 294, W - M, 412], "SoftCream")
            add_text(steps, sp, [M + 8, 302, W - M - 8, 406], trim_lines(ch["code"], 560), "CodeText")
            add_rect(steps, sp, [M, 422, W - M, 546], "TintCyan")
            tk = "KEY TAKEAWAYS\n" + "\n".join(f"- {trim_lines(b, 110)}" for b in ch["bullets"][:5])
            add_text(steps, sp, [M + 10, 430, W - M - 10, 540], trim_lines(tk, 520), "CalloutText")
        else:
            add_text(steps, sp, [M, 58, W - M, 365], trim_lines(rem_body, 1120), "BodyText")
            add_rect(steps, sp, [M, 376, W - M, 546], "TintCyan")
            tk = "KEY TAKEAWAYS\n" + "\n".join(f"- {trim_lines(b, 115)}" for b in ch["bullets"][:7])
            add_text(steps, sp, [M + 10, 384, W - M - 10, 540], trim_lines(tk, 720), "CalloutText")

        add_text(steps, sp, [M, 560, W - M, 580], f"{TITLE}  |  Page {sp + 1}", "FooterText")
        sp += 1

    # Back Cover
    add_rect(steps, sp, [0, 0, W, H], "Obsidian")
    add_rect(steps, sp, [0, 0, W, 8], "WarmAmber")
    add_rect(steps, sp, [0, H - 8, W, H], "WarmAmber")
    add_text(steps, sp, [M, 128, W - M, 200], f"{SHORT_TITLE}\n{SUBTITLE}", "CoverTitle")
    add_text(
        steps,
        sp,
        [M, 218, W - M, 440],
        f"{TAGLINE}\n\n"
        "Source, Live WASM Demos & EPUB 3 Edition:\n"
        "  https://github.com/sandraschi/craft-showcase\n\n"
        "CraftApp Fleet:\n"
        "  https://github.com/sandraschi\n\n"
        "Typeset natively with Storytold DesignCraft.",
        "CoverSub",
    )
    return steps


def main() -> None:
    parser = argparse.ArgumentParser(description="Build CraftApp Making Illustrated Primer (PDF + EPUB 3)")
    parser.add_argument("--epub-only", action="store_true", help="Build only the EPUB 3 edition")
    args = parser.parse_args()

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    WEB_DL_DIR.mkdir(parents=True, exist_ok=True)

    md_files = sorted(CHAPTERS_DIR.glob("*.md"))
    shot_files = sorted(SHOTS_DIR.glob("*.png"))
    chapters: list[dict] = []
    for idx, md_path in enumerate(md_files):
        prefix = md_path.name[:3]
        matched = next((s for s in shot_files if s.name.startswith(prefix)), shot_files[idx] if idx < len(shot_files) else None)
        chapters.append(parse_chapter(md_path, matched))

    cover_img = PRIMER_DIR / "cover_collage.png"
    out_dc = OUT_DIR / "craftapp-making-illustrated-primer.designcraft"
    out_pdf = OUT_DIR / "craftapp-making-illustrated-primer.pdf"
    out_epub = OUT_DIR / "craftapp-making-illustrated-primer.epub"
    out_thumb = OUT_DIR / "cover_preview.png"

    if not args.epub_only:
        if not DC_CLI.exists():
            raise SystemExit(f"Storytold DesignCraft CLI not found at {DC_CLI}")
        steps = build_designcraft_steps(chapters, cover_img, shot_files)
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8") as tf:
            json.dump(steps, tf, indent=2)
            script_path = Path(tf.name)
        try:
            res = subprocess.run(  # noqa: S603
                [str(DC_CLI), "script", str(script_path), "--save", str(out_dc), "--export", str(out_pdf)],
                capture_output=True,
                text=True,
            )
            if res.returncode != 0:
                print("STDOUT:", res.stdout)
                print("STDERR:", res.stderr)
                raise SystemExit(res.returncode)
        finally:
            script_path.unlink(missing_ok=True)
        subprocess.run([str(DC_CLI), "thumbnail", str(out_dc), str(out_thumb), "1200"], check=True)  # noqa: S603
        shutil.copy2(out_pdf, WEB_DL_DIR / out_pdf.name)

    epub_cover = out_thumb if out_thumb.exists() else cover_img
    build_epub(out_epub, "craft-showcase", TITLE, TAGLINE, VERSION, chapters, epub_cover, shot_files)
    shutil.copy2(out_epub, WEB_DL_DIR / out_epub.name)

    print(
        f"Built {TITLE} ({len(chapters)} chapters, {3 + len(chapters) * 2 + 1} A5 pages): "
        f"{out_pdf.name} ({out_pdf.stat().st_size:,} B), {out_epub.name} ({out_epub.stat().st_size:,} B)"
    )


if __name__ == "__main__":
    main()
