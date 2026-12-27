extends SceneTree

func _initialize() -> void:
	assert(FracturedBoss.signature_attack_velocity("ashen_warden", "wall_charge", 1, 200.0) == 400.0,
		"Ashen Warden must keep its committed wall-charge speed.")
	assert(FracturedBoss.wall_impact_should_stagger("ashen_warden", "wall_charge", Vector2(-1.0, 0.0), 1),
		"A wall directly in front of the Warden must interrupt its charge.")
	assert(FracturedBoss.wall_impact_should_stagger("ashen_warden", "wall_charge", Vector2(1.0, 0.0), -1),
		"A wall in the Warden's facing direction must interrupt a leftward charge.")
	assert(not FracturedBoss.wall_impact_should_stagger("ashen_warden", "wall_charge", Vector2(1.0, 0.0), 1),
		"A collision behind the Warden must not trigger the wall-crash punish.")
	assert(not FracturedBoss.wall_impact_should_stagger("ashen_warden", "wall_charge", Vector2(-1.0, 0.0), 1, true),
		"Contact with the player must not be mistaken for a wall collision.")
	assert(not FracturedBoss.wall_impact_should_stagger("white_ram", "wall_charge", Vector2(-1.0, 0.0), 1),
		"The signature punish must not affect unrelated bosses.")
	assert(not FracturedBoss.wall_impact_should_stagger("ashen_warden", "ordinary_charge", Vector2(-1.0, 0.0), 1),
		"The punish must only apply to the Warden's wall-charge move.")
	assert(is_equal_approx(FracturedBoss.wall_impact_vulnerability_duration(), 1.55),
		"The Warden must remain vulnerable long enough for a meaningful counterattack.")
	assert(is_equal_approx(FracturedBoss.wall_impact_recovery_duration(), 1.65),
		"The Warden must visibly recover after the collision.")

	print("PASS: Ashen Warden wall-charge collisions create a directional, player-safe punish window.")
	quit(0)
