extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var undertow_from_right := FracturedBoss.drowned_bell_undertow_velocity(Vector2(0.0, 35.0), 120.0, 0.0, 0.1, 1)
	assert(undertow_from_right.x < 0.0 and undertow_from_right.y == 35.0,
		"Undertow should pull a player toward the boss without changing vertical movement.")
	var undertow_from_left := FracturedBoss.drowned_bell_undertow_velocity(Vector2.ZERO, -120.0, 0.0, 0.1, 1)
	assert(undertow_from_left.x > 0.0, "Undertow should pull correctly from either side.")
	var undertow_phase_two := FracturedBoss.drowned_bell_undertow_velocity(Vector2.ZERO, 120.0, 0.0, 0.1, 2)
	assert(absf(undertow_phase_two.x) > absf(undertow_from_right.x), "Phase two should strengthen the undertow.")
	assert(FracturedBoss.drowned_bell_undertow_velocity(Vector2(25.0, -12.0), 0.0, 0.0, 0.1, 2) == Vector2(25.0, -12.0),
		"Undertow should not create directional force on the boss centerline.")
	assert(FracturedBoss.drowned_bell_undertow_velocity(Vector2.ZERO, 120.0, 0.0, 0.0, 1) == Vector2.ZERO,
		"Undertow should not change velocity when no attack frame has elapsed.")
	var protected_undertow := FracturedBoss.drowned_bell_undertow_velocity(Vector2.ZERO, 120.0, 0.0, 0.1, 2, 0.4)
	assert(absf(protected_undertow.x) < absf(undertow_phase_two.x),
		"Tide Pulse resistance should weaken the boss undertow.")
	assert(FracturedBoss.drowned_bell_undertow_velocity(Vector2.ZERO, 120.0, 0.0, 0.1, 2, 0.0) == Vector2.ZERO,
		"Full current resistance should completely negate undertow acceleration.")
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
