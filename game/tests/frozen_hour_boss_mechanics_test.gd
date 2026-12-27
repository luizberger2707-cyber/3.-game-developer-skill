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

	# Ice Sweep now briefly slows Veyr when a frost patch connects; dashing and
	# existing invulnerability both provide clear counterplay.
	assert(is_equal_approx(BossHazard.frost_slow_duration_for_phase(1), 1.2),
		"First-phase frost patches should apply a short slow.")
	assert(is_equal_approx(BossHazard.frost_slow_duration_for_phase(2), 1.35),
		"Second-phase frost patches should extend the slow slightly.")
	assert(is_equal_approx(BossHazard.frost_slow_multiplier_for_phase(1), 0.74),
		"Frost should reduce movement without immobilizing Veyr.")
	assert(BossHazard.frost_slow_multiplier_for_phase(2) < BossHazard.frost_slow_multiplier_for_phase(1),
		"Later phases should apply a slightly stronger but still mobile frost slow.")
	var player_scene := load("res://scenes/player.tscn") as PackedScene
	assert(player_scene != null, "Player scene must load for frost status coverage.")
	var player := player_scene.instantiate() as VeyrController
	root.add_child(player)
	await process_frame
	var hazard_scene := load("res://scenes/boss_hazard.tscn") as PackedScene
	assert(hazard_scene != null, "Boss hazard scene must load for frost collision coverage.")
	var frost_patch := hazard_scene.instantiate() as BossHazard
	root.add_child(frost_patch)
	await process_frame
	frost_patch.configure_for_move("ice_sweep")
	frost_patch.configure_for_phase(1)
	frost_patch.armed = true
	frost_patch._on_body_entered(player)
	assert(is_equal_approx(player.frost_slow_multiplier, 0.74), "An Ice Sweep collision should apply the configured frost slow.")
	assert(player.health == player.max_health - frost_patch.damage, "The frost patch should still apply its ordinary damage.")
	frost_patch.damaged_targets.clear()
	player.frost_slow_timer = 0.0
	player.frost_slow_multiplier = 1.0
	player.invulnerability_timer = 0.0
	player.dash_timer = 0.1
	frost_patch._on_body_entered(player)
	assert(is_equal_approx(player.frost_slow_multiplier, 1.0), "A dash should avoid the frost status when the patch connects.")
	player.dash_timer = 0.0
	player.invulnerability_timer = 0.2
	frost_patch.damaged_targets.clear()
	frost_patch._on_body_entered(player)
	assert(is_equal_approx(player.frost_slow_multiplier, 1.0), "Invulnerability should avoid the frost status when the patch connects.")
	frost_patch.queue_free()
	player.invulnerability_timer = 0.0
	player.frost_slow_timer = 0.0
	player.frost_slow_multiplier = 1.0
	assert(player.apply_frost_slow(1.2, 0.74), "A valid frost patch should slow an unprotected player.")
	assert(is_equal_approx(player.frost_slow_multiplier, 0.74), "Frost should combine with the player's ordinary movement multiplier.")
	assert(player.frost_slow_timer >= 1.19, "Frost slow should persist for its configured duration.")
	player.dash_timer = 0.1
	assert(not player.apply_frost_slow(2.0, 0.5), "An active dash should avoid new frost slow applications.")
	assert(is_equal_approx(player.frost_slow_multiplier, 0.74), "Avoiding frost during a dash should preserve the current status.")
	player.dash_timer = 0.0
	player.invulnerability_timer = 0.2
	assert(not player.apply_frost_slow(2.0, 0.5), "Damage invulnerability should also prevent frost status application.")
	player.invulnerability_timer = 0.0
	player.frost_slow_timer = 0.0
	player._update_timers(0.01)
	assert(is_equal_approx(player.frost_slow_multiplier, 1.0), "The movement penalty should clear when the frost timer expires.")
	player.queue_free()

	# Drowned Bell's retreating drift now leaves two delayed tidal eddies.
	assert(FracturedBoss.move_family("current_drift") == "trick",
		"Drowned Bell must retain its evasive drift behavior.")
	assert(FracturedBoss.hazard_count_for_move("current_drift") == 2,
		"Current Drift must leave two tidal eddies.")
	assert(BossHazard.telegraph_duration_for_move("current_drift") == 0.84,
		"Tidal eddies must provide a readable warning.")
	assert(BossHazard.warning_color_for_move("current_drift") == Color(0.22, 0.86, 0.82, 0.56),
		"Tidal eddies must use a distinct teal warning.")
	assert(BossHazard.active_duration_for_move("current_drift") == 0.56,
		"Tidal eddies must remain active briefly.")
	assert(is_equal_approx(BossHazard.sequence_delay_for_move("current_drift", 1), 0.28),
		"The second tidal eddy must warn after the first.")

	print("PASS: Frozen Hour frost trails and Drowned Bell tidal eddies add distinct, staggered arena hazards.")
	quit(0)
