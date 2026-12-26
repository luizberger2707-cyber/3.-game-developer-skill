#!/usr/bin/env python3
"""Validate the canonical 15-region world graph against the implemented boss roster."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "game" / "data" / "region_manifest.json"
ROSTER = ROOT / "game" / "scripts" / "boss_roster.gd"


def main() -> None:
    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    roster_text = ROSTER.read_text(encoding="utf-8")
    boss_ids = set(re.findall(r'^\s*\["([a-z0-9_]+)"\s*,', roster_text, re.MULTILINE))

    regions = data["regions"]
    ids = [region["id"] for region in regions]
    assert len(regions) == 15, f"Expected 15 regions, got {len(regions)}"
    assert len(ids) == len(set(ids)), "Region IDs must be unique"
    assert data["critical_path"] == ids, "Critical path must visit every region exactly once in manifest order"

    room_total = 0
    for region in regions:
        assert 8 <= len(region["rooms"]) <= 10, f"{region['id']} has {len(region['rooms'])} rooms; expected 8-10"
        assert region["boss_id"] in boss_ids, f"Missing boss scene/roster ID {region['boss_id']}"
        assert len(region["rooms"]) == len(set(region["rooms"])), f"Duplicate room label inside {region['id']}"
        room_total += len(region["rooms"])

    region_ids = set(ids)
    edges = data["links"]
    edge_keys = set()
    for edge in edges:
        assert edge["from"] in region_ids and edge["to"] in region_ids, f"Unknown region in link: {edge}"
        assert edge["from"] != edge["to"], f"Self-link is invalid: {edge}"
        key = (edge["from"], edge["to"], edge["type"])
        assert key not in edge_keys, f"Duplicate world link: {key}"
        edge_keys.add(key)
        assert edge["type"] in {"main", "shortcut"}, f"Unknown link type: {edge['type']}"
        assert edge["gate"], f"Every link needs a gate or traversal rule: {edge}"

    main_edges = {(e["from"], e["to"]) for e in edges if e["type"] == "main"}
    for left, right in zip(data["critical_path"], data["critical_path"][1:]):
        assert (left, right) in main_edges, f"Missing critical path connection {left} -> {right}"

    # Verify all regions are reachable from the opening region through the undirected
    # world graph, so optional links cannot accidentally create isolated clusters.
    adjacency = {region_id: set() for region_id in ids}
    for edge in edges:
        adjacency[edge["from"]].add(edge["to"])
        adjacency[edge["to"]].add(edge["from"])
    visited = set()
    stack = [data["critical_path"][0]]
    while stack:
        node = stack.pop()
        if node in visited:
            continue
        visited.add(node)
        stack.extend(adjacency[node] - visited)
    assert visited == region_ids, f"Disconnected regions: {sorted(region_ids - visited)}"

    assert len(boss_ids) == 40, f"Expected 40 roster bosses, found {len(boss_ids)}"
    print("WORLD GRAPH VALIDATION: PASS")
    print(f"Regions: {len(regions)} | Rooms in room briefs: {room_total} | Boss IDs matched: {len(boss_ids)}")
    print(f"Main-route links: {len(main_edges)} | Optional/shortcut links: {sum(1 for e in edges if e['type'] == 'shortcut')}")
    print("All 15 regions are connected; the canonical critical path covers all regions once.")


if __name__ == "__main__":
    main()
