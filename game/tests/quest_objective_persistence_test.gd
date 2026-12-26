extends SceneTree

const QuestRegistry = preload("res://scripts/story_quest_registry.gd")
const ObjectiveScene = preload("res://scenes/quest_objective.tscn")
const OBJECTIVE_SAVE := "user://elyndra_quest_objectives.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# Isolate this regression case from a player's existing local save.
	var quest_config := ConfigFile.new()
	quest_config.set_value("quests", "maera.state", "active")
	quest_config.set_value("quests", "maera.progress", 0)
	assert(quest_config.save(QuestRegistry.SAVE_PATH) == OK)

	var objective_config := ConfigFile.new()
	objective_config.set_value("collected", "maera_999", false)
	assert(objective_config.save(OBJECTIVE_SAVE) == OK)

	var objective: StoryQuestObjective = ObjectiveScene.instantiate()
	objective.npc_id = "maera"
	objective.objective_index = 999
	root.add_child(objective)
	await process_frame

	var player := Area2D.new()
	player.add_to_group("player")
	root.add_child(player)
	objective._on_body_entered(player)

	assert(QuestRegistry.status("maera").progress == 1, "Collecting an active objective must award exactly one progress")
	var saved := ConfigFile.new()
	assert(saved.load(OBJECTIVE_SAVE) == OK)
	assert(bool(saved.get_value("collected", "maera_999", false)), "Collected objective must be persisted")

	var duplicate: StoryQuestObjective = ObjectiveScene.instantiate()
	duplicate.npc_id = "maera"
	duplicate.objective_index = 999
	root.add_child(duplicate)
	await process_frame
	assert(duplicate.is_queued_for_deletion(), "A collected objective must not respawn after reload")

	print("PASS: quest objective collection persists and cannot award duplicate progress after reload.")
	quit(0)
