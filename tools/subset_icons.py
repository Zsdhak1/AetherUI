#!/usr/bin/env python3
"""Subset Material Symbols Rounded icon fonts and generate IconCodepoints.h."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path
from typing import Dict, List, Tuple

from fontTools import subset
from fontTools.ttLib import TTFont

# Curated high-value desktop & console icons (144 icons, within 120-150).
# Includes all required core navigation, action, status, media, hardware,
# windowing, and developer console icons.
CURATED_ICONS: List[str] = [
    # Required core & navigation
    "home",
    "search",
    "settings",
    "close",
    "check",
    "add",
    "remove",
    "edit",
    "delete",
    "refresh",
    "menu",
    "more_vert",
    "more_horiz",
    "chevron_left",
    "chevron_right",
    "expand_more",
    "expand_less",
    "arrow_back",
    "arrow_forward",
    "arrow_upward",
    "arrow_downward",
    # Status & feedback
    "info",
    "warning",
    "error",
    "check_circle",
    "cancel",
    "help",
    "visibility",
    "visibility_off",
    # Theme & customization
    "dark_mode",
    "light_mode",
    "contrast",
    "palette",
    "tune",
    # Workspace, console & files
    "dashboard",
    "widgets",
    "terminal",
    "code",
    "folder",
    "description",
    "content_copy",
    "save",
    "download",
    "upload",
    # Media & audio
    "play_arrow",
    "pause",
    "stop",
    "skip_next",
    "skip_previous",
    "volume_up",
    "volume_off",
    # Connectivity & hardware
    "wifi",
    "wifi_off",
    "bluetooth",
    "lan",
    "sensors",
    "memory",
    "speed",
    "bolt",
    # Security & account
    "shield",
    "lock",
    "lock_open",
    "person",
    "notifications",
    # Organization & views
    "star",
    "favorite",
    "filter_list",
    "sort",
    "view_list",
    "grid_view",
    "splitscreen",
    "open_in_new",
    "fullscreen",
    "fullscreen_exit",
    "zoom_in",
    "zoom_out",
    # Tools, input & system
    "bug_report",
    "build",
    "auto_awesome",
    "layers",
    "format_size",
    "touch_app",
    "keyboard",
    "mouse",
    "timer",
    "history",
    "sync",
    "cloud_done",
    "cloud_off",
    "power_settings_new",
    "restart_alt",
    "flag",
    "bookmark",
    "tag",
    "label",
    # Additional curated desktop & console icons
    "account_circle",
    "apps",
    "arrow_drop_down",
    "arrow_drop_up",
    "article",
    "attach_file",
    "backspace",
    "battery_full",
    "block",
    "cached",
    "calendar_today",
    "check_box",
    "check_box_outline_blank",
    "clear_all",
    "cloud_download",
    "cloud_upload",
    "computer",
    "content_cut",
    "content_paste",
    "create_new_folder",
    "data_object",
    "database",
    "desktop_windows",
    "devices",
    "dns",
    "dock_to_left",
    "dock_to_right",
    "done_all",
    "drag_indicator",
    "extension",
    "file_open",
    "folder_open",
    "hub",
    "indeterminate_check_box",
    "key",
    "link",
    "logout",
    "minimize",
    "monitor_heart",
    "notifications_off",
    "print",
    "push_pin",
    "radio_button_checked",
    "radio_button_unchecked",
    "redo",
    "security",
    "sliders",
    "storage",
    "swap_horiz",
    "swap_vert",
    "task_alt",
    "toggle_off",
    "toggle_on",
    "undo",
    "view_sidebar",
]


def to_pascal_case(snake_name: str) -> str:
    return "".join(part.capitalize() for part in snake_name.split("_") if part)


def decode_escape(literal: str) -> int:
    if literal.startswith(r"\u") and len(literal) == 6:
        return int(literal[2:], 16)
    if literal.startswith(r"\U") and len(literal) == 10:
        return int(literal[2:], 16)
    if len(literal) == 1:
        return ord(literal)
    raise ValueError(f"Unsupported escape literal in icon_code.inl: {literal!r}")


def parse_icon_code_inl(inl_path: Path) -> Dict[str, int]:
    text = inl_path.read_text(encoding="utf-8")
    mapping: Dict[str, int] = {}
    for match in re.finditer(r'CODE\(\s*([^,\s]+)\s*,\s*"([^"]+)"\s*\)', text):
        name, raw_code = match.group(1), match.group(2)
        mapping[name] = decode_escape(raw_code)
    return mapping


def subset_font(src_ttf: Path, dst_ttf: Path, codepoints: List[int]) -> None:
    dst_ttf.parent.mkdir(parents=True, exist_ok=True)
    options = subset.Options()
    options.name_IDs = ["*"]
    options.name_languages = ["*"]
    options.layout_features = ["*"]
    options.drop_tables = []

    font = subset.load_font(str(src_ttf), options)
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=codepoints)
    subsetter.subset(font)
    subset.save_font(font, str(dst_ttf), options)


def verify_font_cmap(ttf_path: Path, icons: List[Tuple[str, str, int]]) -> int:
    font = TTFont(str(ttf_path))
    cmap = font.getBestCmap()
    if cmap is None:
        raise RuntimeError(f"No cmap found in {ttf_path}")
    missing = [
        (pascal, snake, hex(cp))
        for pascal, snake, cp in icons
        if cp not in cmap or not cmap[cp]
    ]
    if missing:
        raise RuntimeError(f"Missing glyphs in {ttf_path}: {missing}")
    glyph_count = len(font.getGlyphOrder())
    font.close()
    return glyph_count


def write_icon_header(header_path: Path, icons: List[Tuple[str, str, int]]) -> None:
    header_path.parent.mkdir(parents=True, exist_ok=True)
    lines = [
        "#pragma once",
        "// Auto-generated by tools/subset_icons.py",
        "#define AETHER_ICON_LIST(X) \\",
    ]
    for idx, (pascal, snake, cp) in enumerate(icons):
        suffix = " \\" if idx < len(icons) - 1 else ""
        lines.append(f'    X({pascal}, "{snake}", 0x{cp:04x}){suffix}')
    lines.append("")
    header_path.write_text("\n".join(lines), encoding="utf-8")


def main() -> int:
    aether_root = Path(__file__).resolve().parent.parent
    workspace_root = aether_root.parent
    qml_mat_root = (
        workspace_root
        / "Scompetition"
        / "build"
        / "references"
        / "QmlMaterial"
    )

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--icon-inl",
        type=Path,
        default=qml_mat_root / "include" / "qml_material" / "token" / "icon_code.inl",
    )
    parser.add_argument(
        "--fill0-ttf",
        type=Path,
        default=qml_mat_root / "assets" / "MaterialSymbolsRounded.wght_400.opsz_24.fill_0.ttf",
    )
    parser.add_argument(
        "--fill1-ttf",
        type=Path,
        default=qml_mat_root / "assets" / "MaterialSymbolsRounded.wght_400.opsz_24.fill_1.ttf",
    )
    args = parser.parse_args()

    # Deduplicate while preserving order
    unique_names = list(dict.fromkeys(CURATED_ICONS))
    code_map = parse_icon_code_inl(args.icon_inl)

    missing_names = [name for name in unique_names if name not in code_map]
    if missing_names:
        print(f"ERROR: Icons missing from {args.icon_inl}: {missing_names}", file=sys.stderr)
        return 1

    icons: List[Tuple[str, str, int]] = []
    seen_pascal = set()
    for name in unique_names:
        pascal = to_pascal_case(name)
        if pascal in seen_pascal:
            print(f"ERROR: Duplicate PascalCase icon name: {pascal}", file=sys.stderr)
            return 1
        seen_pascal.add(pascal)
        icons.append((pascal, name, code_map[name]))

    codepoints = [cp for _, _, cp in icons]

    out_outline = aether_root / "src" / "Aether" / "UI" / "assets" / "MaterialSymbolsRounded-Subset.ttf"
    out_filled = aether_root / "src" / "Aether" / "UI" / "assets" / "MaterialSymbolsRounded-Filled-Subset.ttf"
    out_header = aether_root / "src" / "Aether" / "UI" / "cpp" / "IconCodepoints.h"

    subset_font(args.fill0_ttf, out_outline, codepoints)
    subset_font(args.fill1_ttf, out_filled, codepoints)
    write_icon_header(out_header, icons)

    outline_glyphs = verify_font_cmap(out_outline, icons)
    filled_glyphs = verify_font_cmap(out_filled, icons)

    print(f"Icon count: {len(icons)}")
    print(f"Header: {out_header}")
    print(
        f"Outline subset: {out_outline} "
        f"({out_outline.stat().st_size} bytes, {outline_glyphs} glyphs)"
    )
    print(
        f"Filled subset:  {out_filled} "
        f"({out_filled.stat().st_size} bytes, {filled_glyphs} glyphs)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
