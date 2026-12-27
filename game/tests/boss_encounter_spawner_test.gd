extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(AdventureRegion.boss_health_label_text("Thornmother Vire", 8, 10) == "Thornmother Vire  " + "■ ".repeat(8) + "□ ".repeat(2),
		"Boss HUD text should show the full starting health before the first damage event.")
	assert(AdventureRegion.boss_health_label_text("Guardian", 12, 10) == "Guardian  " + "■ ".repeat(10),
		"Boss HUD formatting must clamp health to its configured maximum.")
	assert(AdventureRegion.boss_health_label_text("Guardian", -2, 10) == "Guardian  " + "□ ".repeat(10),
		"Boss HUD formatting must safely clamp negative health.")
	assert(RegionWorld.boss_health_label_text(8, 10) == "THORNMOTHER VIRE  " + "■ ".repeat(8) + "□ ".repeat(2),
		"Emerald Forest boss HUD must display initial health without waiting for a damage signal.")
	assert(RegionWorld.boss_health_label_text(12, 10) == "THORNMOTHER VIRE  " + "■ ".repeat(10),
		"Emerald Forest boss HUD must clamp health to its maximum.")
	assert(RegionWorld.boss_health_label_text(-2, 10) == "THORNMOTHER VIRE  " + "□ ".repeat(10),
		"Emerald Forest boss HUD must clamp negative health.")
	const BOSS_ID := "thornmother_vire"
	RegionProgression.defeated_bosses.erase(BOSS_ID)
	var spawner := BossEncounterSpawner.new()
	spawner.boss_id = BOSS_ID
	var observed := {"health": 0, "maximum": 0, "health_events": 0, "defeated": false, "phase_events": []}
	spawner.boss_health_changed.connect(func(current: int, maximum: int) -> void:
		observed.health = current
		observed.maximum = maximum
		observed.health_events += 1
	)
	spawner.boss_phase_changed.connect(func(current_phase: int) -> void:
		observed.phase_events.append(current_phase)
	)
	spawner.boss_defeated.connect(func(id: String, _reward: String) -> void:
		observed.defeated = id == BOSS_ID
	)
	root.add_child(spawner)
	await process_frame
	assert(spawner.boss != null, "Boss spawner should instantiate its configured guardian")
	assert(observed.health_events > 0, "Spawner must forward the boss's initial health signal from _ready")
	assert(observed.health == spawner.boss.max_health and observed.maximum == spawner.boss.max_health,
		"Initial boss HUD values should match the guardian's starting health")
	spawner.boss.definition["phases"] = 4
	spawner.boss.health = int(spawner.boss.max_health * 0.5)
	spawner.boss.take_damage(1, 1)
	assert(observed.phase_events.size() == 1 and observed.phase_events[0] == spawner.boss.phase,
		"Spawner should forward phase changes so the region HUD can announce boss escalation.")
	assert(spawner.boss.get_node_or_null("PhaseTransitionRing") is Line2D,
		"A phase transition should create a readable expanding visual ring.")
	spawner.boss.phase_transitioning = false
	spawner.boss.health = 1
	spawner.boss.take_damage(1, 1)
	assert(observed.defeated, "Spawner should continue forwarding the boss defeat signal")
	var victory_shards := spawner.get_children().filter(func(node: Node) -> bool: return node is MemoryShard)
	assert(victory_shards.size() == 1,
		"Defeating a regional boss should always create one Memory Shard reward")
	assert((victory_shards[0] as Node2D).global_position == spawner.boss.global_position,
		"Boss victory Memory Shard should appear at the guardian's arena position")
	var victory_fragments := spawner.get_children().filter(func(node: Node) -> bool: return node is FragmentPickup)
	assert(victory_fragments.size() == 1 and victory_fragments[0].amount == 12,
		"Every regional guardian should guarantee a 12-fragment victory reward.")
	assert((victory_fragments[0] as Node2D).global_position == spawner.boss.global_position,
		"Boss fragments should appear at the guardian's arena position.")
	spawner.queue_free()
	await process_frame

	# The Emerald Forest uses RegionWorld rather than AdventureRegion. Verify the
	# real scene hydrates its boss HUD even though the spawner's first signal fired
	# before the region parent connected to it.
	RegionProgression.defeated_bosses.erase(BOSS_ID)
	var forest_scene := load("res://scenes/regions/emerald_forest.tscn") as PackedScene
	assert(forest_scene != null, "Emerald Forest scene must load for the HUD integration test.")
	var forest := forest_scene.instantiate() as Node2D
	root.add_child(forest)
	await process_frame
	var forest_spawner := forest.get_node("BossSpawner") as BossEncounterSpawner
	var forest_boss_label := forest.get_node("HUD/BossHealth") as Label
	assert(forest_spawner.boss != null, "Emerald Forest must spawn Thornmother Vire in a fresh encounter.")
	assert(forest_boss_label.text.count("■") == forest_spawner.boss.max_health,
		"Emerald Forest HUD must display the guardian's full health immediately after scene initialization.")
	forest.queue_free()
	await process_frame
	print("PASS: Boss encounter spawner forwards initial health and defeat signals; Emerald Forest HUD initializes correctly.")
	quit(0)
