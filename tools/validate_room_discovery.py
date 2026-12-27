#!/usr/bin/env python3
"""Check that playable region scenes expose one discovery trigger per manifest room."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "game"
MANIFEST = json.loads((GAME / "data" / "region_manifest.json").read_text(encoding="utf-8"))
SCENES = {
    "ashen": GAME / "scenes" / "world.tscn",
    "emerald_forest": GAME / "scenes" / "regions" / "emerald_forest.tscn",
}


def room_zones(scene_text: str) -> dict[str, list[str]]:
    zones: dict[str, list[str]] = {}
    blocks = re.split(r"(?=^\\[node )", scene_text, flags=re.MULTILINE)
    for block in blocks:
        if 'script = ExtResource(' not in block or 'room_name = ' not in block:
            continue
        region_match = re.search(r'^region_id = "([^"]+)"$', block, re.MULTILINE)
        room_match = re.search(r'^room_name = "([^"]+)"$', block, re.MULTILINE)
        if region_match and room_match:
            zones.setdefault(region_match.group(1), []).append(room_match.group(1))
    return zones


def main() -> None:
    manifest_regions = {region["id"]: region for region in MANIFEST["regions"]}
    trigger_script = GAME / "scripts" / "room_discovery_zone.gd"
    trigger_text = trigger_script.read_text(encoding="utf-8")
    assert "extends Area2D" in trigger_text
    assert "body_entered.connect(_on_body_entered)" in trigger_text
    assert "RegionProgression.discover_room(region_id, room_name)" in trigger_text

    checked = 0
    for region_id, scene_path in SCENES.items():
        scene_text = scene_path.read_text(encoding="utf-8")
        assert "res://scripts/room_discovery_zone.gd" in scene_text, f"{region_id}: missing discovery script"
        actual = room_zones(scene_text).get(region_id, [])
        expected = manifest_regions[region_id]["rooms"]
        assert len(actual) == len(set(actual)), f"{region_id}: duplicate discovery zones"
        assert set(actual) == set(expected), (
            f"{region_id}: room trigger mismatch; missing={sorted(set(expected) - set(actual))}, "
            f"extra={sorted(set(actual) - set(expected))}"
        )
        checked += len(actual)

    print("ROOM DISCOVERY VALIDATION: PASS")
    print(f"Playable regions checked: {len(SCENES)} | Individual room triggers: {checked}")


if __name__ == "__main__":
    main()
