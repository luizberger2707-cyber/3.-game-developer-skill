extends CharacterBody2D
class_name VeyrController

signal health_changed(current: int, maximum: int)
signal charges_changed(current: int, maximum: int)

@export_category("Movement")
@export var move_speed: float = 310.0
@export var ground_acceleration: float = 2200.0
@export var air_acceleration: float = 1350.0
@export var ground_friction: float = 2600.0
@export var jump_velocity: float = -610.0
@export var gravity: float = 1650.0
@export var max_fall_speed: float = 950.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.14

@export_category("Abilities")
@export var dash_speed: float = 760.0
@export var dash_duration: float = 0.17
@export var dash_cooldown: float = 0.75
@export var max_heal_charges: int = 2
@export var heal_amount: int = 2

@export_category("Combat")
@export var max_health: int = 6
@export var attack_cooldown: float = 0.32
@export var attack_duration: float = 0.16
@export var attack_damage: int = 1
@export var damage_invulnerability: float = 0.85
@export var knockback_force: float = 280.0

var health: int = 6
var heal_charges: int = 1
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var facing: int = 1
var surface_friction_multiplier: float = 1.0
var movement_speed_multiplier: float = 1.0
var gravity_multiplier: float = 1.0
var attack_timer: float = 0.0
var attack_cooldown_timer: float = 0.0
var invulnerability_timer: float = 0.0
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var hit_targets: Array[Node] = []
var checkpoint_position: Vector2 = Vector2(-420, 250)
var defeat_timer: float = 0.0
var dialogue_panel: PanelContainer
var dialogue_label: Label
var quest_journal_panel: PanelContainer
var quest_journal_label: Label
@export var defeat_respawn_delay: float = 1.0

@onready var attack_area: Area2D = $AttackArea
@onready var body_visual: Polygon2D = $Body
@onready var slash_visual: Polygon2D = $AttackArea/SlashVisual

func _ready() -> void:
	add_to_group("player")
	health = max_health
	RegionProgression.apply_player_state(self)
	attack_area.monitoring = false
	slash_visual.visible = false
	health_changed.emit(health, max_health)
	charges_changed.emit(heal_charges, max_heal_charges)
	_build_gameplay_ui()

func _physics_process(delta: float) -> void:
	if health <= 0:
		defeat_timer -= delta
		if defeat_timer <= 0.0:
			health = max_health
			heal_charges = max_heal_charges
			global_position = checkpoint_position
			velocity = Vector2.ZERO
			invulnerability_timer = 1.0
			health_changed.emit(health, max_health)
			charges_changed.emit(heal_charges, max_heal_charges)
		return
	_update_timers(delta)
	_handle_npc_interaction()
	_toggle_quest_journal()
	if dash_timer > 0.0:
		velocity.y = 0.0
		velocity.x = facing * dash_speed
	else:
		_handle_movement(delta)
		_handle_abilities()
	_handle_combat()
	move_and_slide()
	_check_attack_hits()


func _build_gameplay_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "GameplayUI"
	add_child(layer)

	dialogue_panel = PanelContainer.new()
	dialogue_panel.name = "DialoguePanel"
	dialogue_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue_panel.offset_left = 36.0
	dialogue_panel.offset_top = -142.0
	dialogue_panel.offset_right = -36.0
	dialogue_panel.offset_bottom = -24.0
	dialogue_panel.visible = false
	layer.add_child(dialogue_panel)

	dialogue_label = Label.new()
	dialogue_label.name = "DialogueText"
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.custom_minimum_size = Vector2(0.0, 76.0)
	dialogue_label.add_theme_font_size_override("font_size", 22)
	dialogue_panel.add_child(dialogue_label)

	quest_journal_panel = PanelContainer.new()
	quest_journal_panel.name = "QuestJournal"
	quest_journal_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	quest_journal_panel.offset_left = -444.0
	quest_journal_panel.offset_top = 24.0
	quest_journal_panel.offset_right = -24.0
	quest_journal_panel.offset_bottom = 330.0
	quest_journal_panel.visible = false
	layer.add_child(quest_journal_panel)

	quest_journal_label = Label.new()
	quest_journal_label.name = "QuestJournalText"
	quest_journal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_journal_label.custom_minimum_size = Vector2(380.0, 260.0)
	quest_journal_label.add_theme_font_size_override("font_size", 17)
	quest_journal_panel.add_child(quest_journal_label)

func _handle_npc_interaction() -> void:
	if not Input.is_action_just_pressed("interact"):
		return
	var nearest: Node2D = null
	var nearest_distance := 96.0 * 96.0
	var candidates: Array[Node] = []
	candidates.append_array(get_tree().get_nodes_in_group("story_npcs"))
	candidates.append_array(get_tree().get_nodes_in_group("interactable"))
	for candidate in candidates:
		if not is_instance_valid(candidate) or not (candidate is Node2D) or not candidate.has_method("interact"):
			continue
		var distance := global_position.distance_squared_to((candidate as Node2D).global_position)
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest = candidate as Node2D
	if nearest == null:
		return
	var dialogue := str(nearest.call("interact"))
	if not dialogue.is_empty():
		dialogue_label.text = dialogue
		dialogue_panel.visible = true
	if nearest.has_method("quest_status"):
		_refresh_quest_journal()

func _toggle_quest_journal() -> void:
	if not Input.is_action_just_pressed("journal"):
		return
	quest_journal_panel.visible = not quest_journal_panel.visible
	if quest_journal_panel.visible:
		_refresh_quest_journal()

func _refresh_quest_journal() -> void:
	var lines: PackedStringArray = ["DIÁRIO DE MISSÕES", "K: fechar", "Fragmentos: %d" % QuestManager.currency]
	var active_quests: Array[String] = QuestManager.get_active_quests()
	if active_quests.is_empty():
		lines.append("")
		lines.append("Nenhuma missão ativa.")
	for quest_id in active_quests:
		var definition: Dictionary = QuestManager.get_quest_definition(quest_id)
		var state: Dictionary = QuestManager.get_quest_state(quest_id)
		lines.append("")
		lines.append(str(definition.get("name", quest_id)))
		if str(state.get("status", "")) == "ready_to_claim":
			lines.append("Objetivos concluídos — volte ao NPC para receber a recompensa.")
		var objectives: Dictionary = state.get("objectives", {})
		for objective in objectives.values():
			var current := int(objective.get("current", 0))
			var required := int(objective.get("required", 1))
			var mark := "✓" if current >= required else "•"
			lines.append("%s %s (%d/%d)" % [mark, str(objective.get("description", "")), current, required])
	quest_journal_label.text = "\n".join(lines)

func _update_timers(delta: float) -> void:
	coyote_timer = coyote_time if is_on_floor() else maxf(coyote_timer - delta, 0.0)
	jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)
	attack_cooldown_timer = maxf(attack_cooldown_timer - delta, 0.0)
	invulnerability_timer = maxf(invulnerability_timer - delta, 0.0)
	dash_cooldown_timer = maxf(dash_cooldown_timer - delta, 0.0)
	if dash_timer > 0.0:
		dash_timer = maxf(dash_timer - delta, 0.0)
	if attack_timer > 0.0:
		attack_timer = maxf(attack_timer - delta, 0.0)
		if attack_timer == 0.0:
			attack_area.set_deferred("monitoring", false)
			hit_targets.clear()

func _handle_movement(delta: float) -> void:
	var input_axis := Input.get_axis("move_left", "move_right")
	if input_axis != 0.0:
		facing = 1 if input_axis > 0.0 else -1
		body_visual.scale.x = float(facing)
		velocity.x = move_toward(velocity.x, input_axis * move_speed * movement_speed_multiplier, (ground_acceleration * surface_friction_multiplier if is_on_floor() else air_acceleration) * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, (ground_friction * surface_friction_multiplier if is_on_floor() else air_acceleration * 0.35) * delta)
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * gravity_multiplier * delta, max_fall_speed)
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.48

func set_surface_friction_multiplier(multiplier: float) -> void:
	surface_friction_multiplier = clampf(multiplier, 0.05, 1.5)

func set_movement_speed_multiplier(multiplier: float) -> void:
	movement_speed_multiplier = clampf(multiplier, 0.1, 1.0)

func set_gravity_multiplier(multiplier: float) -> void:
	gravity_multiplier = clampf(multiplier, 0.15, 1.5)

func _handle_abilities() -> void:
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0.0:
		dash_timer = dash_duration
		dash_cooldown_timer = dash_cooldown
		invulnerability_timer = maxf(invulnerability_timer, dash_duration)
	if Input.is_action_just_pressed("heal"):
		_heal()

func _heal() -> void:
	if heal_charges <= 0 or health >= max_health:
		return
	heal_charges -= 1
	health = mini(health + heal_amount, max_health)
	health_changed.emit(health, max_health)
	charges_changed.emit(heal_charges, max_heal_charges)
	body_visual.modulate = Color(0.45, 1.0, 0.75, 1.0)
	var tween := create_tween()
	tween.tween_property(body_visual, "modulate", Color.WHITE, 0.3)

func add_heal_charge() -> void:
	heal_charges = mini(heal_charges + 1, max_heal_charges)
	charges_changed.emit(heal_charges, max_heal_charges)

func restore_at_checkpoint(spawn_position: Vector2) -> void:
	checkpoint_position = spawn_position
	health = max_health
	velocity = Vector2.ZERO
	global_position = checkpoint_position
	health_changed.emit(health, max_health)

func _handle_combat() -> void:
	if Input.is_action_just_pressed("attack") and attack_cooldown_timer <= 0.0 and dash_timer <= 0.0:
		_start_attack()

func _start_attack() -> void:
	attack_cooldown_timer = attack_cooldown
	attack_timer = attack_duration
	hit_targets.clear()
	attack_area.position.x = 38.0 * facing
	slash_visual.scale.x = float(facing)
	attack_area.set_deferred("monitoring", true)
	slash_visual.visible = true
	slash_visual.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_property(slash_visual, "modulate:a", 0.0, attack_duration)
	tween.finished.connect(func() -> void:
		if is_instance_valid(slash_visual):
			slash_visual.visible = false
	)

func _check_attack_hits() -> void:
	if attack_timer <= 0.0:
		return
	for target in attack_area.get_overlapping_bodies():
		if target in hit_targets:
			continue
		if target.has_method("take_damage"):
			hit_targets.append(target)
			target.take_damage(attack_damage, facing)

func take_damage(amount: int, source_position: Vector2) -> void:
	if invulnerability_timer > 0.0 or health <= 0:
		return
	health = maxi(health - amount, 0)
	invulnerability_timer = damage_invulnerability
	var direction := signf(global_position.x - source_position.x)
	if direction == 0.0:
		direction = -float(facing)
	velocity = Vector2(direction * knockback_force, -170.0)
	health_changed.emit(health, max_health)
	body_visual.modulate = Color(1.0, 0.45, 0.45, 1.0)
	var tween := create_tween()
	tween.tween_property(body_visual, "modulate", Color.WHITE, 0.2)
	if health <= 0:
		defeat_timer = defeat_respawn_delay
		attack_area.set_deferred("monitoring", false)
		slash_visual.visible = false
		velocity = Vector2.ZERO
