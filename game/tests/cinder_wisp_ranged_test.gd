extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(CinderWisp.should_begin_ember_burst(190.0, 0.0), "Wisp should begin a ranged burst at preferred distance")
	assert(not CinderWisp.should_begin_ember_burst(80.0, 0.0), "Wisp should not fire when the player is too close")
	assert(not CinderWisp.should_begin_ember_burst(311.0, 0.0), "Wisp should not fire beyond its detection envelope")
	assert(not CinderWisp.should_begin_ember_burst(190.0, 0.1), "Wisp should respect its attack cooldown")
	assert(CinderWisp.should_continue_ember_windup(true, 300.0, 310.0), "Wisp should finish a telegraphed attack while the target remains nearby")
	assert(not CinderWisp.should_continue_ember_windup(true, 400.0, 310.0), "Wisp should cancel its attack if the player escapes the warning range")
	assert(not CinderWisp.should_continue_ember_windup(false, 10.0, 310.0), "Wisp should cancel its attack when the target disappears")
	assert(CinderWisp.should_begin_ember_burst(140.0, 0.0, 140.0, 280.0), "Wisp should respect its configured minimum attack distance")
	assert(not CinderWisp.should_begin_ember_burst(130.0, 0.0, 140.0, 280.0), "Wisp should not attack inside its configured minimum distance")
	assert(not CinderWisp.should_begin_ember_burst(290.0, 0.0, 140.0, 280.0), "Wisp should not attack outside its configured maximum distance")
	assert(CinderWisp.interrupted_attack_cooldown() >= 1.0, "An interrupted wind-up should grant the player a clear reprieve")
	assert(CinderWisp.post_shot_reposition_offset(1) == Vector2(-54, -18), "Wisp should shift away from the player after firing to avoid a predictable counterattack")
	assert(CinderWisp.post_shot_reposition_offset(-1) == Vector2(54, -18), "Wisp reposition should mirror when facing left")
	assert(CinderWisp.post_shot_reposition_offset(0, 40, 10) == Vector2(-40, -10), "Wisp reposition should use a stable fallback when facing is neutral")
	assert(is_equal_approx(CinderWisp.reposition_weight(0.23, 0.46), 0.5), "Post-shot reposition influence should decay smoothly over its duration")
	assert(CinderWisp.reposition_weight(1.0, 0.0) == 0.0, "A zero-duration reposition should not apply movement")
	assert(CinderWisp.predicted_ember_target(Vector2.ZERO, Vector2(100, 0), 0.2) == Vector2(20, 0), "Wisp should lead a moving target during its ranged attack")
	assert(CinderWisp.predicted_ember_target(Vector2.ZERO, Vector2(1000, 0), 0.2, 50.0) == Vector2(50, 0), "Wisp aim lead should be capped to preserve a dodgeable projectile")
	assert(CinderWisp.predicted_ember_target(Vector2(5, 8), Vector2(100, 0), -1.0) == Vector2(5, 8), "Negative lead time must not move the aim point")
	assert(CinderWisp.aim_telegraph_endpoint(Vector2.ZERO, Vector2(100, 0), 220.0) == Vector2(100, 0), "Aim telegraph should reach nearby targets")
	assert(CinderWisp.aim_telegraph_endpoint(Vector2.ZERO, Vector2(500, 0), 220.0) == Vector2(220, 0), "Aim telegraph should stay within its readable maximum length")
	assert(CinderWisp.aim_telegraph_endpoint(Vector2(4, 8), Vector2(100, 0), 0.0) == Vector2(4, 8), "A disabled telegraph length should collapse safely to its origin")
	assert(CinderWisp.hover_velocity(Vector2.ZERO, Vector2(100, 0), 42.0) == Vector2(42, 0), "Wisp drift should never exceed its configured movement speed")
	assert(CinderWisp.hover_velocity(Vector2.ZERO, Vector2(10, 0), 42.0) == Vector2(10, 0), "Wisp should slow down as it reaches its hover point")
	assert(CinderWisp.hover_velocity(Vector2.ZERO, Vector2.ZERO, 42.0) == Vector2.ZERO, "Wisp should remain still at its hover point")
	assert(CinderWisp.hover_velocity(Vector2.ZERO, Vector2(1000, 0), 42.0).length() <= 42.001, "Wisp steering must cap movement speed even when its target point is far away")
	assert(CinderWisp.preferred_retreat_offset(Vector2(200, 0), Vector2.ZERO) == Vector2(190, -58), "Wisp should hold a readable ranged spacing on the right")
	assert(CinderWisp.preferred_retreat_offset(Vector2(-200, 0), Vector2.ZERO) == Vector2(-190, -58), "Wisp should hold a readable ranged spacing on the left")
	assert(CinderEmber.aim_direction(Vector2.ZERO, Vector2(0, 100)) == Vector2.DOWN, "Ember should aim toward the target")
	assert(CinderEmber.aim_direction(Vector2.ZERO, Vector2.ZERO) == Vector2.RIGHT, "Ember should use a stable direction for a coincident target")
	assert(CinderEmber.travel_offset(Vector2.RIGHT, 270.0, 0.5) == Vector2(135, 0), "Ember travel should scale with speed and elapsed time")
	assert(CinderEmber.should_damage_body(true, true), "Ember should damage a valid player target")
	assert(not CinderEmber.should_damage_body(false, true), "Ember should not damage arena objects or other bodies")
	assert(not CinderEmber.should_damage_body(true, false), "Ember should safely ignore a player without a damage receiver")
	assert(CinderEmber.should_consume_on_collision(false), "Ember should be consumed when it hits a wall or body")
	assert(not CinderEmber.should_consume_on_collision(true), "A spent ember should ignore duplicate collision callbacks")
	assert(CinderEmber.impact_fade_duration() >= 0.1, "Ember impact should remain visible briefly instead of vanishing instantly")
	var wisp_scene := load("res://scenes/cinder_wisp.tscn") as PackedScene
	var ember_scene := load("res://scenes/cinder_ember.tscn") as PackedScene
	assert(wisp_scene != null and ember_scene != null, "Cinder Wisp and Ember scenes should both load")
	var wisp := wisp_scene.instantiate() as CinderWisp
	assert(wisp != null and wisp.ember_projectile_scene != null, "Cinder Wisp should own its ember projectile scene")
	assert(wisp.aim_line != null and not wisp.aim_line.visible, "Cinder Wisp should have a hidden aim telegraph before winding up")
	assert(wisp.ember_windup >= 0.4 and wisp.ember_cooldown >= 2.5, "Ranged attack should have a readable warning and recovery")
	root.add_child(wisp)
	await process_frame
	wisp.attack_state = CinderWisp.AttackState.WINDUP
	wisp.charge_halo.visible = true
	var health_before_invalid_hit := wisp.health
	wisp.take_damage(-3, 1)
	assert(wisp.health == health_before_invalid_hit, "Negative damage must not heal Cinder Wisp beyond its maximum health.")
	assert(wisp.attack_state == CinderWisp.AttackState.WINDUP and wisp.charge_halo.visible,
		"Invalid damage must not interrupt a telegraphed ranged attack.")
	wisp.take_damage(1, -1)
	assert(wisp.health == 1, "Cinder Wisp should take damage during its wind-up")
	assert(wisp.attack_state == CinderWisp.AttackState.HOVER, "A successful hit should interrupt the ember wind-up")
	assert(wisp.attack_cooldown_timer >= 1.0, "Interrupting the wind-up should prevent an immediate restart")
	assert(not wisp.charge_halo.visible, "Interrupting the attack should remove its warning halo")
	wisp.queue_free()
	print("Cinder Wisp ranged attack checks passed")
	quit()
