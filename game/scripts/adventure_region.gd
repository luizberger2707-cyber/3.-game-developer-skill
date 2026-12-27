extends Node2D
class_name AdventureRegion

@export var region_id: String = ""
@export var region_title: String = ""
@export var boss_display_name: String = ""
@export var unlock_ability: String = ""
@export var shrine_path: NodePath = NodePath("RegionalShrine")

@onready var player: VeyrController = $Player
@onready var health_label: Label = $HUD/Health
@onready var charges_label: Label = $HUD/Charges
@onready var boss_label: Label = $HUD/BossHealth
@onready var quest_label: Label = $HUD/Quest
@onready var message_label: Label = $HUD/Message
@onready var boss_spawner: BossEncounterSpawner = $BossSpawner
@onready var shrine: CheckpointShrine = get_node(shrine_path)

var message_timer: float = 0.0
var boss_defeated: bool = false
var map_overlay: CanvasLayer

func _ready() -> void:
	MusicDirector.play_region(region_id)
	RegionProgression.room_discovered.connect(_on_room_discovered)
	RegionProgression.secret_discovered.connect(_on_secret_discovered)
	RegionProgression.exploration_milestone_rewarded.connect(_on_exploration_milestone_rewarded)
	QuestManager.objective_updated.connect(_on_quest_objective_updated)
	QuestManager.quest_updated.connect(_on_quest_updated)
	var first_rooms: Variant = RegionProgression.region_data(region_id).get("rooms", [])
	if first_rooms is Array and not first_rooms.is_empty():
		RegionProgression.discover_room(region_id, str(first_rooms[0]))
	map_overlay = preload("res://scripts/world_map_overlay.gd").new()
	add_child(map_overlay)
	var ambience = preload("res://scripts/region_ambience.gd").new()
	ambience.region_id = region_id
	ambience.follow_target = player
	ambience.name = "BiomeAmbience"
	add_child(ambience)
	if RegionProgression.has_pending_spawn:
		player.global_position = RegionProgression.consume_pending_spawn()
	# Restore the health and healing charges captured before travelling.
	# Without this, every newly loaded region silently resets the player to
	# the controller's scene defaults even though progression saved a snapshot.
	RegionProgression.apply_player_state(player)
	player.health_changed.connect(_on_health_changed)
	player.charges_changed.connect(_on_charges_changed)
	shrine.activated.connect(_on_checkpoint_activated)
	boss_spawner.boss_health_changed.connect(_on_boss_health_changed)
	boss_spawner.boss_phase_changed.connect(_on_boss_phase_changed)
	boss_spawner.boss_defeated.connect(_on_boss_defeated)
	_on_health_changed(player.health, player.max_health)
	_on_charges_changed(player.heal_charges, player.max_heal_charges)
	boss_label.text = boss_display_name
	# BossEncounterSpawner creates its boss before this region's _ready runs.
	# Its initial health signal has already fired, so explicitly hydrate the HUD
	# after all region UI defaults have been assigned.
	if boss_spawner.boss != null:
		_on_boss_health_changed(boss_spawner.boss.health, boss_spawner.boss.max_health)
	quest_label.text = LocaleManager.tr_key("explore")
	if RegionProgression.is_boss_defeated(boss_spawner.boss_id):
		# Apply completion after default HUD text so it cannot be overwritten.
		_restore_defeated_boss_state()
	message_label.text = region_title + " — descubra seus caminhos e segredos."
	if RegionProgression.has_visited(region_id):
		message_label.text = "Você retornou a " + region_title + "."

func _process(delta: float) -> void:
	if message_timer > 0.0:
		message_timer -= delta
		if message_timer <= 0.0:
			message_label.text = "A/D: mover   ESPAÇO: pular   J: atacar   SHIFT: impulso   Q: curar   E: falar   K: missões   I: inventário"
	if Input.is_action_just_pressed("interact"):
		if _interact_with_story_npc():
			return
		_show_message("Explore a região e converse com seus habitantes.", 2.5)

func _on_quest_objective_updated(quest_id: String, objective_id: String, current: int, required: int) -> void:
	var state := QuestManager.get_quest_state(quest_id)
	var objectives: Dictionary = state.get("objectives", {})
	var objective: Dictionary = objectives.get(objective_id, {})
	var description := str(objective.get("description", "Objetivo atualizado"))
	_show_message("MISSÃO: " + description + " (%d/%d)" % [current, required], 3.5)

func _on_quest_updated(quest_id: String, status: String) -> void:
	var definition := QuestManager.get_quest_definition(quest_id)
	var quest_title := str(definition.get("name", definition.get("title", quest_id)))
	match status:
		"active":
			_show_message("MISSÃO INICIADA: " + quest_title, 4.0)
		"ready_to_claim":
			_show_message("OBJETIVOS CONCLUÍDOS: " + quest_title + ". Volte ao personagem!", 5.0)
		"completed":
			_show_message("MISSÃO CONCLUÍDA: " + quest_title, 5.0)

func _on_secret_discovered(secret_id: String, fragments: int, item_id: String) -> void:
	var relic_name := item_id.replace("_", " ").capitalize()
	_show_message("SEGREDO DESCOBERTO: " + secret_id.replace("_", " ").capitalize() + "  •  +" + str(fragments) + " FRAGMENTOS  •  RELÍQUIA: " + relic_name, 5.5)

func _on_exploration_milestone_rewarded(discovered_region: String, milestone_percent: int, fragments: int) -> void:
	if discovered_region != region_id:
		return
	_show_message("MARCO DE EXPLORAÇÃO: %d%%  •  +%d FRAGMENTOS" % [milestone_percent, fragments], 5.0)

func _on_room_discovered(discovered_region: String, room_name: String) -> void:
	if discovered_region != region_id:
		return
	_show_message("ÁREA DESCOBERTA: " + room_name + "  •  +" + str(RegionProgression.ROOM_DISCOVERY_FRAGMENT_REWARD) + " FRAGMENTOS", 4.0)

func _on_health_changed(current: int, maximum: int) -> void:
	health_label.text = LocaleManager.tr_key("health") + "  " + "◆ ".repeat(current) + "◇ ".repeat(maximum - current)

func _on_charges_changed(current: int, maximum: int) -> void:
	charges_label.text = LocaleManager.tr_key("essence") + "  " + "✦ ".repeat(current) + "· ".repeat(maximum - current)

func _on_boss_phase_changed(current_phase: int) -> void:
	_show_message(boss_display_name.to_upper() + " — FASE %d" % current_phase, 3.8)

static func boss_health_label_text(display_name: String, current: int, maximum: int) -> String:
	var safe_maximum := maxi(0, maximum)
	var safe_current := clampi(current, 0, safe_maximum)
	return display_name + "  " + "■ ".repeat(safe_current) + "□ ".repeat(safe_maximum - safe_current)

func _on_boss_health_changed(current: int, maximum: int) -> void:
	boss_label.text = boss_health_label_text(boss_display_name, current, maximum)

func _restore_defeated_boss_state() -> void:
	# Restoring a completed encounter must not replay victory messages or credits.
	boss_defeated = true
	if not unlock_ability.is_empty():
		RegionProgression.unlock_ability(unlock_ability)
		boss_label.text = LocaleManager.tr_key("boss_defeated")
		quest_label.text = "HABILIDADE DESBLOQUEADA: " + unlock_ability.to_upper()
	else:
		boss_label.text = "GUARDIÃO DERROTADO"
		quest_label.text = LocaleManager.tr_key("seal_obtained")

func _on_boss_defeated(defeated_id: String, reward: String) -> void:
	# A spawner must never grant this region's reward for a mismatched encounter.
	if defeated_id != boss_spawner.boss_id:
		push_warning("Ignoring boss reward %s in region %s; expected %s." % [defeated_id, region_id, boss_spawner.boss_id])
		return
	boss_defeated = true
	if not unlock_ability.is_empty():
		RegionProgression.unlock_ability(unlock_ability)
		boss_label.text = LocaleManager.tr_key("boss_defeated")
		quest_label.text = "HABILIDADE DESBLOQUEADA: " + unlock_ability.to_upper()
		_show_message(boss_display_name + " foi derrotado. Nova habilidade: " + unlock_ability + ".", 7.0)
	else:
		boss_label.text = "GUARDIÃO DERROTADO"
		quest_label.text = LocaleManager.tr_key("seal_obtained")
		_show_message("O guardião foi derrotado. " + reward, 7.0)
		if region_id == "ancient_throne":
			call_deferred("_show_final_credits")

func _show_final_credits() -> void:
	await get_tree().create_timer(5.0).timeout
	get_tree().change_scene_to_file("res://scenes/credits.tscn")

func _interact_with_story_npc() -> bool:
	var candidates: Array[Node] = []
	candidates.append_array(get_tree().get_nodes_in_group("story_npcs"))
	candidates.append_array(get_tree().get_nodes_in_group("interactable"))
	var nearest: Node2D = null
	var nearest_distance := 104.0 * 104.0
	for candidate in candidates:
		if not is_instance_valid(candidate) or not (candidate is Node2D) or not candidate.has_method("interact"):
			continue
		var distance := player.global_position.distance_squared_to((candidate as Node2D).global_position)
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest = candidate as Node2D
	if nearest == null:
		return false
	var npc_name := NPCDialogueCatalog.display_name("orun")
	if nearest.has_method("display_name"):
		npc_name = str(nearest.call("display_name"))
	var dialogue := str(nearest.call("interact"))
	_show_message(npc_name + ": " + dialogue, 6.0)
	return true

func _show_message(message: String, duration: float) -> void:
	message_label.text = message
	message_timer = duration

func _on_checkpoint_activated(spawn_position: Vector2) -> void:
	player.restore_at_checkpoint(spawn_position)
	RegionProgression.capture_player_state(player, spawn_position)
	_show_message(LocaleManager.tr_key("checkpoint_saved"), 4.0)
