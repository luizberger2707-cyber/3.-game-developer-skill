#!/usr/bin/env python3
"""Validate the manifest-to-scene-to-boss encounter wiring for every region."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "game"
MANIFEST = GAME / "data" / "region_manifest.json"


def node_block(scene_text: str, node_name: str) -> str:
    blocks = re.split(r"(?=^\\[node )", scene_text, flags=re.MULTILINE)
    for block in blocks:
        if re.search(r'^\\[node name="' + re.escape(node_name) + r'"(?: |\\])', block, re.MULTILINE):
            return block
    return ""


def main() -> None:
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    regions = manifest.get("regions", [])
    assert isinstance(regions, list) and regions, "Manifest must contain regions."

    region_ids: set[str] = set()
    boss_ids: set[str] = set()
    for region in regions:
        region_id = str(region.get("id", "")).strip()
        boss_id = str(region.get("boss_id", "")).strip()
        assert region_id and region_id not in region_ids, f"Missing or duplicate region id: {region_id}"
        assert boss_id and boss_id not in boss_ids, f"Missing or duplicate boss id: {boss_id}"
        region_ids.add(region_id)
        boss_ids.add(boss_id)

        region_scene = (
            GAME / "scenes" / "world.tscn"
            if region_id == "ashen"
            else GAME / "scenes" / "regions" / f"{region_id}.tscn"
        )
        assert region_scene.is_file(), f"{region_id}: missing region scene {region_scene}"
        scene_text = region_scene.read_text(encoding="utf-8")

        if region_id == "ashen":
            boss_node = node_block(scene_text, "AshenWarden")
            assert boss_node, "ashen: missing AshenWarden encounter node"
            assert boss_id in boss_node, f"ashen: AshenWarden does not reference {boss_id}"
        else:
            spawner = node_block(scene_text, "BossSpawner")
            assert spawner, f"{region_id}: missing BossSpawner node"
            configured_boss = re.search(r'^boss_id = "([^"]+)"$', spawner, re.MULTILINE)
            assert configured_boss and configured_boss.group(1) == boss_id, (
                f"{region_id}: expected BossSpawner boss_id {boss_id}, "
                f"found {configured_boss.group(1) if configured_boss else 'none'}"
            )

        boss_scene = GAME / "scenes" / "bosses" / f"{boss_id}.tscn"
        assert boss_scene.is_file(), f"{region_id}: missing boss scene {boss_scene}"
        boss_text = boss_scene.read_text(encoding="utf-8")
        assert boss_text.startswith("[gd_scene"), f"{boss_id}: invalid or empty boss scene"

    print("REGIONAL BOSS ROSTER VALIDATION: PASS")
    print(f"Regions: {len(regions)} | Unique boss IDs: {len(boss_ids)}")
    print("Every region references an existing, uniquely assigned boss encounter scene.")


if __name__ == "__main__":
    main()
