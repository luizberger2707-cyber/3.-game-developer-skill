extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(BossProjectile.can_be_parried(false, false, true), "A live boss projectile with a source should be parryable")
	assert(not BossProjectile.can_be_parried(true, false, true), "A projectile already returning should not be parried again")
	assert(not BossProjectile.can_be_parried(false, true, true), "An impacted projectile should not be parried")
	assert(not BossProjectile.can_be_parried(false, false, false), "A projectile without a valid boss source should not be parried")
	assert(not BossProjectile.can_damage_player(true), "A parried projectile should not damage the player on its return")
	assert(is_equal_approx(BossProjectile.return_speed_multiplier(1.45), 1.45), "A parried projectile should gain a readable return-speed boost")
	assert(BossProjectile.return_speed_multiplier(4.0) == 1.8, "Parry speed boost should remain capped")
	assert(BossProjectile.return_speed_multiplier(0.2) == 1.0, "Return speed should never become slower than the base projectile")
	assert(BossProjectile.return_velocity(Vector2.ZERO, Vector2(100, 0), 100, 1.5) == Vector2(150, 0), "Parried projectile velocity should use its configured multiplier")
	assert(BossProjectile.can_damage_player(false), "An outbound projectile should retain its player threat")
	assert(BossProjectile.should_consume_on_body(false, false), "Outbound projectiles should stop on solid world geometry")
	assert(BossProjectile.should_consume_on_body(true, false), "Outbound projectiles should be consumed after hitting the player")
	assert(not BossProjectile.should_consume_on_body(true, true), "Returning projectiles should pass through the player without damage")
	assert(BossProjectile.should_consume_on_body(false, true), "Returning projectiles should still stop at solid geometry")
	assert(not BossProjectile.should_consume_on_body(false, false, true), "A projectile should not consume itself against its firing boss")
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
	assert(projectile.return_visual_active, "Parrying should immediately activate the distinct return visual")
	assert(projectile.visual.scale.x > 1.0, "A parried projectile should become easier to read")
	assert(not projectile.parry_from_player(Vector2.ZERO, 1), "A returning projectile must reject a second parry")
	projectile.queue_free()
	var wall := StaticBody2D.new()
	wall.collision_layer = 1
	var wall_shape := CollisionShape2D.new()
	var wall_circle := CircleShape2D.new()
	wall_circle.radius = 24.0
	wall_shape.shape = wall_circle
	wall.add_child(wall_shape)
	root.add_child(wall)
	var wall_shot := projectile_scene.instantiate() as BossProjectile
	root.add_child(wall_shot)
	wall_shot.global_position = Vector2.ZERO
	wall.global_position = Vector2.ZERO
	await physics_frame
	assert(wall_shot.consumed, "Boss projectiles should be consumed when they strike solid world geometry")
	wall_shot.queue_free()
	wall.queue_free()
	projectile.queue_free()
	var impact_projectile := projectile_scene.instantiate() as BossProjectile
	root.add_child(impact_projectile)
	await process_frame
	impact_projectile._consume()
	assert(impact_projectile.consumed, "An impact should enter the one-shot consume state")
	await process_frame
	assert(not impact_projectile.monitoring, "Consumed projectiles must stop detecting new collisions")
	assert(BossProjectile.impact_fade_duration() > 0.0 and BossProjectile.impact_fade_duration() <= 0.25,
		"Projectile impact feedback should be brief and bounded")
	await create_timer(BossProjectile.impact_fade_duration() + 0.08).timeout
	await process_frame
	assert(not is_instance_valid(impact_projectile), "Consumed projectiles should be freed after their visual fade")
	var player_scene := load("res://scenes/player.tscn") as PackedScene
	assert(player_scene != null, "Player scene should load for melee integration")
	var player := player_scene.instantiate() as VeyrController
	root.add_child(player)
	player.set_physics_process(false)
	player.attack_area.position = Vector2(38.0, 0.0)
	player.attack_area.monitoring = true
	var integration_boss := Node2D.new()
	root.add_child(integration_boss)
	var incoming := projectile_scene.instantiate() as BossProjectile
	root.add_child(incoming)
	incoming.configure_source(integration_boss)
	incoming.global_position = player.global_position + Vector2(38.0, 0.0)
	await physics_frame
	player.attack_timer = 0.1
	player._check_attack_hits()
	assert(incoming.returning, "An active player melee hitbox should detect and parry an overlapping boss projectile")
	assert(incoming.return_target == integration_boss, "The melee parry should return the projectile to its actual source")
	incoming.queue_free()
	player.queue_free()
	integration_boss.queue_free()
	source.queue_free()
	assert(FracturedBoss.phase_visual_tint(2) != FracturedBoss.phase_visual_tint(1), "Boss phase presentation should remain available")
	assert(FracturedBoss.parry_vulnerability_duration() > 0.8, "A successful parry should create a meaningful punish window")
	assert(FracturedBoss.parry_damage_multiplier() > 1.0, "A parry-opened window should reward precise timing with bonus damage")
	assert(FracturedBoss.parry_damage_multiplier() <= 1.3, "Parry bonus should remain bounded to avoid trivializing boss fights")
	var boss_scene := load("res://scenes/fractured_boss.tscn") as PackedScene
	assert(boss_scene != null, "Boss scene should load for parry vulnerability integration")
	var boss := boss_scene.instantiate() as FracturedBoss
	root.add_child(boss)
	var returned_projectile := Node2D.new()
	root.add_child(returned_projectile)
	boss.on_parried_projectile_returned(returned_projectile)
	assert(boss.state == "recover" and boss.timer >= FracturedBoss.parry_vulnerability_duration(),
		"The boss recovery must last for the full parry punish window.")
	assert(boss.parry_vulnerability_bonus, "A returned parry projectile should activate the stronger punish bonus")
	assert(boss.vulnerability_timer > 0.8, "The boss should remain vulnerable after the parry callback")
	boss._set_vulnerable(0.0)
	assert(not boss.parry_vulnerability_bonus, "The parry damage bonus must clear when vulnerability ends")
	boss.queue_free()
	returned_projectile.queue_free()
	print("Boss projectile parry checks passed")
	quit()
