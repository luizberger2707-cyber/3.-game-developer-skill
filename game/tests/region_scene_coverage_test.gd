extends SceneTree
## Structural smoke coverage for every region represented in the canonical world manifest.

const REGION_SCENES := {
	"ashen": "res://scenes/world.tscn",
	"emerald_forest": "res://scenes/regions/emerald_forest.tscn",
	"sunken_abyss": "res://scenes/regions/sunken_abyss.tscn",
	"bone_desert": "res://scenes/regions/bone_desert.tscn",
	"sky_city": "res://scenes/regions/sky_city.tscn",
	"frozen_mountains": "res://scenes/regions/frozen_mountains.tscn",
	"eternal_volcano": "res://scenes/regions/eternal_volcano.tscn",
	"cursed_swamp": "res://scenes/regions/cursed_swamp.tscn",
	"mushroom_kingdom": "res://scenes/regions/mushroom_kingdom.tscn",
	"forgotten_cathedral": "res://scenes/regions/forgotten_cathedral.tscn",
	"soul_garden": "res://scenes/regions/soul_garden.tscn",
	"mechanical_empire": "res://scenes/regions/mechanical_empire.tscn",
	"lost_ocean": "res://scenes/regions/lost_ocean.tscn",
	"fractured_dimension": "res://scenes/regions/fractured_dimension.tscn",
	"ancient_throne": "res://scenes/regions/ancient_throne.tscn"
}

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var manifest_regions: Array = RegionProgression.manifest.get("regions", [])
	assert(REGION_SCENES.size() == manifest_regions.size(),
		"Every canonical region must have exactly one playable scene mapping.")

	for region_data in manifest_regions:
		var region_id := str(region_data.get("id", ""))
		assert(REGION_SCENES.has(region_id), "Missing scene mapping for region: " + region_id)
		var scene_path := str(REGION_SCENES[region_id])
		assert(ResourceLoader.exists(scene_path), "Missing region scene: " + scene_path)
		var packed := load(scene_path) as PackedScene
		assert(packed != null, "Region scene failed to load: " + scene_path)
		var region := packed.instantiate() as Node2D
		assert(region != null, "Region root must be a Node2D: " + scene_path)

		assert(region.get_node_or_null("Player") != null, region_id + ": missing player")
		assert(region.get_node_or_null("HUD/Health") != null, region_id + ": missing health HUD")
		assert(region.get_node_or_null("HUD/Charges") != null, region_id + ": missing essence HUD")
		assert(region.get_node_or_null("HUD/Quest") != null, region_id + ": missing quest HUD")
		assert(region.get_node_or_null("HUD/Message") != null, region_id + ": missing message HUD")

		var expected_boss_id := str(region_data.get("boss_id", ""))
		assert(not expected_boss_id.is_empty(), region_id + ": manifest must assign a regional boss")
		var boss_scene_path := "res://scenes/bosses/%s.tscn" % expected_boss_id
		assert(ResourceLoader.exists(boss_scene_path), region_id + ": missing boss scene " + boss_scene_path)
		var boss_packed := load(boss_scene_path) as PackedScene
		assert(boss_packed != null, region_id + ": boss scene failed to load " + boss_scene_path)
		var boss_instance := boss_packed.instantiate() as FracturedBoss
		assert(boss_instance != null, region_id + ": boss scene root must inherit FracturedBoss")
		assert(boss_instance.boss_id == expected_boss_id,
			"%s: boss scene identity %s does not match manifest %s" % [region_id, boss_instance.boss_id, expected_boss_id])
		boss_instance.free()

		if region_id == "ashen":
			assert(region.get_node_or_null("AshenNPCSpawner") != null, "Ashen: missing NPC spawner")
			assert(region.get_node_or_null("AshenQuestObjectives") != null, "Ashen: missing quest objective spawner")
			var ashen_boss := region.get_node_or_null("AshenWarden") as FracturedBoss
			assert(ashen_boss != null, "Ashen: missing regional guardian")
			assert(ashen_boss.boss_id == expected_boss_id,
				"Ashen Warden scene identity must match the canonical boss roster.")
		else:
			assert(region.get_node_or_null("BossSpawner") != null, region_id + ": missing boss spawner")
			var boss_spawner := region.get_node("BossSpawner") as BossEncounterSpawner
			assert(boss_spawner != null, region_id + ": BossSpawner must use the shared encounter controller")
			assert(boss_spawner.boss_id == expected_boss_id,
				"%s: configured boss %s does not match manifest boss %s" % [region_id, boss_spawner.boss_id, expected_boss_id])
			if region_id == "emerald_forest":
				assert(region.get_node_or_null("ForestNPCSpawner") != null, "Emerald Forest: missing NPC spawner")
				assert(region.get_node_or_null("ForestQuestObjectives") != null, "Emerald Forest: missing quest objective spawner")
			else:
				assert(region.get_node_or_null("NPCSpawner") != null, region_id + ": missing NPC spawner")
				assert(region.get_node_or_null("QuestObjectives") != null, region_id + ": missing quest objective spawner")

		var gate_count := 0
		for child in region.get_children():
			if child is RegionGate:
				gate_count += 1
				assert(RegionProgression.region_exists(child.destination_region),
					"%s: gate %s targets an unknown region %s" % [region_id, child.name, child.destination_region])
				var canonical_gate := RegionProgression.gate_for_route(region_id, child.destination_region)
				assert(not canonical_gate.is_empty(),
					"%s: gate %s is not present in the canonical world graph" % [region_id, child.name])
				var expected_scene := "res://scenes/world.tscn" if child.destination_region == "ashen" else "res://scenes/regions/%s.tscn" % child.destination_region
				assert(child.destination_scene == expected_scene,
					"%s: gate %s scene does not match its destination region" % [region_id, child.name])
				assert(ResourceLoader.exists(child.destination_scene),
					"%s: gate %s points to a missing scene %s" % [region_id, child.name, child.destination_scene])
		assert(gate_count > 0, region_id + ": no traversable region gate is present")

		var room_zone_count := 0
		for child in region.get_children():
			if child is Area2D and str(child.name).begins_with("RoomDiscovery"):
				room_zone_count += 1
		var expected_rooms := RegionProgression.region_room_count(region_id)
		assert(room_zone_count == expected_rooms,
			"%s: expected %d room discovery zones, found %d" % [region_id, expected_rooms, room_zone_count])
		region.free()

	print("PASS: all 15 canonical regions load with player, HUD, valid region gates, encounter/NPC/quest systems, and complete room-discovery coverage.")
	quit(0)
