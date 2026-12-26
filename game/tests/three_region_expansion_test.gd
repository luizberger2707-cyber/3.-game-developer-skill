extends SceneTree

const CASES := [
	{
		"path": "res://scenes/regions/sunken_abyss.tscn",
		"region": "sunken_abyss",
		"boss": "drowned_bell",
		"npcs": 2,
		"previous": "emerald_forest",
		"next": "bone_desert"
	},
	{
		"path": "res://scenes/regions/bone_desert.tscn",
		"region": "bone_desert",
		"boss": "ossuary_colossus",
		"npcs": 1,
		"previous": "sunken_abyss",
		"next": "sky_city"
	},
	{
		"path": "res://scenes/regions/sky_city.tscn",
		"region": "sky_city",
		"boss": "seraph_broken_lift",
		"npcs": 2,
		"previous": "bone_desert",
		"next": "frozen_mountains"
	}
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var progression: Node = root.get_node("RegionProgression")
	for ability in ["Gancho de Esporos", "Pulso de Maré", "Véu de Areia", "Asa de Retorno"]:
		progression.unlock_ability(ability)
	assert(progression.can_travel("emerald_forest", "sunken_abyss"))
	assert(progression.can_travel("sunken_abyss", "bone_desert"))
	assert(progression.can_travel("bone_desert", "sky_city"))
	assert(progression.can_travel("sky_city", "frozen_mountains"))

	for data in CASES:
		var packed := load(str(data.path)) as PackedScene
		assert(packed != null, "Missing region scene: " + str(data.path))
		var region := packed.instantiate()
		root.add_child(region)
		await process_frame
		assert(region.get_node_or_null("Player") != null, "Region requires Veyr: " + str(data.region))
		assert(region.get_node_or_null("ReturnGate") != null, "Region requires a return gate: " + str(data.region))
		assert(region.get_node_or_null("ExitGate") != null, "Region requires a forward gate: " + str(data.region))
		assert(region.get_node_or_null("RegionalShrine") != null, "Region requires a checkpoint: " + str(data.region))
		assert(region.get_node_or_null("QuestObjectives") != null, "Region requires quest objectives: " + str(data.region))
		var boss_spawner: BossEncounterSpawner = region.get_node("BossSpawner")
		assert(boss_spawner.boss != null, "Boss must spawn: " + str(data.boss))
		assert(boss_spawner.boss.boss_id == str(data.boss), "Wrong boss in " + str(data.region))
		assert(get_nodes_in_group("story_npcs").size() == int(data.npcs), "Wrong NPC population in " + str(data.region))
		region.queue_free()
		await process_frame

	print("PASS: Abismo Submerso, Deserto dos Ossos and Cidade Celestial scenes, gates, checkpoints, NPCs, objectives and bosses.")
	quit(0)
