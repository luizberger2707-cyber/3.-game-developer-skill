extends SceneTree
const BossRosterData = preload("res://scripts/boss_roster.gd")
const DialogueCatalog = preload("res://scripts/npc_dialogue_catalog.gd")
const DamageDummy = preload("res://tests/boss_damage_test_dummy.gd")
const BossProjectileScene = preload("res://scenes/boss_projectile.tscn")
func _initialize() -> void:
	call_deferred("_run_tests")
func _run_tests() -> void:
	assert(BossRosterData.ROWS.size() == 40, "Expected 40 boss definitions")
	assert(ResourceLoader.exists("res://scenes/boss_projectile.tscn"), "Missing boss projectile scene")
	assert(ResourceLoader.exists("res://scenes/boss_hazard.tscn"), "Missing boss hazard scene")
	var projectile := BossProjectileScene.instantiate() as BossProjectile
	var damage_dummy := DamageDummy.new()
	root.add_child(damage_dummy)
	root.add_child(projectile)
	projectile._on_body_entered(damage_dummy)
	projectile._on_body_entered(damage_dummy)
	assert(damage_dummy.damage_received == projectile.damage, "A projectile must damage a target only once")
	assert(projectile.impacted, "Projectile must mark itself impacted before cleanup")
	projectile.queue_free()
	damage_dummy.queue_free()
	await process_frame
	assert(FracturedBoss.hazard_count_for_move("sound_lanes") == 3, "Lane attacks should cover multiple positions")
	assert(FracturedBoss.hazard_count_for_move("glass_columns") == 3, "Column attacks should cover multiple positions")
	assert(FracturedBoss.hazard_count_for_move("sound_ring") == 1, "Ring attacks should create one centered hazard")
	assert(FracturedBoss.projectile_count_for_move("seed_fan") == 3, "Fan attacks should spawn a spread")
	assert(FracturedBoss.projectile_count_for_move("line_projectile") == 1, "Line attacks should spawn one projectile")
	assert(FracturedBoss.projectile_count_for_move("projectile_grid") == 3, "Grid attacks should spawn a spread")
	assert(FracturedBoss.warning_offset_for_facing(-1).x == -100.0, "Left warning must sit at attack reach")
	assert(FracturedBoss.warning_offset_for_facing(1).x == 100.0, "Right warning must sit at attack reach")
	assert(FracturedBoss.warning_scale_for_facing(-1, 1).x < 0.0, "Left-facing warning must mirror")
	assert(FracturedBoss.warning_scale_for_facing(1, 2).x > 1.0, "Later phases should widen right-facing warning")
	assert(FracturedBoss.phase_visual_tint(1) == Color.WHITE, "Opening phase should use its base visual tint")
	assert(FracturedBoss.phase_visual_tint(2) != FracturedBoss.phase_visual_tint(1), "Second phase should change boss tint")
	assert(FracturedBoss.phase_visual_tint(3) != FracturedBoss.phase_visual_tint(2), "Third phase should have a distinct tint")
	assert(FracturedBoss.phase_warning_scale(3) > FracturedBoss.phase_warning_scale(2), "Later phases should intensify warning scale")
	assert(BossHazard.telegraph_for_phase(0.68, 1) == 0.68, "First phase arena hazard should keep base warning time")
	assert(BossHazard.telegraph_for_phase(0.68, 3) < BossHazard.telegraph_for_phase(0.68, 2), "Later phases should shorten arena hazard warning")
	assert(BossHazard.telegraph_for_phase(0.68, 4) >= 0.38, "Arena hazard warning must retain a readable minimum")
	assert(BossHazard.width_scale_for_phase(3) > BossHazard.width_scale_for_phase(2), "Later phases should widen arena hazards")
	assert(FracturedBoss.move_index_for_phase(0, 1, 3) == 0, "Opening phase should preserve its move order")
	assert(FracturedBoss.move_index_for_phase(0, 2, 3) == 1, "Second phase should rotate its opening move")
	assert(FracturedBoss.move_index_for_phase(1, 2, 3) == 2, "Second phase should reorder the move sequence")
	assert(FracturedBoss.move_index_for_phase(4, 3, 3) < 3, "Later phase move index must remain in range")
	assert(FracturedBoss.move_index_for_phase(0, 2, 0) == 0, "Empty moveset should safely return index zero")
	# The same target may only be registered once during one attack.
	var hit_guard := FracturedBoss.new()
	assert(hit_guard._register_target_hit(12345), "First hit should be accepted")
	assert(not hit_guard._register_target_hit(12345), "Repeated hit in the same attack must be rejected")
	hit_guard.hit_targets.clear()
	assert(hit_guard._register_target_hit(12345), "A new attack should allow a fresh hit")
	hit_guard.free()
	for boss_id in BossRosterData.all_ids():
		var definition: Dictionary = BossRosterData.get_boss(boss_id)
		assert(not definition.is_empty())
		assert(int(definition.hp) >= 10)
		assert(int(definition.phases) >= 2)
		assert(definition.moves.size() == 3, "Boss needs three named moves: " + boss_id)
		for move_name in definition.moves:
			var family := FracturedBoss.move_family(str(move_name))
			assert(family in ["rush", "ranged", "sweep", "slam", "area", "trick", "precision"], "Unknown move family: " + str(move_name))
			assert(FracturedBoss.telegraph_duration_for_move(str(move_name), 1) > 0.0, "Invalid telegraph timing: " + str(move_name))
			assert(FracturedBoss.attack_duration_for_move(str(move_name), 1) > 0.0, "Invalid attack timing: " + str(move_name))
		var boss_path := "res://scenes/bosses/%s.tscn" % boss_id
		assert(ResourceLoader.exists(boss_path), "Missing boss scene: " + boss_path)
		var boss_scene := load(boss_path) as PackedScene
		assert(boss_scene != null)
		var boss: FracturedBoss = boss_scene.instantiate()
		root.add_child(boss)
		await process_frame
		assert(boss.health == int(definition.hp), "Boss failed initialization: " + boss_id)
		boss.queue_free()
		await process_frame
	assert(DialogueCatalog.all_ids().size() == 25, "Expected 25 NPC definitions")
	assert(ResourceLoader.exists("res://scenes/quest_objective.tscn"), "Missing quest objective scene")
	for npc_id in DialogueCatalog.all_ids():
		for state_index in range(6):
			assert(not DialogueCatalog.line_for(npc_id, state_index).is_empty(), "Missing NPC line")
		var npc_path := "res://scenes/npcs/%s.tscn" % npc_id
		assert(ResourceLoader.exists(npc_path), "Missing NPC scene: " + npc_path)
		var npc_scene := load(npc_path) as PackedScene
		assert(npc_scene != null)
		var npc: StoryNPC = npc_scene.instantiate()
		root.add_child(npc)
		await process_frame
		assert(npc.npc_id == npc_id)
		assert(not NPCDialogueCatalog.display_name(npc_id).is_empty())
		npc.interact()
		npc.set_quest_available()
		npc.set_quest_active()
		var quest_data := npc.quest_status()
		npc.advance_quest(int(quest_data.target))
		assert(npc.resolve_quest(), "Quest failed completion: " + npc_id)
		assert(npc.has_quest_flag(), "Quest flag not persisted: " + npc_id)
		npc.set_epilogue()
		assert(npc.dialogue_state == 5)
		npc.queue_free()
		await process_frame
	var phase_test_scene := load("res://scenes/bosses/empty_regent.tscn") as PackedScene
	var phase_test: FracturedBoss = phase_test_scene.instantiate()
	root.add_child(phase_test)
	await process_frame
	phase_test.take_damage(17, 1)
	assert(phase_test.phase == 2, "Regent phase transition failed")
	phase_test.take_damage(17, 1)
	assert(phase_test.is_queued_for_deletion(), "Boss defeat flow failed")
	await process_frame
	print("PASS: 40 unique boss scenes initialized; 25 NPC scenes × 6 dialogue states; quest-state persistence API; phase and defeat flow.")
	quit(0)
