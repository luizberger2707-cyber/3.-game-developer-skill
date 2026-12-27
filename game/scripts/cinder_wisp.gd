extends CharacterBody2D
class_name CinderWisp

enum AttackState { HOVER, WINDUP, COOLDOWN }

@export var max_health: int = 2
@export var hover_height: float = 28.0
@export var drift_speed: float = 42.0
@export var contact_damage: int = 1
@export var detection_range: float = 310.0
@export var preferred_distance: float = 190.0
@export var minimum_attack_distance: float = 125.0
@export var ember_windup: float = 0.58
@export var ember_cooldown: float = 3.2
@export var ember_lead_time: float = 0.22
@export var maximum_aim_lead: float = 72.0
@export var post_shot_reposition_duration: float = 0.46
@export var post_shot_reposition_distance: float = 54.0
@export var ember_projectile_scene: PackedScene = preload("res://scenes/cinder_ember.tscn")

var health: int = 2
var origin: Vector2
var phase: float = 0.0
var hurt_timer: float = 0.0
var attack_timer: float = 0.0
var attack_cooldown_timer: float = 0.8
var reposition_timer: float = 0.0
var reposition_offset: Vector2 = Vector2.ZERO
var attack_state: AttackState = AttackState.HOVER
var target: Node2D
var facing: int = 1

@onready var visual: Polygon2D = $Visual
@onready var core: Polygon2D = $Core
@onready var charge_halo: Polygon2D = $ChargeHalo
@onready var aim_line: Line2D = $AimLine

func _ready() -> void:
	health = max_health
	origin = global_position
	phase = randf() * TAU
	charge_halo.visible = false
	$ContactArea.body_entered.connect(_on_contact)

func _physics_process(delta: float) -> void:
	phase += delta
	attack_cooldown_timer = maxf(attack_cooldown_timer - delta, 0.0)
	reposition_timer = maxf(reposition_timer - delta, 0.0)
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		target = players[0] as Node2D
	var has_target := is_instance_valid(target)
	var target_distance := global_position.distance_to(target.global_position) if has_target else INF
	if has_target:
		facing = 1 if target.global_position.x >= global_position.x else -1
		visual.scale.x = absf(visual.scale.x) * float(facing)
		if attack_state == AttackState.HOVER and should_begin_ember_burst(target_distance, attack_cooldown_timer, minimum_attack_distance, detection_range):
			attack_state = AttackState.WINDUP
			attack_timer = ember_windup
			charge_halo.visible = true
			aim_line.visible = true
			visual.modulate = Color(1.0, 0.72, 0.32, 1.0)
	var desired := origin + Vector2(sin(phase * 0.7) * 55.0, sin(phase * 1.8) * hover_height)
	if has_target and target_distance < detection_range:
		desired = target.global_position + preferred_retreat_offset(global_position, target.global_position, preferred_distance)
	if reposition_timer > 0.0:
		desired += reposition_offset * reposition_weight(reposition_timer, post_shot_reposition_duration)
	if attack_state == AttackState.WINDUP and not should_continue_ember_windup(has_target, target_distance, detection_range):
		_cancel_ember_windup()
	if attack_state == AttackState.WINDUP:
		_update_aim_telegraph()
		var charge_pulse := 1.0 + (sin(phase * 9.0) + 1.0) * 0.08
		charge_halo.scale = Vector2.ONE * charge_pulse
		attack_timer = maxf(attack_timer - delta, 0.0)
		velocity = Vector2.ZERO
		if attack_timer <= 0.0:
			_fire_ember()
			reposition_offset = post_shot_reposition_offset(facing, post_shot_reposition_distance, 18.0)
			reposition_timer = maxf(post_shot_reposition_duration, 0.0)
			charge_halo.visible = false
			aim_line.visible = false
			attack_state = AttackState.COOLDOWN
			attack_cooldown_timer = ember_cooldown
			visual.modulate = Color(1.0, 0.58, 0.25, 1.0)
	elif attack_state == AttackState.COOLDOWN:
		velocity = hover_velocity(global_position, desired, drift_speed)
		if attack_cooldown_timer <= 0.0:
			attack_state = AttackState.HOVER
			visual.modulate = Color.WHITE
	else:
		velocity = hover_velocity(global_position, desired, drift_speed)
	move_and_slide()
	hurt_timer = maxf(hurt_timer - delta, 0.0)
	if hurt_timer <= 0.0 and attack_state == AttackState.HOVER:
		visual.modulate = Color.WHITE
	core.rotation = sin(phase * 2.1) * 0.12

func _cancel_ember_windup() -> void:
	attack_state = AttackState.HOVER
	attack_timer = 0.0
	attack_cooldown_timer = maxf(attack_cooldown_timer, interrupted_attack_cooldown())
	charge_halo.visible = false
	aim_line.visible = false
	visual.modulate = Color.WHITE

func _update_aim_telegraph() -> void:
	if not is_instance_valid(target):
		aim_line.visible = false
		return
	var target_velocity := Vector2.ZERO
	if target is CharacterBody2D:
		target_velocity = (target as CharacterBody2D).velocity
	var predicted := predicted_ember_target(target.global_position, target_velocity, ember_lead_time, maximum_aim_lead)
	var local_endpoint := aim_telegraph_endpoint(to_local(global_position + Vector2(float(facing) * 18.0, 2.0)), to_local(predicted), 220.0)
	aim_line.points = PackedVector2Array([Vector2(float(facing) * 18.0, 2.0), local_endpoint])

func _fire_ember() -> void:
	if not is_instance_valid(target) or ember_projectile_scene == null:
		return
	var ember := ember_projectile_scene.instantiate() as CinderEmber
	if ember == null:
		return
	var parent := get_tree().current_scene
	if parent == null:
		parent = get_tree().root
	parent.add_child(ember)
	var target_velocity := Vector2.ZERO
	if target is CharacterBody2D:
		target_velocity = (target as CharacterBody2D).velocity
	var predicted_target := predicted_ember_target(target.global_position, target_velocity, ember_lead_time, maximum_aim_lead)
	ember.configure(global_position + Vector2(float(facing) * 18.0, 2.0), predicted_target)

func take_damage(amount: int, attack_direction: int) -> void:
	if health <= 0 or amount <= 0:
		return
	health = maxi(health - amount, 0)
	if attack_state == AttackState.WINDUP:
		attack_state = AttackState.HOVER
		attack_timer = 0.0
		attack_cooldown_timer = maxf(attack_cooldown_timer, interrupted_attack_cooldown())
		charge_halo.visible = false
		aim_line.visible = false
	hurt_timer = 0.16
	visual.modulate = Color(1.0, 0.5, 0.35, 1.0)
	velocity = Vector2(attack_direction * 210.0, -120.0)
	if health <= 0:
		QuestManager.report_enemy_defeated("cinder_wisp")
		queue_free()

func _on_contact(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(contact_damage, global_position)

static func should_continue_ember_windup(has_target: bool, distance_to_target: float, maximum_range: float, grace_multiplier: float = 1.25) -> bool:
	return has_target and distance_to_target <= maximum_range * maxf(grace_multiplier, 1.0)

static func should_begin_ember_burst(distance_to_target: float, cooldown_remaining: float, minimum_distance: float = 125.0, maximum_distance: float = 310.0) -> bool:
	return distance_to_target >= minimum_distance and distance_to_target <= maximum_distance and cooldown_remaining <= 0.0

static func aim_telegraph_endpoint(start_position: Vector2, target_position: Vector2, maximum_length: float = 220.0) -> Vector2:
	var offset := target_position - start_position
	var limit := maxf(maximum_length, 0.0)
	if offset.length() > limit and limit > 0.0:
		return start_position + offset.normalized() * limit
	return target_position if limit > 0.0 else start_position

static func predicted_ember_target(target_position: Vector2, target_velocity: Vector2, lead_time: float, maximum_lead: float = 72.0) -> Vector2:
	var lead := target_velocity * maxf(lead_time, 0.0)
	var limit := maxf(maximum_lead, 0.0)
	if lead.length() > limit and limit > 0.0:
		lead = lead.normalized() * limit
	elif limit <= 0.0:
		lead = Vector2.ZERO
	return target_position + lead

static func post_shot_reposition_offset(enemy_facing: int, distance: float = 54.0, vertical_offset: float = 18.0) -> Vector2:
	var away_direction := -signi(enemy_facing)
	if away_direction == 0:
		away_direction = -1
	return Vector2(float(away_direction) * absf(distance), -absf(vertical_offset))

static func reposition_weight(time_remaining: float, total_duration: float) -> float:
	if total_duration <= 0.0:
		return 0.0
	return clampf(time_remaining / total_duration, 0.0, 1.0)

static func interrupted_attack_cooldown() -> float:
	return 1.1

static func hover_velocity(current_position: Vector2, desired_position: Vector2, maximum_speed: float) -> Vector2:
	var offset := desired_position - current_position
	return offset.normalized() * minf(offset.length(), maxf(maximum_speed, 0.0)) if offset.length_squared() > 0.0001 else Vector2.ZERO

static func preferred_retreat_offset(wisp_position: Vector2, target_position: Vector2, distance: float = 190.0) -> Vector2:
	var side := signf(wisp_position.x - target_position.x)
	if is_zero_approx(side):
		side = -1.0
	return Vector2(side * absf(distance), -58.0)
