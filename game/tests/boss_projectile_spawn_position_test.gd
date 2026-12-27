extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var origin := Vector2(100.0, 80.0)
	var right := FracturedBoss.projectile_spawn_position(origin, Vector2.RIGHT, 1)
	assert(right.distance_to(origin + Vector2(42.0, 0.0)) < 0.001,
		"Rightward shots should spawn in front of the boss.")
	var vertical := FracturedBoss.projectile_spawn_position(origin, Vector2.UP, 1)
	assert(vertical.distance_to(origin + Vector2(0.0, -42.0)) < 0.001,
		"Upward shots should spawn along their actual aim direction, not at the boss's side.")
	var diagonal := FracturedBoss.projectile_spawn_position(origin, Vector2(3.0, 4.0), -1, Vector2(0.0, 18.0))
	assert(diagonal.distance_to(origin + Vector2(25.2, 33.6) + Vector2(0.0, 18.0)) < 0.001,
		"Diagonal shots should use normalized aim and preserve their pattern lane offset.")
	var fallback := FracturedBoss.projectile_spawn_position(origin, Vector2.ZERO, -1, Vector2.ZERO, 50.0)
	assert(fallback.distance_to(origin + Vector2(-50.0, 0.0)) < 0.001,
		"Invalid aim vectors should safely fall back to the committed facing.")
	var clamped := FracturedBoss.projectile_spawn_position(origin, Vector2.RIGHT, 1, Vector2.ZERO, -10.0)
	assert(clamped == origin, "Negative spawn distance must not move the projectile behind the boss.")
	print("PASS: boss projectiles spawn ahead along their committed aim direction.")
	quit(0)
