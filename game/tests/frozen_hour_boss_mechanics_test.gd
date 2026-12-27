extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(FracturedBoss.move_family("ice_sweep") == "sweep",
		"Frozen Hour must retain its forward melee sweep.")
	assert(FracturedBoss.hazard_count_for_move("ice_sweep") == 3,
		"Ice Sweep must leave three frost patches.")
	assert(BossHazard.telegraph_duration_for_move("ice_sweep") == 0.88,
		"Frost patches must have a readable warning window.")
	assert(BossHazard.warning_color_for_move("ice_sweep") == Color(0.42, 0.82, 1.0, 0.58),
		"Frost patches must use a distinct icy-blue warning.")
	assert(BossHazard.active_duration_for_move("ice_sweep") == 0.68,
		"Frost patches must remain active briefly after the warning.")
	assert(BossHazard.sequence_delay_for_move("ice_sweep", 0) == 0.0,
		"The first frost patch must begin its warning immediately.")
	assert(is_equal_approx(BossHazard.sequence_delay_for_move("ice_sweep", 2), 0.36),
		"The outer frost patches must warn in a staggered sequence.")

	print("PASS: Frozen Hour combines a melee sweep with three staggered, clearly telegraphed frost patches.")
	quit(0)
