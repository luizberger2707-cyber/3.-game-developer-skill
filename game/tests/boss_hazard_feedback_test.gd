extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(BossHazard.warning_pulse_scale(0.0) == 1.0, "Hazard warning pulse should begin at neutral scale")
	assert(BossHazard.warning_pulse_scale(0.0, 0.2) <= 1.16, "Warning pulse strength should be clamped")
	assert(BossHazard.warning_pulse_scale(0.0, -1.0) == 1.0, "Negative pulse strength should not invert the warning")
	assert(BossHazard.active_warning_alpha(0.0, 0.5) == 0.9, "Fresh active hazards should be highly visible")
	assert(is_equal_approx(BossHazard.active_warning_alpha(0.5, 0.5), 0.48), "Hazard warning should fade toward the end of its active window")
	assert(BossHazard.active_warning_alpha(0.5, 0.0) == 0.45, "Zero-duration hazards should use a safe fallback alpha")
	assert(BossHazard.active_color_for_move("ice_sweep").a > 0.8, "Active hazard color should be clearly visible")
	var scene := load("res://scenes/boss_hazard.tscn") as PackedScene
	assert(scene != null, "Boss hazard scene should load")
	var hazard := scene.instantiate() as BossHazard
	root.add_child(hazard)
	hazard.configure_for_move("ice_sweep")
	hazard.configure_for_phase(2)
	assert(hazard.telegraph_duration < hazard.base_telegraph_duration, "Higher phases should shorten the warning window")
	assert(hazard.scale.x > 1.0, "Higher phases should increase hazard width")
	hazard._finish_hazard()
	assert(hazard.finished, "Expired hazards should enter a finished state")
	await process_frame
	assert(not hazard.monitoring, "Finished hazards must stop monitoring player collisions")
	assert(hazard.collision_shape.disabled, "Finished hazards must disable their collision shape")
	hazard.queue_free()
	var boss_scene := load("res://scenes/fractured_boss.tscn") as PackedScene
	assert(boss_scene != null, "Fractured Boss scene should load for hazard cleanup coverage")
	var boss := boss_scene.instantiate() as FracturedBoss
	root.add_child(boss)
	var lingering_hazard := scene.instantiate() as BossHazard
	root.add_child(lingering_hazard)
	await process_frame
	assert(lingering_hazard.is_in_group("boss_hazards"), "Active boss hazards should register for encounter cleanup")
	boss._clear_active_boss_hazards()
	assert(lingering_hazard.finished, "Boss cleanup should immediately finish all active arena hazards")
	await process_frame
	assert(not lingering_hazard.monitoring, "Encounter cleanup must disable hazard collisions before freeing them")
	var defeat_hazard := scene.instantiate() as BossHazard
	root.add_child(defeat_hazard)
	await process_frame
	boss.health = 1
	boss.take_damage(1, 1)
	assert(boss.defeated_once, "Lethal boss damage should enter the defeated state")
	assert(defeat_hazard.finished, "Defeating a boss should clear any remaining arena hazards")
	boss.queue_free()
	print("Boss hazard feedback checks passed")
	quit()
