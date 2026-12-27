extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	const BOSS_ID := "thornmother_vire"
	RegionProgression.defeated_bosses.erase(BOSS_ID)
	var spawner := BossEncounterSpawner.new()
	spawner.boss_id = BOSS_ID
	var observed := {"health": 0, "maximum": 0, "health_events": 0, "defeated": false}
	spawner.boss_health_changed.connect(func(current: int, maximum: int) -> void:
		observed.health = current
		observed.maximum = maximum
		observed.health_events += 1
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
	spawner.boss.health = 1
	spawner.boss.take_damage(1, 1)
	assert(observed.defeated, "Spawner should continue forwarding the boss defeat signal")
	spawner.queue_free()
	print("PASS: Boss encounter spawner forwards initial health and defeat signals.")
	quit(0)
