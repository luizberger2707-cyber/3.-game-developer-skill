extends SceneTree

const ObjectiveScene = preload("res://scenes/quest_objective.tscn")
const OBJECTIVE_SAVE := "user://elyndra_quest_objectives.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	QuestManager.quest_states.clear()
	QuestManager.currency = 0
	QuestManager.inventory.clear()
	QuestManager.save_progress()

	var objective_config := ConfigFile.new()
	objective_config.set_value("collected", "maera_999", false)
	for evidence_index in range(7001, 7004):
		objective_config.set_value("collected", "maera_" + str(evidence_index), false)
	assert(objective_config.save(OBJECTIVE_SAVE) == OK)

	var quest_events: Array[String] = []
	var objective_events: Array[String] = []
	QuestManager.quest_updated.connect(func(quest_id: String, status: String) -> void:
		quest_events.append(quest_id + ":" + status)
	)
	QuestManager.objective_updated.connect(func(quest_id: String, objective_id: String, current: int, required: int) -> void:
		objective_events.append("%s:%s:%d/%d" % [quest_id, objective_id, current, required])
	)
	assert(QuestManager.start_quest("maera"), "Maera's journal quest should start.")
	assert(quest_events.has("maera:active"), "Starting a quest should emit a HUD-friendly status event.")
	var objective: StoryQuestObjective = ObjectiveScene.instantiate()
	objective.npc_id = "maera"
	objective.objective_index = 999
	root.add_child(objective)
	await process_frame

	var player := Area2D.new()
	player.add_to_group("player")
	root.add_child(player)
	objective._on_body_entered(player)

	var state := QuestManager.get_quest_state("maera")
	assert(int(state.objectives.field_evidence.current) == 1,
		"Collecting active evidence must award exactly one journal progress.")
	assert(objective_events == ["maera:field_evidence:1/3"],
		"Collecting evidence should emit the updated objective count for the journal HUD.")
	var saved := ConfigFile.new()
	assert(saved.load(OBJECTIVE_SAVE) == OK)
	assert(bool(saved.get_value("collected", "maera_999", false)),
		"Collected evidence must be persisted.")
	assert(objective.taken, "Collected evidence should enter its one-shot feedback state.")
	assert(not objective.monitoring, "Collected evidence must disable further overlap events.")
	assert(objective.visual.color == StoryQuestObjective.evidence_color_for_npc("maera"),
		"Each NPC evidence pickup should use its assigned identity color.")
	assert(StoryQuestObjective.evidence_color_for_npc("maera") != StoryQuestObjective.evidence_color_for_npc("talo"),
		"Different NPCs should receive distinguishable evidence colors.")
	assert(objective.glow.color.a > 0.0 and objective.glow.color.a < objective.visual.color.a,
		"Evidence glow should remain translucent behind the collectible.")
	assert(objective.has_node("CollectionFeedback"), "Collection should identify whose evidence was found.")

	var duplicate: StoryQuestObjective = ObjectiveScene.instantiate()
	duplicate.npc_id = "maera"
	duplicate.objective_index = 999
	root.add_child(duplicate)
	await process_frame
	assert(duplicate.is_queued_for_deletion(),
		"Collected evidence must not respawn after reload.")
	assert(objective.is_inside_tree(), "Collection feedback should remain visible briefly before the pickup disappears.")

	# Evidence touched before accepting a quest must remain available.
	QuestManager.quest_states.erase("talo")
	QuestManager.save_progress()
	var inactive: StoryQuestObjective = ObjectiveScene.instantiate()
	inactive.npc_id = "talo"
	inactive.objective_index = 998
	root.add_child(inactive)
	await process_frame
	inactive._on_body_entered(player)
	var inactive_save := ConfigFile.new()
	assert(inactive_save.load(OBJECTIVE_SAVE) == OK)
	assert(not bool(inactive_save.get_value("collected", "talo_998", false)),
		"An inactive quest must not consume its evidence.")
	assert(QuestManager.start_quest("talo"),
		"Talo's quest should be startable after the NPC conversation.")

	var accepted: StoryQuestObjective = ObjectiveScene.instantiate()
	accepted.npc_id = "talo"
	accepted.objective_index = 998
	root.add_child(accepted)
	await process_frame
	accepted._on_body_entered(player)
	assert(int(QuestManager.get_quest_state("talo").objectives.field_evidence.current) == 1,
		"Evidence should award progress after quest acceptance.")
	var accepted_save := ConfigFile.new()
	assert(accepted_save.load(OBJECTIVE_SAVE) == OK)
	assert(bool(accepted_save.get_value("collected", "talo_998", false)),
		"Accepted evidence must be persisted.")

	# Verify the same acceptance, turn-in, and epilogue flow used by NPCs.
	QuestManager.quest_states.erase("maera")
	QuestManager.save_progress()
	var npc := StoryNPC.new()
	npc.npc_id = "maera"
	assert(not npc.interact().is_empty(), "NPC should introduce the quest.")
	assert(npc.dialogue_state == 1)
	assert(not npc.interact().is_empty(), "NPC should offer the quest.")
	assert(npc.dialogue_state == 3, "Accepting the quest should activate it.")
	# Complete the quest through real world evidence pickups, not a synthetic event.
	for evidence_index in range(7001, 7004):
		var evidence: StoryQuestObjective = ObjectiveScene.instantiate()
		evidence.npc_id = "maera"
		evidence.objective_index = evidence_index
		root.add_child(evidence)
		await process_frame
		evidence._on_body_entered(player)
		assert(evidence.taken, "A valid active-quest evidence pickup should be collected.")
	assert(int(QuestManager.get_quest_state("maera").objectives.field_evidence.current) == 3,
		"Three real evidence pickups should complete Maera's journal objective.")
	assert(quest_events.has("maera:ready_to_claim"),
		"Completing all objectives should emit the ready-to-claim HUD state.")
	var completion_line := npc.interact()
	assert(not completion_line.is_empty())
	assert(npc.dialogue_state == 4, "Returning with enough evidence should claim the reward.")
	assert(QuestManager.get_quest_status("maera") == "completed",
		"NPC turn-in should mark the journal quest complete.")
	assert(quest_events.has("maera:completed"),
		"Claiming the reward should emit the completed HUD state.")
	var epilogue_line := npc.interact()
	assert(not epilogue_line.is_empty())
	assert(npc.dialogue_state == 5, "The next interaction should unlock the epilogue.")
	npc.free()

	print("PASS: journal evidence persistence, inactive rollback, duplicate prevention, NPC turn-in, and epilogue flow.")
	quit(0)
