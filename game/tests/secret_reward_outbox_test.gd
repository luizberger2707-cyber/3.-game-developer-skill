extends SceneTree

const REGION_SAVE := "user://secret_reward_outbox_region_test.cfg"
const QUEST_SAVE := "user://secret_reward_outbox_quest_test.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var old_region_path: String = RegionProgression.save_path
	var old_quest_path: String = QuestManager.save_path
	var old_pending: Dictionary = RegionProgression.pending_secret_rewards.duplicate(true)
	var old_secrets: Array[String] = RegionProgression.discovered_secrets.duplicate()
	var old_currency: int = QuestManager.currency
	var old_inventory: Dictionary = QuestManager.inventory.duplicate(true)
	var old_receipts: Array[String] = QuestManager.applied_reward_ids.duplicate()
	RegionProgression.save_path = REGION_SAVE
	QuestManager.save_path = QUEST_SAVE
	RegionProgression.pending_secret_rewards.clear()
	RegionProgression.discovered_secrets.clear()
	QuestManager.currency = 0
	QuestManager.inventory.clear()
	QuestManager.applied_reward_ids.clear()
	QuestManager.save_progress()
	RegionProgression.pending_secret_rewards["outbox_secret"] = {
		"currency": 13,
		"item_id": "outbox_relic"
	}
	RegionProgression.discovered_secrets.append("outbox_secret")
	RegionProgression.save_progress()

	# Simulate a restart after the discovery was saved but before its reward
	# reached the quest/economy journal.
	var restored_region: Variant = load("res://scripts/region_progression.gd").new()
	restored_region.save_path = REGION_SAVE
	root.add_child(restored_region)
	await process_frame
	assert(QuestManager.currency == 13, "A pending cache reward should be delivered after loading.")
	assert(int(QuestManager.inventory.get("outbox_relic", 0)) == 1,
		"The pending cache relic should be delivered exactly once.")
	assert(restored_region.pending_secret_rewards.is_empty(),
		"Successfully delivered rewards should be removed from the pending outbox.")

	# Replaying the same reward ID must not grant a second copy.
	assert(not QuestManager.grant_reward_once("secret_cache:outbox_secret", 13, "outbox_relic", 1),
		"A previously committed reward receipt must reject duplicate delivery.")
	assert(QuestManager.currency == 13 and int(QuestManager.inventory.get("outbox_relic", 0)) == 1,
		"Retrying a delivered reward must not duplicate currency or inventory.")
	var saved_quest := ConfigFile.new()
	assert(saved_quest.load(QUEST_SAVE) == OK, "The reward receipt must be durable.")
	assert(saved_quest.get_value("economy", "applied_reward_ids", []).has("secret_cache:outbox_secret"),
		"The journal must persist the idempotency receipt alongside the reward.")

	RegionProgression.save_path = old_region_path
	QuestManager.save_path = old_quest_path
	RegionProgression.pending_secret_rewards = old_pending
	RegionProgression.discovered_secrets = old_secrets
	QuestManager.currency = old_currency
	QuestManager.inventory = old_inventory
	QuestManager.applied_reward_ids = old_receipts
	if FileAccess.file_exists(REGION_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(REGION_SAVE))
	if FileAccess.file_exists(QUEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(QUEST_SAVE))
	print("PASS: secret cache rewards survive interrupted delivery and reject duplicate retries.")
	quit(0)
