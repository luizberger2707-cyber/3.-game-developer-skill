extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/cursed_swamp.tscn") as PackedScene
	assert(packed != null, "Cursed Swamp scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var mire := region.get_node_or_null("BogMire") as BogMire
	assert(mire != null, "Swamp needs a mire traversal zone")
	assert(mire.monitoring and mire.get_node_or_null("CollisionShape2D") != null)
	assert(mire.movement_multiplier > 0.1 and mire.movement_multiplier < 1.0)
	var player := region.get_node("Player") as VeyrController
	assert(player != null)
	mire._on_body_entered(player)
	assert(is_equal_approx(player.movement_speed_multiplier, mire.movement_multiplier),
		"Entering mire should reduce player movement speed")
	mire._on_body_exited(player)
	assert(is_equal_approx(player.movement_speed_multiplier, 1.0),
		"Leaving mire should restore player movement speed")
	RegionProgression.unlocked_abilities.append("Sopro Purificador")
	mire._on_body_entered(player)
	assert(is_equal_approx(player.movement_speed_multiplier, 1.0),
		"Purifying Breath must prevent mire slowdown")
	RegionProgression.unlocked_abilities.erase("Sopro Purificador")

	print("PASS: Cursed Swamp mire slows Veyr and restores normal movement on exit.")
	quit(0)
