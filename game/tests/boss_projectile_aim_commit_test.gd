extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene := load("res://scenes/fractured_boss.tscn") as PackedScene
	assert(scene != null, "The boss scene must load for projectile aim commitment coverage.")
	var boss := scene.instantiate() as FracturedBoss
	assert(boss != null, "The boss scene must use FracturedBoss.")
	boss.boss_id = "salt_archivist"
	root.add_child(boss)

	var player_scene := load("res://scenes/player.tscn") as PackedScene
	assert(player_scene != null, "The player scene must load for target tracking coverage.")
	var player := player_scene.instantiate() as VeyrController
	root.add_child(player)
	await process_frame
	player.set_physics_process(false)
	boss.target = player
	boss.global_position = Vector2.ZERO
	player.global_position = Vector2(240.0, 20.0)

	boss._begin_telegraph()
	assert(boss.has_attack_committed_projectile_direction,
		"A ranged boss telegraph must capture its predicted projectile direction.")
	var committed_direction := boss.attack_committed_projectile_direction
	assert(committed_direction.x > 0.0, "The initial target position should produce a rightward aim.")

	player.global_position = Vector2(-240.0, 20.0)
	boss.current_move = "memory_orb"
	boss._spawn_projectiles()
	var projectiles: Array[BossProjectile] = []
	for child in root.get_children():
		if child is BossProjectile:
			projectiles.append(child as BossProjectile)
	assert(not projectiles.is_empty(), "The ranged move should create at least one projectile.")
	for projectile in projectiles:
		assert(projectile.direction.dot(committed_direction) > 0.999,
			"Projectiles must keep the warned aim direction after the player crosses behind.")

	print("PASS: ranged boss projectiles preserve their telegraphed aim direction.")
	for projectile in projectiles:
		projectile.queue_free()
	boss.queue_free()
	player.queue_free()
	quit(0)
