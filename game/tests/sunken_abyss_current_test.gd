extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/sunken_abyss.tscn") as PackedScene
	assert(packed != null, "Sunken Abyss scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var current := region.get_node_or_null("AbyssCurrent") as EnvironmentalCurrent
	assert(current != null, "Sunken Abyss must contain its environmental current")
	assert(current.monitoring, "Current must detect bodies")
	assert(current.current_direction.is_equal_approx(Vector2.RIGHT), "Current should guide traversal deeper into the region")
	assert(current.get_node_or_null("CollisionShape2D") != null, "Current requires a collision volume")
	assert(current.get_node_or_null("Visual") != null, "Current needs a visible flow field")

	var test_player := CharacterBody2D.new()
	test_player.add_to_group("player")
	root.add_child(test_player)
	test_player.velocity = Vector2.ZERO
	current.apply_current(test_player, 0.25)
	assert(test_player.velocity.x > 0.0, "Current should accelerate the player horizontally")
	assert(test_player.velocity.x <= current.current_speed, "Current must respect its speed cap")
	assert(is_zero_approx(test_player.velocity.y), "Horizontal current must not pull the player vertically")

	var neutral_body := CharacterBody2D.new()
	root.add_child(neutral_body)
	neutral_body.velocity = Vector2.ZERO
	current.apply_current(neutral_body, 0.25)
	assert(neutral_body.velocity == Vector2.ZERO, "Current must not affect non-player bodies")

	print("PASS: Sunken Abyss current has a visible trigger and applies bounded movement only to Veyr.")
	quit(0)
