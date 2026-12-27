#!/usr/bin/env python3
"""Validate that every canonical world link is represented by matching scene gates."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "game"
MANIFEST_PATH = GAME / "data" / "region_manifest.json"


def scene_path(region_id: str) -> Path:
    if region_id == "ashen":
        return GAME / "scenes" / "world.tscn"
    return GAME / "scenes" / "regions" / f"{region_id}.tscn"


def scene_gate_targets(text: str) -> list[tuple[str, str]]:
    targets: list[tuple[str, str]] = []
    blocks = re.split(r"(?=^\[node )", text, flags=re.MULTILINE)
    for block in blocks:
        region = re.search(r'^destination_region = "([^"]+)"$', block, re.MULTILINE)
        destination = re.search(r'^destination_scene = "([^"]+)"$', block, re.MULTILINE)
        if region or destination:
            assert region and destination, "Region gate must define both destination_region and destination_scene"
            targets.append((region.group(1), destination.group(1)))
    return targets


def main() -> None:
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    regions = {str(region["id"]) for region in manifest["regions"]}
    links = {
        frozenset((str(link["from"]), str(link["to"])))
        for link in manifest["links"]
    }
    scene_targets: dict[str, set[str]] = {}

    for region_id in sorted(regions):
        path = scene_path(region_id)
        assert path.is_file(), f"{region_id}: missing scene {path}"
        text = path.read_text(encoding="utf-8")
        assert re.search(r'^\[node name="[^"]+" type="Node2D"\]$', text, re.MULTILINE), (
            f"{region_id}: scene root must be Node2D"
        )
        targets: set[str] = set()
        for destination_region, destination_scene in scene_gate_targets(text):
            assert destination_region in regions, (
                f"{region_id}: gate targets unknown region {destination_region}"
            )
            assert frozenset((region_id, destination_region)) in links, (
                f"{region_id}: gate to {destination_region} is absent from the canonical manifest"
            )
            expected_scene = (
                "res://scenes/world.tscn"
                if destination_region == "ashen"
                else f"res://scenes/regions/{destination_region}.tscn"
            )
            assert destination_scene == expected_scene, (
                f"{region_id}: gate to {destination_region} points to {destination_scene}, "
                f"expected {expected_scene}"
            )
            target_file = GAME / destination_scene.removeprefix("res://")
            assert target_file.is_file(), (
                f"{region_id}: gate to {destination_region} references missing scene {target_file}"
            )
            assert destination_region not in targets, (
                f"{region_id}: duplicate gate destination {destination_region}"
            )
            targets.add(destination_region)
        assert targets, f"{region_id}: no region gates found"
        scene_targets[region_id] = targets

    for link in manifest["links"]:
        origin = str(link["from"])
        destination = str(link["to"])
        assert destination in scene_targets[origin], (
            f"Missing forward scene gate: {origin} -> {destination}"
        )
        assert origin in scene_targets[destination], (
            f"Missing return scene gate: {destination} -> {origin}"
        )

    total_gates = sum(len(targets) for targets in scene_targets.values())
    print("REGION SCENE GRAPH VALIDATION: PASS")
    print(f"Regions: {len(regions)} | Manifest links: {len(links)} | Scene gates: {total_gates}")
    print("Every route has matching forward/return gates and valid destination scene paths.")


if __name__ == "__main__":
    main()
, text, re.MULTILINE), (
            f"{region_id}: scene root must be Node2D"
        )
        targets: set[str] = set()
        for destination_region, destination_scene in scene_gate_targets(text):
            assert destination_region in regions, (
                f"{region_id}: gate targets unknown region {destination_region}"
            )
            assert frozenset((region_id, destination_region)) in links, (
                f"{region_id}: gate to {destination_region} is absent from the canonical manifest"
            )
            expected_scene = (
                "res://scenes/world.tscn"
                if destination_region == "ashen"
                else f"res://scenes/regions/{destination_region}.tscn"
            )
            assert destination_scene == expected_scene, (
                f"{region_id}: gate to {destination_region} points to {destination_scene}, "
                f"expected {expected_scene}"
            )
            target_file = GAME / destination_scene.removeprefix("res://")
            assert target_file.is_file(), (
                f"{region_id}: gate to {destination_region} references missing scene {target_file}"
            )
            assert destination_region not in targets, (
                f"{region_id}: duplicate gate destination {destination_region}"
            )
            targets.add(destination_region)
        assert targets, f"{region_id}: no region gates found"
        scene_targets[region_id] = targets

    for link in manifest["links"]:
        origin = str(link["from"])
        destination = str(link["to"])
        assert destination in scene_targets[origin], (
            f"Missing forward scene gate: {origin} -> {destination}"
        )
        assert origin in scene_targets[destination], (
            f"Missing return scene gate: {destination} -> {origin}"
        )

    total_gates = sum(len(targets) for targets in scene_targets.values())
    print("REGION SCENE GRAPH VALIDATION: PASS")
    print(f"Regions: {len(regions)} | Manifest links: {len(links)} | Scene gates: {total_gates}")
    print("Every route has matching forward/return gates and valid destination scene paths.")


if __name__ == "__main__":
    main()
