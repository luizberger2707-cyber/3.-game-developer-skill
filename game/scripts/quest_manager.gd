extends Node
## Persistent quest journal and event-driven objective progression.
signal quest_updated(quest_id: String, status: String)
signal objective_updated(quest_id: String, objective_id: String, current: int, required: int)
signal currency_changed(total: int)
signal inventory_changed(item_id: String, amount: int, total: int)
signal reward_claimed(quest_id: String, reward: Dictionary)

const CATALOG_PATH := "res://data/quest_catalog.json"
var save_path := "user://quest_progress.cfg"
var catalog: Dictionary = {}
var quest_states: Dictionary = {}
var currency: int = 0
var inventory: Dictionary = {}
var applied_reward_ids: Array[String] = []

func _ready() -> void:
	_load_catalog()
	load_progress()

func _load_catalog() -> void:
	if not FileAccess.file_exists(CATALOG_PATH):
		push_error("Quest catalog not found: " + CATALOG_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	if parsed is Dictionary:
		catalog = parsed
	else:
		push_error("Quest catalog is not a valid JSON object.")

func get_quest_definition(quest_id: String) -> Dictionary:
	var quests: Dictionary = catalog.get("quests", {})
	return quests.get(quest_id, {})

func get_quest_state(quest_id: String) -> Dictionary:
	return quest_states.get(quest_id, {}).duplicate(true)

func get_quest_status(quest_id: String) -> String:
	return str(quest_states.get(quest_id, {}).get("status", "available"))

func can_start_quest(quest_id: String) -> bool:
	var definition := get_quest_definition(quest_id)
	if definition.is_empty() or get_quest_status(quest_id) != "available":
		return false
	for prerequisite in definition.get("prerequisites", []):
		if get_quest_status(str(prerequisite)) != "completed":
			return false
	return true

func start_quest(quest_id: String) -> bool:
	if not can_start_quest(quest_id):
		return false
	var definition := get_quest_definition(quest_id)
	var objectives: Dictionary = {}
	for objective in definition.get("objectives", []):
		var objective_id := str(objective.get("id", ""))
		if objective_id.is_empty():
			continue
		objectives[objective_id] = {
			"event": str(objective.get("event", "")),
			"required": maxi(1, int(objective.get("required", 1))),
			"current": 0,
			"description": str(objective.get("description", ""))
		}
	quest_states[quest_id] = {"status": "active", "objectives": objectives}
	# Commit state before observers update quest markers or dialogue.
	save_progress()
	quest_updated.emit(quest_id, "active")
	return true

func has_quests_for_npc(npc_id: String) -> bool:
	var definitions: Dictionary = catalog.get("quests", {})
	for definition in definitions.values():
		if str(definition.get("giver", "")) == npc_id:
			return true
	return false

func has_available_for_npc(npc_id: String) -> bool:
	var definitions: Dictionary = catalog.get("quests", {})
	for quest_id in definitions.keys():
		var definition: Dictionary = definitions[quest_id]
		if str(definition.get("giver", "")) == npc_id and can_start_quest(str(quest_id)):
			return true
	return false

func has_ready_to_claim_for_npc(npc_id: String) -> bool:
	var definitions: Dictionary = catalog.get("quests", {})
	for quest_id in definitions.keys():
		var definition: Dictionary = definitions[quest_id]
		if str(definition.get("giver", "")) == npc_id and get_quest_status(str(quest_id)) == "ready_to_claim":
			return true
	return false

func has_active_for_npc(npc_id: String) -> bool:
	var definitions: Dictionary = catalog.get("quests", {})
	for quest_id in definitions.keys():
		var definition: Dictionary = definitions[quest_id]
		if str(definition.get("giver", "")) != npc_id:
			continue
		if get_quest_status(str(quest_id)) in ["active", "ready_to_claim"]:
			return true
	return false

func start_available_for_npc(npc_id: String) -> Array[String]:
	var started: Array[String] = []
	var definitions: Dictionary = catalog.get("quests", {})
	for quest_id in definitions.keys():
		var definition: Dictionary = definitions[quest_id]
		if str(definition.get("giver", "")) != npc_id:
			continue
		if can_start_quest(str(quest_id)) and start_quest(str(quest_id)):
			started.append(str(quest_id))
	return started

func claim_ready_for_npc(npc_id: String) -> int:
	var claimed := 0
	var definitions: Dictionary = catalog.get("quests", {})
	for quest_id in definitions.keys():
		var definition: Dictionary = definitions[quest_id]
		if str(definition.get("giver", "")) != npc_id:
			continue
		if get_quest_status(str(quest_id)) == "ready_to_claim" and claim_quest(str(quest_id)):
			claimed += 1
	return claimed

func report_event(event_id: String, amount: int = 1) -> int:
	if event_id.strip_edges().is_empty() or amount <= 0:
		return 0
	var changed := 0
	var objective_notifications: Array[Dictionary] = []
	var quest_notifications: Array[Dictionary] = []
	for quest_id in quest_states.keys():
		var state: Dictionary = quest_states[quest_id]
		if str(state.get("status", "")) != "active":
			continue
		var objectives: Dictionary = state.get("objectives", {})
		for objective_id in objectives.keys():
			var objective: Dictionary = objectives[objective_id]
			if str(objective.get("event", "")) != event_id:
				continue
			var required := maxi(1, int(objective.get("required", 1)))
			var previous := int(objective.get("current", 0))
			var current := mini(previous + amount, required)
			if current == previous:
				continue
			objective["current"] = current
			objectives[objective_id] = objective
			objective_notifications.append({
				"quest_id": str(quest_id),
				"objective_id": str(objective_id),
				"current": current,
				"required": required
			})
			changed += 1
		state["objectives"] = objectives
		if _all_objectives_complete(objectives):
			state["status"] = "ready_to_claim"
			quest_notifications.append({"quest_id": str(quest_id), "status": "ready_to_claim"})
		quest_states[quest_id] = state
	if changed > 0:
		# Persist every objective and completion transition before publishing
		# notifications; listeners may immediately inspect or reload the journal.
		save_progress()
		for notification in objective_notifications:
			objective_updated.emit(
				str(notification.quest_id),
				str(notification.objective_id),
				int(notification.current),
				int(notification.required)
			)
		for notification in quest_notifications:
			quest_updated.emit(str(notification.quest_id), str(notification.status))
	return changed

func report_enemy_defeated(enemy_id: String) -> int:
	return report_event("enemy:" + enemy_id)

func report_boss_defeated(boss_id: String) -> int:
	return report_event("boss:" + boss_id)

func report_npc_spoken(npc_id: String) -> int:
	return report_event("npc:" + npc_id)

func report_room_discovered(region_id: String, room_id: String) -> int:
	return report_event("room:" + region_id + ":" + room_id)

func _all_objectives_complete(objectives: Dictionary) -> bool:
	if objectives.is_empty():
		return false
	for objective in objectives.values():
		if int(objective.get("current", 0)) < int(objective.get("required", 1)):
			return false
	return true

func spend_currency(amount: int) -> bool:
	if amount <= 0 or currency < amount:
		return false
	currency -= amount
	save_progress()
	currency_changed.emit(currency)
	return true

func add_item(item_id: String, amount: int = 1) -> int:
	var normalized_id := item_id.strip_edges()
	if normalized_id.is_empty() or amount <= 0:
		return int(inventory.get(normalized_id, 0))
	var total := int(inventory.get(normalized_id, 0)) + amount
	inventory[normalized_id] = total
	save_progress()
	inventory_changed.emit(normalized_id, amount, total)
	return total

func add_currency(amount: int) -> int:
	var safe_amount := maxi(0, amount)
	if safe_amount <= 0:
		return currency
	currency += safe_amount
	save_progress()
	currency_changed.emit(currency)
	return currency

func grant_reward_once(reward_id: String, currency_amount: int = 0, item_id: String = "", item_amount: int = 1) -> bool:
	var normalized_reward_id := reward_id.strip_edges()
	var normalized_item_id := item_id.strip_edges()
	if normalized_reward_id.is_empty() or applied_reward_ids.has(normalized_reward_id):
		return false
	var safe_currency := maxi(0, currency_amount)
	var safe_item_amount := maxi(0, item_amount) if not normalized_item_id.is_empty() else 0
	currency += safe_currency
	var item_total := int(inventory.get(normalized_item_id, 0))
	if safe_item_amount > 0:
		item_total += safe_item_amount
		inventory[normalized_item_id] = item_total
	applied_reward_ids.append(normalized_reward_id)
	# Reward receipt and its contents share one journal save, making retries safe.
	save_progress()
	if safe_item_amount > 0:
		inventory_changed.emit(normalized_item_id, safe_item_amount, item_total)
	if safe_currency > 0:
		currency_changed.emit(currency)
	return true

func claim_quest(quest_id: String) -> bool:
	if get_quest_status(quest_id) != "ready_to_claim":
		return false
	var definition := get_quest_definition(quest_id)
	var reward: Dictionary = definition.get("reward", {})
	currency += maxi(0, int(reward.get("currency", 0)))
	# Unlock abilities first (their progression data is stored separately), then
	# commit currency, items, and the completed quest together in one journal save.
	for ability_id in reward.get("abilities", []):
		if is_instance_valid(RegionProgression):
			RegionProgression.unlock_ability(str(ability_id))
	var awarded_items: Array[Dictionary] = []
	for item_id in reward.get("items", []):
		var normalized_id := str(item_id).strip_edges()
		if normalized_id.is_empty():
			continue
		var total := int(inventory.get(normalized_id, 0)) + 1
		inventory[normalized_id] = total
		awarded_items.append({"id": normalized_id, "total": total})
	var state: Dictionary = quest_states.get(quest_id, {})
	state["status"] = "completed"
	quest_states[quest_id] = state
	_sync_legacy_quest_flag(quest_id, definition)
	# Do not call add_item() here: it saves immediately while the quest is still
	# claimable, which could duplicate rewards if the game closes mid-claim.
	save_progress()
	for item in awarded_items:
		inventory_changed.emit(str(item.id), 1, int(item.total))
	currency_changed.emit(currency)
	quest_updated.emit(quest_id, "completed")
	reward_claimed.emit(quest_id, reward)
	return true

func _sync_legacy_quest_flag(quest_id: String, definition: Dictionary) -> void:
	var giver := str(definition.get("giver", ""))
	if giver.is_empty():
		return
	if giver == "orun" and quest_id != "a_name_returned":
		return
	if giver == "aru" and quest_id != "fracture_survey":
		return
	var flag := NPCDialogueCatalog.quest_flag(giver)
	if flag.is_empty():
		return
	var legacy_definition := StoryQuestRegistry.definition(giver)
	if legacy_definition.is_empty():
		return
	var legacy_config := ConfigFile.new()
	var load_error := legacy_config.load(StoryQuestRegistry.SAVE_PATH)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		push_warning("Could not load legacy quest flags for %s: %s" % [giver, load_error])
		return
	legacy_config.set_value("quests", giver + ".state", "complete")
	legacy_config.set_value("quests", giver + ".progress", int(legacy_definition.get("target", 1)))
	legacy_config.set_value("flags", flag, true)
	var save_error := legacy_config.save(StoryQuestRegistry.SAVE_PATH)
	if save_error != OK:
		push_warning("Could not sync legacy quest flag for %s: %s" % [giver, save_error])

func get_active_quests() -> Array[String]:
	var result: Array[String] = []
	for quest_id in quest_states.keys():
		if str(quest_states[quest_id].get("status", "")) in ["active", "ready_to_claim"]:
			result.append(str(quest_id))
	result.sort()
	return result

func get_available_quests() -> Array[String]:
	var result: Array[String] = []
	var definitions: Dictionary = catalog.get("quests", {})
	for quest_id in definitions.keys():
		if can_start_quest(str(quest_id)):
			result.append(str(quest_id))
	result.sort()
	return result

func save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("quests", "states", quest_states)
	config.set_value("economy", "currency", currency)
	config.set_value("economy", "inventory", inventory)
	config.set_value("economy", "applied_reward_ids", applied_reward_ids)
	var error := config.save(save_path)
	if error != OK:
		push_warning("Could not save quest progress: %s" % error)

func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return
	var saved_states: Variant = config.get_value("quests", "states", {})
	quest_states = saved_states if saved_states is Dictionary else {}
	currency = maxi(0, int(config.get_value("economy", "currency", 0)))
	var saved_inventory: Variant = config.get_value("economy", "inventory", {})
	inventory = saved_inventory if saved_inventory is Dictionary else {}
	var saved_reward_ids: Variant = config.get_value("economy", "applied_reward_ids", [])
	applied_reward_ids.clear()
	if saved_reward_ids is Array:
		for reward_id in saved_reward_ids:
			var normalized_reward_id := str(reward_id).strip_edges()
			if not normalized_reward_id.is_empty() and not applied_reward_ids.has(normalized_reward_id):
				applied_reward_ids.append(normalized_reward_id)
	for quest_id in quest_states.keys():
		if get_quest_definition(str(quest_id)).is_empty():
			quest_states.erase(quest_id)
	_migrate_legacy_progress()


func _migrate_legacy_progress() -> void:
	# Preserve progress from saves created before the journal replaced the
	# legacy NPC quest registry. Orun and Aru use dedicated story chains.
	var legacy := ConfigFile.new()
	var load_error := legacy.load(StoryQuestRegistry.SAVE_PATH)
	if load_error != OK:
		return
	var definitions: Dictionary = catalog.get("quests", {})
	for quest_id in definitions.keys():
		var quest_key := str(quest_id)
		if quest_states.has(quest_key):
			continue
		var definition: Dictionary = definitions[quest_key]
		var giver := str(definition.get("giver", ""))
		if giver.is_empty() or giver in ["orun", "aru"]:
			continue
		# Legacy saves tracked one quest per NPC. Never copy that progress into
		# a newer follow-up quest owned by the same NPC (for example Nima's atlas).
		if quest_key != giver:
			continue
		var legacy_definition := StoryQuestRegistry.definition(giver)
		if legacy_definition.is_empty():
			continue
		var legacy_status := str(legacy.get_value("quests", giver + ".state", "available"))
		if legacy_status == "available":
			continue
		var legacy_progress := maxi(0, int(legacy.get_value("quests", giver + ".progress", 0)))
		var legacy_target := maxi(1, int(legacy_definition.get("target", 1)))
		var objectives: Dictionary = {}
		for objective in definition.get("objectives", []):
			var objective_id := str(objective.get("id", ""))
			if objective_id.is_empty():
				continue
			var required := maxi(1, int(objective.get("required", 1)))
			var current := mini(legacy_progress, required)
			objectives[objective_id] = {
				"event": str(objective.get("event", "")),
				"required": required,
				"current": current,
				"description": str(objective.get("description", ""))
			}
		var status := "active"
		if legacy_status == "complete":
			status = "completed"
		elif legacy_progress >= legacy_target and not objectives.is_empty():
			status = "ready_to_claim"
		quest_states[quest_key] = {"status": status, "objectives": objectives}
		quest_updated.emit(quest_key, status)
	if not quest_states.is_empty():
		save_progress()
