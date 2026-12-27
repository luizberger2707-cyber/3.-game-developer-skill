extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# Memory Shards can be earned from common enemies and are more likely
	# from elite archetypes, with a deterministic helper for reliable tests.
	assert(is_equal_approx(AshenCrawler.memory_shard_drop_chance("bone_scuttler"), 0.12),
		"Common enemies should have a modest Memory Shard drop chance")
	assert(is_equal_approx(AshenCrawler.memory_shard_drop_chance("Frost_Ram"), 0.24),
		"Elite enemies should have an increased Memory Shard drop chance")
	assert(AshenCrawler.should_drop_memory_shard("bone_scuttler", 0.0),
		"A roll at zero should award a shard")
	assert(not AshenCrawler.should_drop_memory_shard("bone_scuttler", 0.12),
		"A roll at the drop threshold should not award a shard")
	assert(not AshenCrawler.should_drop_memory_shard("bone_scuttler", -0.01),
		"Negative random rolls should never award a shard")
	assert(not AshenCrawler.should_drop_memory_shard("bone_scuttler", 1.0),
		"Out-of-range rolls should never award a shard")
	var loot_enemy_scene := load("res://scenes/enemies/bone_scuttler.tscn") as PackedScene
	var loot_enemy := loot_enemy_scene.instantiate() as AshenCrawler
	root.add_child(loot_enemy)
	await process_frame
	loot_enemy.global_position = Vector2(640.0, 220.0)
	assert(loot_enemy._spawn_memory_shard_drop("bone_scuttler", 0.0),
		"A successful enemy drop roll should spawn a Memory Shard")
	var dropped_shards := root.get_children().filter(func(node: Node) -> bool: return node is MemoryShard)
	assert(dropped_shards.size() == 1,
		"Enemy loot should create exactly one Memory Shard in the current region")
	assert((dropped_shards[0] as Node2D).global_position == loot_enemy.global_position,
		"Enemy loot should appear at the defeated enemy's location")
	assert(not loot_enemy._spawn_memory_shard_drop("bone_scuttler", 0.5),
		"A failed drop roll should not create a shard")
	assert(root.get_children().filter(func(node: Node) -> bool: return node is MemoryShard).size() == 1,
		"Failed drop rolls must not create extra loot")
	for dropped_shard in dropped_shards:
		dropped_shard.queue_free()
	loot_enemy.queue_free()
	await process_frame

	assert(is_equal_approx(AshenCrawler.fragment_drop_chance("bone_scuttler"), 0.52),
		"Common enemies should have a moderate fragment drop chance.")
	assert(is_equal_approx(AshenCrawler.fragment_drop_chance("frost_ram"), 0.78),
		"Elite enemies should have a higher fragment drop chance.")
	assert(AshenCrawler.should_drop_fragments("bone_scuttler", 0.0))
	assert(not AshenCrawler.should_drop_fragments("bone_scuttler", 0.52))
	assert(not AshenCrawler.should_drop_fragments("bone_scuttler", -0.1))
	assert(AshenCrawler.fragment_drop_amount(0.0) == 1)
	assert(AshenCrawler.fragment_drop_amount(0.5) == 2)
	assert(AshenCrawler.fragment_drop_amount(0.99) == 3)
	assert(AshenCrawler.fragment_drop_amount(1.0) == 0)
	var fragment_enemy_scene := load("res://scenes/enemies/bone_scuttler.tscn") as PackedScene
	var fragment_enemy := fragment_enemy_scene.instantiate() as AshenCrawler
	root.add_child(fragment_enemy)
	await process_frame
	fragment_enemy.global_position = Vector2(720.0, 240.0)
	assert(fragment_enemy._spawn_fragment_drop("bone_scuttler", 0.0, 0.99),
		"A successful fragment roll should create a pickup.")
	var pickups := root.get_children().filter(func(node: Node) -> bool: return node is FragmentPickup)
	assert(pickups.size() == 1 and pickups[0].amount == 3,
		"Enemy fragment loot should preserve the rolled amount.")
	assert((pickups[0] as Node2D).global_position == fragment_enemy.global_position)
	assert(not fragment_enemy._spawn_fragment_drop("bone_scuttler", 0.9, 0.0),
		"A failed fragment roll should not create a pickup.")
	for pickup in pickups:
		pickup.queue_free()
	fragment_enemy.queue_free()
	await process_frame

	var enemy_paths := [
		"abyssal_skitter", "anchor_guard", "bog_maskling", "bone_scuttler",
		"brine_stalker", "capling", "frost_ram", "petal_echo",
		"phase_shade", "polarity_drone", "sky_sentinel", "slag_walker", "vellum_wisp"
	]
	var observed_speeds: Array[float] = []
	var observed_attack_windups: Array[float] = []
	var observed_attack_speeds: Array[float] = []
	var observed_detection_ranges: Array[float] = []
	for enemy_id in enemy_paths:
		var enemy_scene := load("res://scenes/enemies/%s.tscn" % enemy_id) as PackedScene
		assert(enemy_scene != null, "Missing enemy scene: " + enemy_id)
		var profile := enemy_scene.instantiate() as AshenCrawler
		profile._apply_attack_profile()
		assert(profile.detection_range > 0.0 and profile.lose_target_range >= profile.detection_range)
		assert(profile.chase_speed > 0.0 and profile.engage_distance > 0.0)
		observed_speeds.append(profile.chase_speed)
		observed_attack_windups.append(profile.attack_windup)
		observed_attack_speeds.append(profile.attack_lunge_speed)
		observed_detection_ranges.append(profile.detection_range)
		assert(profile.attack_range > 0.0 and profile.attack_lunge_duration > 0.0)
		assert(profile.attack_cooldown > 0.0 and profile.attack_recovery > 0.0)
		profile.free()
	observed_speeds.sort()
	assert(observed_speeds[0] < observed_speeds[-1], "Enemy roster should contain distinct pursuit speeds")
	observed_attack_windups.sort()
	observed_attack_speeds.sort()
	observed_detection_ranges.sort()
	assert(observed_attack_windups[0] < observed_attack_windups[-1], "Enemy attacks should have distinct telegraph timings")
	assert(observed_attack_speeds[0] < observed_attack_speeds[-1], "Enemy attacks should have distinct lunge speeds")
	assert(observed_detection_ranges[0] < observed_detection_ranges[-1], "Enemy archetypes should have distinct perception ranges")

	assert(AshenCrawler.combo_finisher_breaks_guard("SkySentinel", true, false),
		"Sky Sentinel's active guard should be breakable by a completed melee combo.")
	assert(AshenCrawler.combo_finisher_breaks_guard("AnchorGuard", false, true),
		"Anchor Guard's wind-up should be interrupted by a completed melee combo.")
	assert(not AshenCrawler.combo_finisher_breaks_guard("BoneScuttler", true, false),
		"Enemies without a shield archetype should not gain a guard-break state.")
	var sentinel_guard_scene := load("res://scenes/enemies/sky_sentinel.tscn") as PackedScene
	var guarded_sentinel := sentinel_guard_scene.instantiate() as AshenCrawler
	root.add_child(guarded_sentinel)
	await process_frame
	guarded_sentinel.sentinel_guard_timer = 0.5
	guarded_sentinel.sentinel_guard_cooldown_timer = 3.0
	guarded_sentinel.apply_combo_finisher(1)
	assert(guarded_sentinel.sentinel_guard_timer == 0.0 and guarded_sentinel.knockback_timer > 0.0,
		"A third combo hit should break Sky Sentinel's active guard and stagger it.")
	assert(guarded_sentinel.sentinel_guard_cooldown_timer >= 3.0,
		"Breaking a guard must not let Sky Sentinel immediately reactivate it.")
	guarded_sentinel.queue_free()
	var anchor_guard_scene := load("res://scenes/enemies/anchor_guard.tscn") as PackedScene
	var guarded_anchor := anchor_guard_scene.instantiate() as AshenCrawler
	root.add_child(guarded_anchor)
	await process_frame
	guarded_anchor.anchor_guard_windup_timer = 0.3
	guarded_anchor.anchor_guard_cooldown_timer = 3.0
	guarded_anchor.apply_combo_finisher(-1)
	assert(guarded_anchor.anchor_guard_windup_timer == 0.0 and guarded_anchor.knockback_timer > 0.0,
		"A third combo hit should interrupt Anchor Guard's shield wind-up and stagger it.")
	assert(guarded_anchor.anchor_guard_cooldown_timer >= 3.0,
		"Breaking a shield wind-up must preserve its cooldown and prevent an immediate retry.")
	guarded_anchor.queue_free()
	await process_frame

	var frost_ram_scene := load("res://scenes/enemies/frost_ram.tscn") as PackedScene
	var frost_ram := frost_ram_scene.instantiate() as AshenCrawler
	frost_ram._apply_attack_profile()
	assert(frost_ram.attack_pattern == AshenCrawler.AttackPattern.HEAVY,
		"Frost Ram should keep its deliberate heavy-charge profile")
	assert(frost_ram.attack_windup >= 0.6 and frost_ram.attack_lunge_speed >= 300.0,
		"Frost Ram should clearly telegraph before its powerful charge")
	frost_ram.free()

	var sentinel_scene := load("res://scenes/enemies/sky_sentinel.tscn") as PackedScene
	var sentinel := sentinel_scene.instantiate() as AshenCrawler
	sentinel._apply_attack_profile()
	assert(sentinel.detection_range == 300.0, "Sky Sentinel should have long-range perception")
	var scuttler_scene := load("res://scenes/enemies/bone_scuttler.tscn") as PackedScene
	var scuttler := scuttler_scene.instantiate() as AshenCrawler
	scuttler._apply_attack_profile()
	assert(scuttler.detection_range < sentinel.detection_range, "Bone Scuttler should detect the player from a shorter distance")
	assert(sentinel.lose_target_range >= sentinel.detection_range, "Perception leash should never be shorter than acquisition range")
	sentinel.free()
	scuttler.free()

	var caller_scene := load("res://scenes/enemies/sky_sentinel.tscn") as PackedScene
	var caller := caller_scene.instantiate() as AshenCrawler
	caller._apply_alert_profile()
	assert(caller.can_call_reinforcements, "Sky Sentinel should call nearby reinforcements")
	assert(caller.alert_broadcast_range == 360.0, "Sky Sentinel should use its configured broadcast range")
	var non_caller_scene := load("res://scenes/enemies/bone_scuttler.tscn") as PackedScene
	var non_caller := non_caller_scene.instantiate() as AshenCrawler
	non_caller._apply_alert_profile()
	assert(not non_caller.can_call_reinforcements, "Bone Scuttler should investigate without calling reinforcements")
	assert(non_caller.alert_hearing_range < caller.alert_hearing_range, "Enemy hearing should vary by archetype")
	caller.free()
	non_caller.free()
	assert(AshenCrawler.flank_goal_x(200.0, -1.0, 60.0) == 140.0, "Left-side flanker should approach from the left")
	assert(AshenCrawler.flank_goal_x(200.0, 1.0, 60.0) == 260.0, "Right-side flanker should approach from the right")
	assert(AshenCrawler.flank_goal_x(200.0, 0.0, 60.0) == 140.0, "Zero flank side should resolve to a stable left approach")
	var flanker_scene := load("res://scenes/enemies/petal_echo.tscn") as PackedScene
	var flanker := flanker_scene.instantiate() as AshenCrawler
	flanker._apply_combat_approach_profile()
	assert(flanker.uses_flanking_approach and flanker.preferred_flank_distance == 72.0, "Petal Echo should use its flanking approach profile")
	var flank_target := Node2D.new()
	flank_target.global_position = Vector2(200, 0)
	flanker.global_position = Vector2(100, 0)
	flanker._select_flank_side(flank_target)
	assert(flanker.flank_side == -1.0, "Flanker should choose the side it initially approaches from")
	flanker.global_position = Vector2(220, 0)
	flanker._select_flank_side(flank_target)
	assert(flanker.flank_side == -1.0, "Flanker should keep its assigned side instead of oscillating after crossing the target")
	var replacement_target := Node2D.new()
	replacement_target.global_position = Vector2(200, 0)
	flanker._select_flank_side(replacement_target)
	assert(flanker.flank_side == 1.0, "Flanker should choose a fresh side when its target changes")
	flank_target.free()
	replacement_target.free()
	var direct_scene := load("res://scenes/enemies/bone_scuttler.tscn") as PackedScene
	var direct_enemy := direct_scene.instantiate() as AshenCrawler
	direct_enemy._apply_combat_approach_profile()
	assert(not direct_enemy.uses_flanking_approach, "Bone Scuttler should keep its direct approach")
	flanker.free()
	direct_enemy.free()

	assert(AshenCrawler.is_within_alert_range(Vector2(100, 0), Vector2.ZERO, 100.0), "Enemy at the hearing boundary should receive an alert")
	assert(not AshenCrawler.is_within_alert_range(Vector2(101, 0), Vector2.ZERO, 100.0), "Enemy outside hearing range should not receive an alert")
	var alert_scene := load("res://scenes/enemies/bone_scuttler.tscn") as PackedScene
	var alert_receiver := alert_scene.instantiate() as AshenCrawler
	alert_receiver._apply_alert_profile()
	alert_receiver.global_position = Vector2(100, 0)
	assert(alert_receiver.receive_alert(Vector2.ZERO), "Nearby enemy should accept an alert")
	assert(alert_receiver.has_last_known_target_position, "Alerted enemy should remember the reported location")
	assert(alert_receiver.last_known_target_position == Vector2.ZERO, "Alerted enemy should investigate the reported location")
	assert(alert_receiver.investigate_timer > 0.0, "Alerted enemy should start an investigation window")
	alert_receiver.global_position = Vector2(140, 0)
	assert(not alert_receiver.receive_alert(Vector2.ZERO), "Enemy outside hearing range should ignore an alert")
	var engaged_target := Node2D.new()
	alert_receiver.target = engaged_target
	assert(not alert_receiver.receive_alert(Vector2.ZERO), "Alert should not overwrite an enemy's existing target")
	engaged_target.free()
	alert_receiver.free()

	var double_scene := load("res://scenes/enemies/brine_stalker.tscn") as PackedScene
	assert(double_scene != null, "Brine Stalker scene must load")
	var double_enemy := double_scene.instantiate() as AshenCrawler
	double_enemy._apply_attack_profile()
	assert(double_enemy.attack_pattern == AshenCrawler.AttackPattern.DOUBLE, "Brine Stalker should use a double-lunge pattern")
	double_enemy._start_attack()
	double_enemy._advance_attack_state(double_enemy.attack_windup)
	double_enemy._advance_attack_state(double_enemy.attack_lunge_duration)
	assert(double_enemy.attack_state == AshenCrawler.AttackState.WINDUP, "Double-lunge enemy should telegraph its second lunge")
	assert(double_enemy.attack_lunges_remaining == 1, "Double-lunge enemy should retain exactly one lunge")
	double_enemy._advance_attack_state(double_enemy.attack_combo_pause)
	assert(double_enemy.attack_state == AshenCrawler.AttackState.LUNGE, "Double-lunge enemy should perform its second lunge")
	double_enemy._advance_attack_state(double_enemy.attack_lunge_duration)
	assert(double_enemy.attack_state == AshenCrawler.AttackState.RECOVERY, "Double-lunge enemy should recover after its second lunge")
	var heavy_scene := load("res://scenes/enemies/frost_ram.tscn") as PackedScene
	assert(heavy_scene != null, "Frost Ram scene must load")
	var heavy_enemy := heavy_scene.instantiate() as AshenCrawler
	heavy_enemy._apply_attack_profile()
	assert(heavy_enemy.attack_pattern == AshenCrawler.AttackPattern.HEAVY, "Frost Ram should use a heavy attack pattern")
	heavy_enemy.free()
	double_enemy.free()

	assert(not AshenCrawler.dash_strike_is_blocked(false, false, -1, 1),
		"An unguarded enemy should be vulnerable to dash-strike knockback.")
	assert(AshenCrawler.dash_strike_is_blocked(true, false, -1, 1),
		"Sky Sentinel's active guard should prevent dash-strike knockback.")
	assert(AshenCrawler.dash_strike_is_blocked(false, true, -1, 1),
		"Anchor Guard should block a dash strike from its shielded front.")
	assert(not AshenCrawler.dash_strike_is_blocked(false, true, -1, -1),
		"A dash strike from behind should bypass Anchor Guard's shield.")
	var dash_push_right := AshenCrawler.dash_strike_velocity(1)
	assert(dash_push_right.x > 0.0 and dash_push_right.y < 0.0,
		"A dash strike should launch an enemy forward and slightly upward.")
	var dash_push_left := AshenCrawler.dash_strike_velocity(-1)
	assert(dash_push_left.x < 0.0 and dash_push_left.y < 0.0,
		"A dash strike should respect the incoming direction.")
	var dash_push_neutral := AshenCrawler.dash_strike_velocity(0, 900.0, -900.0)
	assert(dash_push_neutral.x > 0.0 and dash_push_neutral.x <= 340.0 and dash_push_neutral.y >= -190.0,
		"Dash strike knockback should use a safe fallback and bounded force.")
	var packed := load("res://scenes/enemies/bone_scuttler.tscn") as PackedScene
	assert(packed != null, "Bone Scuttler scene must load")
	var enemy := packed.instantiate() as AshenCrawler
	root.add_child(enemy)
	await physics_frame

	var player := Node2D.new()
	player.add_to_group("player")
	root.add_child(player)
	player.global_position = Vector2(120, 0)
	enemy.global_position = Vector2.ZERO
	enemy._update_target_state(player)
	assert(enemy.target == player, "Enemy should acquire Veyr inside detection range")
	assert(enemy.direction == 1, "Enemy should face a player to its right")
	assert(enemy._chase_velocity(Vector2(120, 0)) > 0.0, "Enemy should close distance outside melee range")
	assert(enemy._chase_velocity(Vector2(30, 0)) == 0.0, "Enemy should stop at melee engagement distance")
	assert(AshenCrawler.is_target_in_attack_lane(Vector2.ZERO, Vector2(60, 20), enemy.attack_range), "Enemy should attack a nearby target in its lane")
	assert(not AshenCrawler.is_target_in_attack_lane(Vector2.ZERO, Vector2(60, 100), enemy.attack_range), "Enemy should not trigger a ground lunge against a target far above or below")
	assert(not AshenCrawler.is_target_in_attack_lane(Vector2.ZERO, Vector2(100, 0), enemy.attack_range), "Enemy should respect horizontal attack reach")
	var nearby_attackers: Array[Vector2] = [Vector2(120, 0)]
	assert(AshenCrawler.group_attack_is_blocked(Vector2(20, 0), nearby_attackers), "Nearby enemies should wait while another enemy attacks")
	assert(not AshenCrawler.group_attack_is_blocked(Vector2(500, 0), nearby_attackers), "Distant encounters should not block each other")
	assert(not AshenCrawler.group_attack_is_blocked(Vector2(400, 0), nearby_attackers, 100.0), "Coordination radius should be configurable")
	var attack_candidates: Array[Vector2] = [Vector2(80, 0), Vector2(-80, 0)]
	assert(not AshenCrawler.is_closest_attack_candidate(Vector2.ZERO, Vector2(100, 0), attack_candidates), "A farther enemy should wait for the closest attacker")
	attack_candidates = [Vector2(140, 0)]
	assert(not AshenCrawler.is_closest_attack_candidate(Vector2.ZERO, Vector2(100, 0), attack_candidates), "An enemy farther from the target should wait")
	attack_candidates = [Vector2(250, 0)]
	assert(AshenCrawler.is_closest_attack_candidate(Vector2.ZERO, Vector2(100, 0), attack_candidates), "The closest enemy should receive attack priority")
	attack_candidates = [Vector2(-100, 0)]
	assert(not AshenCrawler.is_closest_attack_candidate(Vector2.ZERO, Vector2(100, 0), attack_candidates), "Equal-distance ties should resolve consistently by position")
	var crowd_positions: Array[Vector2] = [Vector2(30, 0)]
	assert(AshenCrawler.group_spacing_velocity(Vector2.ZERO, crowd_positions) < 0.0, "Enemy should move away from a nearby enemy on its right")
	crowd_positions = [Vector2(-30, 0)]
	assert(AshenCrawler.group_spacing_velocity(Vector2.ZERO, crowd_positions) > 0.0, "Enemy should move away from a nearby enemy on its left")
	crowd_positions = [Vector2(300, 0)]
	assert(is_zero_approx(AshenCrawler.group_spacing_velocity(Vector2.ZERO, crowd_positions)), "Distant enemies should not affect spacing")
	assert(AshenCrawler.wall_recovery_velocity(1.0, 52.0) < 0.0, "Wall recovery should briefly move away from a right-facing obstruction")
	assert(AshenCrawler.wall_recovery_velocity(-1.0, 52.0) > 0.0, "Wall recovery should briefly move away from a left-facing obstruction")
	assert(is_zero_approx(AshenCrawler.wall_recovery_velocity(0.0, 52.0)), "Wall recovery should not invent a direction when stationary")
	assert(AshenCrawler.investigation_velocity(0.0, 100.0, 60.0) > 0.0, "Enemy should investigate a last known position to its right")
	assert(AshenCrawler.investigation_velocity(100.0, 0.0, 60.0) < 0.0, "Enemy should investigate a last known position to its left")
	assert(is_zero_approx(AshenCrawler.investigation_velocity(95.0, 100.0, 60.0)), "Enemy should stop when it reaches the investigation area")

	enemy._start_attack()
	assert(enemy.attack_state == 1, "Enemy should telegraph before lunging")
	enemy._advance_attack_state(enemy.attack_windup)
	assert(enemy.attack_state == 2, "Enemy should enter the lunge after its windup")
	enemy._advance_attack_state(0.05)
	assert(enemy.velocity.x > 0.0, "Enemy lunge should move toward the target")
	enemy._advance_attack_state(enemy.attack_lunge_duration)
	assert(enemy.attack_state == 3, "Enemy should enter recovery after lunging")
	enemy._advance_attack_state(enemy.attack_recovery)
	assert(enemy.attack_state == 0, "Enemy should return to ready after recovery")
	assert(enemy.attack_cooldown_timer > 0.0, "Enemy should observe an attack cooldown")

	enemy._start_attack()
	enemy.take_damage(1, -1)
	assert(enemy.attack_state == 0, "Taking damage should interrupt an enemy windup or lunge")
	assert(enemy.attack_timer == 0.0, "Interrupted attacks should clear their state timer")
	assert(enemy.knockback_timer > 0.0, "Interrupted attacks should enter knockback recovery")

	player.global_position = Vector2(-120, 0)
	enemy._update_target_state(player)
	assert(enemy.direction == -1, "Enemy should turn toward a player to its left")
	assert(enemy._chase_velocity(Vector2(-120, 0)) < 0.0, "Enemy should pursue targets on its left")

	player.global_position = Vector2(500, 0)
	enemy._update_target_state(player)
	assert(enemy.target == null, "Enemy should forget a player outside its leash range")
	assert(enemy.has_last_known_target_position, "Enemy should retain the last known player position")
	assert(enemy.last_known_target_position == player.global_position, "Enemy should remember where it last saw the player")
	assert(enemy.investigate_timer > 0.0, "Enemy should investigate briefly after losing the player")
	assert(AshenCrawler.investigation_velocity(enemy.global_position.x, enemy.last_known_target_position.x, enemy.chase_speed) > 0.0, "Enemy should move toward the last known position")
	player.global_position = Vector2(100, 0)
	enemy._update_target_state(player)
	assert(enemy.target == player and is_zero_approx(enemy.investigate_timer), "Enemy should reacquire the player and stop investigating")

	assert(AshenCrawler.vellum_phase_step_offset(1) == Vector2(-82.0, 0.0),
		"Vellum Wisp should evade to the left of a right-facing strike")
	assert(AshenCrawler.vellum_phase_step_offset(-1) == Vector2(82.0, 0.0),
		"Vellum Wisp should evade to the right of a left-facing strike")
	assert(AshenCrawler.vellum_phase_step_offset(0) == Vector2(-82.0, 0.0),
		"Vellum Wisp should use a stable fallback when attack direction is neutral")
	var vellum_scene := load("res://scenes/enemies/vellum_wisp.tscn") as PackedScene
	var vellum := vellum_scene.instantiate() as AshenCrawler
	root.add_child(vellum)
	await process_frame
	vellum.global_position = Vector2(700, 0)
	vellum.take_damage(1, 1)
	assert(vellum.global_position == Vector2(618, 0),
		"Vellum Wisp should phase-step away from the incoming strike")
	assert(is_equal_approx(vellum.vellum_phase_step_cooldown, 2.8),
		"Vellum Wisp should start its phase-step cooldown")
	vellum.take_damage(1, -1)
	assert(vellum.global_position == Vector2(618, 0),
		"Vellum Wisp should not chain phase-steps while its cooldown is active")
	vellum.queue_free()

	assert(AshenCrawler.frost_ram_wall_impact_should_stagger("FrostRam", AshenCrawler.AttackState.LUNGE, Vector2.LEFT, 1),
		"Frost Ram should stagger on a head-on wall collision during its charge")
	assert(not AshenCrawler.frost_ram_wall_impact_should_stagger("FrostRam", AshenCrawler.AttackState.READY, Vector2.LEFT, 1),
		"Frost Ram should not stagger from a wall while idle")
	assert(not AshenCrawler.frost_ram_wall_impact_should_stagger("BoneScuttler", AshenCrawler.AttackState.LUNGE, Vector2.LEFT, 1),
		"Other enemy archetypes should not inherit Frost Ram's crash punish")
	assert(not AshenCrawler.frost_ram_wall_impact_should_stagger("FrostRam", AshenCrawler.AttackState.LUNGE, Vector2.RIGHT, 1),
		"A rear-side collision should not trigger the head-on crash punish")
	assert(not AshenCrawler.frost_ram_wall_impact_should_stagger("FrostRam", AshenCrawler.AttackState.LUNGE, Vector2.LEFT, 1, true),
		"Player contact should never be mistaken for an arena wall")
	assert(not AshenCrawler.frost_ram_wall_impact_should_stagger("FrostRam", AshenCrawler.AttackState.LUNGE, Vector2.UP, 1),
		"Floor or ceiling contacts should not trigger a horizontal crash punish")
	assert(is_equal_approx(AshenCrawler.frost_ram_wall_recovery_duration(), 0.85),
		"A wall crash should create a readable recovery window")
	assert(AshenCrawler.heavy_attack_wall_impact_should_stagger("SlagWalker", AshenCrawler.AttackState.LUNGE, Vector2.LEFT, 1),
		"Slag Walker should stagger after its heavy charge crashes head-on into arena geometry")
	assert(not AshenCrawler.heavy_attack_wall_impact_should_stagger("SlagWalker", AshenCrawler.AttackState.LUNGE, Vector2.LEFT, 1, true),
		"Slag Walker should not mistake player contact for a wall crash")
	assert(is_equal_approx(AshenCrawler.heavy_attack_wall_recovery_duration("SlagWalker"), 0.58),
		"Slag Walker should recover faster than Frost Ram after a wall crash")
	assert(is_zero_approx(AshenCrawler.heavy_attack_wall_recovery_duration("BoneScuttler")),
		"Non-heavy enemies should not receive a heavy wall-crash recovery profile")
	var ram_impact_right := AshenCrawler.frost_ram_impact_velocity(Vector2(80, 0), Vector2.ZERO, 1)
	var ram_impact_left := AshenCrawler.frost_ram_impact_velocity(Vector2(-80, 0), Vector2.ZERO, -1)
	assert(ram_impact_right.x == 420.0 and ram_impact_right.y == -240.0,
		"Frost Ram charge should launch Veyr away and upward on its right")
	assert(ram_impact_left.x == -420.0 and ram_impact_left.y == -240.0,
		"Frost Ram charge should mirror its impact to the left")
	var ram_center_impact := AshenCrawler.frost_ram_impact_velocity(Vector2.ZERO, Vector2.ZERO, -1)
	assert(ram_center_impact.x == -420.0, "Centered impacts should use the Ram's facing direction")

	var slag_impact_right := AshenCrawler.heavy_attack_impact_velocity(Vector2(80, 0), Vector2.ZERO, "SlagWalker", 1)
	var slag_impact_left := AshenCrawler.heavy_attack_impact_velocity(Vector2(-80, 0), Vector2.ZERO, "SlagWalker", -1)
	assert(slag_impact_right == Vector2(350.0, -195.0) and slag_impact_left == Vector2(-350.0, -195.0),
		"Slag Walker heavy charge should launch Veyr away and upward from either side")
	var slag_scene := load("res://scenes/enemies/slag_walker.tscn") as PackedScene
	var slag := slag_scene.instantiate() as AshenCrawler
	slag._apply_attack_profile()
	assert(slag.attack_pattern == AshenCrawler.AttackPattern.HEAVY, "Slag Walker should use the heavy attack profile")
	slag.attack_state = AshenCrawler.AttackState.LUNGE
	slag.direction = 1
	slag.global_position = Vector2.ZERO
	var player_scene := load("res://scenes/player.tscn") as PackedScene
	var heavy_target := player_scene.instantiate() as CharacterBody2D
	root.add_child(slag)
	root.add_child(heavy_target)
	await process_frame
	heavy_target.global_position = Vector2(80, 0)
	slag._on_contact_body_entered(heavy_target)
	assert(heavy_target.velocity == Vector2(350.0, -195.0),
		"Slag Walker's active heavy lunge should apply its distinct impact launch")
	slag.queue_free()
	heavy_target.queue_free()
	await process_frame

	assert(AshenCrawler.normalized_damage_amount(3) == 3, "Positive enemy damage should remain unchanged.")
	assert(AshenCrawler.normalized_damage_amount(0) == 0, "Zero enemy damage should remain zero.")
	assert(AshenCrawler.normalized_damage_amount(-4) == 0, "Negative enemy damage must never become healing.")
	assert(AshenCrawler.committed_lunge_direction(1) == 1, "Enemy lunge should preserve a rightward telegraphed direction.")
	assert(AshenCrawler.committed_lunge_direction(-1) == -1, "Enemy lunge should preserve a leftward telegraphed direction.")
	assert(AshenCrawler.committed_lunge_direction(0) == 1, "Neutral enemy direction should use a stable rightward fallback.")
	var warning_shape := AshenCrawler.attack_warning_polygon(70.0)
	assert(warning_shape.size() == 7 and warning_shape[3].x > warning_shape[0].x,
		"Enemy attack warning should form a forward-pointing direction marker.")
	assert(AshenCrawler.attack_warning_color("PolarityDrone").b > AshenCrawler.attack_warning_color("BoneScuttler").b,
		"Polarity Drone warning should use a distinct cool color.")
	var committed_scene := load("res://scenes/enemies/bone_scuttler.tscn") as PackedScene
	var committed_enemy := committed_scene.instantiate() as AshenCrawler
	root.add_child(committed_enemy)
	await process_frame
	var safe_health := committed_enemy.health
	committed_enemy.take_damage(-5, 1)
	assert(committed_enemy.health == safe_health, "Negative incoming damage must not heal an enemy.")
	committed_enemy.take_damage(0, 1)
	assert(committed_enemy.health == safe_health, "Zero incoming damage must not alter enemy health.")
	assert(is_instance_valid(committed_enemy.attack_warning), "Enemy should create a dedicated attack direction warning.")
	assert(not committed_enemy.attack_warning.visible, "Attack warning should stay hidden outside a wind-up.")
	committed_enemy.direction = 1
	committed_enemy._start_attack()
	assert(committed_enemy.attack_warning.visible, "Starting an attack should immediately show its directional warning.")
	assert(committed_enemy.attack_warning.scale.x > 0.0, "Right-facing enemy warning should point right.")	
	committed_enemy.attack_state = AshenCrawler.AttackState.READY
	committed_enemy.direction = -1
	committed_enemy._start_attack()
	assert(committed_enemy.attack_warning.scale.x < 0.0 and committed_enemy.attack_warning.position.x < 0.0,
		"Left-facing enemy warning should mirror its direction marker.")
	committed_enemy.apply_dash_strike(1)
	assert(not committed_enemy.attack_warning.visible, "A dash strike should immediately clear the enemy's warning when it interrupts the wind-up.")
	committed_enemy.direction = 1
	committed_enemy._start_attack()
	committed_enemy._advance_attack_state(committed_enemy.attack_windup)
	assert(committed_enemy.attack_state == AshenCrawler.AttackState.LUNGE and committed_enemy.attack_committed_direction == 1,
		"Enemy should commit to the direction shown at the end of its warning.")
	assert(not committed_enemy.attack_warning.visible, "Directional warning should disappear when the lunge begins.")
	committed_enemy.direction = -1
	committed_enemy._advance_attack_state(0.04)
	assert(committed_enemy.velocity.x > 0.0,
		"Enemy should not turn its active lunge into an unavoidable homing attack.")
	committed_enemy.queue_free()
	var double_scene := load("res://scenes/enemies/brine_stalker.tscn") as PackedScene
	var double_enemy := double_scene.instantiate() as AshenCrawler
	root.add_child(double_enemy)
	await process_frame
	double_enemy.direction = 1
	double_enemy._start_attack()
	double_enemy._advance_attack_state(double_enemy.attack_windup)
	double_enemy._advance_attack_state(double_enemy.attack_lunge_duration)
	assert(double_enemy.attack_state == AshenCrawler.AttackState.WINDUP, "Second lunge should receive its own warning window.")
	assert(double_enemy.attack_warning.visible, "A double-lunge enemy should show a fresh warning before its second strike.")
	double_enemy.direction = -1
	double_enemy._advance_attack_state(double_enemy.attack_combo_pause)
	assert(not double_enemy.attack_warning.visible, "The second warning should disappear as the follow-up lunge begins.")
	assert(double_enemy.attack_committed_direction == -1, "Second lunge should commit to the updated direction after its warning.")
	double_enemy._advance_attack_state(0.04)
	assert(double_enemy.velocity.x < 0.0, "Second lunge should use its own committed direction.")
	double_enemy.queue_free()

	assert(AshenCrawler.combo_finisher_velocity(1) == Vector2(270.0, -155.0), "Right-facing combo finisher should launch enemies away and upward")
	assert(AshenCrawler.combo_finisher_velocity(-1) == Vector2(-270.0, -155.0), "Left-facing combo finisher should mirror its impact")
	assert(AshenCrawler.combo_finisher_velocity(0).x > 0.0, "Neutral finisher direction should use a stable fallback")
	assert(AshenCrawler.combo_finisher_velocity(1, 900.0, -900.0) == Vector2(320.0, -210.0), "Finisher impact should respect force bounds")
	assert(AshenCrawler.combo_finisher_stagger(0.5) > 0.5, "Combo finisher should extend enemy stagger")
	assert(AshenCrawler.combo_finisher_stagger(2.0) <= 1.4, "Combo stagger should remain capped")
	var finisher_scene := load("res://scenes/enemies/bone_scuttler.tscn") as PackedScene
	var finisher_enemy := finisher_scene.instantiate() as AshenCrawler
	root.add_child(finisher_enemy)
	await process_frame
	finisher_enemy._start_attack()
	finisher_enemy.apply_combo_finisher(1)
	assert(finisher_enemy.attack_state == AshenCrawler.AttackState.READY, "Finisher should interrupt an enemy attack")
	assert(finisher_enemy.knockback_timer > finisher_enemy.knockback_recovery, "Finisher should create a longer stagger window")
	assert(finisher_enemy.velocity.x > 0.0 and finisher_enemy.velocity.y < 0.0, "Finisher should push enemies away and slightly upward")
	finisher_enemy.queue_free()

	assert(AshenCrawler.is_front_guard_hit(-1, 1), "A hit from the front should meet the Anchor Guard shield")
	assert(not AshenCrawler.is_front_guard_hit(-1, -1), "A hit from behind should bypass the Anchor Guard shield")
	var anchor_scene := load("res://scenes/enemies/anchor_guard.tscn") as PackedScene
	assert(anchor_scene != null, "Anchor Guard scene must exist")
	var anchor_guard := anchor_scene.instantiate() as AshenCrawler
	root.add_child(anchor_guard)
	await process_frame
	anchor_guard.direction = -1
	anchor_guard.global_position = Vector2.ZERO
	anchor_guard.target = player
	player.global_position = Vector2(80, 0)
	anchor_guard.anchor_guard_cooldown_timer = 0.0
	anchor_guard._try_start_anchor_guard()
	assert(anchor_guard.anchor_guard_windup_timer > 0.0,
		"Anchor Guard should telegraph its shield when Veyr approaches")
	anchor_guard.anchor_guard_windup_timer = 0.0
	anchor_guard.anchor_guard_timer = 0.3
	var shielded_health := anchor_guard.health
	anchor_guard.take_damage(1, 1)
	assert(anchor_guard.health == shielded_health, "Active Anchor Guard shield must block frontal hits")
	anchor_guard.take_damage(1, -1)
	assert(anchor_guard.health == shielded_health - 1, "Attacks from behind must bypass the shield")
	assert(is_zero_approx(anchor_guard.anchor_guard_timer),
		"A successful flank must break the active shield")
	anchor_guard.queue_free()

	player.queue_free()
	enemy.queue_free()
	await process_frame
	var aerial_launch := AshenCrawler.aerial_combo_finisher_velocity(1)
	assert(aerial_launch.x > 0.0 and aerial_launch.y < -190.0,
		"Aerial combo finisher should launch enemies upward and away from Veyr.")
	var reversed_aerial_launch := AshenCrawler.aerial_combo_finisher_velocity(-1)
	assert(reversed_aerial_launch.x < 0.0 and reversed_aerial_launch.y < -190.0,
		"Aerial combo finisher should respect the player's facing direction.")
	assert(AshenCrawler.aerial_combo_finisher_velocity(0).x > 0.0,
		"Aerial combo finisher should safely handle a neutral direction.")

	print("PASS: 13 enemy profiles validated; pursuit, combat recovery, target leash and Anchor Guard directional shield verified.")
	quit(0)
