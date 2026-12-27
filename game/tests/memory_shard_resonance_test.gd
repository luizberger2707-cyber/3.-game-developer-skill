extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/memory_shard.tscn") as PackedScene
	assert(packed != null, "Memory shard scene must load")
	RegionProgression.unlocked_abilities.erase("Ressonância")
	var ordinary_shard := packed.instantiate() as MemoryShard
	root.add_child(ordinary_shard)
	await process_frame
	var ordinary_shape := ordinary_shard.get_node("CollisionShape2D") as CollisionShape2D
	assert(is_equal_approx(ordinary_shape.scale.x, 1.0),
		"Without Resonance, memory shard pickup radius must remain standard")

	# A shard already in the room must react when Resonance is unlocked later.
	RegionProgression.unlocked_abilities.append("Ressonância")
	await process_frame
	assert(is_equal_approx(ordinary_shape.scale.x, ordinary_shard.resonance_radius_multiplier),
		"Existing memory shards must gain the expanded pickup radius after Resonance unlocks")
	assert(ordinary_shard.get_node("ResonanceHalo").visible,
		"Existing memory shards must show the Resonance halo after the ability is unlocked")
	RegionProgression.unlocked_abilities.erase("Ressonância")
	await process_frame
	assert(is_equal_approx(ordinary_shape.scale.x, 1.0) and not ordinary_shard.get_node("ResonanceHalo").visible,
		"Removing Resonance in a reset/test state must restore the standard pickup field")
	RegionProgression.unlocked_abilities.append("Ressonância")
	var resonant_shard := packed.instantiate() as MemoryShard
	root.add_child(resonant_shard)
	await process_frame
	var resonant_shape := resonant_shard.get_node("CollisionShape2D") as CollisionShape2D
	assert(resonant_shape.scale.x > 1.5,
		"Resonance must expand the memory shard pickup radius")
	assert(resonant_shard.get_node("ResonanceHalo").visible,
		"Resonance should visibly communicate the expanded pickup field")
	var collector := Node2D.new()
	collector.add_to_group("player")
	root.add_child(collector)
	var collected_count := [0]
	resonant_shard.collected.connect(func() -> void: collected_count[0] += 1)
	resonant_shard._on_body_entered(collector)
	assert(resonant_shard.taken, "A valid player contact should mark the shard as collected immediately")
	assert(collected_count[0] == 1, "A valid pickup should emit exactly one collection signal")
	resonant_shard._on_body_entered(collector)
	assert(collected_count[0] == 1, "Repeated overlap must not duplicate the pickup reward signal")
	await process_frame
	assert(not resonant_shard.monitoring, "Collected shards should stop monitoring new overlaps")
	collector.queue_free()
	RegionProgression.unlocked_abilities.erase("Ressonância")
	ordinary_shard.queue_free()

	# A real player receives one healing charge, and the pickup cannot exceed the cap.
	var player_scene := load("res://scenes/player.tscn") as PackedScene
	assert(player_scene != null, "Player scene must load for shard reward validation")
	var player := player_scene.instantiate() as VeyrController
	root.add_child(player)
	await process_frame
	player.heal_charges = 0
	var reward_shard := packed.instantiate() as MemoryShard
	root.add_child(reward_shard)
	await process_frame
	var reward_signal_count := [0]
	player.charges_changed.connect(func(_current: int, _maximum: int) -> void:
		reward_signal_count[0] += 1
	)
	reward_shard._on_body_entered(player)
	assert(player.heal_charges == 1,
		"Collecting a Memory Shard should restore one healing charge")
	assert(reward_signal_count[0] == 1,
		"Memory Shard reward should refresh the healing-charge HUD")
	var capped_shard := packed.instantiate() as MemoryShard
	root.add_child(capped_shard)
	await process_frame
	player.heal_charges = player.max_heal_charges
	capped_shard._on_body_entered(player)
	assert(player.heal_charges == player.max_heal_charges,
		"Memory Shard rewards must respect the player's healing-charge cap")
	player.queue_free()

	print("PASS: Resonance expands pickup reach and Memory Shards restore a capped healing charge.")
	quit(0)
