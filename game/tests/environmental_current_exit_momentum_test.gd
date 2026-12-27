extends SceneTree

func _initialize() -> void:
	var normal := EnvironmentalCurrent.exit_momentum(Vector2.RIGHT, 200.0, false, false, 0.35)
	assert(is_equal_approx(normal.x, 70.0) and is_zero_approx(normal.y),
		"Leaving a current should preserve a portion of its direction as momentum.")
	var reversed := EnvironmentalCurrent.exit_momentum(Vector2.RIGHT, 200.0, true, false, 0.35)
	assert(is_equal_approx(reversed.x, -70.0),
		"Maré Reversa should reverse the exit momentum.")
	var pulsed := EnvironmentalCurrent.exit_momentum(Vector2.RIGHT, 200.0, false, true, 0.35)
	assert(is_equal_approx(pulsed.x, 28.0),
		"Pulso de Maré should reduce exit momentum.")
	var capped := EnvironmentalCurrent.exit_momentum(Vector2.UP, 200.0, false, false, 2.0)
	assert(is_equal_approx(capped.y, -120.0),
		"Exit momentum ratio should be capped to avoid excessive launch speed.")
	var disabled := EnvironmentalCurrent.exit_momentum(Vector2.ZERO, 200.0, false, false, 0.35)
	assert(disabled == Vector2.ZERO, "A zero-direction current should not add momentum.")
	print("Environmental current exit momentum checks passed")
	quit()
