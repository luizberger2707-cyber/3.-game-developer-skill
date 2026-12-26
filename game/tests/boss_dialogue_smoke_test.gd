extends SceneTree
const BossScene = preload("res://scenes/fractured_boss.tscn")
const BossRosterData = preload("res://scripts/boss_roster.gd")
const DialogueCatalog = preload("res://scripts/npc_dialogue_catalog.gd")
func _initialize() -> void:
	call_deferred("_run_tests")
func _run_tests() -> void:
	assert(BossRosterData.ROWS.size() == 40, "Expected 40 boss definitions")
	for row in BossRosterData.ROWS:
		var definition: Dictionary = BossRosterData.get_boss(str(row[0]))
		assert(not definition.is_empty())
		assert(int(definition.hp) >= 10)
		assert(int(definition.phases) >= 2)
	assert(DialogueCatalog.all_ids().size() == 25, "Expected 25 NPC definitions")
	for npc_id in DialogueCatalog.all_ids():
		for state_index in range(6):
			assert(not DialogueCatalog.line_for(npc_id, state_index).is_empty(), "Missing NPC line")
	var boss = BossScene.instantiate()
	boss.boss_id = "empty_regent"
	root.add_child(boss)
	await process_frame
	assert(boss.health == 34)
	boss.take_damage(17, 1)
	assert(boss.phase == 2, "Multi-phase boss must transition")
	boss.take_damage(17, 1)
	assert(boss.is_queued_for_deletion())
	await process_frame
	assert(not is_instance_valid(boss))
	var origin = BossScene.instantiate()
	origin.boss_id = "origin_regent"
	root.add_child(origin)
	await process_frame
	assert(origin.health == 38)
	origin.take_damage(13, 1)
	assert(origin.phase >= 2)
	print("PASS: 40 boss definitions; 25 NPCs × 6 dialogue states; boss phase/defeat tests.")
	quit(0)
