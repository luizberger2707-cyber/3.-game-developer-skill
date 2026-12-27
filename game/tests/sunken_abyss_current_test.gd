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

	# Traversal abilities must also affect the ordinary regional current field.
	assert(EnvironmentalCurrent.adjusted_direction(Vector2.RIGHT, false) == Vector2.RIGHT)
	assert(EnvironmentalCurrent.adjusted_direction(Vector2.RIGHT, true) == Vector2.LEFT,
		"Reverse Tide must reverse ordinary current fields.")
	assert(is_equal_approx(EnvironmentalCurrent.adjusted_strength(185.0, false), 185.0))
	assert(is_equal_approx(EnvironmentalCurrent.adjusted_strength(185.0, true), 74.0),
		"Tide Pulse must reduce current speed to 40 percent.")
	var veyr := region.get_node("Player") as VeyrController
	assert(veyr != null, "The region must contain Veyr.")
	veyr.velocity = Vector2.ZERO
	RegionProgression.unlocked_abilities.append("Pulso de Maré")
	current.apply_current(veyr, 0.25)
	assert(veyr.velocity.x > 0.0 and veyr.velocity.x < current.current_speed,
		"Tide Pulse must soften the Sunken Abyss current.")
	RegionProgression.unlocked_abilities.erase("Pulso de Maré")
	veyr.velocity = Vector2.ZERO
	RegionProgression.unlocked_abilities.append("Maré Reversa")
	current.apply_current(veyr, 0.25)
	assert(veyr.velocity.x < 0.0,
		"Reverse Tide must reverse the Sunken Abyss current.")
	RegionProgression.unlocked_abilities.erase("Maré Reversa")

	print("PASS: Sunken Abyss currents are bounded, affect only Veyr, and respond to Tide Pulse and Reverse Tide.")
	quit(0)
