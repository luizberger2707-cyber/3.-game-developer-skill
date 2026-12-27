extends SceneTree

class CurrentTestPlayer extends CharacterBody2D:
	var abilities: Array[String] = []

	func has_ability(ability_id: String) -> bool:
		return abilities.has(ability_id)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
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

	# Exercise the real body integration, not only the static tuning helpers.
	var player := CurrentTestPlayer.new()
	player.add_to_group("player")
	root.add_child(player)
	var current := EnvironmentalCurrent.new()
	current.current_direction = Vector2.RIGHT
	current.current_speed = 185.0
	current.current_acceleration = 520.0

	current.apply_current(player, 1.0)
	assert(is_equal_approx(player.velocity.x, 185.0),
		"An unmodified player should be carried by the current at its configured speed.")

	player.velocity = Vector2.ZERO
	player.abilities = ["Pulso de Maré"]
	current.apply_current(player, 1.0)
	assert(is_equal_approx(player.velocity.x, 74.0),
		"Pulso de Maré should reduce the actual current force to forty percent.")

	player.velocity = Vector2.ZERO
	player.abilities = ["Maré Reversa"]
	current.apply_current(player, 1.0)
	assert(is_equal_approx(player.velocity.x, -185.0),
		"Maré Reversa should reverse the actual current force.")

	player.velocity = Vector2.ZERO
	player.abilities = ["Maré Reversa", "Pulso de Maré"]
	current.apply_current(player, 1.0)
	assert(is_equal_approx(player.velocity.x, -74.0),
		"Both tide abilities should combine reversal with reduced current force.")

	player.velocity = Vector2.ZERO
	current.apply_exit_momentum(player)
	assert(is_equal_approx(player.velocity.x, -25.9),
		"Leaving a reversed, weakened current should preserve the matching momentum.")

	player.queue_free()
	print("Environmental current ability integration and exit momentum checks passed")
	quit()
