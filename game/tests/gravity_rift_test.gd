extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/fractured_dimension.tscn") as PackedScene
	assert(packed != null, "Fractured Dimension scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var rift := region.get_node_or_null("GravityRift") as GravityRift
	assert(rift != null and rift.monitoring, "Fractured Dimension needs an active gravity rift")
	assert(rift.get_node_or_null("CollisionShape2D") != null)
	var player := region.get_node("Player") as VeyrController
	assert(player != null)
	assert(is_equal_approx(player.gravity_multiplier, 1.0))
	rift._on_body_entered(player)
	assert(is_equal_approx(player.gravity_multiplier, rift.gravity_scale),
		"Entering the rift should reduce gravity")
	var other := CharacterBody2D.new()
	root.add_child(other)
	rift._on_body_entered(other)
	assert(is_equal_approx(player.gravity_multiplier, rift.gravity_scale),
		"Non-player bodies must not alter Veyr's gravity")
	rift._on_body_exited(player)
	assert(is_equal_approx(player.gravity_multiplier, 1.0),
		"Leaving the rift should restore normal gravity")
	RegionProgression.unlocked_abilities.append("Âncora Gravitacional")
	rift._on_body_entered(player)
	assert(is_equal_approx(player.gravity_multiplier, 1.0),
		"Gravitational Anchor must stabilize gravity inside the rift")
	RegionProgression.unlocked_abilities.erase("Âncora Gravitacional")
	rift._on_body_exited(player)

	print("PASS: Fracture rift lowers gravity for Veyr and restores it on exit.")
	quit(0)
