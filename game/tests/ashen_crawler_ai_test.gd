extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/enemies/bone_scuttler.tscn") as PackedScene
	assert(packed != null, "Bone Scuttler scene must load")
	var enemy := packed.instantiate() as AshenCrawler
	root.add_child(enemy)
	await physics_frame

	var player := Node2D.new()
	player.add_to_group("player")
	root.add_child(player)
	player.global_position = Vector2(120, 0)
	enemy.global_position = Vector2.ZERO
	enemy._update_target_state(player)
	assert(enemy.target == player, "Enemy should acquire Veyr inside detection range")
	assert(enemy.direction == 1, "Enemy should face a player to its right")
	assert(enemy._chase_velocity(Vector2(120, 0)) > 0.0, "Enemy should close distance outside melee range")
	assert(enemy._chase_velocity(Vector2(30, 0)) == 0.0, "Enemy should stop at melee engagement distance")

	player.global_position = Vector2(-120, 0)
	enemy._update_target_state(player)
	assert(enemy.direction == -1, "Enemy should turn toward a player to its left")
	assert(enemy._chase_velocity(Vector2(-120, 0)) < 0.0, "Enemy should pursue targets on its left")

	player.global_position = Vector2(500, 0)
	enemy._update_target_state(player)
	assert(enemy.target == null, "Enemy should forget a player outside its leash range")

	player.queue_free()
	enemy.queue_free()
	await process_frame
	print("PASS: Common enemy acquires, tracks, turns toward and loses Veyr at the intended ranges.")
	quit(0)
