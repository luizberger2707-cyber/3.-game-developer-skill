extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene := load("res://scenes/fractured_boss.tscn") as PackedScene
	assert(scene != null, "The boss scene must load for area-attack telegraph coverage.")
	var boss := scene.instantiate() as FracturedBoss
	assert(boss != null, "The boss scene must use FracturedBoss.")
	boss.boss_id = "frozen_hour"
	root.add_child(boss)

	var player_scene := load("res://scenes/player.tscn") as PackedScene
	assert(player_scene != null, "The player scene must load for target tracking coverage.")
	var player := player_scene.instantiate() as VeyrController
	root.add_child(player)
	await process_frame
	player.set_physics_process(false)
	boss.target = player
	boss.global_position = Vector2.ZERO
	player.global_position = Vector2(180.0, 24.0)

	boss._begin_telegraph()
	var committed_position := player.global_position
	assert(boss.has_attack_committed_target_position, "A targeted boss warning must capture the player's location.")
	assert(boss.attack_committed_target_position == committed_position,
		"The area attack must record the target location when its warning begins.")

	player.global_position = Vector2(620.0, 24.0)
	boss.current_move = "ice_sweep"
	boss._spawn_area_hazards()

	var hazards: Array[BossHazard] = []
	for child in root.get_children():
		if child is BossHazard:
			hazards.append(child as BossHazard)
	assert(hazards.size() == 3, "Ice Sweep should create its three staggered hazard patches.")
	var total_position := Vector2.ZERO
	for hazard in hazards:
		total_position += hazard.global_position
	var average_position := total_position / float(hazards.size())
	assert(average_position.distance_to(committed_position + Vector2(0.0, 42.0)) < 0.01,
		"Delayed area hazards must remain centered on the warned location after the player moves.")
	assert(average_position.distance_to(player.global_position + Vector2(0.0, 42.0)) > 300.0,
		"The hazards must not silently retarget the player's new location.")

	print("PASS: boss area hazards resolve at the telegraphed target position, leaving a fair movement dodge.")
	for hazard in hazards:
		hazard.queue_free()
	boss.queue_free()
	player.queue_free()
	quit(0)
