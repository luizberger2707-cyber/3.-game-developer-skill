extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(is_equal_approx(VeyrController.wall_slide_vertical_speed(900.0, 185.0), 185.0),
		"Wall sliding must cap a falling player's vertical speed.")
	assert(is_equal_approx(VeyrController.wall_slide_vertical_speed(90.0, 185.0), 90.0),
		"Wall sliding must not accelerate a player already falling slowly.")
	assert(is_equal_approx(VeyrController.wall_slide_vertical_speed(-240.0, 185.0), -240.0),
		"Wall sliding must not interrupt upward movement.")
	assert(is_zero_approx(VeyrController.wall_slide_vertical_speed(90.0, 0.0)),
		"A zero slide cap must stop downward movement.")
	assert(VeyrController.wall_jump_is_available(0.08, Vector2.LEFT),
		"A short grace window should allow jumping just after leaving a wall.")
	assert(not VeyrController.wall_jump_is_available(0.0, Vector2.LEFT),
		"The wall-jump grace window must expire cleanly.")
	assert(not VeyrController.wall_jump_is_available(0.08, Vector2.UP),
		"A floor or ceiling normal must not qualify as a wall jump.")
	assert(not VeyrController.wall_jump_is_available(0.08, Vector2.LEFT, true),
		"Grounded jump input must take priority over a nearby wall.")
	var right_wall_jump := VeyrController.wall_jump_velocity(Vector2.LEFT)
	assert(right_wall_jump.x < 0.0 and right_wall_jump.y < 0.0,
		"A wall on the player's right must launch the player up and left.")
	var left_wall_jump := VeyrController.wall_jump_velocity(Vector2.RIGHT)
	assert(left_wall_jump.x > 0.0 and left_wall_jump.y < 0.0,
		"A wall on the player's left must launch the player up and right.")
	var neutral_wall_jump := VeyrController.wall_jump_velocity(Vector2.ZERO)
	assert(neutral_wall_jump.x < 0.0 and neutral_wall_jump.y < 0.0,
		"A degenerate wall normal must still produce a safe upward escape.")
	var bounded_jump := VeyrController.wall_jump_velocity(Vector2.RIGHT, 2000.0, -2000.0)
	assert(bounded_jump.x <= 520.0 and bounded_jump.y >= -720.0,
		"Wall-jump tuning inputs must remain bounded.")
	var packed := load("res://scenes/player.tscn") as PackedScene
	assert(packed != null, "The player scene must remain loadable.")
	var player := packed.instantiate() as VeyrController
	root.add_child(player)
	assert(player.wall_slide_speed > 0.0 and player.wall_jump_input_lock > 0.0 and player.wall_coyote_time > 0.0,
		"Wall traversal must have playable slide and input-lock settings.")
	player.queue_free()
	print("PASS: wall slide caps falls and wall jumps launch away from either side.")
	quit()
