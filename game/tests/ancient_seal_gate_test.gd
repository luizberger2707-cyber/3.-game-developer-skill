extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/ancient_throne.tscn") as PackedScene
	assert(packed != null, "Ancient Throne scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var gate := region.get_node_or_null("AncientSealGate") as AncientSealGate
	assert(gate != null, "Ancient Throne needs its seal gate")
	assert(gate.sealed_duration > 0.0 and gate.open_duration > 0.0)
	assert(gate.collision_layer == 1 and not gate.collision.disabled,
		"Sealed gate must block passage")
	gate.set_phase_for_test(AncientSealGate.GatePhase.UNSEALING)
	assert(gate.collision_layer == 1, "Gate remains solid while unsealing")
	gate.set_phase_for_test(AncientSealGate.GatePhase.OPEN)
	await physics_frame
	assert(gate.collision_layer == 0 and gate.collision.disabled,
		"Open gate must allow passage")
	gate.set_phase_for_test(AncientSealGate.GatePhase.RESEALING)
	assert(gate.collision_layer == 0, "Gate remains passable while resealing")
	gate.set_phase_for_test(AncientSealGate.GatePhase.SEALED)
	await physics_frame
	assert(gate.collision_layer == 1 and not gate.collision.disabled,
		"Sealed gate must block passage again")

	var player := region.get_node("Player") as VeyrController
	gate.set_phase_for_test(AncientSealGate.GatePhase.RESEALING)
	gate._on_occupancy_body_entered(player)
	gate.phase_timer = gate.transition_duration
	await physics_frame
	assert(gate.phase == AncientSealGate.GatePhase.RESEALING and gate.collision.disabled,
		"Gate must remain passable while Veyr is occupying its doorway.")
	gate._on_occupancy_body_exited(player)
	await physics_frame
	assert(gate.phase == AncientSealGate.GatePhase.SEALED and not gate.collision.disabled,
		"Gate must reseal after Veyr safely leaves the doorway.")

	print("PASS: Ancient Throne seal gate cycles between sealed and open safely.")
	quit(0)
