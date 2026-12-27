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
	RegionProgression.unlocked_abilities.erase("Ressonância")

	print("PASS: Resonance expands the memory shard collection radius.")
	quit(0)
