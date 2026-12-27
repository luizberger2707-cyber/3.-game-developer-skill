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

	print("PASS: checkpoints restore health, healing charges, respawn position, movement and brief protection.")
	quit(0)
