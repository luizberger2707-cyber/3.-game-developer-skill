extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/lost_ocean.tscn") as PackedScene
	assert(packed != null, "Lost Ocean scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var tide := region.get_node_or_null("TidalSurge") as TidalSurge
	assert(tide != null, "Lost Ocean needs its tidal surge")
	assert(tide.monitoring and tide.get_node_or_null("CollisionShape2D") != null)
	assert(tide.flood_duration > 0.0 and tide.ebb_duration > 0.0)
	var player := region.get_node("Player") as CharacterBody2D
	assert(player != null)
	player.velocity = Vector2.ZERO
	tide.set_phase_for_test(TidalSurge.TidePhase.FLOOD)
	tide._apply_tide(player, 0.25)
	assert(player.velocity.x > 0.0 and player.velocity.x <= tide.flow_speed)
	player.velocity = Vector2.ZERO
	tide.set_phase_for_test(TidalSurge.TidePhase.EBB)
	tide._apply_tide(player, 0.25)
	assert(player.velocity.x < 0.0 and player.velocity.x >= -tide.flow_speed)
	player.velocity = Vector2.ZERO
	tide.set_phase_for_test(TidalSurge.TidePhase.SLACK)
	tide._apply_tide(player, 0.25)
	assert(is_zero_approx(player.velocity.x), "Slack tide must not add horizontal force")
	var other := CharacterBody2D.new()
	root.add_child(other)
	tide.set_phase_for_test(TidalSurge.TidePhase.FLOOD)
	tide._apply_tide(other, 0.25)
	assert(is_zero_approx(other.velocity.x), "Tide must only affect Veyr")
	player.velocity = Vector2.ZERO
	RegionProgression.unlocked_abilities.append("Pulso de Maré")
	tide.set_phase_for_test(TidalSurge.TidePhase.FLOOD)
	tide._apply_tide(player, 0.25)
	assert(player.velocity.x > 0.0 and player.velocity.x < tide.flow_speed,
		"Tide Pulse must reduce the force of ocean currents")
	RegionProgression.unlocked_abilities.erase("Pulso de Maré")
	player.velocity = Vector2.ZERO
	RegionProgression.unlocked_abilities.append("Maré Reversa")
	tide.set_phase_for_test(TidalSurge.TidePhase.FLOOD)
	tide._apply_tide(player, 0.25)
	assert(player.velocity.x < 0.0,
		"Reverse Tide must invert the flood current")
	RegionProgression.unlocked_abilities.erase("Maré Reversa")

	print("PASS: Lost Ocean tide cycles, respects Tide Pulse, and reverses with Reverse Tide.")
	quit(0)
