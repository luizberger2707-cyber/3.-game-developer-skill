#!/usr/bin/env python3
"""Check every canonical room has exactly one discovery trigger in its playable scene."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "game"
MANIFEST = json.loads((GAME / "data" / "region_manifest.json").read_text(encoding="utf-8"))


def scene_for(region_id: str) -> Path:
    if region_id == "ashen":
        return GAME / "scenes" / "world.tscn"
    if region_id == "emerald_forest":
        return GAME / "scenes" / "regions" / "emerald_forest.tscn"
    return GAME / "scenes" / "regions" / f"{region_id}.tscn"


def room_zones(scene_text: str) -> dict[str, list[str]]:
    zones: dict[str, list[str]] = {}
    blocks = re.split(r"(?=^\\[node )", scene_text, flags=re.MULTILINE)
    for block in blocks:
        if 'script = ExtResource(' not in block or 'room_name = ' not in block:
            continue
        region_match = re.search(r'^region_id = "([^"]+)"$', block, re.MULTILINE)
        room_match = re.search(r'^room_name = "((?:[^"\\\\]|\\\\.)*)"$', block, re.MULTILINE)
        if region_match and room_match:
            room_name = json.loads('"' + room_match.group(1) + '"')
            zones.setdefault(region_match.group(1), []).append(room_name)
    return zones


def main() -> None:
    trigger_script = GAME / "scripts" / "room_discovery_zone.gd"
    trigger_text = trigger_script.read_text(encoding="utf-8")
    assert "extends Area2D" in trigger_text
    assert "body_entered.connect(_on_body_entered)" in trigger_text
    assert "RegionProgression.discover_room(region_id, room_name)" in trigger_text

    checked = 0
    for region in MANIFEST["regions"]:
        region_id = region["id"]
        scene_path = scene_for(region_id)
        assert scene_path.is_file(), f"{region_id}: missing scene {scene_path}"
        scene_text = scene_path.read_text(encoding="utf-8")
        assert "res://scripts/room_discovery_zone.gd" in scene_text, f"{region_id}: missing discovery script"
        actual = room_zones(scene_text).get(region_id, [])
        expected = region["rooms"]
        assert len(actual) == len(set(actual)), f"{region_id}: duplicate discovery zones"
        assert set(actual) == set(expected), (
            f"{region_id}: room trigger mismatch; missing={sorted(set(expected) - set(actual))}, "
            f"extra={sorted(set(actual) - set(expected))}"
        )
        checked += len(actual)

    print("ROOM DISCOVERY VALIDATION: PASS")
    print(f"Regions checked: {len(MANIFEST['regions'])} | Individual room triggers: {checked}")


if __name__ == "__main__":
    main()
