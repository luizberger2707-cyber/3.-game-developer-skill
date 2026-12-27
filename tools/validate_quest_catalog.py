#!/usr/bin/env python3
"""Validate quest catalog structure, references, and prerequisite graph."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "game" / "data" / "quest_catalog.json"
MANIFEST = ROOT / "game" / "data" / "region_manifest.json"
ROSTER = ROOT / "game" / "scripts" / "boss_roster.gd"
ALLOWED_EVENT_TYPES = {"enemy", "room", "boss", "npc_objective", "secret_cache"}


def main() -> None:
    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    roster_text = ROSTER.read_text(encoding="utf-8")
    quests = catalog.get("quests")
    assert isinstance(quests, dict), "Quest catalog must contain a quest object"
    assert len(quests) >= 28, f"Expected at least 28 questlines, found {len(quests)}"

    region_rooms = {
        region["id"]: set(region["rooms"])
        for region in manifest["regions"]
    }
    region_ids = set(region_rooms)
    boss_ids = set(re.findall(r'^\s*\["([a-z0-9_]+)"\s*,', roster_text, re.MULTILINE))
    objective_total = 0

    for quest_id, quest in quests.items():
        assert re.fullmatch(r"[a-z0-9_]+", quest_id), f"Invalid quest ID: {quest_id}"
        assert isinstance(quest.get("name"), str) and quest["name"].strip(), f"{quest_id}: missing name"
        assert isinstance(quest.get("giver"), str) and quest["giver"].strip(), f"{quest_id}: missing quest giver"
        region_id = quest.get("region")
        if region_id is not None:
            assert region_id in region_ids, f"{quest_id}: unknown region {region_id}"

        prerequisites = quest.get("prerequisites", [])
        assert isinstance(prerequisites, list), f"{quest_id}: prerequisites must be a list"
        assert len(prerequisites) == len(set(prerequisites)), f"{quest_id}: duplicate prerequisites"
        for prerequisite in prerequisites:
            assert prerequisite in quests, f"{quest_id}: missing prerequisite {prerequisite}"
            assert prerequisite != quest_id, f"{quest_id}: cannot depend on itself"

        objectives = quest.get("objectives")
        assert isinstance(objectives, list) and objectives, f"{quest_id}: at least one objective is required"
        objective_ids: set[str] = set()
        for objective in objectives:
            objective_total += 1
            objective_id = str(objective.get("id", "")).strip()
            event = str(objective.get("event", "")).strip()
            description = str(objective.get("description", "")).strip()
            required = objective.get("required")
            assert objective_id, f"{quest_id}: objective without ID"
            assert objective_id not in objective_ids, f"{quest_id}: duplicate objective ID {objective_id}"
            objective_ids.add(objective_id)
            assert description, f"{quest_id}/{objective_id}: missing description"
            assert isinstance(required, int) and required > 0, f"{quest_id}/{objective_id}: required must be positive"
            parts = event.split(":")
            assert parts[0] in ALLOWED_EVENT_TYPES, f"{quest_id}/{objective_id}: unsupported event {event}"
            if parts[0] == "room":
                assert len(parts) == 3, f"{quest_id}/{objective_id}: room event must be room:region:room"
                room_region, room_name = parts[1], parts[2]
                assert room_region in region_rooms, f"{quest_id}/{objective_id}: unknown room region {room_region}"
                assert room_name in region_rooms[room_region], f"{quest_id}/{objective_id}: unknown room {room_name}"
            elif parts[0] == "boss":
                assert len(parts) == 2 and parts[1] in boss_ids, f"{quest_id}/{objective_id}: unknown boss event {event}"
            elif parts[0] == "enemy":
                assert len(parts) == 2 and parts[1], f"{quest_id}/{objective_id}: malformed event {event}"
            elif parts[0] == "npc_objective":
                assert len(parts) == 2 and parts[1], f"{quest_id}/{objective_id}: malformed event {event}"
                assert parts[1] == quest["giver"], (
                    f"{quest_id}/{objective_id}: NPC objective target {parts[1]} does not match giver {quest['giver']}"
                )
            else:
                assert len(parts) == 1, f"{quest_id}/{objective_id}: malformed secret-cache event {event}"

        reward = quest.get("reward", {})
        assert isinstance(reward, dict), f"{quest_id}: reward must be an object"
        currency = reward.get("currency", 0)
        assert isinstance(currency, int) and currency >= 0, f"{quest_id}: invalid currency reward"
        items = reward.get("items", [])
        assert isinstance(items, list) and all(isinstance(item, str) and item.strip() for item in items), (
            f"{quest_id}: reward items must be non-empty strings"
        )

    # Detect dependency cycles before they can make questlines permanently unavailable.
    visiting: set[str] = set()
    visited: set[str] = set()

    def visit(quest_id: str) -> None:
        if quest_id in visiting:
            raise AssertionError(f"Quest prerequisite cycle includes {quest_id}")
        if quest_id in visited:
            return
        visiting.add(quest_id)
        for prerequisite in quests[quest_id].get("prerequisites", []):
            visit(prerequisite)
        visiting.remove(quest_id)
        visited.add(quest_id)

    for quest_id in quests:
        visit(quest_id)

    print("QUEST CATALOG VALIDATION: PASS")
    print(f"Questlines: {len(quests)} | Objectives: {objective_total} | Boss references: {len(boss_ids)}")
    print("All regions, room targets, rewards, prerequisites, and dependency chains are valid.")


if __name__ == "__main__":
    main()
