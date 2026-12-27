#!/usr/bin/env python3
"""Validate that each regional guardian grants and restores the next main-route ability."""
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


def root_script_path(scene_text: str) -> str:
    resources = {
        resource_id: path
        for path, resource_id in re.findall(
            r'^\[ext_resource type="Script" path="res://([^"]+)" id="([^"]+)"\]$',
            scene_text,
            re.MULTILINE,
        )
    }
    root = re.search(
        r'^\[node name="[^"]+" type="Node2D"[^\]]*\](.*?)(?=^\[node |\Z)',
        scene_text,
        re.MULTILINE | re.DOTALL,
    )
    if root is None:
        return ""
    reference = re.search(r'^script = ExtResource\("([^"]+)"\)$', root.group(1), re.MULTILINE)
    return resources.get(reference.group(1), "") if reference else ""


def method_body(script_text: str, method_name: str) -> str:
    match = re.search(
        rf"^func {re.escape(method_name)}\([^\n]*\).*?(?=^func |\Z)",
        script_text,
        re.MULTILINE | re.DOTALL,
    )
    return match.group(0) if match else ""


def scene_unlock_ability(scene_text: str, region_id: str) -> str:
    configured = re.search(r'^unlock_ability = "([^"]*)"$', scene_text, re.MULTILINE)
    if configured:
        return configured.group(1).strip()

    script_path = root_script_path(scene_text)
    if script_path:
        path = GAME / script_path
        if path.is_file():
            granted = re.search(
                r'RegionProgression\.unlock_ability\("([^"]+)"\)',
                path.read_text(encoding="utf-8"),
            )
            if granted:
                return granted.group(1).strip()

    if region_id == "ashen":
        progression = PROGRESSION_SCRIPT.read_text(encoding="utf-8")
        starting = re.search(r'START_ABILITIES\s*:=\s*\[([^\]]*)\]', progression)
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

    checked = 0
    for region_id in regions:
        outgoing = main_links[region_id]
        assert len(outgoing) <= 1, f"{region_id}: expected at most one forward main route"
        if not outgoing:
            continue
        expected = outgoing[0]
        assert expected and "/" not in expected, f"{region_id}: main route must name one ability"
        scene_text = region_scene(region_id).read_text(encoding="utf-8")
        actual = scene_unlock_ability(scene_text, region_id)
        assert actual == expected, (
            f"{region_id}: guardian must grant '{expected}', found '{actual or 'no ability configured'}'"
        )

        # Ashen Warden's Impulso is the starting ability, not a post-victory reward.
        if region_id == "ashen":
            progression = PROGRESSION_SCRIPT.read_text(encoding="utf-8")
            assert f'"{expected}"' in re.search(
                r'START_ABILITIES\s*:=\s*\[([^\]]*)\]', progression
            ).group(1), "Ashen's opening route ability must be granted at game start"
            checked += 1
            continue

        controller_path = root_script_path(scene_text)
        assert controller_path, f"{region_id}: scene root must reference its region controller"
        controller_file = GAME / controller_path
        assert controller_file.is_file(), f"{region_id}: missing controller script {controller_file}"
        controller = controller_file.read_text(encoding="utf-8")
        ready = method_body(controller, "_ready")
        restore = method_body(controller, "_restore_defeated_boss_state")
        defeat = method_body(controller, "_on_boss_defeated")
        assert "_restore_defeated_boss_state()" in ready and "RegionProgression.is_boss_defeated" in ready, (
            f"{region_id}: loading a defeated guardian must invoke reward recovery"
        )
        configured_reward = (
            f'RegionProgression.unlock_ability("{expected}")' in restore
            or (
                "RegionProgression.unlock_ability(unlock_ability)" in restore
                and f'unlock_ability = "{expected}"' in scene_text
            )
        )
        assert configured_reward, f"{region_id}: reload recovery must grant '{expected}'"
        live_reward = (
            f'RegionProgression.unlock_ability("{expected}")' in defeat
            or (
                "RegionProgression.unlock_ability(unlock_ability)" in defeat
                and f'unlock_ability = "{expected}"' in scene_text
            )
        )
        assert live_reward, f"{region_id}: live victory must grant '{expected}'"
        assert "if defeated_id != boss_spawner.boss_id:" in defeat, (
            f"{region_id}: reject victory signals from mismatched boss identities"
        )
        checked += 1

    print("REGIONAL BOSS ABILITY PROGRESSION VALIDATION: PASS")
    print(f"Regions checked: {checked} | Live victory and reload recovery are wired.")


if __name__ == "__main__":
    main()
