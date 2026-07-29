#!/usr/bin/env python3
"""Temporary visual test for reviewing a terminal color palette."""

RESET = "\033[0m"

print("\nNORMAL AND BRIGHT FOREGROUNDS")
names = ["Black", "Red", "Green", "Yellow", "Blue", "Magenta", "Cyan", "White"]
for i, name in enumerate(names):
    normal = 30 + i
    bright = 90 + i
    print(
        f"{name:8} "
        f"\033[{normal}m normal text ███████ {RESET}  "
        f"\033[{bright}m bright text ███████ {RESET}"
    )

print("\nNORMAL AND BRIGHT BACKGROUNDS")
for i, name in enumerate(names):
    normal = 40 + i
    bright = 100 + i
    print(
        f"{name:8} "
        f"\033[{normal}m  foreground on normal  {RESET}  "
        f"\033[{bright}m  foreground on bright  {RESET}"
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

print("\nTRUE-COLOR THEME ACCENTS")
colors = [
    ("Red", "f85552"),
    ("Orange", "f57d26"),
    ("Yellow", "dfa000"),
    ("Green", "8da101"),
    ("Aqua", "35a77c"),
    ("Blue", "3a94c5"),
    ("Purple", "df69ba"),
]
for name, value in colors:
    r, g, b = (int(value[i : i + 2], 16) for i in (0, 2, 4))
    print(f"\033[38;2;{r};{g};{b}m████ {name:8} sample text  #{value}{RESET}")

print("\nLINK")
print("\033]8;;https://example.com\033\\https://example.com\033]8;;\033\\")

print("\nAlso check the terminal's actual cursor and select some text with the mouse.\n")
