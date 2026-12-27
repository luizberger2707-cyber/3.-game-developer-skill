extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/mushroom_kingdom.tscn") as PackedScene
	assert(packed != null, "Mushroom Kingdom scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var spring := region.get_node_or_null("BounceMushroom") as MushroomSpring
	assert(spring != null, "Mushroom Kingdom needs a bounce mushroom")
	assert(spring.monitoring and spring.get_node_or_null("CollisionShape2D") != null)
	var player := region.get_node("Player") as CharacterBody2D
	assert(player != null)
	player.velocity.y = 120.0
	spring._on_body_entered(player)
	assert(is_equal_approx(player.velocity.y, spring.bounce_velocity),
		"Falling player should be launched upward")
	player.velocity.y = 0.0
	spring._on_body_entered(player)
	assert(is_equal_approx(player.velocity.y, 0.0),
		"Spring should not relaunch the same player before leaving")
	spring._on_body_exited(player)
	player.velocity.y = -240.0
	spring._on_body_entered(player)
	assert(is_equal_approx(player.velocity.y, -240.0),
		"Spring should not interrupt a player already moving upward")
	spring._on_body_exited(player)
	RegionProgression.unlocked_abilities.append("Passo Micelial")
	player.velocity.y = 120.0
	spring._on_body_entered(player)
	assert(is_equal_approx(player.velocity.y, spring.bounce_velocity * 1.18),
		"Mycelial Step must strengthen mushroom spring launches")
	RegionProgression.unlocked_abilities.erase("Passo Micelial")

	print("PASS: Mushroom spring launches Veyr and respects Mycelial Step.")
	quit(0)
