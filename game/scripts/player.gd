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
@export var wall_slide_speed: float = 185.0
@export var wall_jump_horizontal_speed: float = 390.0
@export var wall_jump_vertical_speed: float = -560.0
@export var wall_jump_input_lock: float = 0.18
@export var wall_coyote_time: float = 0.11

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
@export var dash_strike_damage: int = 1
@export var dash_strike_reach: float = 1.22

var health: int = 6
var heal_charges: int = 1
var coyote_timer: float = 0.0
var air_jumps_used: int = 0
var jump_buffer_timer: float = 0.0
var wall_jump_lock_timer: float = 0.0
var wall_coyote_timer: float = 0.0
var last_wall_normal: Vector2 = Vector2.LEFT
var facing: int = 1
var surface_friction_multiplier: float = 1.0
var movement_speed_multiplier: float = 1.0
var frost_slow_timer: float = 0.0
var frost_slow_multiplier: float = 1.0
var gravity_multiplier: float = 1.0
var attack_timer: float = 0.0
var attack_cooldown_timer: float = 0.0
var combo_step: int = 0
var combo_reset_timer: float = 0.0
var active_attack_damage: int = 1
var active_attack_airborne: bool = false
var dash_strike_active: bool = false
@export var combo_reset_window: float = 0.78
@export var combo_finisher_reach: float = 1.18
var invulnerability_timer: float = 0.0
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var hit_targets: Array[Node] = []
var checkpoint_position: Vector2 = Vector2(-420, 250)
var defeat_timer: float = 0.0
var quest_journal_panel: PanelContainer
var quest_journal_label: Label
var inventory_panel: PanelContainer
var inventory_label: Label
var inventory_key_was_down: bool = false
var combo_label: Label
@export var defeat_respawn_delay: float = 1.0

@onready var attack_area: Area2D = $AttackArea
@onready var body_visual: Polygon2D = $Body
@onready var slash_visual: Polygon2D = $AttackArea/SlashVisual
@onready var attack_shape: CollisionShape2D = $AttackArea/CollisionShape2D

func _ready() -> void:
	add_to_group("player")
	health = max_health
	RegionProgression.apply_player_state(self)
	attack_area.monitoring = false
	attack_shape.shape = attack_shape.shape.duplicate()
	slash_visual.visible = false
	health_changed.emit(health, max_health)
	charges_changed.emit(heal_charges, max_heal_charges)
	_build_gameplay_ui()
	health_changed.connect(_on_health_changed)
	charges_changed.connect(_on_charges_changed)
	QuestManager.objective_updated.connect(_on_quest_objective_updated)
	QuestManager.quest_updated.connect(_on_quest_updated)
	QuestManager.currency_changed.connect(_on_quest_currency_changed)
	QuestManager.inventory_changed.connect(_on_inventory_item_changed)
	QuestManager.reward_claimed.connect(_on_quest_reward_claimed)
	RegionProgression.ability_unlocked.connect(_on_inventory_ability_unlocked)

func _physics_process(delta: float) -> void:
	if health <= 0:
		defeat_timer -= delta
		if defeat_timer <= 0.0:
			restore_after_defeat()
		return
	_update_timers(delta)
	_toggle_quest_journal()
	_toggle_inventory()
	if dash_timer > 0.0:
		velocity.y = 0.0
		velocity.x = facing * dash_speed
	else:
		_handle_movement(delta)
		_handle_abilities()
	_handle_combat()
	move_and_slide()
	_check_attack_hits()


func restore_after_defeat() -> void:
	# A death respawn is a real state change: persist the refill so a quit/reload
	# immediately afterward cannot restore the pre-death low-health snapshot.
	health = max_health
	body_visual.modulate = Color.WHITE
	heal_charges = max_heal_charges
	global_position = checkpoint_position
	velocity = Vector2.ZERO
	invulnerability_timer = 1.0
	frost_slow_timer = 0.0
	frost_slow_multiplier = 1.0

	# Clear transient traversal/combat state so a death during a dash or combo
	# cannot carry an attack hitbox or forced movement into the respawn.
	dash_timer = 0.0
	dash_cooldown_timer = 0.0
	attack_timer = 0.0
	attack_cooldown_timer = 0.0
	dash_strike_active = false
	active_attack_airborne = false
	hit_targets.clear()
	combo_step = 0
	combo_reset_timer = 0.0
	jump_buffer_timer = 0.0
	wall_jump_lock_timer = 0.0
	wall_coyote_timer = 0.0
	air_jumps_used = 0
	attack_area.set_deferred("monitoring", false)
	slash_visual.visible = false
	slash_visual.modulate.a = 1.0
	slash_visual.color = Color(0.48, 0.96, 0.88, 0.78)
	slash_visual.scale = Vector2(float(facing), 1.0)
	attack_area.position = Vector2.ZERO
	var respawn_shape := attack_shape.shape as RectangleShape2D
	if respawn_shape != null:
		respawn_shape.size = Vector2(66.0, 34.0)

	health_changed.emit(health, max_health)
	charges_changed.emit(heal_charges, max_heal_charges)
	RegionProgression.capture_player_snapshot(self)

func _build_gameplay_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "GameplayUI"
	add_child(layer)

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
	quest_journal_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quest_journal_label.add_theme_font_size_override("font_size", 17)
	var journal_scroll := ScrollContainer.new()
	journal_scroll.name = "QuestJournalScroll"
	journal_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	quest_journal_panel.add_child(journal_scroll)
	journal_scroll.add_child(quest_journal_label)

	inventory_panel = PanelContainer.new()
	inventory_panel.name = "InventoryPanel"
	inventory_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	inventory_panel.offset_left = 24.0
	inventory_panel.offset_top = 24.0
	inventory_panel.offset_right = 344.0
	inventory_panel.offset_bottom = 260.0
	inventory_panel.visible = false
	layer.add_child(inventory_panel)

	inventory_label = Label.new()
	inventory_label.name = "InventoryText"
	inventory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_label.custom_minimum_size = Vector2(280.0, 190.0)
	inventory_label.add_theme_font_size_override("font_size", 17)
	inventory_panel.add_child(inventory_label)

	combo_label = Label.new()
	combo_label.name = "ComboFeedback"
	combo_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	combo_label.offset_left = -150.0
	combo_label.offset_top = -112.0
	combo_label.offset_right = 150.0
	combo_label.offset_bottom = -72.0
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	combo_label.add_theme_font_size_override("font_size", 23)
	combo_label.add_theme_color_override("font_color", Color(0.55, 1.0, 0.9, 1.0))
	combo_label.add_theme_color_override("font_outline_color", Color(0.04, 0.08, 0.12, 0.95))
	combo_label.add_theme_constant_override("outline_size", 5)
	combo_label.visible = false
	layer.add_child(combo_label)

func _on_quest_objective_updated(_quest_id: String, _objective_id: String, _current: int, _required: int) -> void:
	if quest_journal_panel.visible:
		_refresh_quest_journal()

func _on_quest_updated(_quest_id: String, _status: String) -> void:
	if quest_journal_panel.visible:
		_refresh_quest_journal()

func _on_quest_currency_changed(_total: int) -> void:
	if quest_journal_panel.visible:
		_refresh_quest_journal()
	if inventory_panel.visible:
		_refresh_inventory()

func _on_inventory_item_changed(_item_id: String, _amount: int, _total: int) -> void:
	if inventory_panel.visible:
		_refresh_inventory()

func _on_quest_reward_claimed(_quest_id: String, _reward: Dictionary) -> void:
	if inventory_panel.visible:
		_refresh_inventory()

func _on_inventory_ability_unlocked(_ability_id: String) -> void:
	if inventory_panel.visible:
		_refresh_inventory()

func _on_health_changed(current: int, maximum: int) -> void:
	if inventory_panel.visible:
		_refresh_inventory()

func _on_charges_changed(current: int, maximum: int) -> void:
	if inventory_panel.visible:
		_refresh_inventory()

func _toggle_quest_journal() -> void:
	if not Input.is_action_just_pressed("journal"):
		return
	quest_journal_panel.visible = not quest_journal_panel.visible
	if quest_journal_panel.visible:
		_refresh_quest_journal()

func _toggle_inventory() -> void:
	var key_down := Input.is_key_pressed(KEY_I)
	if key_down and not inventory_key_was_down:
		inventory_panel.visible = not inventory_panel.visible
		if inventory_panel.visible:
			_refresh_inventory()
	inventory_key_was_down = key_down

static func inventory_display_lines(total_currency: int, owned_items: Dictionary, unlocked_abilities: Array = [], current_health: int = -1, maximum_health: int = -1, current_charges: int = -1, maximum_charges: int = -1) -> PackedStringArray:
	var lines: PackedStringArray = ["INVENTÁRIO", "I: fechar", "Fragmentos: %d" % maxi(0, total_currency), "", "RELÍQUIAS"]
	if maximum_health > 0:
		lines.append("Vida: %d/%d" % [clampi(current_health, 0, maximum_health), maximum_health])
	if maximum_charges >= 0:
		lines.append("Essência: %d/%d" % [clampi(current_charges, 0, maximum_charges), maximum_charges])
	var item_ids: Array = owned_items.keys()
	item_ids.sort()
	if item_ids.is_empty():
		lines.append("Nenhuma relíquia encontrada.")
	else:
		for item_id in item_ids:
			var quantity := maxi(0, int(owned_items[item_id]))
			if quantity <= 0:
				continue
			var display_name := str(item_id).replace("_", " ").capitalize()
			lines.append("%s  ×%d" % [display_name, quantity])
	if lines.size() == 5:
		lines.append("Nenhuma relíquia encontrada.")
	lines.append("")
	lines.append("HABILIDADES")
	var abilities: Array = unlocked_abilities.duplicate()
	abilities.sort()
	if abilities.is_empty():
		lines.append("Nenhuma habilidade especial desbloqueada.")
	else:
		for ability_id in abilities:
			lines.append("✦ " + str(ability_id))
	return lines

func _refresh_inventory() -> void:
	inventory_label.text = "\n".join(inventory_display_lines(QuestManager.currency, QuestManager.inventory, RegionProgression.unlocked_abilities, health, max_health, heal_charges, max_heal_charges))

static func quest_reward_display_lines(reward: Dictionary) -> PackedStringArray:
	var lines := PackedStringArray()
	var currency_reward := maxi(0, int(reward.get("currency", 0)))
	if currency_reward > 0:
		lines.append("Recompensa: +%d fragmentos" % currency_reward)
	for item_id in reward.get("items", []):
		var normalized_item := str(item_id).strip_edges()
		if not normalized_item.is_empty():
			lines.append("Relíquia: " + normalized_item.replace("_", " ").capitalize())
	for ability_id in reward.get("abilities", []):
		var normalized_ability := str(ability_id).strip_edges()
		if not normalized_ability.is_empty():
			lines.append("Habilidade: " + normalized_ability)
	if lines.is_empty():
		lines.append("Recompensa: nenhuma registrada.")
	return lines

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
		var description := str(definition.get("description", ""))
		if not description.is_empty():
			lines.append(description)
		var giver_id := str(definition.get("giver", ""))
		lines.append("NPC: " + NPCDialogueCatalog.display_name(giver_id))
		var reward: Dictionary = definition.get("reward", {})
		for reward_line in quest_reward_display_lines(reward):
			lines.append(reward_line)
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
	combo_reset_timer = maxf(combo_reset_timer - delta, 0.0)
	if combo_reset_timer <= 0.0:
		combo_step = 0
	if is_instance_valid(combo_label):
		combo_label.text = combo_display_text(combo_step)
		combo_label.visible = combo_step > 0
		combo_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.38, 1.0) if combo_step == 3 else Color(0.55, 1.0, 0.9, 1.0))
	invulnerability_timer = maxf(invulnerability_timer - delta, 0.0)
	frost_slow_timer = maxf(frost_slow_timer - delta, 0.0)
	if frost_slow_timer <= 0.0:
		frost_slow_multiplier = 1.0
	body_visual.modulate.a = invulnerability_flash_alpha(invulnerability_timer) if invulnerability_timer > 0.0 else 1.0
	dash_cooldown_timer = maxf(dash_cooldown_timer - delta, 0.0)
	if dash_timer > 0.0:
		dash_timer = maxf(dash_timer - delta, 0.0)
	wall_jump_lock_timer = maxf(wall_jump_lock_timer - delta, 0.0)
	if is_on_wall() and absf(get_wall_normal().x) > 0.7:
		wall_coyote_timer = maxf(wall_coyote_time, 0.0)
		last_wall_normal = get_wall_normal()
	else:
		wall_coyote_timer = maxf(wall_coyote_timer - delta, 0.0)
	if attack_timer > 0.0:
		attack_timer = maxf(attack_timer - delta, 0.0)
		if attack_timer == 0.0:
			attack_area.set_deferred("monitoring", false)
			hit_targets.clear()
			if dash_strike_active:
				dash_strike_active = false
				slash_visual.visible = false
				attack_area.position.y = 0.0
				var ended_shape := attack_shape.shape as RectangleShape2D
				if ended_shape != null:
					ended_shape.size = Vector2(66.0, 34.0)

func _handle_movement(delta: float) -> void:
	var input_axis := Input.get_axis("move_left", "move_right")
	if wall_jump_lock_timer <= 0.0:
		if input_axis != 0.0:
			facing = 1 if input_axis > 0.0 else -1
			body_visual.scale.x = float(facing)
			velocity.x = move_toward(velocity.x, input_axis * move_speed * movement_speed_multiplier * frost_slow_multiplier, (ground_acceleration * surface_friction_multiplier if is_on_floor() else air_acceleration) * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, (ground_friction * surface_friction_multiplier if is_on_floor() else air_acceleration * 0.35) * delta)
	if is_on_floor():
		air_jumps_used = 0
	else:
		velocity.y = minf(velocity.y + gravity * gravity_multiplier * delta, max_fall_speed)
		if is_on_wall() and input_axis != 0.0 and signf(input_axis) == -signf(get_wall_normal().x):
			velocity.y = wall_slide_vertical_speed(velocity.y, wall_slide_speed)
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	if jump_buffer_timer > 0.0 and wall_jump_is_available(wall_coyote_timer, last_wall_normal, is_on_floor()):
		var launch := wall_jump_velocity(last_wall_normal, wall_jump_horizontal_speed, wall_jump_vertical_speed)
		velocity = launch
		facing = signi(launch.x)
		body_visual.scale.x = float(facing)
		wall_jump_lock_timer = wall_jump_input_lock
		wall_coyote_timer = 0.0
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		air_jumps_used = 0
		body_visual.modulate = Color(0.48, 0.88, 1.0, 1.0)
		var wall_jump_tween := create_tween()
		wall_jump_tween.tween_property(body_visual, "modulate", Color.WHITE, 0.2)
	elif jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
	elif jump_buffer_timer > 0.0 and return_wing_jump_available(air_jumps_used, _has_ability("Asa de Retorno")):
		velocity.y = jump_velocity * 0.9
		air_jumps_used = 1
		jump_buffer_timer = 0.0
		body_visual.modulate = Color(0.55, 0.88, 1.0, 1.0)
		var jump_tween := create_tween()
		jump_tween.tween_property(body_visual, "modulate", Color.WHITE, 0.22)
		_play_return_wing_burst()
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.48

static func wall_jump_is_available(grace_remaining: float, wall_normal: Vector2, is_grounded: bool = false) -> bool:
	return not is_grounded and grace_remaining > 0.0 and absf(wall_normal.x) > 0.7

static func wall_slide_vertical_speed(current_speed: float, maximum_speed: float = 185.0) -> float:
	if current_speed < 0.0:
		return current_speed
	return minf(current_speed, maxf(maximum_speed, 0.0))

static func wall_jump_velocity(wall_normal: Vector2, horizontal_speed: float = 390.0, vertical_speed: float = -560.0) -> Vector2:
	var away_direction := signf(wall_normal.x)
	if is_zero_approx(away_direction):
		away_direction = -1.0
	return Vector2(away_direction * clampf(absf(horizontal_speed), 180.0, 520.0), clampf(vertical_speed, -720.0, -360.0))


static func return_wing_jump_available(air_jumps_used_count: int, ability_unlocked: bool) -> bool:
	return ability_unlocked and air_jumps_used_count == 0

static func return_wing_burst_direction(index: int, count: int) -> Vector2:
	if count <= 0:
		return Vector2.UP
	var centered_index := float(index) - float(count - 1) * 0.5
	var spread := clampf(centered_index * 0.24, -0.58, 0.58)
	return Vector2(spread, -1.0).normalized()

func _play_return_wing_burst() -> void:
	for index in range(5):
		var direction := return_wing_burst_direction(index, 5)
		var feather := Polygon2D.new()
		feather.name = "ReturnWingFeather"
		feather.polygon = PackedVector2Array([
			Vector2(0.0, -9.0), Vector2(4.0, -2.0), Vector2(2.0, 8.0),
			Vector2(0.0, 5.0), Vector2(-2.0, 8.0), Vector2(-4.0, -2.0)
		])
		feather.color = Color(0.58, 0.9, 1.0, 0.92)
		feather.position = Vector2(-float(facing) * 5.0, 2.0)
		feather.rotation = direction.angle() + PI * 0.5
		feather.z_index = 2
		body_visual.add_child(feather)
		var tween := feather.create_tween()
		tween.set_parallel(true)
		tween.tween_property(feather, "position", direction * 38.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(feather, "modulate:a", 0.0, 0.3)
		tween.tween_property(feather, "scale", Vector2(0.45, 0.45), 0.3)
		tween.chain().tween_callback(feather.queue_free)

func _has_ability(ability_id: String) -> bool:
	return RegionProgression.unlocked_abilities.has(ability_id)

func has_ability(ability_id: String) -> bool:
	return _has_ability(ability_id)


func set_surface_friction_multiplier(multiplier: float) -> void:
	surface_friction_multiplier = clampf(multiplier, 0.05, 1.5)

func set_movement_speed_multiplier(multiplier: float) -> void:
	movement_speed_multiplier = clampf(multiplier, 0.1, 1.0)

func set_gravity_multiplier(multiplier: float) -> void:
	gravity_multiplier = clampf(multiplier, 0.15, 1.5)

func _handle_abilities() -> void:
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0.0:
		_start_dash()
	if Input.is_action_just_pressed("heal"):
		_heal()

static func dash_strike_reach_scale(base_scale: float = 1.22) -> float:
	return clampf(base_scale, 1.0, 1.4)

func _start_dash() -> void:
	dash_timer = maxf(dash_duration, 0.05)
	dash_cooldown_timer = maxf(dash_cooldown, 0.0)
	invulnerability_timer = maxf(invulnerability_timer, dash_timer)
	dash_strike_active = true
	active_attack_damage = maxi(1, dash_strike_damage)
	active_attack_airborne = false
	attack_timer = dash_timer
	hit_targets.clear()
	var reach_scale := dash_strike_reach_scale(dash_strike_reach)
	attack_area.position = Vector2(38.0 * float(facing), 0.0)
	var dash_shape := attack_shape.shape as RectangleShape2D
	if dash_shape != null:
		dash_shape.size = Vector2(66.0 * reach_scale, 38.0)
	attack_area.set_deferred("monitoring", true)
	slash_visual.visible = true
	slash_visual.modulate.a = 0.9
	slash_visual.color = Color(0.48, 0.78, 1.0, 0.95)
	slash_visual.scale = Vector2(float(facing) * reach_scale, 1.08)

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
	heal_charges = max_heal_charges
	velocity = Vector2.ZERO
	global_position = checkpoint_position
	invulnerability_timer = maxf(invulnerability_timer, 0.45)
	health_changed.emit(health, max_health)
	charges_changed.emit(heal_charges, max_heal_charges)

func _handle_combat() -> void:
	if Input.is_action_just_pressed("attack") and attack_cooldown_timer <= 0.0 and dash_timer <= 0.0:
		_start_attack()

static func aerial_finisher_rebound_velocity(current_velocity: Vector2, attack_facing: int, rebound_speed: float = -340.0, horizontal_boost: float = 55.0) -> Vector2:
	var safe_facing := 1 if attack_facing >= 0 else -1
	var upward_speed := clampf(rebound_speed, -520.0, -220.0)
	var boost := clampf(horizontal_boost, 0.0, 100.0)
	return Vector2(clampf(current_velocity.x + float(safe_facing) * boost, -520.0, 520.0), minf(current_velocity.y, upward_speed))


static func remaining_health(current_health: int, incoming_damage: int) -> int:
	return maxi(current_health - maxi(incoming_damage, 0), 0)

static func invulnerability_flash_alpha(time_remaining: float, interval: float = 0.09) -> float:
	if time_remaining <= 0.0:
		return 1.0
	var safe_interval := maxf(interval, 0.02)
	var flash_step := int(floor(maxf(time_remaining, 0.0) / safe_interval))
	return 0.42 if flash_step % 2 == 0 else 1.0

static func combo_display_text(step: int) -> String:
	if step <= 0:
		return ""
	if step >= 3:
		return "FINALIZADOR!"
	return "COMBO %d/3" % clampi(step, 1, 2)

static func next_combo_step(current_step: int) -> int:
	return posmod(current_step, 3) + 1

static func combo_damage(base_damage: int, step: int) -> int:
	return maxi(1, base_damage) + (1 if step >= 3 else 0)

static func combo_reach_scale(step: int, finisher_reach: float = 1.18) -> float:
	return clampf(finisher_reach, 1.0, 1.35) if step >= 3 else 1.0

func _start_attack() -> void:
	combo_step = next_combo_step(combo_step)
	combo_reset_timer = combo_reset_window
	var reach_scale := combo_reach_scale(combo_step, combo_finisher_reach)
	active_attack_damage = combo_damage(attack_damage, combo_step)
	active_attack_airborne = not is_on_floor()
	attack_cooldown_timer = attack_cooldown
	attack_timer = attack_duration
	hit_targets.clear()
	attack_area.position.x = 38.0 * float(facing) * reach_scale
	attack_area.position.y = -10.0 if combo_step == 3 and active_attack_airborne else 0.0
	var rectangle := attack_shape.shape as RectangleShape2D
	if rectangle != null:
		var attack_height := 42.0 if combo_step == 3 and active_attack_airborne else 34.0
		rectangle.size = Vector2(66.0 * reach_scale, attack_height)
	slash_visual.scale = Vector2(float(facing) * reach_scale, reach_scale)
	slash_visual.color = Color(1.0, 0.78, 0.38, 0.92) if combo_step == 3 else Color(0.48, 0.96, 0.88, 0.78)
	attack_area.set_deferred("monitoring", true)
	slash_visual.visible = true
	slash_visual.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_property(slash_visual, "modulate:a", 0.0, attack_duration)
	tween.finished.connect(func() -> void:
		if is_instance_valid(slash_visual):
			slash_visual.visible = false
			slash_visual.color = Color(0.48, 0.96, 0.88, 0.78)
			slash_visual.scale = Vector2(float(facing), 1.0)
		var current_shape := attack_shape.shape as RectangleShape2D
		if current_shape != null:
			current_shape.size = Vector2(66.0, 34.0)
		attack_area.position.y = 0.0
	)

func _check_attack_hits() -> void:
	if attack_timer <= 0.0:
		return
	for target in attack_area.get_overlapping_bodies():
		if target in hit_targets:
			continue
		if target.has_method("take_damage"):
			hit_targets.append(target)
			if dash_strike_active:
				var dash_strike_allowed := true
				if target.has_method("can_receive_dash_strike"):
					dash_strike_allowed = target.can_receive_dash_strike(facing)
				target.take_damage(maxi(1, dash_strike_damage), facing)
				if dash_strike_allowed and target.has_method("apply_dash_strike"):
					target.apply_dash_strike(facing)
				continue
			target.take_damage(active_attack_damage, facing)
			if combo_step == 3 and active_attack_airborne:
				if target.has_method("apply_aerial_combo_finisher"):
					target.apply_aerial_combo_finisher(facing)
				velocity = aerial_finisher_rebound_velocity(velocity, facing)
				body_visual.modulate = Color(0.52, 0.9, 1.0, 1.0)
				var rebound_tween := create_tween()
				rebound_tween.tween_property(body_visual, "modulate", Color.WHITE, 0.18)
			elif combo_step == 3 and target.has_method("apply_combo_finisher"):
				target.apply_combo_finisher(facing)
	for area in attack_area.get_overlapping_areas():
		if area.has_method("parry_from_player"):
			area.parry_from_player(global_position, facing)

func apply_frost_slow(duration: float = 1.25, speed_multiplier: float = 0.72) -> bool:
	if health <= 0 or invulnerability_timer > 0.0 or dash_timer > 0.0:
		return false
	frost_slow_timer = maxf(frost_slow_timer, maxf(0.0, duration))
	frost_slow_multiplier = minf(frost_slow_multiplier, clampf(speed_multiplier, 0.5, 1.0))
	return frost_slow_timer > 0.0

func take_damage(amount: int, source_position: Vector2) -> void:
	if invulnerability_timer > 0.0 or health <= 0:
		return
	health = remaining_health(health, amount)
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
