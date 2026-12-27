#!/usr/bin/env python3
"""Check every canonical room has one collision-backed, gap-free discovery trigger."""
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


def room_zones(scene_text: str) -> dict[str, list[dict[str, object]]]:
    zones: dict[str, list[dict[str, object]]] = {}
    blocks = re.split(r"(?=^\[node )", scene_text, flags=re.MULTILINE)
    for block in blocks:
        header = re.search(r'^\[node name="([^"]+)" type="Area2D" parent="\."\]', block, re.MULTILINE)
        if not header or "room_name = " not in block:
            continue
        region_match = re.search(r'^region_id = "([^"]+)"$', block, re.MULTILINE)
        room_match = re.search(r'^room_name = "(.*)"$', block, re.MULTILINE)
        position_match = re.search(r'^position = Vector2\(([-\d.]+), ([-\d.]+)\)$', block, re.MULTILINE)
        assert region_match and room_match and position_match, f"{header.group(1)}: incomplete trigger metadata"
        zones.setdefault(region_match.group(1), []).append({
            "node": header.group(1),
            "room": json.loads('"' + room_match.group(1) + '"'),
            "x": float(position_match.group(1)),
        })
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
        names = [str(zone["room"]) for zone in actual]
        assert len(names) == len(set(names)), f"{region_id}: duplicate discovery zones"
        assert set(names) == set(expected), (
            f"{region_id}: room trigger mismatch; missing={sorted(set(expected) - set(names))}, "
            f"extra={sorted(set(names) - set(expected))}"
        )

        blocks = re.split(r"(?=^\[node )", scene_text, flags=re.MULTILINE)
        resources = {
            match.group(1): float(match.group(2))
            for match in re.finditer(
                r'^\[sub_resource type="RectangleShape2D" id="([^"]+)"\]\nsize = Vector2\(([-\d.]+), ([-\d.]+)\)$',
                scene_text, re.MULTILINE
            )
        }
        intervals = []
        for zone in actual:
            node_name = str(zone["node"])
            child = next((block for block in blocks
                          if f'parent="{node_name}"' in block and 'type="CollisionShape2D"' in block), None)
            assert child is not None, f"{region_id}/{zone['room']}: missing CollisionShape2D"
            shape_line = next((line for line in child.splitlines() if line.startswith("shape = SubResource(")), "")
            shape_id = shape_line.removeprefix('shape = SubResource("').removesuffix('")')
            assert shape_id in resources, (
                f"{region_id}/{zone['room']}: missing valid rectangle collision resource"
            )
            width = resources[shape_id]
            intervals.append((float(zone["x"]) - width / 2, float(zone["x"]) + width / 2))

        intervals.sort()
        for left, right in zip(intervals, intervals[1:]):
            assert right[0] <= left[1] + 0.5, (
                f"{region_id}: discovery gap between x={left[1]:.1f} and x={right[0]:.1f}"
            )
        checked += len(actual)

    print("ROOM DISCOVERY VALIDATION: PASS")
    print(f"Regions checked: {len(MANIFEST['regions'])} | Individual room triggers: {checked}")
    print("Collision-backed triggers checked; horizontal discovery coverage has no gaps.")


if __name__ == "__main__":
    main()
, child, re.MULTILINE)
            assert shape and shape.group(1) in resources, (
                f"{region_id}/{zone['room']}: missing valid rectangle collision resource"
            )
            width = resources[shape.group(1)]
            intervals.append((float(zone["x"]) - width / 2, float(zone["x"]) + width / 2))

        intervals.sort()
        for left, right in zip(intervals, intervals[1:]):
            assert right[0] <= left[1] + 0.5, (
                f"{region_id}: discovery gap between x={left[1]:.1f} and x={right[0]:.1f}"
            )
        checked += len(actual)

    print("ROOM DISCOVERY VALIDATION: PASS")
    print(f"Regions checked: {len(MANIFEST['regions'])} | Individual room triggers: {checked}")
    print("Collision-backed triggers checked; horizontal discovery coverage has no gaps.")


if __name__ == "__main__":
    main()
, child, re.MULTILINE)
            assert shape and shape.group(1) in resources, (
                f"{region_id}/{zone['room']}: missing valid rectangle collision resource"
            )
            width = resources[shape.group(1)]
            intervals.append((float(zone["x"]) - width / 2, float(zone["x"]) + width / 2))

        intervals.sort()
        for left, right in zip(intervals, intervals[1:]):
            assert right[0] <= left[1] + 0.5, (
                f"{region_id}: discovery gap between x={left[1]:.1f} and x={right[0]:.1f}"
            )
        checked += len(actual)

    print("ROOM DISCOVERY VALIDATION: PASS")
    print(f"Regions checked: {len(MANIFEST['regions'])} | Individual room triggers: {checked}")
    print("Collision-backed triggers checked; horizontal discovery coverage has no gaps.")


if __name__ == "__main__":
    main()
, child, re.MULTILINE)
            assert shape and shape.group(1) in resources, (
                f"{region_id}/{zone['room']}: missing valid rectangle collision resource"
            )
            width = resources[shape.group(1)]
            intervals.append((float(zone["x"]) - width / 2, float(zone["x"]) + width / 2))

        intervals.sort()
        for left, right in zip(intervals, intervals[1:]):
            assert right[0] <= left[1] + 0.5, (
                f"{region_id}: discovery gap between x={left[1]:.1f} and x={right[0]:.1f}"
            )
        checked += len(actual)

    print("ROOM DISCOVERY VALIDATION: PASS")
    print(f"Regions checked: {len(MANIFEST['regions'])} | Individual room triggers: {checked}")
    print("Collision-backed triggers checked; horizontal discovery coverage has no gaps.")


if __name__ == "__main__":
    main()
