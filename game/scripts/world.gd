extends Node2D

@onready var player: VeyrController = $Player
@onready var health_label: Label = $HUD/Health
@onready var charges_label: Label = $HUD/Charges
@onready var boss_label: Label = $HUD/BossHealth
@onready var quest_label: Label = $HUD/Quest
@onready var message_label: Label = $HUD/Message
@onready var elder: ElderNPC = $Elder
@onready var shrine: CheckpointShrine = $CheckpointShrine
@onready var shard: MemoryShard = $MemoryShard
@onready var boss: FracturedBoss = $AshenWarden

var has_memory: bool = false
var boss_defeated: bool = false
var memory_delivered: bool = false
var message_timer: float = 0.0
var save_path: String = "user://elyndra_save.cfg"
var map_overlay: CanvasLayer

func _ready() -> void:
	MusicDirector.play_region("ashen")
	map_overlay = preload("res://scripts/world_map_overlay.gd").new()
	add_child(map_overlay)
	player.health_changed.connect(_on_health_changed)
	player.charges_changed.connect(_on_charges_changed)
	shrine.activated.connect(_on_checkpoint_activated)
	shard.collected.connect(_on_memory_collected)
	boss.health_changed.connect(_on_boss_health_changed)
	boss.defeated.connect(_on_boss_defeated)
	_on_health_changed(player.health, player.max_health)
	_on_charges_changed(player.heal_charges, player.max_heal_charges)
	_on_boss_health_changed(boss.health, boss.max_health)
	quest_label.text = "MISSÃO: encontre a Memória Cristalina"
	message_label.text = "Fale com o Ancião usando E."
	_load_progress()
	if RegionProgression.is_boss_defeated("ashen_warden") and not boss_defeated:
		boss_defeated = true
		if is_instance_valid(boss):
			boss.queue_free()
		boss = null
		boss_label.text = "GUARDIÃO DAS CINZAS — DERROTADO"
		quest_label.text = "MISSÃO CONCLUÍDA: o caminho adiante está aberto"
	var first_rooms: Variant = RegionProgression.region_data("ashen").get("rooms", [])
	if first_rooms is Array and not first_rooms.is_empty():
		RegionProgression.discover_room("ashen", str(first_rooms[0]))
	if RegionProgression.has_pending_spawn:
		player.global_position = RegionProgression.consume_pending_spawn()
		RegionProgression.apply_player_state(player)
	if RegionProgression.current_region == "emerald_forest":
		call_deferred("_resume_forest")

func _process(delta: float) -> void:
	if message_timer > 0.0:
		message_timer -= delta
		if message_timer <= 0.0:
			message_label.text = "E: conversar     Q: curar     SHIFT: impulso     K: missões   I: inventário"
	if Input.is_action_just_pressed("interact"):
		if elder.overlaps_body(player):
			_show_message(elder.interact(), 6.0)
		elif _interact_with_story_npc():
			pass
		elif has_memory and not memory_delivered and shrine.overlaps_body(player):
			memory_delivered = true
			StoryQuestRegistry.add_progress("orun", 1)
			StoryQuestRegistry.complete("orun")
			quest_label.text = "MISSÃO: memória entregue ao Santuário"
			_show_message("A memória despertou o Santuário. Uma carga de cura foi restaurada.", 5.0)
			_save_progress()
		elif boss_defeated:
			_show_message("A passagem além das cinzas está livre. Elyndra ainda guarda muitos segredos...", 5.0)
		else:
			_show_message("Não há ninguém por perto para conversar.", 2.0)

func _on_health_changed(current: int, maximum: int) -> void:
	health_label.text = "VIDA  " + "◆ ".repeat(current) + "◇ ".repeat(maximum - current)

func _on_charges_changed(current: int, maximum: int) -> void:
	charges_label.text = "ESSÊNCIA  " + "✦ ".repeat(current) + "· ".repeat(maximum - current)

func _on_boss_health_changed(current: int, maximum: int) -> void:
	boss_label.text = "GUARDIÃO DAS CINZAS  " + "■ ".repeat(current) + "□ ".repeat(maximum - current)

func _on_checkpoint_activated(spawn_position: Vector2) -> void:
	player.restore_at_checkpoint(spawn_position)
	RegionProgression.capture_player_state(player, spawn_position)
	_show_message("Santuário despertado. Vida e essência restauradas; ponto de retorno salvo.", 3.5)
	_save_progress()

func _on_memory_collected() -> void:
	has_memory = true
	player.add_heal_charge()
	quest_label.text = "MISSÃO: Memória encontrada — leve-a ao Santuário"
	_show_message("Memória Cristalina obtida! Você recebeu uma carga de cura.", 4.0)
	_save_progress()

func _on_boss_defeated(boss_id: String, reward: String) -> void:
	boss_defeated = true
	boss_label.text = "CHEFE DERROTADO — " + reward
	quest_label.text = "MISSÃO CONCLUÍDA: o caminho adiante está aberto"
	_show_message("O Guardião caiu. A primeira passagem de Elyndra foi libertada!", 6.0)
	_save_progress()

func _show_message(message: String, duration: float) -> void:
	message_label.text = message
	message_timer = duration

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "has_memory", has_memory)
	config.set_value("progress", "boss_defeated", boss_defeated)
	config.set_value("progress", "memory_delivered", memory_delivered)
	config.set_value("progress", "health", player.health)
	config.set_value("progress", "heal_charges", player.heal_charges)
	config.set_value("progress", "checkpoint_x", player.checkpoint_position.x)
	config.set_value("progress", "checkpoint_y", player.checkpoint_position.y)
	config.set_value("progress", "player_x", player.global_position.x)
	config.set_value("progress", "player_y", player.global_position.y)
	var error := config.save(save_path)
	if error != OK:
		push_warning("Não foi possível salvar o progresso: %s" % error)

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return
	has_memory = config.get_value("progress", "has_memory", false)
	boss_defeated = config.get_value("progress", "boss_defeated", false)
	memory_delivered = config.get_value("progress", "memory_delivered", false)
	player.health = int(config.get_value("progress", "health", player.max_health))
	player.heal_charges = int(config.get_value("progress", "heal_charges", player.heal_charges))
	player.health_changed.emit(player.health, player.max_health)
	player.charges_changed.emit(player.heal_charges, player.max_heal_charges)
	var checkpoint := Vector2(
		config.get_value("progress", "checkpoint_x", -420.0),
		config.get_value("progress", "checkpoint_y", 250.0)
	)
	player.checkpoint_position = checkpoint
	player.global_position = Vector2(
		config.get_value("progress", "player_x", checkpoint.x),
		config.get_value("progress", "player_y", checkpoint.y)
	)
	if has_memory:
		shard.queue_free()
		quest_label.text = "MISSÃO: Memória Cristalina recuperada"
	if memory_delivered:
		quest_label.text = "MISSÃO: memória entregue ao Santuário"
	if boss_defeated:
		boss.queue_free()
		boss = null
		boss_label.text = "GUARDIÃO DAS CINZAS — DERROTADO"
		quest_label.text = "MISSÃO CONCLUÍDA: o caminho adiante está aberto"

func _interact_with_story_npc() -> bool:
	for npc in get_tree().get_nodes_in_group("story_npcs"):
		if npc is StoryNPC and npc.overlaps_body(player):
			_show_message(npc.display_name() + ": " + npc.interact(), 6.0)
			return true
	return false

func _resume_forest() -> void:
	get_tree().change_scene_to_file("res://scenes/regions/emerald_forest.tscn")
