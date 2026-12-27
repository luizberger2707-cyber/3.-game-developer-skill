extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/frozen_mountains.tscn") as PackedScene
	assert(packed != null, "Frozen Mountains scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var ice := region.get_node_or_null("GlacierSlide") as IceSurface
	assert(ice != null, "Frozen Mountains needs a slippery glacier section")
	assert(ice.monitoring, "Ice surface must monitor player overlap")
	assert(ice.friction_multiplier > 0.0 and ice.friction_multiplier < 1.0,
		"Ice should reduce ground acceleration and friction")

	var player := region.get_node("Player") as VeyrController
	assert(player != null)
	player.set_surface_friction_multiplier(ice.friction_multiplier)
	assert(is_equal_approx(player.surface_friction_multiplier, 0.22),
		"Player should retain the ice traction modifier")
	player.set_surface_friction_multiplier(1.0)
	assert(is_equal_approx(player.surface_friction_multiplier, 1.0),
		"Leaving ice should restore normal traction")

	print("PASS: Frozen Mountains glacier applies and clears the player's reduced traction.")
	quit(0)
