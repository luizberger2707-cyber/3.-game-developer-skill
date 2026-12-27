extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(BossProjectile.can_be_parried(false, false, true), "A live boss projectile with a source should be parryable")
	assert(not BossProjectile.can_be_parried(true, false, true), "A projectile already returning should not be parried again")
	assert(not BossProjectile.can_be_parried(false, true, true), "An impacted projectile should not be parried")
	assert(not BossProjectile.can_be_parried(false, false, false), "A projectile without a valid boss source should not be parried")
	assert(not BossProjectile.can_damage_player(true), "A parried projectile should not damage the player on its return")
	assert(BossProjectile.can_damage_player(false), "An outbound projectile should retain its player threat")
	var projectile_scene := load("res://scenes/boss_projectile.tscn") as PackedScene
	assert(projectile_scene != null, "Boss projectile scene should load")
	var projectile := projectile_scene.instantiate() as BossProjectile
	assert(projectile != null, "Boss projectile should use its parry controller")
	assert(projectile.collision_layer == 2, "Boss projectile must be visible to the player's melee Area2D")
	var source := Node2D.new()
	root.add_child(source)
	root.add_child(projectile)
	projectile.configure_source(source)
	assert(projectile.parry_from_player(Vector2.ZERO, 1), "A melee strike should send a valid boss projectile back")
	assert(projectile.returning and projectile.was_parried, "A parried projectile should enter its return state")
	assert(projectile.return_target == source, "A parried projectile should target the boss that fired it")
	assert(not projectile.parry_from_player(Vector2.ZERO, 1), "A returning projectile must reject a second parry")
	projectile.queue_free()
	source.queue_free()
	assert(FracturedBoss.phase_visual_tint(2) != FracturedBoss.phase_visual_tint(1), "Boss phase presentation should remain available")
	print("Boss projectile parry checks passed")
	quit()
