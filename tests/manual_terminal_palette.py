#!/usr/bin/env python3
"""Visual test for reviewing a terminal and theme-pack palette."""

import argparse
import json
import os
from pathlib import Path

RESET = "\033[0m"


def load_pack(pack_arg: str | None) -> dict:
    packs_dir = Path(__file__).resolve().parent.parent / "packs"
    if pack_arg:
        candidate = Path(pack_arg).expanduser()
        colors_file = candidate / "colors.json" if candidate.is_dir() else candidate
        if not colors_file.is_file():
            colors_file = packs_dir / pack_arg / "colors.json"
    else:
        config_home = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
        current_file = config_home / "theme/current"
        if not current_file.is_file():
            raise SystemExit(f"No pack given and {current_file} does not exist")
        colors_file = packs_dir / current_file.read_text().strip() / "colors.json"

    if not colors_file.is_file():
        raise SystemExit(f"Theme pack not found: {colors_file}")
    with colors_file.open() as file:
        return json.load(file)


def resolve(pack: dict, group: str, role: str) -> str:
    palette_key = pack[group][role]
    return pack["palette"][palette_key].lstrip("#")


parser = argparse.ArgumentParser(
    description="Display terminal colors and semantic colors from a theme pack."
)
parser.add_argument(
    "pack",
    nargs="?",
    help="pack ID, pack directory, or colors.json (defaults to the current pack)",
)
args = parser.parse_args()
pack = load_pack(args.pack)

print("\nNORMAL AND BRIGHT FOREGROUNDS")
names = ["Black", "Red", "Green", "Yellow", "Blue", "Magenta", "Cyan", "White"]
for i, name in enumerate(names):
    normal = 30 + i
    bright = 90 + i
    # A dark theme's background is commonly its ANSI black. Give that one
    # foreground swatch an ANSI white background rather than testing black on
    # the same black; bright black remains useful against the default background.
    normal_background = ";107" if i == 0 else ""
    print(
        f"{name:8} "
        f"\033[{normal}{normal_background}m normal text ███████ {RESET}  "
        f"\033[{bright}m bright text ███████ {RESET}"
    )

print("\nNORMAL AND BRIGHT BACKGROUNDS")
for i, name in enumerate(names):
    normal = 40 + i
    bright = 100 + i
    # A light theme's default foreground is its ANSI black, so leaving it in
    # place on a black swatch tests black-on-black rather than the background.
    # Use ANSI white there and ANSI black on the remaining backgrounds.
    foreground = 97 if i == 0 else 30
    print(
        f"{name:8} "
        f"\033[{foreground};{normal}m  contrasting text on normal  {RESET}  "
        f"\033[{foreground};{bright}m  contrasting text on bright  {RESET}"
    )

print("\nTEXT STYLES")
print("Regular:   sample text")
print(f"Bold:      \033[1m sample text {RESET}")
print(f"Dim:       \033[2m sample text {RESET}")
print(f"Italic:    \033[3m sample text {RESET}")
print(f"Underline: \033[4m sample text {RESET}")
print(f"Reverse:   \033[7m sample text {RESET}")

print("\nCOMMON COMBINATIONS")
pairs = [
    ("Error", 31),
    ("Success", 32),
    ("Warning", 33),
    ("Link/info", 34),
    ("Accent", 35),
    ("Secondary info", 36),
    ("Muted/ordinary", 37),
]
for label, color in pairs:
    print(
        f"\033[{color}m● {label:16} "
        f"Example message and symbols: + - ! ? → ✓ ✗{RESET}"
    )

print("\n256-COLOR EXTENSIONS")
print(f"Index 16: \033[38;5;16m████████ sample text{RESET}")
print(f"Index 17: \033[38;5;17m████████ sample text{RESET}")

print(f"\nTRUE-COLOR SEMANTIC COLORS — {pack['name']}")
semantic_colors = [
    ("Error", "diag", "error"),
    ("Warning", "diag", "warning"),
    ("Success", "diag", "ok"),
    ("Info", "diag", "info"),
    ("Hint", "diag", "hint"),
    ("Accent", "chrome", "accent"),
    ("Alt accent", "chrome", "accent_alt"),
    ("Author", "chrome", "author"),
]
for label, group, role in semantic_colors:
    value = resolve(pack, group, role)
    r, g, b = (int(value[i : i + 2], 16) for i in (0, 2, 4))
    print(f"\033[38;2;{r};{g};{b}m████ {label:10} sample text  #{value}{RESET}")

print("\nLINK")
print("\033]8;;https://example.com\033\\https://example.com\033]8;;\033\\")

print("\nAlso check the terminal's actual cursor and select some text with the mouse.\n")
