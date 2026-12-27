extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene := load("res://scenes/fractured_boss.tscn") as PackedScene
	assert(scene != null, "The boss scene must load for telegraph commitment coverage.")
	var boss := scene.instantiate() as FracturedBoss
	assert(boss != null, "The boss scene must use FracturedBoss.")
	boss.boss_id = "ashen_warden"
	root.add_child(boss)
	var player_scene := load("res://scenes/player.tscn") as PackedScene
	assert(player_scene != null, "The player scene must load for target tracking coverage.")
	var player := player_scene.instantiate() as VeyrController
	root.add_child(player)
	await process_frame
	player.set_physics_process(false)
	boss.target = player
	boss.global_position = Vector2.ZERO
	player.global_position = Vector2(240.0, 0.0)

	boss._begin_telegraph()
	assert(boss.state == "tell", "A boss attack should enter its telegraph state.")
	assert(boss.attack_committed_facing == 1, "The boss should commit toward the player's initial side.")
	var committed_warning_position := boss.warning.position
	var committed_warning_scale := boss.warning.scale

	player.global_position = Vector2(-240.0, 0.0)
	boss._update_telegraph_warning()
	assert(boss.facing == 1, "The boss must not turn toward the player after its warning begins.")
	assert(boss.warning.position == committed_warning_position,
		"The warning must remain on the side where the attack was committed.")
	assert(boss.warning.scale == committed_warning_scale,
		"The warning footprint must not flip after the player crosses behind the boss.")

	boss._activate_attack()
	assert(boss.state == "attack", "The committed telegraph should activate its attack.")
	assert(boss.facing == 1, "The active attack should preserve the warned direction.")
	assert(boss.attack_area.position.x > 0.0,
		"The active melee hitbox should remain on the warned side even if the player crossed behind.")

	print("PASS: boss wind-ups commit to a direction; the warning and active hitbox do not home onto the player.")
	boss.queue_free()
	player.queue_free()
	quit(0)
