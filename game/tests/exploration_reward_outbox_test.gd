extends SceneTree

const REGION_SAVE := "user://exploration_reward_outbox_region_test.cfg"
const QUEST_SAVE := "user://exploration_reward_outbox_quest_test.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var old_region_path: String = RegionProgression.save_path
	var old_quest_path: String = QuestManager.save_path
	var old_currency: int = QuestManager.currency
	var old_inventory: Dictionary = QuestManager.inventory.duplicate(true)
	var old_receipts: Array[String] = QuestManager.applied_reward_ids.duplicate()
	var old_rooms: Dictionary = RegionProgression.discovered_rooms.duplicate(true)
	var old_milestones: Dictionary = RegionProgression.exploration_milestones.duplicate(true)
	var old_pending: Dictionary = RegionProgression.pending_exploration_rewards.duplicate(true)
	RegionProgression.save_path = REGION_SAVE
	QuestManager.save_path = QUEST_SAVE
	QuestManager.currency = 0
	QuestManager.inventory.clear()
	QuestManager.applied_reward_ids.clear()
	RegionProgression.discovered_rooms.clear()
	RegionProgression.exploration_milestones.clear()
	RegionProgression.pending_exploration_rewards.clear()
	RegionProgression.save_progress()
	QuestManager.save_progress()

	# Simulate a crash after discovery/milestone claims reach disk but before
	# the economy journal receives either reward.
	RegionProgression.discovered_rooms["ashen"] = ["Pórtico do Despertar", "Galeria das Cinzas", "Ponte Partida"]
	RegionProgression.exploration_milestones["ashen"] = [25]
	RegionProgression.pending_exploration_rewards = {
		"room:ashen:Pórtico do Despertar": {
			"kind": "room", "region_id": "ashen", "room_name": "Pórtico do Despertar", "fragments": 2
		},
		"milestone:ashen:25": {
			"kind": "milestone", "region_id": "ashen", "milestone": 25, "fragments": 5
		}
	}
	RegionProgression.save_progress()

	var restored: Variant = load("res://scripts/region_progression.gd").new()
	restored.save_path = REGION_SAVE
	root.add_child(restored)
	await process_frame
	assert(QuestManager.currency == 7,
		"Reload must deliver both the room discovery and the 25% exploration milestone rewards.")
	assert(restored.pending_exploration_rewards.is_empty(),
		"Delivered exploration rewards must be removed from the durable outbox.")
	assert(restored.exploration_milestones.get("ashen", []) == [25],
		"Recovering a reward must not reset the claimed milestone.")
	assert(not QuestManager.grant_reward_once("exploration:room:ashen:Pórtico do Despertar", 2, "", 0),
		"Room discovery reward receipts must reject duplicate delivery.")
	assert(not QuestManager.grant_reward_once("exploration:milestone:ashen:25", 5, "", 0),
		"Milestone reward receipts must reject duplicate delivery.")
	assert(QuestManager.currency == 7, "Retrying recovered exploration rewards must not duplicate fragments.")

	RegionProgression.save_path = old_region_path
	QuestManager.save_path = old_quest_path
	QuestManager.currency = old_currency
	QuestManager.inventory = old_inventory
	QuestManager.applied_reward_ids = old_receipts
	RegionProgression.discovered_rooms = old_rooms
	RegionProgression.exploration_milestones = old_milestones
	RegionProgression.pending_exploration_rewards = old_pending
	if FileAccess.file_exists(REGION_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(REGION_SAVE))
	if FileAccess.file_exists(QUEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(QUEST_SAVE))
	print("PASS: room and milestone rewards recover after interrupted delivery without duplication.")
	quit(0)
