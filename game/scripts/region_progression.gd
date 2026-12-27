extends Node
## Persistent world progression. This service validates region links against the canonical manifest.
signal region_changed(region_id: String)
signal ability_unlocked(ability_id: String)
signal room_discovered(region_id: String, room_name: String)
signal secret_discovered(secret_id: String, currency_reward: int, item_id: String)
signal exploration_rewarded(region_id: String, room_name: String, fragments: int)
signal exploration_milestone_rewarded(region_id: String, milestone_percent: int, fragments: int)

const MANIFEST_PATH := "res://data/region_manifest.json"
var save_path: String = "user://region_progress.cfg"
const START_REGION := "ashen"
const START_ABILITIES := ["Impulso"]
const ROOM_DISCOVERY_FRAGMENT_REWARD := 2
const EXPLORATION_MILESTONES := {25: 5, 50: 10, 75: 15, 100: 25}

var manifest: Dictionary = {}
var current_region: String = START_REGION
var visited_regions: Array[String] = [START_REGION]
var unlocked_abilities: Array[String] = []
var defeated_bosses: Array[String] = []
var discovered_rooms: Dictionary = {}
var discovered_secrets: Array[String] = []
var pending_secret_rewards: Dictionary = {}
var pending_exploration_rewards: Dictionary = {}
var exploration_milestones: Dictionary = {}
var carried_health: int = 6
var carried_heal_charges: int = 1
var has_player_snapshot: bool = false
var checkpoint_position: Vector2 = Vector2(-420.0, 250.0)
var has_checkpoint: bool = false
var pending_spawn_position: Vector2 = Vector2.ZERO
var has_pending_spawn: bool = false

func _ready() -> void:
	_load_manifest()
	unlocked_abilities.clear()
	for starting_ability in START_ABILITIES:
		unlocked_abilities.append(str(starting_ability))
	load_progress()
	call_deferred("_deliver_pending_secret_rewards")
	call_deferred("_deliver_pending_exploration_rewards")

func _load_manifest() -> void:
	if not FileAccess.file_exists(MANIFEST_PATH):
		push_error("Region manifest not found: " + MANIFEST_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if parsed is Dictionary:
		manifest = parsed
	else:
		push_error("Region manifest is not a valid JSON object.")

func region_exists(region_id: String) -> bool:
	for region: Dictionary in manifest.get("regions", []):
		if str(region.get("id", "")) == region_id:
			return true
	return false

func region_data(region_id: String) -> Dictionary:
	for region: Dictionary in manifest.get("regions", []):
		if str(region.get("id", "")) == region_id:
			return region
	return {}

static func gate_requirements_met(gate: String, available_abilities: Array) -> bool:
	var normalized_gate := gate.strip_edges()
	if normalized_gate.is_empty():
		return true
	# A slash in the manifest lists alternate traversal abilities, not cumulative requirements.
	for requirement in normalized_gate.split("/"):
		var ability := str(requirement).strip_edges()
		if not ability.is_empty() and available_abilities.has(ability):
			return true
	return false

func gate_for_route(from_region: String, to_region: String) -> String:
	if not region_exists(from_region) or not region_exists(to_region):
		return ""
	for link: Dictionary in manifest.get("links", []):
		var forward := str(link.get("from", "")) == from_region and str(link.get("to", "")) == to_region
		var backward := str(link.get("to", "")) == from_region and str(link.get("from", "")) == to_region
		if forward or backward:
			return str(link.get("gate", "")).strip_edges()
	return ""

func can_travel(from_region: String, to_region: String) -> bool:
	if not region_exists(from_region) or not region_exists(to_region):
		return false
	var gate := gate_for_route(from_region, to_region)
	for link: Dictionary in manifest.get("links", []):
		var forward := str(link.get("from", "")) == from_region and str(link.get("to", "")) == to_region
		var backward := str(link.get("to", "")) == from_region and str(link.get("from", "")) == to_region
		if forward or backward:
			return gate_requirements_met(gate, unlocked_abilities)
	return false

func capture_player_snapshot(player: VeyrController) -> void:
	if player == null:
		return
	carried_health = clampi(player.health, 1, player.max_health)
	carried_heal_charges = clampi(player.heal_charges, 0, player.max_heal_charges)
	has_player_snapshot = true
	save_progress()

func capture_player_state(player: VeyrController, spawn_position: Vector2) -> void:
	if player == null:
		return
	capture_player_snapshot(player)
	checkpoint_position = spawn_position
	has_checkpoint = true
	pending_spawn_position = spawn_position
	has_pending_spawn = true
	save_progress()

func apply_player_state(player: VeyrController) -> void:
	if player == null or not has_player_snapshot:
		return
	player.health = clampi(carried_health, 1, player.max_health)
	player.heal_charges = clampi(carried_heal_charges, 0, player.max_heal_charges)
	if has_checkpoint:
		player.checkpoint_position = checkpoint_position
	player.health_changed.emit(player.health, player.max_health)
	player.charges_changed.emit(player.heal_charges, player.max_heal_charges)

func consume_pending_spawn() -> Vector2:
	var result := pending_spawn_position
	if has_pending_spawn:
		# A region entrance is a safe fallback checkpoint until its shrine is activated.
		checkpoint_position = result
		has_checkpoint = true
	has_pending_spawn = false
	pending_spawn_position = Vector2.ZERO
	save_progress()
	return result

func unlock_ability(ability_id: String) -> bool:
	var normalized := ability_id.strip_edges()
	if normalized.is_empty() or unlocked_abilities.has(normalized):
		return false
	unlocked_abilities.append(normalized)
	# Persist the traversal reward before notifying listeners. A listener may
	# immediately change scenes or trigger UI that assumes the ability is saved.
	save_progress()
	ability_unlocked.emit(normalized)
	return true

func is_boss_defeated(boss_id: String) -> bool:
	return defeated_bosses.has(boss_id)

func mark_boss_defeated(boss_id: String) -> bool:
	var normalized := boss_id.strip_edges()
	if normalized.is_empty() or defeated_bosses.has(normalized):
		return false
	defeated_bosses.append(normalized)
	save_progress()
	return true

func travel_to(region_id: String) -> bool:
	if not can_travel(current_region, region_id):
		return false
	current_region = region_id
	if not visited_regions.has(region_id):
		visited_regions.append(region_id)
	# Persist the canonical destination before listeners react to the transition.
	# UI, audio, and scene listeners may inspect the save immediately.
	save_progress()
	region_changed.emit(region_id)
	return true

func has_visited(region_id: String) -> bool:
	return visited_regions.has(region_id)

func capture_travel_rollback_state() -> Dictionary:
	return {
		"current_region": current_region,
		"visited_regions": visited_regions.duplicate(),
		"carried_health": carried_health,
		"carried_heal_charges": carried_heal_charges,
		"has_player_snapshot": has_player_snapshot,
		"checkpoint_position": checkpoint_position,
		"has_checkpoint": has_checkpoint,
		"pending_spawn_position": pending_spawn_position,
		"has_pending_spawn": has_pending_spawn
	}

func rollback_failed_travel(previous_state: Dictionary) -> void:
	# SceneTree.change_scene_to_file() can fail after travel_to() has updated
	# the canonical region and queued a destination spawn. Restore the entire
	# pre-transition snapshot so the still-loaded scene keeps its own checkpoint.
	var previous_region := str(previous_state.get("current_region", START_REGION))
	if not region_exists(previous_region):
		return
	current_region = previous_region
	visited_regions.clear()
	for region_id in previous_state.get("visited_regions", [START_REGION]):
		if region_exists(str(region_id)) and not visited_regions.has(str(region_id)):
			visited_regions.append(str(region_id))
	carried_health = int(previous_state.get("carried_health", carried_health))
	carried_heal_charges = int(previous_state.get("carried_heal_charges", carried_heal_charges))
	has_player_snapshot = bool(previous_state.get("has_player_snapshot", has_player_snapshot))
	checkpoint_position = previous_state.get("checkpoint_position", checkpoint_position)
	has_checkpoint = bool(previous_state.get("has_checkpoint", has_checkpoint))
	pending_spawn_position = previous_state.get("pending_spawn_position", pending_spawn_position)
	has_pending_spawn = bool(previous_state.get("has_pending_spawn", has_pending_spawn))
	# Keep rollback notifications consistent with travel_to(): observers must
	# never see a restored in-memory region paired with a stale on-disk region.
	save_progress()
	region_changed.emit(previous_region)

static func milestone_threshold_reached(discovered_count: int, total_count: int, threshold_percent: int) -> bool:
	return total_count > 0 and threshold_percent > 0 and discovered_count * 100 >= total_count * threshold_percent

static func exploration_milestone_reward(threshold_percent: int) -> int:
	return int(EXPLORATION_MILESTONES.get(threshold_percent, 0))

func _queue_exploration_milestones(region_id: String, discovered_count: int, total_count: int) -> void:
	var claimed: Array = exploration_milestones.get(region_id, []).duplicate()
	for threshold in [25, 50, 75, 100]:
		var milestone := int(threshold)
		if claimed.has(milestone) or not milestone_threshold_reached(discovered_count, total_count, milestone):
			continue
		var reward := exploration_milestone_reward(milestone)
		if reward <= 0:
			continue
		claimed.append(milestone)
		pending_exploration_rewards["milestone:%s:%d" % [region_id, milestone]] = {
			"kind": "milestone",
			"region_id": region_id,
			"milestone": milestone,
			"fragments": reward
		}
	if claimed.size() > exploration_milestones.get(region_id, []).size():
		exploration_milestones[region_id] = claimed

func _deliver_pending_exploration_rewards() -> void:
	for reward_id in pending_exploration_rewards.keys().duplicate():
		var reward: Dictionary = pending_exploration_rewards[reward_id]
		var kind := str(reward.get("kind", ""))
		var region_id := str(reward.get("region_id", ""))
		var fragments := maxi(0, int(reward.get("fragments", 0)))
		var item_id := "exploration:" + str(reward_id)
		QuestManager.grant_reward_once(item_id, fragments, "", 0)
		pending_exploration_rewards.erase(reward_id)
		save_progress()
		if kind == "room":
			exploration_rewarded.emit(region_id, str(reward.get("room_name", "")), fragments)
		elif kind == "milestone":
			exploration_milestone_rewarded.emit(region_id, int(reward.get("milestone", 0)), fragments)

func discover_room(region_id: String, room_name: String) -> bool:
	var normalized_room := room_name.strip_edges()
	if normalized_room.is_empty():
		return false
	var data := region_data(region_id)
	var rooms: Variant = data.get("rooms", [])
	if not rooms is Array or not rooms.has(normalized_room):
		return false
	var discovered: Array = discovered_rooms.get(region_id, [])
	if discovered.has(normalized_room):
		return false
	discovered.append(normalized_room)
	discovered_rooms[region_id] = discovered
	pending_exploration_rewards["room:%s:%s" % [region_id, normalized_room]] = {
		"kind": "room",
		"region_id": region_id,
		"room_name": normalized_room,
		"fragments": ROOM_DISCOVERY_FRAGMENT_REWARD
	}
	_queue_exploration_milestones(region_id, discovered.size(), rooms.size())
	# Discovery, claimed thresholds, and every earned reward enter one durable
	# outbox before any economy update or observer notification is attempted.
	save_progress()
	QuestManager.report_room_discovered(region_id, normalized_room)
	_deliver_pending_exploration_rewards()
	room_discovered.emit(region_id, normalized_room)
	return true

func discover_secret(secret_id: String, currency_reward: int = 0, item_id: String = "") -> bool:
	var normalized_id := secret_id.strip_edges()
	if normalized_id.is_empty() or discovered_secrets.has(normalized_id):
		return false
	discovered_secrets.append(normalized_id)
	pending_secret_rewards[normalized_id] = {
		"currency": maxi(0, currency_reward),
		"item_id": item_id.strip_edges()
	}
	# Persist the discovery and its undelivered reward together. A restart can
	# safely resume delivery instead of permanently losing the cache contents.
	save_progress()
	_deliver_pending_secret_rewards()
	return true

func _deliver_pending_secret_rewards() -> void:
	for secret_id in pending_secret_rewards.keys().duplicate():
		var reward: Dictionary = pending_secret_rewards[secret_id]
		var currency_amount := maxi(0, int(reward.get("currency", 0)))
		var item_id := str(reward.get("item_id", "")).strip_edges()
		QuestManager.grant_reward_once(
			"secret_cache:" + str(secret_id),
			currency_amount,
			item_id,
			1 if not item_id.is_empty() else 0
		)
		pending_secret_rewards.erase(secret_id)
		save_progress()
		QuestManager.report_event("secret_cache")
		secret_discovered.emit(str(secret_id), currency_amount, item_id)

func is_secret_discovered(secret_id: String) -> bool:
	return discovered_secrets.has(secret_id.strip_edges())

func is_room_discovered(region_id: String, room_name: String) -> bool:
	return discovered_rooms.get(region_id, []).has(room_name)

func discovered_rooms_for_region(region_id: String) -> Array:
	return discovered_rooms.get(region_id, []).duplicate()

func region_room_count(region_id: String) -> int:
	var rooms: Variant = region_data(region_id).get("rooms", [])
	return rooms.size() if rooms is Array else 0

func room_discovery_percentage(region_id: String) -> int:
	var total := region_room_count(region_id)
	if total <= 0:
		return 0
	return roundi(float(discovered_rooms_for_region(region_id).size()) * 100.0 / float(total))

func total_room_count() -> int:
	var total := 0
	for region: Dictionary in manifest.get("regions", []):
		total += region_room_count(str(region.get("id", "")))
	return total

func total_discovered_room_count() -> int:
	var total := 0
	for region: Dictionary in manifest.get("regions", []):
		total += discovered_rooms_for_region(str(region.get("id", ""))).size()
	return total

func world_discovery_percentage() -> int:
	var total := total_room_count()
	if total <= 0:
		return 0
	return roundi(float(total_discovered_room_count()) * 100.0 / float(total))

func total_region_count() -> int:
	var regions: Variant = manifest.get("regions", [])
	return regions.size() if regions is Array else 0

func total_visited_region_count() -> int:
	var total := 0
	for region: Dictionary in manifest.get("regions", []):
		if has_visited(str(region.get("id", ""))):
			total += 1
	return total

func region_visit_percentage() -> int:
	var total := total_region_count()
	if total <= 0:
		return 0
	return roundi(float(total_visited_region_count()) * 100.0 / float(total))

func total_boss_count() -> int:
	var total := 0
	for region: Dictionary in manifest.get("regions", []):
		if not str(region.get("boss_id", "")).is_empty():
			total += 1
	return total

func total_defeated_boss_count() -> int:
	var total := 0
	for region: Dictionary in manifest.get("regions", []):
		var boss_id := str(region.get("boss_id", ""))
		if not boss_id.is_empty() and is_boss_defeated(boss_id):
			total += 1
	return total

func boss_completion_percentage() -> int:
	var total := total_boss_count()
	if total <= 0:
		return 0
	return roundi(float(total_defeated_boss_count()) * 100.0 / float(total))

func save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("world", "current_region", current_region)
	config.set_value("world", "visited_regions", visited_regions)
	config.set_value("world", "unlocked_abilities", unlocked_abilities)
	config.set_value("world", "defeated_bosses", defeated_bosses)
	config.set_value("world", "discovered_rooms", discovered_rooms)
	config.set_value("world", "discovered_secrets", discovered_secrets)
	config.set_value("world", "pending_secret_rewards", pending_secret_rewards)
	config.set_value("world", "pending_exploration_rewards", pending_exploration_rewards)
	config.set_value("world", "exploration_milestones", exploration_milestones)
	config.set_value("player", "health", carried_health)
	config.set_value("player", "heal_charges", carried_heal_charges)
	config.set_value("player", "has_snapshot", has_player_snapshot)
	config.set_value("player", "has_checkpoint", has_checkpoint)
	config.set_value("player", "checkpoint_x", checkpoint_position.x)
	config.set_value("player", "checkpoint_y", checkpoint_position.y)
	config.set_value("player", "has_pending_spawn", has_pending_spawn)
	config.set_value("player", "pending_spawn_x", pending_spawn_position.x)
	config.set_value("player", "pending_spawn_y", pending_spawn_position.y)
	var error := config.save(save_path)
	if error != OK:
		push_warning("Could not save world progression: %s" % error)

func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return
	var saved_region := str(config.get_value("world", "current_region", START_REGION))
	if region_exists(saved_region):
		current_region = saved_region
	var saved_visited: Variant = config.get_value("world", "visited_regions", [START_REGION])
	if saved_visited is Array:
		visited_regions.clear()
		for region_id in saved_visited:
			if region_exists(str(region_id)) and not visited_regions.has(str(region_id)):
				visited_regions.append(str(region_id))
	if not visited_regions.has(START_REGION):
		visited_regions.push_front(START_REGION)
	# A valid current region is necessarily visited, even if an older or edited
	# save omitted it from the visited list.
	if not visited_regions.has(current_region):
		visited_regions.append(current_region)
	carried_health = int(config.get_value("player", "health", carried_health))
	carried_heal_charges = int(config.get_value("player", "heal_charges", carried_heal_charges))
	has_player_snapshot = bool(config.get_value("player", "has_snapshot", false))
	has_checkpoint = bool(config.get_value("player", "has_checkpoint", false))
	checkpoint_position = Vector2(
		float(config.get_value("player", "checkpoint_x", -420.0)),
		float(config.get_value("player", "checkpoint_y", 250.0))
	)
	has_pending_spawn = bool(config.get_value("player", "has_pending_spawn", false))
	if not has_checkpoint and has_pending_spawn:
		# Migrate older saves that only stored the one-time region-entry spawn.
		checkpoint_position = Vector2(
			float(config.get_value("player", "pending_spawn_x", 0.0)),
			float(config.get_value("player", "pending_spawn_y", 0.0))
		)
		has_checkpoint = true
	pending_spawn_position = Vector2(
		float(config.get_value("player", "pending_spawn_x", 0.0)),
		float(config.get_value("player", "pending_spawn_y", 0.0))
	)
	var saved_bosses: Variant = config.get_value("world", "defeated_bosses", [])
	defeated_bosses.clear()
	if saved_bosses is Array:
		for boss_id in saved_bosses:
			var normalized_boss := str(boss_id).strip_edges()
			if not normalized_boss.is_empty() and not defeated_bosses.has(normalized_boss):
				defeated_bosses.append(normalized_boss)
	var saved_discovered: Variant = config.get_value("world", "discovered_rooms", {})
	discovered_rooms.clear()
	if saved_discovered is Dictionary:
		for region_id in saved_discovered:
			var data := region_data(str(region_id))
			var valid_rooms: Variant = data.get("rooms", [])
			var entries: Variant = saved_discovered[region_id]
			if not valid_rooms is Array or not entries is Array:
				continue
			var clean_entries: Array = []
			for room_name in entries:
				var normalized_room := str(room_name).strip_edges()
				if valid_rooms.has(normalized_room) and not clean_entries.has(normalized_room):
					clean_entries.append(normalized_room)
			if not clean_entries.is_empty():
				discovered_rooms[str(region_id)] = clean_entries
	var saved_milestones: Variant = config.get_value("world", "exploration_milestones", {})
	exploration_milestones.clear()
	if saved_milestones is Dictionary:
		for region_id in saved_milestones:
			if not region_exists(str(region_id)) or not saved_milestones[region_id] is Array:
				continue
			var clean_milestones: Array[int] = []
			for threshold in saved_milestones[region_id]:
				var milestone := int(threshold)
				if EXPLORATION_MILESTONES.has(milestone) and not clean_milestones.has(milestone):
					clean_milestones.append(milestone)
			if not clean_milestones.is_empty():
				exploration_milestones[str(region_id)] = clean_milestones
	var saved_pending_secret_rewards: Variant = config.get_value("world", "pending_secret_rewards", {})
	pending_secret_rewards = saved_pending_secret_rewards if saved_pending_secret_rewards is Dictionary else {}
	var saved_pending_exploration_rewards: Variant = config.get_value("world", "pending_exploration_rewards", {})
	pending_exploration_rewards = saved_pending_exploration_rewards if saved_pending_exploration_rewards is Dictionary else {}
	var saved_secrets: Variant = config.get_value("world", "discovered_secrets", [])
	discovered_secrets.clear()
	if saved_secrets is Array:
		for secret_id in saved_secrets:
			var normalized_secret := str(secret_id).strip_edges()
			if not normalized_secret.is_empty() and not discovered_secrets.has(normalized_secret):
				discovered_secrets.append(normalized_secret)
	var saved_abilities: Variant = config.get_value("world", "unlocked_abilities", START_ABILITIES)
	if saved_abilities is Array:
		unlocked_abilities = START_ABILITIES.duplicate()
		for ability_id in saved_abilities:
			var normalized := str(ability_id).strip_edges()
			if not normalized.is_empty() and not unlocked_abilities.has(normalized):
				unlocked_abilities.append(normalized)
