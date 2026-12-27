extends SceneTree

const FracturedBossScript = preload("res://scripts/fractured_boss.gd")

func _initialize() -> void:
	assert(FracturedBossScript.is_copy_memory_fresh(0.0), "A just-observed action must be fresh")
	assert(FracturedBossScript.is_copy_memory_fresh(0.55), "A recent action must remain available")
	assert(FracturedBossScript.is_copy_memory_fresh(1.1), "The memory window includes its boundary")
	assert(not FracturedBossScript.is_copy_memory_fresh(1.101), "An old action must expire")
	assert(not FracturedBossScript.is_copy_memory_fresh(-0.01), "Negative action ages are invalid")
	assert(not FracturedBossScript.is_copy_memory_fresh(0.8, 0.5), "The configured memory window must be respected")
	print("PASS: Unmade Veyr only copies recent player actions.")
	quit(0)
