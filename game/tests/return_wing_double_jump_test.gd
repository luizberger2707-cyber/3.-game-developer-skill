extends SceneTree

func _initialize() -> void:
	_run()

func _run() -> void:
	assert(not VeyrController.return_wing_jump_available(0, false),
		"Return Wing must not allow an extra jump before it is unlocked.")
	assert(VeyrController.return_wing_jump_available(0, true),
		"Unlocked Return Wing should allow one extra mid-air jump.")
	assert(not VeyrController.return_wing_jump_available(1, true),
		"Return Wing must not allow a third jump before landing.")
	assert(not VeyrController.return_wing_jump_available(2, true),
		"Unexpected jump counters must remain safely locked.")
	var left := VeyrController.return_wing_burst_direction(0, 5)
	var center := VeyrController.return_wing_burst_direction(2, 5)
	var right := VeyrController.return_wing_burst_direction(4, 5)
	assert(left.x < 0.0 and right.x > 0.0,
		"Return Wing feathers should fan out symmetrically.")
	assert(is_equal_approx(left.length(), 1.0) and is_equal_approx(center.length(), 1.0) and is_equal_approx(right.length(), 1.0),
		"Return Wing burst directions should be normalized.")
	assert(center.is_equal_approx(Vector2.UP),
		"The center feather should travel vertically upward.")
	print("PASS: Return Wing grants exactly one mid-air jump and emits a symmetric feather burst.")
	quit(0)
