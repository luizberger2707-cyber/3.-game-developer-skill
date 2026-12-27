#!/usr/bin/env python3
"""Validate that each regional guardian grants the ability for the next main route."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "game"
MANIFEST = GAME / "data" / "region_manifest.json"
PROGRESSION_SCRIPT = GAME / "scripts" / "region_progression.gd"


def region_scene(region_id: str) -> Path:
    return GAME / "scenes" / "world.tscn" if region_id == "ashen" else GAME / "scenes" / "regions" / f"{region_id}.tscn"


def scene_unlock_ability(scene_text: str, region_id: str) -> str:
    # Exported values on adventure_region scenes override the script's empty default.
    configured = re.search(r'^unlock_ability = "([^"]*)"$', scene_text, re.MULTILINE)
    if configured:
        return configured.group(1).strip()

    # Legacy region scripts may grant their ability directly in victory/restoration handlers.
    script_resources = {
        resource_id: path
        for path, resource_id in re.findall(
            r'^\[ext_resource type="Script" path="res://([^"]+)" id="([^"]+)"\]$',
            scene_text,
            re.MULTILINE,
        )
    }
    root = re.search(r'^\[node name="[^"]+" type="Node2D"[^\]]*\](.*?)(?=^\[node |\Z)',
                     scene_text, re.MULTILINE | re.DOTALL)
    script_ref = re.search(r'^script = ExtResource\("([^"]+)"\)$', root.group(1), re.MULTILINE) if root else None
    if script_ref and script_ref.group(1) in script_resources:
        script_path = GAME / script_resources[script_ref.group(1)]
        if script_path.is_file():
            script_text = script_path.read_text(encoding="utf-8")
            granted = re.search(r'RegionProgression\.unlock_ability\("([^"]+)"\)', script_text)
            if granted:
                return granted.group(1).strip()

    # The opening region starts with Impulso; its first guardian does not grant it.
    if region_id == "ashen":
        progression_text = PROGRESSION_SCRIPT.read_text(encoding="utf-8")
        starting = re.search(r'START_ABILITIES\s*:=\s*\[([^\]]*)\]', progression_text)
        if starting:
            values = re.findall(r'"([^"]+)"', starting.group(1))
            if values:
                return values[0].strip()
    return ""


def main() -> None:
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    regions = {str(item["id"]): item for item in manifest.get("regions", [])}
    main_links: dict[str, list[str]] = {region_id: [] for region_id in regions}
    for link in manifest.get("links", []):
        if str(link.get("type", "")) == "main":
            main_links[str(link["from"])].append(str(link.get("gate", "")).strip())

    # Reward handlers must verify that the defeated encounter belongs to this region.
    for script_name in ("adventure_region.gd", "region_world.gd"):
        script_path = GAME / "scripts" / script_name
        assert script_path.is_file(), f"Missing regional boss handler: {script_path}"
        handler_text = script_path.read_text(encoding="utf-8")
        assert "if defeated_id != boss_spawner.boss_id:" in handler_text, (
            f"{script_name}: boss reward handler must reject mismatched boss identities"
        )

    checked = 0
    for region_id in regions:
        outgoing = main_links[region_id]
        assert len(outgoing) <= 1, f"{region_id}: expected at most one forward main route, found {len(outgoing)}"
        if not outgoing:
            continue  # The final region has no next traversal ability.
        expected = outgoing[0]
        assert expected and "/" not in expected, f"{region_id}: main route must name one traversal ability"
        path = region_scene(region_id)
        assert path.is_file(), f"{region_id}: missing scene {path}"
        actual = scene_unlock_ability(path.read_text(encoding="utf-8"), region_id)
        assert actual == expected, (
            f"{region_id}: guardian reward must unlock '{expected}', found "
            f"'{actual or 'no ability configured'}'"
        )
        checked += 1

    print("REGIONAL BOSS ABILITY PROGRESSION VALIDATION: PASS")
    print(f"Regions checked: {checked} | Each guardian grants the next main-route ability.")


if __name__ == "__main__":
    main()
