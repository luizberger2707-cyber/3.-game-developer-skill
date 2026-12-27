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

	# Encounter cleanup must also remove delayed Veyr echo actors, not only
	# hazards, so no clone hitbox survives the boss defeat.
	var boss_scene: PackedScene = preload("res://scenes/fractured_boss.tscn")
	var boss := boss_scene.instantiate() as FracturedBoss
	boss.boss_id = "unmade_veyr"
	root.add_child(boss)
	var target := Node2D.new()
	root.add_child(target)
	await process_frame
	boss.target = target
	boss._spawn_veyr_clones()
	assert(get_nodes_in_group("boss_echo_clones").size() == 2,
		"Unmade Veyr must register both temporary echo attackers for encounter cleanup.")
	var second_boss := boss_scene.instantiate() as FracturedBoss
	second_boss.boss_id = "unmade_veyr"
	root.add_child(second_boss)
	await process_frame
	second_boss.target = target
	second_boss._spawn_veyr_clones()
	assert(get_nodes_in_group("boss_echo_clones").size() == 4,
		"Two encounters must be able to own independent echo attackers.")

	var projectile_scene: PackedScene = preload("res://scenes/boss_projectile.tscn")
	var projectile := projectile_scene.instantiate() as BossProjectile
	projectile.configure_source(boss)
	root.add_child(projectile)
	var other_projectile := projectile_scene.instantiate() as BossProjectile
	other_projectile.configure_source(second_boss)
	root.add_child(other_projectile)
	# Delayed Mirror creates both an owned strike hazard and a visual echo.
	# Both must be removed if the encounter ends before their timers finish.
	boss.boss_id = "fracture_twin"
	boss.current_move = "delayed_mirror"
	boss._spawn_mirror_afterimage()
	assert(get_nodes_in_group("boss_echo_effects").size() == 1,
		"Delayed Mirror must register its temporary visual echo for encounter cleanup.")
	var mirror_hazards := get_nodes_in_group("boss_hazards").filter(
		func(node: Node) -> bool: return node.get("encounter_owner") == boss
	)
	assert(mirror_hazards.size() == 2,
		"Both delayed mirror strike zones must be owned by the encounter.")
	var hazard_scene: PackedScene = preload("res://scenes/boss_hazard.tscn")
	var hazard := hazard_scene.instantiate() as BossHazard
	hazard.configure_encounter_owner(boss)
	root.add_child(hazard)
	var other_hazard := hazard_scene.instantiate() as BossHazard
	other_hazard.configure_encounter_owner(second_boss)
	root.add_child(other_hazard)
	await process_frame
	assert(get_nodes_in_group("boss_projectiles").has(projectile) and get_nodes_in_group("boss_projectiles").has(other_projectile),
		"Both encounters must register their own projectiles.")
	boss._clear_active_boss_hazards()
	await process_frame
	assert(get_nodes_in_group("boss_echo_clones").size() == 2,
		"Cleaning one encounter must preserve the other boss's echo attackers.")
	assert(projectile.consumed and not projectile.monitoring and not other_projectile.consumed,
		"Encounter cleanup must disable only the owning boss's projectiles.")
	assert(hazard.finished and not other_hazard.finished,
		"Encounter cleanup must finish only hazards owned by the defeated boss.")
	for mirror_hazard in mirror_hazards:
		assert(mirror_hazard.finished,
			"Encounter cleanup must finish every delayed mirror strike zone.")
	await process_frame
	assert(get_nodes_in_group("boss_echo_effects").is_empty(),
		"Encounter cleanup must remove delayed visual echoes even when their boss is freed.")
	second_boss._clear_active_boss_hazards()
	await create_timer(BossProjectile.impact_fade_duration() + 0.02).timeout
	assert(get_nodes_in_group("boss_projectiles").is_empty(),
		"Both encounters' consumed projectiles must finish cleanup.")
	assert(get_nodes_in_group("boss_echo_clones").is_empty(),
		"Both encounters' echo attackers must be removable independently.")
	boss.queue_free()
	second_boss.queue_free()
	target.queue_free()
	await process_frame

	print("PASS: Fracture Twin teleports away, leaves staggered mirror strikes, and encounter cleanup removes delayed echo attackers.")
	quit(0)
