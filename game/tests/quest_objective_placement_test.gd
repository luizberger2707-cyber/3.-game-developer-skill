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
	for npc_id in DIALOGUE.ids_for_region("emerald_forest"):
		if npc_id == "orun":
			continue
		var definition: Dictionary = QUESTS.definition(npc_id)
		expected_count += int(definition.get("target", 0))
	for child in objective_spawner.get_children():
		if child is StoryQuestObjective and not child.is_queued_for_deletion():
			actual_count += 1
			var owner: StoryNPC = npcs_by_id.get(child.npc_id)
			assert(owner != null, "Objective has no matching NPC: " + child.npc_id)
			assert(child.global_position.distance_to(owner.global_position) < 125.0,
				"Objective must be placed beside its quest NPC: " + child.npc_id)

	assert(actual_count == expected_count,
		"Expected %d nearby quest objectives, found %d" % [expected_count, actual_count])
	print("PASS: quest pickups are grouped beside their matching NPCs in the region.")
	quit(0)
