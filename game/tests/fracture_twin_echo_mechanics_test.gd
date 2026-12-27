extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(FracturedBoss.is_mirror_step_move("delayed_mirror"),
		"Fracture Twin's signature move must use the mirror-step teleport.")
	assert(FracturedBoss.move_family("delayed_mirror") == "trick",
		"Delayed Mirror must remain a trick attack with a reposition.")
	assert(FracturedBoss.hazard_count_for_move("delayed_mirror") == 2,
		"The original position must produce two echo strike zones.")
	var left_offset := FracturedBoss.signature_hazard_offset("fracture_twin", "delayed_mirror", 0, 2, 125.0)
	var right_offset := FracturedBoss.signature_hazard_offset("fracture_twin", "delayed_mirror", 1, 2, 125.0)
	assert(left_offset.x < 0.0 and right_offset.x > 0.0,
		"Echo zones must spread to both sides of the old position.")
	assert(left_offset.y < 0.0 and right_offset.y > 0.0,
		"Echo zones must be vertically staggered.")

	assert(is_equal_approx(BossHazard.telegraph_duration_for_move("delayed_mirror"), 0.94),
		"Echo zones must give the player time to react.")
	assert(BossHazard.warning_color_for_move("delayed_mirror") == Color(0.72, 0.46, 1.0, 0.58),
		"Echo zones must use a distinct violet warning.")
	assert(is_equal_approx(BossHazard.active_duration_for_move("delayed_mirror"), 0.5))
	assert(is_equal_approx(BossHazard.sequence_delay_for_move("delayed_mirror", 1), 0.24),
		"The second echo zone must activate after the first.")

	print("PASS: Fracture Twin teleports away and leaves two staggered, telegraphed mirror strikes at its former position.")
	quit(0)
