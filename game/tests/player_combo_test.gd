extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var rebound_right := VeyrController.aerial_finisher_rebound_velocity(Vector2(120.0, 80.0), 1)
	assert(rebound_right.y <= -340.0 and rebound_right.x > 120.0,
		"An aerial finisher should bounce the player upward and add forward momentum.")
	var rebound_left := VeyrController.aerial_finisher_rebound_velocity(Vector2(-120.0, 40.0), -1)
	assert(rebound_left.y <= -340.0 and rebound_left.x < -120.0,
		"An aerial finisher should respect the player's facing direction.")
	var rebound_capped := VeyrController.aerial_finisher_rebound_velocity(Vector2(500.0, 20.0), 1, -900.0, 500.0)
	assert(rebound_capped.y >= -520.0 and rebound_capped.x <= 520.0,
		"Aerial rebound tuning must remain within safe movement bounds.")
	var rebound_preserves_ascent := VeyrController.aerial_finisher_rebound_velocity(Vector2.ZERO, 1, -300.0)
	assert(rebound_preserves_ascent.y <= -300.0,
		"Aerial rebound should provide at least its configured upward launch.")
	assert(VeyrController.remaining_health(5, 2) == 3, "Damage should reduce health by its positive amount")
	assert(VeyrController.remaining_health(5, 0) == 5, "Zero damage should preserve health")
	assert(VeyrController.remaining_health(5, -4) == 5, "Negative damage must not heal beyond the current health")
	assert(VeyrController.remaining_health(2, 9) == 0, "Damage should never reduce health below zero")
	assert(VeyrController.invulnerability_flash_alpha(0.0) == 1.0, "Expired invulnerability should restore full visibility")
	assert(VeyrController.invulnerability_flash_alpha(0.05) < 1.0, "Invulnerability should provide a visible flash phase")
	assert(VeyrController.invulnerability_flash_alpha(0.14) == 1.0, "Invulnerability flash should alternate visibility")
	assert(VeyrController.combo_display_text(0).is_empty(), "Combo feedback should hide when the chain resets")
	assert(VeyrController.combo_display_text(1) == "COMBO 1/3", "First strike should show the combo count")
	assert(VeyrController.combo_display_text(2) == "COMBO 2/3", "Second strike should update the combo count")
	assert(VeyrController.combo_display_text(3) == "FINALIZADOR!", "Third strike should announce the finisher")
	assert(VeyrController.next_combo_step(0) == 1, "The melee chain should begin at its first strike")
	assert(VeyrController.next_combo_step(1) == 2, "The second input should advance the combo")
	assert(VeyrController.next_combo_step(2) == 3, "The third input should reach the finisher")
	assert(VeyrController.next_combo_step(3) == 1, "The combo should loop cleanly after its finisher")
	assert(VeyrController.combo_damage(1, 1) == 1, "Opening strikes should retain normal damage")
	assert(VeyrController.combo_damage(1, 2) == 1, "The middle strike should retain normal damage")
	assert(VeyrController.combo_damage(1, 3) == 2, "The finisher should reward a completed combo")
	assert(VeyrController.combo_reach_scale(1) == 1.0, "Opening strikes should use standard reach")
	assert(is_equal_approx(VeyrController.combo_reach_scale(3), 1.18), "The finisher should have a modest reach bonus")
	assert(VeyrController.combo_reach_scale(3, 2.0) <= 1.35, "Finisher reach should remain capped")	
	assert(is_equal_approx(VeyrController.dash_strike_reach_scale(1.22), 1.22),
		"Dash strike should use its configured reach bonus.")
	assert(VeyrController.dash_strike_reach_scale(2.0) <= 1.4,
		"Dash strike reach must remain capped.")
	assert(VeyrController.dash_strike_reach_scale(0.2) >= 1.0,
		"Dash strike reach must not shrink below the normal attack.")
	var scene := load("res://scenes/player.tscn") as PackedScene
	assert(scene != null, "Player scene should load for combo integration")
	var player := scene.instantiate() as VeyrController
	root.add_child(player)
	player.set_physics_process(false)
	player._start_dash()
	assert(player.dash_timer > 0.0 and player.dash_strike_active,
		"Starting a dash should open its short dash-strike window.")
	assert(player.attack_timer > 0.0 and player.active_attack_damage >= 1,
		"Dash strike should have a bounded active hit window and positive damage.")
	player._update_timers(player.dash_duration + 0.01)
	assert(not player.dash_strike_active and player.attack_timer <= 0.0,
		"Dash strike should close cleanly when its movement window expires.")
	player._start_attack()
	assert(player.combo_step == 1 and player.active_attack_damage == 1, "First strike should initialize the combo")
	player.attack_cooldown_timer = 0.0
	player._start_attack()
	assert(player.combo_step == 2 and player.active_attack_damage == 1, "Second strike should advance without extra damage")
	player.attack_cooldown_timer = 0.0
	player._start_attack()
	assert(player.combo_step == 3 and player.active_attack_damage == 2, "Third strike should become the finisher")
	player.combo_step = 2
	player.global_position.y -= 80.0
	player._start_attack()
	assert(player.combo_step == 3 and player.active_attack_damage == 2, "Airborne third strike should remain the combo finisher")
	assert(player.active_attack_airborne, "Attacks started while airborne should retain their aerial context")
	assert((player.attack_shape.shape as RectangleShape2D).size.y > 34.0, "Aerial finisher should gain vertical reach")
	assert((player.attack_shape.shape as RectangleShape2D).size.x > 66.0, "Finisher hitbox should gain limited reach")
	player._update_timers(player.combo_reset_window + 0.01)
	assert(player.combo_step == 0, "Combo should reset after the input window expires")
	player.queue_free()
	print("Player combo checks passed")
	quit()
