extends SceneTree

const QUEST_SAVE := "user://quest_reward_signal_test.cfg"
const REGION_SAVE := "user://quest_reward_region_test.cfg"
const TEST_QUEST := "quest_reward_signal_regression"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var original_catalog: Dictionary = QuestManager.catalog.duplicate(true)
	var original_states: Dictionary = QuestManager.quest_states.duplicate(true)
	var original_currency: int = QuestManager.currency
	var original_inventory: Dictionary = QuestManager.inventory.duplicate(true)
	var original_quest_save: String = QuestManager.save_path
	var original_region_save: String = RegionProgression.save_path
	var original_abilities: Array[String] = RegionProgression.unlocked_abilities.duplicate()

	QuestManager.save_path = QUEST_SAVE
	RegionProgression.save_path = REGION_SAVE
	QuestManager.catalog = original_catalog.duplicate(true)
	var definitions: Dictionary = QuestManager.catalog.get("quests", {})
	definitions[TEST_QUEST] = {
		"giver": "",
		"prerequisites": [],
		"objectives": [],
		"reward": {
			"currency": 17,
			"items": ["quest_relic_alpha", "quest_relic_beta"],
			"abilities": ["Quest Test Traversal"]
		}
	}
	QuestManager.catalog["quests"] = definitions
	QuestManager.quest_states.clear()
	QuestManager.quest_states[TEST_QUEST] = {"status": "ready_to_claim", "objectives": {}}
	QuestManager.currency = 0
	QuestManager.inventory.clear()
	RegionProgression.unlocked_abilities = RegionProgression.START_ABILITIES.duplicate()

	var inventory_events: Array[String] = []
	var currency_events: Array[int] = []
	var inventory_event_statuses: Array[String] = []
	QuestManager.inventory_changed.connect(func(item_id: String, amount: int, total: int) -> void:
		inventory_events.append("%s:%d:%d" % [item_id, amount, total])
		inventory_event_statuses.append(QuestManager.get_quest_status(TEST_QUEST))
	)
	QuestManager.currency_changed.connect(func(total: int) -> void:
		currency_events.append(total)
	)

	assert(QuestManager.claim_quest(TEST_QUEST), "A completed quest should grant its reward.")
	assert(inventory_events == [
		"quest_relic_alpha:1:1",
		"quest_relic_beta:1:1"
	], "Every quest item reward must notify the live inventory UI.")
	assert(inventory_event_statuses == ["completed", "completed"],
		"Reward listeners must only run after the completed state and rewards are committed.")
	var committed_save := ConfigFile.new()
	assert(committed_save.load(QUEST_SAVE) == OK, "The claimed quest should be persisted.")
	var committed_states: Dictionary = committed_save.get_value("quests", "states", {})
	assert(str(committed_states.get(TEST_QUEST, {}).get("status", "")) == "completed",
		"The journal save must atomically include the completed state.")
	assert(int(committed_save.get_value("economy", "currency", 0)) == 17,
		"The same journal save must include the currency reward.")
	var committed_inventory: Dictionary = committed_save.get_value("economy", "inventory", {})
	assert(int(committed_inventory.get("quest_relic_alpha", 0)) == 1,
		"The same journal save must include item rewards.")
	assert(QuestManager.currency == 17 and currency_events == [17],
		"Quest currency should be awarded and announced exactly once.")
	assert(RegionProgression.unlocked_abilities.has("Quest Test Traversal"),
		"Ability rewards should unlock through the world progression service.")
	assert(not QuestManager.claim_quest(TEST_QUEST),
		"A completed quest reward must not be claimable a second time.")
	assert(inventory_events.size() == 2 and currency_events.size() == 1,
		"Repeated claims must not duplicate item or currency notifications.")

	# A legacy NPC save must not leak progress into a newer follow-up quest
	# from the same giver. Nima's old progress belongs only to her first quest.
	var legacy_save_existed := FileAccess.file_exists(StoryQuestRegistry.SAVE_PATH)
	var legacy_save_backup := FileAccess.get_file_as_string(StoryQuestRegistry.SAVE_PATH) if legacy_save_existed else ""
	var legacy_config := ConfigFile.new()
	legacy_config.set_value("quests", "nima.state", "active")
	legacy_config.set_value("quests", "nima.progress", 2)
	assert(legacy_config.save(StoryQuestRegistry.SAVE_PATH) == OK,
		"Regression setup should create an isolated legacy NPC quest save.")
	QuestManager.quest_states.clear()
	QuestManager._migrate_legacy_progress()
	assert(int(QuestManager.get_quest_state("nima").objectives.field_evidence.current) == 2,
		"Legacy Nima evidence should migrate into Nima's original quest.")
	assert(not QuestManager.quest_states.has("mapa_dos_escondidos"),
		"Legacy Nima evidence must not pre-complete the later secret atlas quest.")
	if legacy_save_existed:
		var restore_legacy := FileAccess.open(StoryQuestRegistry.SAVE_PATH, FileAccess.WRITE)
		assert(restore_legacy != null, "Legacy quest save should be restorable after the test.")
		restore_legacy.store_string(legacy_save_backup)
		restore_legacy.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(StoryQuestRegistry.SAVE_PATH))

	QuestManager.catalog = original_catalog
	QuestManager.quest_states = original_states
	QuestManager.currency = original_currency
	QuestManager.inventory = original_inventory
	QuestManager.save_path = original_quest_save
	RegionProgression.unlocked_abilities = original_abilities
	RegionProgression.save_path = original_region_save
	if FileAccess.file_exists(QUEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(QUEST_SAVE))
	if FileAccess.file_exists(REGION_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(REGION_SAVE))

	print("PASS: quest rewards notify inventory and currency HUDs, unlock abilities, and reject duplicate claims.")
	quit(0)
