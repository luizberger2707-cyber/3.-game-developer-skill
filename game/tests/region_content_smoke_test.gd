extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/emerald_forest.tscn") as PackedScene
	assert(packed != null, "Emerald Forest scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await process_frame
	assert(region.get_node_or_null("Player") != null, "Forest must contain the player")
	var ambience := region.get_node_or_null("BiomeAmbience")
	assert(ambience != null, "Forest must contain biome ambience")
	assert(ambience.region_id == "emerald_forest", "Forest must use its own ambience palette")
	assert(ambience.follow_target == region.get_node("Player"), "Forest ambience must follow Veyr")
	assert(region.get_node_or_null("ReturnGate") != null, "Forest must contain a return gate")
	assert(region.get_node_or_null("ForestNPCSpawner") != null, "Forest must spawn its story NPCs")
	assert(region.get_node_or_null("ForestQuestObjectives") != null, "Forest must spawn its quest objectives")
	var spawner: BossEncounterSpawner = region.get_node("BossSpawner")
	assert(spawner.boss != null, "Thornmother must spawn")
	assert(spawner.boss.boss_id == "thornmother_vire")
	assert(get_nodes_in_group("story_npcs").size() == 3, "Forest must contain Iven, Aru and Vell")
	var progression: Node = root.get_node("RegionProgression")
	assert(progression.can_travel("emerald_forest", "ashen"), "Return route must be traversable")
	print("PASS: Emerald Forest scene, player, return gate, three NPCs, quest spawner and Thornmother encounter.")
	quit(0)
