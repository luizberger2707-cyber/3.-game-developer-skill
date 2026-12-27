extends SceneTree

const CASES := [
	{"path":"res://scenes/regions/sunken_abyss.tscn","region":"sunken_abyss","boss":"drowned_bell","npcs":2,"previous":"emerald_forest","next":"bone_desert"},
	{"path":"res://scenes/regions/bone_desert.tscn","region":"bone_desert","boss":"ossuary_colossus","npcs":1,"previous":"sunken_abyss","next":"sky_city"},
	{"path":"res://scenes/regions/sky_city.tscn","region":"sky_city","boss":"seraph_broken_lift","npcs":2,"previous":"bone_desert","next":"frozen_mountains"},
	{"path":"res://scenes/regions/frozen_mountains.tscn","region":"frozen_mountains","boss":"frozen_hour","npcs":2,"previous":"sky_city","next":"eternal_volcano"},
	{"path":"res://scenes/regions/eternal_volcano.tscn","region":"eternal_volcano","boss":"cinder_sovereign","npcs":2,"previous":"frozen_mountains","next":"cursed_swamp"},
	{"path":"res://scenes/regions/cursed_swamp.tscn","region":"cursed_swamp","boss":"mire_matron","npcs":1,"previous":"eternal_volcano","next":"mushroom_kingdom"},
	{"path":"res://scenes/regions/mushroom_kingdom.tscn","region":"mushroom_kingdom","boss":"mycella_shared_crown","npcs":2,"previous":"cursed_swamp","next":"forgotten_cathedral"},
	{"path":"res://scenes/regions/forgotten_cathedral.tscn","region":"forgotten_cathedral","boss":"unwritten_bishop","npcs":2,"previous":"mushroom_kingdom","next":"soul_garden"},
	{"path":"res://scenes/regions/soul_garden.tscn","region":"soul_garden","boss":"ashas_regret","npcs":1,"previous":"forgotten_cathedral","next":"mechanical_empire"},
	{"path":"res://scenes/regions/mechanical_empire.tscn","region":"mechanical_empire","boss":"engine_regent","npcs":1,"previous":"soul_garden","next":"lost_ocean"},
	{"path":"res://scenes/regions/lost_ocean.tscn","region":"lost_ocean","boss":"leviathan_lost_port","npcs":1,"previous":"mechanical_empire","next":"fractured_dimension"},
	{"path":"res://scenes/regions/fractured_dimension.tscn","region":"fractured_dimension","boss":"fracture_twin","npcs":1,"previous":"lost_ocean","next":"ancient_throne"},
	{"path":"res://scenes/regions/ancient_throne.tscn","region":"ancient_throne","boss":"empty_regent","npcs":1,"previous":"fractured_dimension","next":""}
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var progression: Node = root.get_node("RegionProgression")
	var abilities := [
		"Gancho de Esporos", "Pulso de Maré", "Véu de Areia", "Asa de Retorno",
		"Âncora Gravitacional", "Núcleo Térmico", "Sopro Purificador",
		"Passo Micelial", "Ressonância", "Passagem Etérea", "Chave de Fase", "Maré Reversa", "Síntese"
	]
	for ability in abilities:
		progression.unlock_ability(ability)
	var routes := [
		["emerald_forest", "sunken_abyss"], ["sunken_abyss", "bone_desert"],
		["bone_desert", "sky_city"], ["sky_city", "frozen_mountains"],
		["frozen_mountains", "eternal_volcano"], ["eternal_volcano", "cursed_swamp"],
		["cursed_swamp", "mushroom_kingdom"], ["mushroom_kingdom", "forgotten_cathedral"],
		["forgotten_cathedral", "soul_garden"], ["soul_garden", "mechanical_empire"],
		["mechanical_empire", "lost_ocean"], ["lost_ocean", "fractured_dimension"],
		["fractured_dimension", "ancient_throne"]
	]
	for route in routes:
		assert(progression.can_travel(str(route[0]), str(route[1])), "Route gate failed: %s -> %s" % [route[0], route[1]])

	for data in CASES:
		var packed := load(str(data.path)) as PackedScene
		assert(packed != null, "Missing region scene: " + str(data.path))
		var region := packed.instantiate()
		root.add_child(region)
		await process_frame
		assert(region.get_node_or_null("Player") != null, "Region requires Veyr: " + str(data.region))
		var ambience := region.get_node_or_null("BiomeAmbience")
		assert(ambience != null, "Region requires biome ambience: " + str(data.region))
		assert(ambience.region_id == str(data.region), "Biome ambience palette mismatch: " + str(data.region))
		assert(ambience.follow_target == region.get_node("Player"), "Biome ambience must follow Veyr: " + str(data.region))
		assert(region.get_node_or_null("ReturnGate") != null, "Region requires a return gate: " + str(data.region))
		if not str(data.next).is_empty():
			assert(region.get_node_or_null("ExitGate") != null, "Region requires a forward gate: " + str(data.region))
		assert(region.get_node_or_null("RegionalShrine") != null, "Region requires a checkpoint: " + str(data.region))
		assert(region.get_node_or_null("QuestObjectives") != null, "Region requires quest objectives: " + str(data.region))
		var boss_spawner: BossEncounterSpawner = region.get_node("BossSpawner")
		assert(boss_spawner.boss != null, "Boss must spawn: " + str(data.boss))
		assert(boss_spawner.boss.boss_id == str(data.boss), "Wrong boss in " + str(data.region))
		assert(get_nodes_in_group("story_npcs").size() == int(data.npcs), "Wrong NPC population in " + str(data.region))
		region.queue_free()
		await process_frame

	print("PASS: thirteen expanded regions, gates, checkpoints, NPCs, objectives and bosses.")
	quit(0)
