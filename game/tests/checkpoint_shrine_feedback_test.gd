extends SceneTree

const SHRINE_SCENE := preload("res://scenes/checkpoint_shrine.tscn")
const PLAYER_SCENE := preload("res://scenes/player.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(CheckpointShrine.can_purchase_heal_charge(8, 0, 2))
	assert(CheckpointShrine.can_purchase_heal_charge(12, 1, 2))
	assert(not CheckpointShrine.can_purchase_heal_charge(7, 0, 2))
	assert(not CheckpointShrine.can_purchase_heal_charge(20, 2, 2))
	assert(not CheckpointShrine.can_purchase_heal_charge(20, 0, 0))
	var previous_has_checkpoint := RegionProgression.has_checkpoint
	var previous_checkpoint := RegionProgression.checkpoint_position
	var shrine_position := Vector2(520.0, 300.0)
	var saved_spawn := shrine_position + Vector2(0, -42)
	RegionProgression.has_checkpoint = true
	RegionProgression.checkpoint_position = saved_spawn

	var saved_shrine := SHRINE_SCENE.instantiate() as CheckpointShrine
	saved_shrine.global_position = shrine_position
	root.add_child(saved_shrine)
	await process_frame
	assert(saved_shrine.active,
		"A shrine matching the saved respawn point should restore its active state")
	assert(saved_shrine.get_node("Visual").color == CheckpointShrine.ACTIVE_COLOR,
		"A previously activated shrine should keep its active visual")

	var other_shrine := SHRINE_SCENE.instantiate() as CheckpointShrine
	other_shrine.global_position = Vector2(920.0, 300.0)
	root.add_child(other_shrine)
	await process_frame
	assert(not other_shrine.active,
		"Unvisited shrines should not appear active when another shrine is saved")
	assert(other_shrine.get_node("Visual").color == CheckpointShrine.INACTIVE_COLOR,
		"Unvisited shrines should keep their inactive visual")

	var player := PLAYER_SCENE.instantiate() as VeyrController
	root.add_child(player)
	await process_frame
	var emitted_positions: Array[Vector2] = []
	other_shrine.activated.connect(func(spawn: Vector2) -> void: emitted_positions.append(spawn))
	other_shrine._on_body_entered(player)
	assert(other_shrine.player_inside == player,
		"Entering a shrine should activate its vendor interaction for the player.")
	assert(other_shrine.active and emitted_positions.size() == 1,
		"Entering an inactive shrine should activate it exactly once")
	assert(emitted_positions[0] == other_shrine.global_position + CheckpointShrine.SPAWN_OFFSET,
		"Shrine activation should emit its respawn offset")
	other_shrine._on_body_exited(player)
	assert(other_shrine.player_inside == null,
		"Leaving a shrine should hide its purchase prompt and clear the nearby player.")
	var previous_currency := QuestManager.currency
	var previous_save_path := RegionProgression.save_path
	var previous_carried_health := RegionProgression.carried_health
	var previous_carried_charges := RegionProgression.carried_heal_charges
	var previous_has_snapshot := RegionProgression.has_player_snapshot
	RegionProgression.save_path = "user://checkpoint_shrine_purchase_test.cfg"
	player.health = player.max_health - 1
	QuestManager.currency = 8
	player.heal_charges = 0
	assert(other_shrine.purchase_heal_charge(player),
		"An eligible player should be able to buy one healing charge at a shrine.")
	assert(player.heal_charges == 1 and QuestManager.currency == 0,
		"A successful purchase should grant one charge and deduct exactly eight fragments.")
	assert(RegionProgression.has_player_snapshot and RegionProgression.carried_health == player.health,
		"A shrine purchase must persist the player's current health snapshot.")
	assert(RegionProgression.carried_heal_charges == 1,
		"A purchased healing charge must be included in the saved player snapshot.")
	var purchase_save := ConfigFile.new()
	assert(purchase_save.load(RegionProgression.save_path) == OK,
		"The shrine purchase should write a readable progression save.")
	assert(int(purchase_save.get_value("player", "heal_charges", 0)) == 1,
		"The saved file must contain the purchased healing charge.")
	RegionProgression.carried_heal_charges = 0
	RegionProgression.load_progress()
	assert(RegionProgression.carried_heal_charges == 1,
		"The purchased healing charge must survive a progression reload.")
	assert(not other_shrine.purchase_heal_charge(player),
		"An unaffordable purchase should not grant a healing charge.")
	QuestManager.currency = 20
	player.heal_charges = player.max_heal_charges
	assert(not other_shrine.purchase_heal_charge(player),
		"A player at maximum healing capacity should not spend fragments.")
	QuestManager.currency = previous_currency
	QuestManager.save_progress()

	saved_shrine.queue_free()
	other_shrine.queue_free()
	player.queue_free()
	RegionProgression.has_checkpoint = previous_has_checkpoint
	RegionProgression.checkpoint_position = previous_checkpoint
	RegionProgression.save_path = previous_save_path
	RegionProgression.carried_health = previous_carried_health
	RegionProgression.carried_heal_charges = previous_carried_charges
	RegionProgression.has_player_snapshot = previous_has_snapshot
	print("PASS: checkpoint shrine visuals restore from saved progression and activate once.")
	quit(0)
