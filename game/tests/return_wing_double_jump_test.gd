extends SceneTree

func _initialize() -> void:
	_run()

func _run() -> void:
	assert(not VeyrController.return_wing_jump_available(0, false),
		"Return Wing must not allow an extra jump before it is unlocked.")
	assert(VeyrController.return_wing_jump_available(0, true),
		"Unlocked Return Wing should allow one extra mid-air jump.")
	assert(not VeyrController.return_wing_jump_available(1, true),
		"Return Wing must not allow a third jump before landing.")
	assert(not VeyrController.return_wing_jump_available(2, true),
		"Unexpected jump counters must remain safely locked.")
	var left := VeyrController.return_wing_burst_direction(0, 5)
	var center := VeyrController.return_wing_burst_direction(2, 5)
	var right := VeyrController.return_wing_burst_direction(4, 5)
	assert(left.x < 0.0 and right.x > 0.0,
		"Return Wing feathers should fan out symmetrically.")
	assert(is_equal_approx(left.length(), 1.0) and is_equal_approx(center.length(), 1.0) and is_equal_approx(right.length(), 1.0),
		"Return Wing burst directions should be normalized.")
	assert(center.is_equal_approx(Vector2.UP),
		"The center feather should travel vertically upward.")

	var player_scene := load("res://scenes/player.tscn") as PackedScene
	assert(player_scene != null, "The player scene should load for the visual regression test.")
	var player := player_scene.instantiate() as VeyrController
	root.add_child(player)
	await process_frame
	player.call("_play_return_wing_burst")
	var feathers := player.get_node("Body").get_children().filter(
		func(child: Node) -> bool: return child.name == "ReturnWingFeather"
	)
	assert(feathers.size() == 5, "The unlocked mid-air jump should create five feather visuals.")
	await create_timer(0.4).timeout
	feathers = player.get_node("Body").get_children().filter(
		func(child: Node) -> bool: return child.name == "ReturnWingFeather"
	)
	assert(feathers.is_empty(), "Return Wing feather visuals should clean themselves up.")
	player.queue_free()
	print("PASS: Return Wing allows one mid-air jump and its feather feedback cleans up.")
	quit(0)
