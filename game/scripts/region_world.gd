extends Node2D
class_name RegionWorld

@export var region_id: String = "emerald_forest"
@export var region_title: String = "FLORESTA ESMERALDA"

@onready var player: VeyrController = $Player
@onready var health_label: Label = $HUD/Health
@onready var charges_label: Label = $HUD/Charges
@onready var boss_label: Label = $HUD/BossHealth
@onready var quest_label: Label = $HUD/Quest
@onready var message_label: Label = $HUD/Message
@onready var boss_spawner: BossEncounterSpawner = $BossSpawner
@onready var shrine: CheckpointShrine = $ForestShrine

var message_timer: float = 0.0
var boss_defeated: bool = false
var map_overlay: CanvasLayer

func _ready() -> void:
	MusicDirector.play_region(region_id)
	RegionProgression.secret_discovered.connect(_on_secret_discovered)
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
	RegionProgression.apply_player_state(player)
	player.health_changed.connect(_on_health_changed)
	player.charges_changed.connect(_on_charges_changed)
	shrine.activated.connect(_on_checkpoint_activated)
	boss_spawner.boss_health_changed.connect(_on_boss_health_changed)
	boss_spawner.boss_defeated.connect(_on_boss_defeated)
	_on_health_changed(player.health, player.max_health)
	_on_charges_changed(player.heal_charges, player.max_heal_charges)
	boss_label.text = "THORNMOTHER VIRE — RASTRO DA RAIZ-MÃE"
	# Emerald Forest uses the legacy RegionWorld controller, so hydrate its HUD
	# explicitly: the child spawner's initial signal fires before this _ready().
	if boss_spawner.boss != null:
		_on_boss_health_changed(boss_spawner.boss.health, boss_spawner.boss.max_health)
	quest_label.text = "EXPLORE: encontre Aru, Vell e a Raiz-Mãe"
	if RegionProgression.is_boss_defeated(boss_spawner.boss_id):
		# Apply completion after default HUD text so it cannot be overwritten.
		_restore_defeated_boss_state()
	message_label.text = "A Floresta Esmeralda guarda caminhos entre as raízes."
	if RegionProgression.has_visited(region_id):
		message_label.text = "Você retornou à Floresta Esmeralda."

func _process(delta: float) -> void:
	if message_timer > 0.0:
		message_timer -= delta
		if message_timer <= 0.0:
			message_label.text = "E: conversar / atravessar   J: atacar   SHIFT: impulso   K: missões   I: inventário"
	if Input.is_action_just_pressed("interact"):
		if _interact_with_story_npc():
			return
		_show_message("As raízes sussurram. Procure os habitantes da clareira.", 2.5)

func _on_secret_discovered(secret_id: String, fragments: int, item_id: String) -> void:
	var relic_name := item_id.replace("_", " ").capitalize()
	_show_message("SEGREDO DESCOBERTO: " + secret_id.replace("_", " ").capitalize() + "  •  +" + str(fragments) + " FRAGMENTOS  •  RELÍQUIA: " + relic_name, 5.5)

func _on_health_changed(current: int, maximum: int) -> void:
	health_label.text = "VIDA  " + "◆ ".repeat(current) + "◇ ".repeat(maximum - current)

func _on_charges_changed(current: int, maximum: int) -> void:
	charges_label.text = "ESSÊNCIA  " + "✦ ".repeat(current) + "· ".repeat(maximum - current)

static func boss_health_label_text(current: int, maximum: int) -> String:
	var safe_maximum := maxi(0, maximum)
	var safe_current := clampi(current, 0, safe_maximum)
	return "THORNMOTHER VIRE  " + "■ ".repeat(safe_current) + "□ ".repeat(safe_maximum - safe_current)

func _on_boss_health_changed(current: int, maximum: int) -> void:
	boss_label.text = boss_health_label_text(current, maximum)

func _restore_defeated_boss_state() -> void:
	# Keep the traversal ability and completed state, but do not replay the reward toast.
	boss_defeated = true
	RegionProgression.unlock_ability("Gancho de Esporos")
	boss_label.text = "RAIZ-MÃE LIBERTADA"
	quest_label.text = "HABILIDADE DESBLOQUEADA: GANCHO DE ESPOROS"

func _on_boss_defeated(defeated_id: String, reward: String) -> void:
	# A spawner must never grant this region's reward for a mismatched encounter.
	if defeated_id != boss_spawner.boss_id:
		push_warning("Ignoring boss reward %s in region %s; expected %s." % [defeated_id, region_id, boss_spawner.boss_id])
		return
	boss_defeated = true
	RegionProgression.unlock_ability("Gancho de Esporos")
	boss_label.text = "RAIZ-MÃE LIBERTADA"
	quest_label.text = "HABILIDADE DESBLOQUEADA: GANCHO DE ESPOROS"
	_show_message("Thornmother Vire foi derrotada. O Gancho de Esporos despertou em Veyr.", 7.0)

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
	var npc_name := NPCDialogueCatalog.display_name("aru")
	if nearest.has_method("display_name"):
		npc_name = str(nearest.call("display_name"))
	_show_message(npc_name + ": " + str(nearest.call("interact")), 6.0)
	return true

func _show_message(message: String, duration: float) -> void:
	message_label.text = message
	message_timer = duration

func _on_checkpoint_activated(spawn_position: Vector2) -> void:
	player.restore_at_checkpoint(spawn_position)
	RegionProgression.capture_player_state(player, spawn_position)
	_show_message("Santuário da Floresta ativado. Seu ponto de retorno foi salvo.", 4.0)
