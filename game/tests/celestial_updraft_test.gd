extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/sky_city.tscn") as PackedScene
	assert(packed != null, "Celestial City scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var updraft := region.get_node_or_null("CelestialUpdraft") as CelestialUpdraft
	assert(updraft != null, "Celestial City needs its updraft")
	assert(updraft.monitoring and updraft.get_node_or_null("CollisionShape2D") != null)
	assert(updraft.lift_speed > 0.0 and updraft.lift_acceleration > 0.0)
	var player := region.get_node("Player") as CharacterBody2D
	assert(player != null)
	player.velocity = Vector2.ZERO
	updraft._apply_lift(player, 0.25)
	assert(player.velocity.y < 0.0 and player.velocity.y >= -updraft.lift_speed)
	assert(player.velocity.x > 0.0 and player.velocity.x <= updraft.horizontal_drift)
	var other := CharacterBody2D.new()
	root.add_child(other)
	updraft._apply_lift(other, 0.25)
	assert(is_zero_approx(other.velocity.y), "Updraft must only affect Veyr")

	print("PASS: Celestial City updraft lifts Veyr with a controlled drift.")
	quit(0)
