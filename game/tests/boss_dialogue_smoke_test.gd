extends SceneTree
const BossScene = preload("res://scenes/ashen_warden.tscn")
const DialogueCatalog = preload("res://scripts/npc_dialogue_catalog.gd")
func _initialize() -> void:
	call_deferred("_run_tests")
func _run_tests() -> void:
	var npc_ids := ["maera","orun","nima","talo","sera","iven","aru","vell","mira","dagan","kesh","oruun_vidreiro","elyra","cael","bram","vaska","lume","pip","mycella","iria","noam","asha","d7","thessa","empty_regent"]
	assert(npc_ids.size() == 25)
	for npc_id in npc_ids:
		for state_index in range(4):
			assert(not DialogueCatalog.line_for(npc_id, state_index).is_empty(), "Missing dialogue: %s / %s" % [npc_id, state_index])
	var boss = BossScene.instantiate()
	root.add_child(boss)
	await process_frame
	assert(boss.health == boss.max_health, "Boss should initialize at full health")
	boss.take_damage(7, 1)
	assert(boss.phase == 2, "Warden should enter phase two at half health")
	assert(boss.health == 7, "Warden should retain correct health after phase transition")
	boss.take_damage(7, -1)
	assert(boss.is_queued_for_deletion(), "Warden should queue deletion at zero health")
	await process_frame
	assert(not is_instance_valid(boss), "Warden should be removed after defeat")
	print("PASS: 25 NPC dialogue sets × 4 states; Ashen Warden phase transition and defeat.")
	quit(0)
