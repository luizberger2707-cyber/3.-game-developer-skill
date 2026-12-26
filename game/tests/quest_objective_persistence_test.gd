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


	# An objective touched before its quest is accepted must not be consumed.
	var inactive: StoryQuestObjective = ObjectiveScene.instantiate()
	inactive.npc_id = "talo"
	inactive.objective_index = 998
	root.add_child(inactive)
	await process_frame
	inactive._on_body_entered(player)
	var inactive_save := ConfigFile.new()
	assert(inactive_save.load(OBJECTIVE_SAVE) == OK)
	assert(not bool(inactive_save.get_value("collected", "talo_998", false)), "An inactive quest must not consume its objective")
	assert(QuestRegistry.start("talo"), "The quest should be startable after the initial interaction")

	var accepted: StoryQuestObjective = ObjectiveScene.instantiate()
	accepted.npc_id = "talo"
	accepted.objective_index = 998
	root.add_child(accepted)
	await process_frame
	accepted._on_body_entered(player)
	assert(QuestRegistry.status("talo").progress == 1, "The objective should award progress after the quest is accepted")
	var accepted_save := ConfigFile.new()
	assert(accepted_save.load(OBJECTIVE_SAVE) == OK)
	assert(bool(accepted_save.get_value("collected", "talo_998", false)), "Accepted objective must be persisted")

	print("PASS: quest objective persistence, inactive rollback and duplicate prevention.")
	quit(0)
