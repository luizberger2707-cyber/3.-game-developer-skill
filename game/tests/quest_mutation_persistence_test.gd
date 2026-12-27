extends SceneTree

const QUEST_SAVE := "user://quest_mutation_persistence_test.cfg"
const TEST_QUEST := "quest_mutation_persistence_regression"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var original_catalog: Dictionary = QuestManager.catalog.duplicate(true)
	var original_states: Dictionary = QuestManager.quest_states.duplicate(true)
	var original_currency: int = QuestManager.currency
	var original_inventory: Dictionary = QuestManager.inventory.duplicate(true)
	var original_save_path: String = QuestManager.save_path

	QuestManager.save_path = QUEST_SAVE
	QuestManager.catalog = original_catalog.duplicate(true)
	var definitions: Dictionary = QuestManager.catalog.get("quests", {})
	definitions[TEST_QUEST] = {
		"giver": "",
		"prerequisites": [],
		"objectives": [{
			"id": "proof",
			"event": "test:proof",
			"required": 2,
			"description": "Collect two proofs"
		}],
		"reward": {"currency": 0, "items": [], "abilities": []}
	}
	QuestManager.catalog["quests"] = definitions
	QuestManager.quest_states.clear()
	QuestManager.currency = 50
	QuestManager.inventory.clear()
	assert(QuestManager.save_progress() == null)

	var observed: Array[String] = []
	QuestManager.quest_updated.connect(func(quest_id: String, status: String) -> void:
		if quest_id != TEST_QUEST:
			return
		var saved := ConfigFile.new()
		assert(saved.load(QUEST_SAVE) == OK, "Quest status must be saved before its signal.")
		var states: Dictionary = saved.get_value("quests", "states", {})
		assert(str(states.get(TEST_QUEST, {}).get("status", "")) == status,
			"Quest listeners must observe the already-persisted status.")
		observed.append("quest:" + status)
	)
	QuestManager.objective_updated.connect(func(quest_id: String, objective_id: String, current: int, required: int) -> void:
		if quest_id != TEST_QUEST:
			return
		var saved := ConfigFile.new()
		assert(saved.load(QUEST_SAVE) == OK, "Objective progress must be saved before its signal.")
		var states: Dictionary = saved.get_value("quests", "states", {})
		var objective: Dictionary = states.get(TEST_QUEST, {}).get("objectives", {}).get(objective_id, {})
		assert(int(objective.get("current", -1)) == current and int(objective.get("required", -1)) == required,
			"Objective listeners must observe persisted progress.")
		observed.append("objective:" + str(current))
	)
	QuestManager.currency_changed.connect(func(total: int) -> void:
		var saved := ConfigFile.new()
		assert(saved.load(QUEST_SAVE) == OK, "Currency must be saved before its signal.")
		assert(int(saved.get_value("economy", "currency", -1)) == total,
			"Currency listeners must observe the persisted balance.")
		observed.append("currency:" + str(total))
	)
	QuestManager.inventory_changed.connect(func(item_id: String, amount: int, total: int) -> void:
		var saved := ConfigFile.new()
		assert(saved.load(QUEST_SAVE) == OK, "Inventory must be saved before its signal.")
		var items: Dictionary = saved.get_value("economy", "inventory", {})
		assert(int(items.get(item_id, -1)) == total,
			"Inventory listeners must observe the persisted item count.")
		observed.append("item:" + item_id)
	)

	assert(QuestManager.spend_currency(10), "A valid purchase should spend currency.")
	assert(QuestManager.add_currency(5) == 45, "Currency rewards should update the balance.")
	assert(QuestManager.add_item("test_relic", 2) == 2, "Inventory additions should update item counts.")
	assert(QuestManager.start_quest(TEST_QUEST), "A valid quest should start.")
	assert(QuestManager.report_event("test:proof", 2) == 1, "The matching objective should progress.")
	assert(QuestManager.get_quest_status(TEST_QUEST) == "ready_to_claim",
		"The final objective event should make the quest claimable.")
	assert(observed == [
		"currency:40",
		"currency:45",
		"item:test_relic",
		"quest:active",
		"objective:2",
		"quest:ready_to_claim"
	], "Every quest, objective, currency, and inventory signal should fire after persistence.")

	QuestManager.catalog = original_catalog
	QuestManager.quest_states = original_states
	QuestManager.currency = original_currency
	QuestManager.inventory = original_inventory
	QuestManager.save_path = original_save_path
	if FileAccess.file_exists(QUEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(QUEST_SAVE))
	print("PASS: quest, objective, currency, and inventory changes persist before notifying listeners.")
	quit(0)
