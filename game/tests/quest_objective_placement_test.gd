extends SceneTree

const NPC_SPAWNER := preload("res://scripts/npc_region_spawner.gd")
const OBJECTIVE_SPAWNER := preload("res://scripts/quest_objective_spawner.gd")
const DIALOGUE := preload("res://scripts/npc_dialogue_catalog.gd")
const QUESTS := preload("res://scripts/story_quest_registry.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var region := Node2D.new()
	root.add_child(region)

	var npc_spawner: NPCRegionSpawner = NPC_SPAWNER.new()
	npc_spawner.region_id = "emerald_forest"
	npc_spawner.spacing = 145.0
	npc_spawner.position = Vector2(-720.0, 340.0)
	region.add_child(npc_spawner)

	var objective_spawner: QuestObjectiveSpawner = OBJECTIVE_SPAWNER.new()
	objective_spawner.region_id = "emerald_forest"
	region.add_child(objective_spawner)
	await process_frame

	var npcs_by_id: Dictionary = {}
	for child in npc_spawner.get_children():
		if child is StoryNPC:
			npcs_by_id[child.npc_id] = child

	var expected_count := 0
	var actual_count := 0
	var occupied_positions: Array[Vector2] = []
	for npc_id in DIALOGUE.ids_for_region("emerald_forest"):
		if npc_id == "orun" or npc_id == "aru":
			continue
		var definition: Dictionary = QUESTS.definition(npc_id)
		expected_count += int(definition.get("target", 0))
	for child in objective_spawner.get_children():
		if child is StoryQuestObjective and not child.is_queued_for_deletion():
			actual_count += 1
			assert(npcs_by_id.has(child.npc_id), "Objective has no matching NPC: " + child.npc_id)
			assert(child.global_position.x >= -900.0 and child.global_position.x <= 900.0,
				"Quest evidence must stay inside the playable region bounds.")
			for previous_position in occupied_positions:
				assert(child.global_position.distance_to(previous_position) > 1.0,
					"Quest evidence should not spawn on top of another pickup.")
			occupied_positions.append(child.global_position)

	assert(actual_count == expected_count,
		"Expected %d collectible quest objectives, found %d" % [expected_count, actual_count])
	print("PASS: NPC quest evidence is distributed across the playable region.")
	quit(0)
