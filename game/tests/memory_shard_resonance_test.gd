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

	print("PASS: Resonance expands the memory shard collection radius.")
	quit(0)
