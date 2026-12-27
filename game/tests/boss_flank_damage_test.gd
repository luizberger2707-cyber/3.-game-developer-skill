extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(is_equal_approx(FracturedBoss.flank_damage_multiplier(-1, -1), 1.22),
		"A strike from behind should receive a modest damage bonus.")
	assert(is_equal_approx(FracturedBoss.flank_damage_multiplier(1, 1), 1.22),
		"Flanking should work in either facing direction.")
	assert(is_equal_approx(FracturedBoss.flank_damage_multiplier(-1, 1), 1.0),
		"A frontal strike should keep its normal damage.")
	assert(is_equal_approx(FracturedBoss.flank_damage_multiplier(1, -1), 1.0),
		"A frontal strike should keep its normal damage when facing right.")
	assert(is_equal_approx(FracturedBoss.flank_damage_multiplier(0, 1), 1.0),
		"Neutral boss facing should not grant a flank bonus.")
	assert(is_equal_approx(FracturedBoss.flank_damage_multiplier(1, 0), 1.0),
		"Neutral attack direction should not grant a flank bonus.")

	var boss_scene := load("res://scenes/fractured_boss.tscn") as PackedScene
	assert(boss_scene != null, "Boss scene should load for flank damage integration.")
	var boss := boss_scene.instantiate() as FracturedBoss
	boss.boss_id = "ashen_warden"
	root.add_child(boss)
	boss.facing = -1
	boss.state = "idle"
	var initial_health := boss.health
	boss.take_damage(2, -1)
	assert(boss.health == initial_health - 3,
		"A rear strike should round the 22 percent bonus up to a full extra damage point.")
	boss.queue_free()
	print("PASS: boss flanking rewards rear positioning without changing frontal damage.")
	quit(0)
