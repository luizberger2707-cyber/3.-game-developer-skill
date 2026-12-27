extends SceneTree

const REGION_GATE_SCRIPT := preload("res://scripts/region_gate.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var progression_script := load("res://scripts/region_progression.gd")
	var room_zone_script := load("res://scripts/room_discovery_zone.gd")
	assert(room_zone_script != null, "Room discovery trigger script must load")
	var map_script := load("res://scripts/world_map_overlay.gd")
	assert(map_script != null, "World map overlay script must load")
	if progression_script == null:
		push_error("Could not load region progression service.")
		quit(1)
		return
	var progression: Variant = progression_script.new()
	progression.save_path = "user://world_progression_test.cfg"
	var test_save_path := ProjectSettings.globalize_path(progression.save_path)
	if FileAccess.file_exists(progression.save_path):
		DirAccess.remove_absolute(test_save_path)
	root.add_child(progression)
	await process_frame
	assert(progression.region_exists("ashen"))
	assert(progression.region_exists("emerald_forest"))
	assert(not progression.region_exists("not_a_region"))
	assert(progression.current_region == "ashen")
	var room_events: Array[String] = []
	progression.room_discovered.connect(func(found_region: String, found_room: String) -> void:
		room_events.append(found_region + ":" + found_room)
	)
	var original_currency := QuestManager.currency
	var exploration_rewards: Array[int] = []
	progression.exploration_rewarded.connect(func(found_region: String, found_room: String, fragments: int) -> void:
		assert(found_region == "ashen" and found_room == "Pórtico do Despertar")
		exploration_rewards.append(fragments)
	)
	assert(not progression.is_room_discovered("ashen", "Pórtico do Despertar"))
	assert(progression.discover_room("ashen", "Pórtico do Despertar"))
	assert(QuestManager.currency == original_currency + RegionProgression.ROOM_DISCOVERY_FRAGMENT_REWARD,
		"First-time room discovery should grant its fragment reward.")
	assert(exploration_rewards == [RegionProgression.ROOM_DISCOVERY_FRAGMENT_REWARD],
		"First-time room discovery should emit exactly one reward event.")
	assert(room_events == ["ashen:Pórtico do Despertar"],
		"A newly discovered room should emit one notification with its region and canonical name.")
	assert(progression.is_room_discovered("ashen", "Pórtico do Despertar"))
	assert(progression.discovered_rooms_for_region("ashen").size() == 1)
	assert(progression.region_room_count("ashen") == 10)
	assert(progression.room_discovery_percentage("ashen") == 10)
	assert(progression.room_discovery_percentage("unknown_region") == 0,
		"Unknown regions should report zero exploration progress without errors.")
	assert(progression.total_room_count() > 100, "World manifest should contain a large map")
	assert(progression.total_discovered_room_count() == 1)
	assert(progression.world_discovery_percentage() > 0)
	assert(progression.world_discovery_percentage() < 100)
	assert(not progression.discover_room("ashen", "Pórtico do Despertar"), "Room discovery must be idempotent")
	assert(QuestManager.currency == original_currency + RegionProgression.ROOM_DISCOVERY_FRAGMENT_REWARD,
		"Re-discovering a room must never farm duplicate fragments.")
	assert(exploration_rewards.size() == 1, "A discovered room must only pay its reward once.")
	assert(room_events.size() == 1, "Re-entering a discovered room must not repeat its discovery notification.")
	assert(not progression.discover_room("ashen", "Sala inexistente"), "Unknown rooms must not be recorded")
	assert(not progression.discover_room("unknown_region", "Pórtico do Despertar"), "Unknown regions must not be recorded")
	assert(progression.gate_for_route("ashen", "emerald_forest") == "Impulso",
		"The gate prompt should read its requirement from the canonical route manifest.")
	assert(progression.gate_for_route("emerald_forest", "ashen") == "Impulso",
		"Gate requirements should be consistent when travelling in either direction.")
	assert(progression.gate_for_route("ashen", "sunken_abyss").is_empty(),
		"Non-adjacent regions must not expose a fabricated gate requirement.")
	assert(progression.can_travel("ashen", "emerald_forest"), "Starting Impulso should open the forest route")
	assert(not progression.can_travel("emerald_forest", "sunken_abyss"), "The forest exit must remain gated")
	assert(progression.unlock_ability("Gancho de Esporos"))
	assert(progression.can_travel("emerald_forest", "sunken_abyss"))
	assert(not progression.unlock_ability("Gancho de Esporos"), "Abilities must not be duplicated")

	# Ability listeners must never observe a reward before it reaches the save.
	var ability_signal_saw_persisted_state := false
	progression.ability_unlocked.connect(func(ability_id: String) -> void:
		var saved_abilities := ConfigFile.new()
		assert(saved_abilities.load(progression.save_path) == OK,
			"Ability reward must be written before its notification.")
		ability_signal_saw_persisted_state = saved_abilities.get_value("world", "unlocked_abilities", []).has(ability_id)
	)
	assert(progression.unlock_ability("Pulso de Maré"))
	assert(ability_signal_saw_persisted_state,
		"Ability notification must only fire after the unlock is persisted.")
	assert(not RegionProgression.gate_requirements_met("Véu de Areia / Âncora Gravitacional", []),
		"An alternate gate remains closed when neither traversal ability is unlocked.")
	assert(RegionProgression.gate_requirements_met("Véu de Areia / Âncora Gravitacional", ["Véu de Areia"]),
		"Either listed traversal ability should open an alternate route.")
	assert(RegionProgression.gate_requirements_met("Véu de Areia / Âncora Gravitacional", ["Âncora Gravitacional"]),
		"The second listed traversal ability should also open the alternate route.")
	assert(WorldMapOverlay.is_region_fully_cleared(true, 10, 10, true),
		"A region should be fully cleared only after every room and its guardian are complete.")
	assert(not WorldMapOverlay.is_region_fully_cleared(true, 9, 10, true),
		"An undiscovered room must prevent a full-clear status.")
	assert(not WorldMapOverlay.is_region_fully_cleared(true, 10, 10, false),
		"A living guardian must prevent a full-clear status.")
	assert(not WorldMapOverlay.is_region_fully_cleared(false, 10, 10, true),
		"Unvisited regions must not receive a full-clear status.")
	assert(not WorldMapOverlay.is_region_fully_cleared(true, 0, 0, true),
		"Regions without canonical room data must not be treated as completed.")
	assert(WorldMapOverlay.format_exploration_milestone_status(0) == "MARCOS 0/4")
	assert(WorldMapOverlay.format_exploration_milestone_status(3) == "MARCOS 3/4")
	assert(WorldMapOverlay.format_exploration_milestone_status(9) == "MARCOS 4/4",
		"World map milestone count should be clamped to the four available rewards.")
	assert(WorldMapOverlay.format_gate_hint("Véu de Areia / Âncora Gravitacional") == "um destes: Véu de Areia ou Âncora Gravitacional",
		"Map shortcut hints should explain that slash-separated abilities are alternatives.")
	assert(WorldMapOverlay.format_gate_hint("Impulso") == "Impulso",
		"Single-ability map hints should remain concise.")
	assert(REGION_GATE_SCRIPT.locked_gate_prompt("Impulso") == "PASSAGEM SELADA — FALTA: Impulso",
		"A locked gate should name its missing traversal ability.")
	assert(RegionGate.locked_gate_prompt("Véu de Areia / Âncora Gravitacional") == "PASSAGEM SELADA — FALTA UMA DESTAS: Véu de Areia OU Âncora Gravitacional",
		"Alternate traversal routes should explain that either ability is enough.")
	assert(RegionGate.locked_gate_prompt("", "rota indisponível") == "PASSAGEM SELADA — rota indisponível",
		"Gates without manifest requirements should retain their authored fallback hint.")
	assert(WorldMapOverlay.format_gate_hint("") == "",
		"Empty map gate hints should stay empty.")
	assert(QuestManager.currency >= 0, "Exploration currency should never display a negative balance.")
	assert(not RegionProgression.gate_requirements_met("Impulso", []),
		"A single-ability gate must still require its named ability.")
	assert(RegionProgression.gate_requirements_met("", []),
		"An explicitly ungated link should remain open.")
	assert(progression.gate_for_route("bone_desert", "frozen_mountains") == "Véu de Areia / Âncora Gravitacional",
		"Shortcut prompts should preserve both alternate traversal requirements from the manifest.")
	progression.unlock_ability("Véu de Areia")
	assert(progression.can_travel("bone_desert", "frozen_mountains"),
		"The Bone Desert shortcut should accept either listed traversal ability.")

	# Exercise every canonical route, not only a few hand-picked progression links.
	var original_abilities: Array[String] = progression.unlocked_abilities.duplicate()
	var checked_routes: Array[String] = []
	for link: Dictionary in progression.manifest.get("links", []):
		var from_region := str(link.get("from", ""))
		var to_region := str(link.get("to", ""))
		var gate := str(link.get("gate", "")).strip_edges()
		assert(progression.region_exists(from_region), "Route origin must exist: " + from_region)
		assert(progression.region_exists(to_region), "Route destination must exist: " + to_region)
		var route_key := from_region + "->" + to_region
		assert(not checked_routes.has(route_key), "Canonical route must not be duplicated: " + route_key)
		checked_routes.append(route_key)
		progression.unlocked_abilities = original_abilities.duplicate()
		if not gate.is_empty():
			var alternatives := gate.split("/")
			var first_ability := str(alternatives[0]).strip_edges()
			assert(not first_ability.is_empty(), "Route gate must not contain an empty ability.")
			progression.unlocked_abilities.append(first_ability)
		assert(progression.can_travel(from_region, to_region),
			"Every manifest route must open when one required traversal ability is available: " + route_key)
		assert(progression.can_travel(to_region, from_region),
			"Every manifest route must be traversable in reverse: " + route_key)
	progression.unlocked_abilities = original_abilities
	assert(checked_routes.size() == progression.manifest.get("links", []).size(),
		"Every canonical manifest link must be covered by the route test.")
	assert(not progression.can_travel("ashen", "sunken_abyss"), "Travel must follow an explicit graph edge")
	var region_signal_saw_persisted_state := false
	progression.region_changed.connect(func(region_id: String) -> void:
		var saved_region := ConfigFile.new()
		assert(saved_region.load(progression.save_path) == OK,
			"Region changes must be saved before listeners are notified.")
		region_signal_saw_persisted_state = saved_region.get_value("world", "current_region", "") == region_id
	)
	assert(progression.travel_to("emerald_forest"))
	assert(region_signal_saw_persisted_state,
		"Region-change listeners must observe the persisted destination.")
	assert(progression.current_region == "emerald_forest")
	assert(progression.has_visited("ashen"))
	assert(progression.has_visited("emerald_forest"))

	# If loading the destination scene fails, the old scene remains active.
	# Roll back both the current region and a first-time visit entry.
	var rollback_snapshot := progression.capture_travel_rollback_state()
	rollback_snapshot["current_region"] = "ashen"
	rollback_snapshot["visited_regions"] = ["ashen", "emerald_forest"]
	rollback_snapshot["checkpoint_position"] = Vector2(42.0, 84.0)
	rollback_snapshot["has_checkpoint"] = true
	rollback_snapshot["pending_spawn_position"] = Vector2.ZERO
	rollback_snapshot["has_pending_spawn"] = false
	progression.rollback_failed_travel(rollback_snapshot)
	assert(progression.current_region == "ashen",
		"Failed scene changes must restore the region matching the active scene.")
	assert(not progression.has_visited("sunken_abyss"),
		"Failed scene changes must not count the destination as visited.")
	assert(progression.has_visited("emerald_forest"),
		"Rollback must preserve regions visited before the failed transition.")
	assert(progression.checkpoint_position == Vector2(42.0, 84.0) and progression.has_checkpoint,
		"Failed scene changes must restore the previous checkpoint instead of leaving the destination spawn active.")
	assert(not progression.has_pending_spawn and progression.pending_spawn_position == Vector2.ZERO,
		"Failed scene changes must clear the destination's pending spawn.")
	# The rollback must be durable too, not merely correct in memory. A quit or
	# crash immediately after a failed scene load must reopen the original region.
	var rollback_save := ConfigFile.new()
	assert(rollback_save.load(progression.save_path) == OK,
		"Failed travel must leave a readable progression save.")
	assert(rollback_save.get_value("world", "current_region", "") == "ashen",
		"Rollback must persist the original region before notifying listeners.")
	assert(rollback_save.get_value("world", "visited_regions", []).has("emerald_forest"),
		"Rollback must preserve the previously visited-region history on disk.")
	assert(rollback_save.get_value("player", "checkpoint_x", 0.0) == 42.0
		and rollback_save.get_value("player", "checkpoint_y", 0.0) == 84.0
		and bool(rollback_save.get_value("player", "has_checkpoint", false)),
		"Rollback must persist the original checkpoint coordinates.")
	assert(not bool(rollback_save.get_value("player", "has_pending_spawn", true)),
		"Rollback must persist removal of the failed destination spawn.")
	assert(progression.travel_to("emerald_forest"),
		"Travel should continue working after a failed transition has been rolled back.")
	assert(not progression.travel_to("ancient_throne"), "Locked or non-adjacent travel must fail")
	progression.save_progress()
	var restored: Variant = progression_script.new()
	restored.save_path = progression.save_path
	root.add_child(restored)
	await process_frame
	assert(restored.current_region == "emerald_forest", "Current region must survive a save/load cycle")
	assert(restored.has_visited("emerald_forest"), "Visited regions must survive a save/load cycle")
	assert(restored.is_room_discovered("ashen", "Pórtico do Despertar"), "Discovered rooms must survive a save/load cycle")
	assert(restored.unlocked_abilities.has("Gancho de Esporos"), "Unlocked abilities must survive a save/load cycle")
	# Older or manually edited saves can omit the active region from visited_regions.
	# Loading must repair that invariant while filtering invalid and duplicate entries.
	var sanitization_path := "user://world_progression_sanitization_test.cfg"
	var sanitization_absolute_path := ProjectSettings.globalize_path(sanitization_path)
	if FileAccess.file_exists(sanitization_path):
		DirAccess.remove_absolute(sanitization_absolute_path)
	var malformed_save := ConfigFile.new()
	malformed_save.set_value("world", "current_region", "emerald_forest")
	malformed_save.set_value("world", "visited_regions", ["ashen", "unknown_region", "ashen"])
	assert(malformed_save.save(sanitization_path) == OK, "A malformed-save fixture should be written.")
	var sanitized: Variant = progression_script.new()
	sanitized.save_path = sanitization_path
	root.add_child(sanitized)
	await process_frame
	assert(sanitized.current_region == "emerald_forest")
	assert(sanitized.has_visited("emerald_forest"),
		"Loading must include the active region in visited progress.")
	assert(sanitized.visited_regions == ["ashen", "emerald_forest"],
		"Loading must remove unknown and duplicate visited-region entries.")
	if FileAccess.file_exists(sanitization_path):
		DirAccess.remove_absolute(sanitization_absolute_path)

	QuestManager.currency = original_currency
	QuestManager.save_progress()
	print("PASS: region graph, ability gates, room metrics, persistence round-trip, save sanitization and isolated save data.")
	if FileAccess.file_exists(progression.save_path):
		DirAccess.remove_absolute(test_save_path)
	quit(0)
