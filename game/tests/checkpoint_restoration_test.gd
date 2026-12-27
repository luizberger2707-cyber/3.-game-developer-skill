extends SceneTree

const PLAYER_SCENE := preload("res://scenes/player.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var player := PLAYER_SCENE.instantiate() as VeyrController
	assert(player != null, "Player scene must instantiate.")
	root.add_child(player)
	await process_frame

	player.health = 2
	player.heal_charges = 0
	player.velocity = Vector2(140.0, -80.0)
	var health_signal_count := [0]
	var charge_signal_count := [0]
	player.health_changed.connect(func(_current: int, _maximum: int) -> void:
		health_signal_count[0] += 1
	)
	player.charges_changed.connect(func(_current: int, _maximum: int) -> void:
		charge_signal_count[0] += 1
	)

	var spawn := Vector2(640.0, 280.0)
	player.restore_at_checkpoint(spawn)

	assert(player.health == player.max_health,
		"Checkpoint activation must restore all health.")
	assert(player.heal_charges == player.max_heal_charges,
		"Checkpoint activation must refill all healing charges.")
	assert(player.global_position == spawn and player.checkpoint_position == spawn,
		"Checkpoint activation must update the respawn position.")
	assert(player.velocity == Vector2.ZERO,
		"Checkpoint activation must clear residual movement.")
	assert(player.invulnerability_timer >= 0.45,
		"Checkpoint activation must provide a brief protection window.")
	assert(health_signal_count[0] == 1 and charge_signal_count[0] == 1,
		"HUD signals must update both health and healing charges.")

	# Region-entry spawns must become persistent fallback checkpoints after transition.
	var previous_save_path := RegionProgression.save_path
	RegionProgression.save_path = "user://checkpoint_progression_test.cfg"
	var region_entry := Vector2(1840.0, 416.0)
	RegionProgression.capture_player_state(player, region_entry)
	assert(RegionProgression.consume_pending_spawn() == region_entry,
		"Region transition must return its requested spawn position.")
	assert(RegionProgression.has_checkpoint and RegionProgression.checkpoint_position == region_entry,
		"Consuming a region-entry spawn must promote it to a fallback checkpoint.")

	# Simulate loading another scene: the player's default checkpoint must be replaced by the saved one.
	RegionProgression.checkpoint_position = Vector2(-420.0, 250.0)
	RegionProgression.has_checkpoint = false
	RegionProgression.load_progress()
	RegionProgression.apply_player_state(player)
	assert(player.checkpoint_position == region_entry,
		"Checkpoint position must survive save/load and be applied to a newly created player.")

	# A later shrine activation replaces the region-entry fallback checkpoint.
	var shrine_spawn := Vector2(2320.0, 192.0)
	RegionProgression.capture_player_state(player, shrine_spawn)
	RegionProgression.apply_player_state(player)
	assert(player.checkpoint_position == shrine_spawn,
		"Activating a shrine must replace the region-entry fallback checkpoint.")

	# Death recovery must persist its restored health and essence immediately.
	player.health = 1
	player.heal_charges = 0
	player.dash_timer = 0.12
	player.dash_cooldown_timer = 0.5
	player.attack_timer = 0.1
	player.attack_cooldown_timer = 0.2
	player.dash_strike_active = true
	player.active_attack_airborne = true
	player.combo_step = 3
	player.combo_reset_timer = 0.6
	player.jump_buffer_timer = 0.1
	player.wall_jump_lock_timer = 0.1
	player.wall_coyote_timer = 0.1
	player.air_jumps_used = 1
	player.attack_area.monitoring = true
	player.slash_visual.visible = true
	player.attack_area.position = Vector2(38.0, -10.0)
	var transient_target := Node2D.new()
	root.add_child(transient_target)
	player.hit_targets.append(transient_target)
	player.restore_after_defeat()
	await process_frame
	assert(player.health == player.max_health and player.heal_charges == player.max_heal_charges,
		"Defeat recovery must refill health and healing charges.")
	assert(is_zero_approx(player.dash_timer) and is_zero_approx(player.dash_cooldown_timer)
		and is_zero_approx(player.attack_timer) and is_zero_approx(player.attack_cooldown_timer),
		"Defeat recovery must clear dash and attack timers.")
	assert(not player.dash_strike_active and not player.active_attack_airborne
		and player.combo_step == 0 and player.hit_targets.is_empty(),
		"Defeat recovery must clear combo and hit-target state.")
	assert(is_zero_approx(player.jump_buffer_timer) and is_zero_approx(player.wall_jump_lock_timer)
		and is_zero_approx(player.wall_coyote_timer) and player.air_jumps_used == 0,
		"Defeat recovery must clear buffered traversal inputs.")
	assert(not player.attack_area.monitoring and not player.slash_visual.visible
		and player.attack_area.position == Vector2.ZERO,
		"Defeat recovery must disable and reset the melee hitbox.")
	transient_target.queue_free()
	assert(RegionProgression.carried_health == player.max_health
		and RegionProgression.carried_heal_charges == player.max_heal_charges,
		"Defeat recovery must refresh the persistent player snapshot.")
	var respawn_save := ConfigFile.new()
	assert(respawn_save.load(RegionProgression.save_path) == OK,
		"Defeat recovery must write a readable progression save.")
	assert(int(respawn_save.get_value("player", "health", 0)) == player.max_health
		and int(respawn_save.get_value("player", "heal_charges", 0)) == player.max_heal_charges,
		"Saved progress must contain the post-respawn refill.")
	RegionProgression.carried_health = 1
	RegionProgression.carried_heal_charges = 0
	RegionProgression.load_progress()
	assert(RegionProgression.carried_health == player.max_health
		and RegionProgression.carried_heal_charges == player.max_heal_charges,
		"Post-defeat health and essence must survive a progression reload.")

	RegionProgression.save_path = previous_save_path

	print("PASS: checkpoints refill health and charges, protect briefly, and persist shrine/region-entry respawn positions.")
	quit(0)
