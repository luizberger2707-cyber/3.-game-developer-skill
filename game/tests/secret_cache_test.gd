extends SceneTree

const CACHE_SCENE := preload("res://scenes/secret_cache.tscn")
const REGION_SAVE := "user://secret_cache_region_test.cfg"
const QUEST_SAVE := "user://secret_cache_quest_test.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var original_currency := QuestManager.currency
	var original_quest_states := QuestManager.quest_states.duplicate(true)
	var original_inventory := QuestManager.inventory.duplicate(true)
	var original_secrets := RegionProgression.discovered_secrets.duplicate()
	var original_region_save := RegionProgression.save_path
	var original_quest_save := QuestManager.save_path
	RegionProgression.save_path = REGION_SAVE
	QuestManager.save_path = QUEST_SAVE
	RegionProgression.discovered_secrets.clear()
	QuestManager.quest_states.clear()
	QuestManager.currency = 0
	QuestManager.inventory.clear()
	QuestManager.save_progress()
	RegionProgression.save_progress()

	assert(not QuestManager.can_start_quest("mapa_dos_escondidos"), "Nima's follow-up quest must stay locked until the first cartography quest is complete.")
	QuestManager.quest_states["nima"] = {"status": "completed", "objectives": {}}
	assert(QuestManager.can_start_quest("mapa_dos_escondidos"), "Completing Nima's first quest should unlock the hidden atlas quest.")
	assert(QuestManager.start_quest("mapa_dos_escondidos"), "Nima's hidden atlas quest should start after her first cartography quest.")
	var inventory_events: Array[String] = []
	QuestManager.inventory_changed.connect(func(item_id: String, amount: int, total: int) -> void:
		inventory_events.append("%s:%d:%d" % [item_id, amount, total])
	)
	var secret_events: Array[String] = []
	RegionProgression.secret_discovered.connect(func(id: String, fragments: int, item_id: String) -> void:
		secret_events.append("%s:%d:%s" % [id, fragments, item_id])
	)
	var opened_events: Array[String] = []
	var cache: SecretCache = CACHE_SCENE.instantiate()
	cache.secret_id = "secret_cache_test_unique"
	cache.currency_reward = 25
	cache.item_id = "forest_seed_test"
	cache.opened.connect(func(id: String, fragments: int, item: String) -> void:
		opened_events.append("%s:%d:%s" % [id, fragments, item])
	)
	root.add_child(cache)
	await process_frame
	var player := Node2D.new()
	player.add_to_group("player")
	root.add_child(player)
	cache._on_body_entered(player)
	assert(RegionProgression.is_secret_discovered("secret_cache_test_unique"),
		"Opening a secret cache must persist its unique discovery ID.")
	assert(QuestManager.currency == 25,
		"The secret cache should award its configured fragment reward.")
	assert(int(QuestManager.inventory.get("forest_seed_test", 0)) == 1,
		"The secret cache should add its unique relic to the inventory.")
	assert(inventory_events == ["forest_seed_test:1:1"],
		"Adding a relic should notify the live inventory UI with the new stack total.")
	assert(QuestManager.add_item("", 1) == 0,
		"Inventory must reject items without an identifier.")
	assert(QuestManager.add_item("forest_seed_test", 0) == 1,
		"Inventory must reject zero-quantity item additions.")
	assert(opened_events == ["secret_cache_test_unique:25:forest_seed_test"],
		"A successful cache opening should emit exactly one reward event.")
	assert(not RegionProgression.discover_secret("secret_cache_test_unique", 25, "forest_seed_test"),
		"A previously opened cache must never grant duplicate rewards.")
	assert(QuestManager.currency == 25 and int(QuestManager.inventory.get("forest_seed_test", 0)) == 1,
		"Duplicate discovery attempts must not change currency or inventory.")

	assert(secret_events == ["secret_cache_test_unique:25:forest_seed_test"],
		"A newly discovered cache should emit one HUD-ready reward event.")
	assert(int(QuestManager.get_quest_state("mapa_dos_escondidos").objectives.secret_caches.current) == 1,
		"Finding the first cache must advance Nima's secret cartography quest.")
	assert(RegionProgression.discover_secret("secret_cache_test_second", 0, ""),
		"A second unique secret cache should be recorded.")
	assert(RegionProgression.discover_secret("secret_cache_test_third", 0, ""),
		"A third unique secret cache should be recorded.")
	assert(int(QuestManager.get_quest_state("mapa_dos_escondidos").objectives.secret_caches.current) == 3,
		"Three unique cache discoveries must complete Nima's evidence objective.")
	assert(QuestManager.get_quest_status("mapa_dos_escondidos") == "ready_to_claim",
		"Finding all three caches must make Nima's quest ready to claim.")
	assert(QuestManager.claim_quest("mapa_dos_escondidos"), "Nima should accept the completed secret atlas evidence.")
	assert(QuestManager.currency == 115, "The follow-up quest should award its 90-fragment reward in addition to the first cache reward.")
	assert(int(QuestManager.inventory.get("secret_atlas", 0)) == 1, "Completing the hidden atlas quest should award the Secret Atlas relic.")
	assert(QuestManager.get_quest_status("mapa_dos_escondidos") == "completed", "Claiming the atlas reward should complete the quest.")

	var progression_script := load("res://scripts/region_progression.gd")
	var restored: Variant = progression_script.new()
	restored.save_path = REGION_SAVE
	root.add_child(restored)
	await process_frame
	assert(restored.is_secret_discovered("secret_cache_test_unique"),
		"Secret cache discoveries must survive a progression save/load cycle.")

	QuestManager.quest_states = original_quest_states
	QuestManager.currency = original_currency
	QuestManager.inventory = original_inventory
	QuestManager.save_path = original_quest_save
	QuestManager.save_progress()
	RegionProgression.save_path = original_region_save
	RegionProgression.discovered_secrets = original_secrets
	RegionProgression.save_progress()
	if FileAccess.file_exists(REGION_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(REGION_SAVE))
	if FileAccess.file_exists(QUEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(QUEST_SAVE))
	print("PASS: secret cache one-time rewards, relic inventory, duplicate protection and persistent discovery.")
	quit(0)
