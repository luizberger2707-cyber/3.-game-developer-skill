#!/usr/bin/env python3
"""Static regression checks for the in-game world map lifecycle."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "game"
errors: list[str] = []

def check(condition: bool, message: str) -> None:
    if not condition:
        errors.append(message)

for relative in ("scripts/world.gd", "scripts/region_world.gd"):
    source_path = GAME / relative
    if not source_path.is_file():
        errors.append(f"Missing world controller: {relative}")
        continue
    source = source_path.read_text(encoding="utf-8")
    count = source.count('preload("res://scripts/world_map_overlay.gd").new()')
    check(count == 1, f"{relative} must instantiate exactly one map overlay (found {count})")
    check("add_child(map_overlay)" in source, f"{relative} must attach its map overlay")

overlay_path = GAME / "scripts/world_map_overlay.gd"
if overlay_path.is_file():
    overlay = overlay_path.read_text(encoding="utf-8")
    check("process_mode = Node.PROCESS_MODE_ALWAYS" in overlay,
          "Map overlay must process input while gameplay is paused")
    check("get_tree().paused = open" in overlay,
          "Opening/closing the map must synchronize the pause state")
    check("event.keycode == KEY_ESCAPE" in overlay,
          "Escape must be supported as a map close shortcut")
    check('const MAP_ACTION := "world_map"' in overlay,
          "Map toggle must use the configurable world_map input action")
else:
    errors.append("Missing world map overlay script")

project = (GAME / "project.godot").read_text(encoding="utf-8")
check("world_map={" in project, "Project input map must define world_map")

if errors:
    print("World map integration validation failed:")
    for error in errors:
        print(f" - {error}")
    sys.exit(1)

print("PASS: one map overlay per world controller, pause-safe input, close shortcut and configurable action.")
