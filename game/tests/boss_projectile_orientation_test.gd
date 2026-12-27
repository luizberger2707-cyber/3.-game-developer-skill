extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(is_equal_approx(BossProjectile.orientation_for_direction(Vector2.RIGHT), 0.0),
		"Rightward projectiles should face right.")
	assert(is_equal_approx(BossProjectile.orientation_for_direction(Vector2.DOWN), PI * 0.5),
		"Downward projectiles should face down.")
	assert(is_equal_approx(BossProjectile.orientation_for_direction(Vector2.LEFT), PI),
		"Leftward projectiles should face left.")
	assert(is_equal_approx(BossProjectile.orientation_for_direction(Vector2.UP), -PI * 0.5),
		"Upward projectiles should face up.")
	assert(is_equal_approx(BossProjectile.orientation_for_direction(Vector2.ZERO, Vector2.UP), -PI * 0.5),
		"Zero aim should use the supplied fallback direction.")
	assert(is_equal_approx(BossProjectile.orientation_for_direction(Vector2.ZERO, Vector2.ZERO), 0.0),
		"Invalid aim and fallback should safely face right.")
	var scene := load("res://scenes/boss_projectile.tscn") as PackedScene
	assert(scene != null, "Boss projectile scene should load.")
	var projectile := scene.instantiate() as BossProjectile
	projectile.direction = Vector2(0.0, -1.0)
	root.add_child(projectile)
	await process_frame
	assert(is_equal_approx(projectile.visual.rotation, -PI * 0.5),
		"Projectile visual should face its assigned direction on spawn.")
	projectile.queue_free()
	print("PASS: boss projectile visuals follow their actual travel direction.")
	quit(0)
