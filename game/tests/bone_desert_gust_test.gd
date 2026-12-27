extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/bone_desert.tscn") as PackedScene
	assert(packed != null, "Bone Desert scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var gust := region.get_node_or_null("SandstormGust") as SandstormGust
	assert(gust != null, "Desert needs a timed sandstorm gust")
	assert(gust.monitoring and gust.get_node_or_null("CollisionShape2D") != null)
	assert(gust.warning_duration > 0.0 and gust.gust_duration > 0.0)
	var player := region.get_node("Player") as VeyrController
	assert(player != null, "Desert region must contain Veyr")
	player.velocity = Vector2.ZERO
	gust.activate_gust()
	gust.apply_gust(player, 0.25)
	assert(player.velocity.x > 0.0 and player.velocity.x <= gust.wind_speed,
		"Gust should accelerate player in wind direction without exceeding its target")
	var neutral := CharacterBody2D.new()
	root.add_child(neutral)
	gust.apply_gust(neutral, 0.25)
	assert(neutral.velocity == Vector2.ZERO, "Gust must not move non-player bodies")
	gust.wind_direction = Vector2.ZERO
	player.velocity = Vector2.ZERO
	gust.apply_gust(player, 0.25)
	assert(player.velocity == Vector2.ZERO, "Zero wind direction must be harmless")
	gust.wind_direction = Vector2.RIGHT
	RegionProgression.unlocked_abilities.append("Véu de Areia")
	gust.apply_gust(player, 0.25)
	assert(player.velocity.x > 0.0 and player.velocity.x <= gust.wind_speed * 0.5,
		"Sand Veil must reduce the force of desert gusts")
	RegionProgression.unlocked_abilities.erase("Véu de Areia")

	print("PASS: Bone Desert gust warns, activates, and respects Sand Veil.")
	quit(0)
