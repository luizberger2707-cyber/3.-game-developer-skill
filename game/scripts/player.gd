extends CharacterBody2D
class_name VeyrController

signal health_changed(current: int, maximum: int)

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

@export_category("Combat")
@export var max_health: int = 5
@export var attack_cooldown: float = 0.34
@export var attack_duration: float = 0.16
@export var attack_damage: int = 1
@export var damage_invulnerability: float = 0.8
@export var knockback_force: float = 260.0

var health: int = 5
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var facing: int = 1
var attack_timer: float = 0.0
var attack_cooldown_timer: float = 0.0
var invulnerability_timer: float = 0.0
var hit_targets: Array[Node] = []

@onready var attack_area: Area2D = $AttackArea
@onready var body_visual: Polygon2D = $Body
@onready var slash_visual: Polygon2D = $AttackArea/SlashVisual

func _ready() -> void:
	health = max_health
	attack_area.monitoring = false
	slash_visual.visible = false
	health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
	_update_timers(delta)
	_handle_movement(delta)
	_handle_combat()
	move_and_slide()
	_check_attack_hits()

func _update_timers(delta: float) -> void:
	coyote_timer = coyote_time if is_on_floor() else maxf(coyote_timer - delta, 0.0)
	jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)
	attack_cooldown_timer = maxf(attack_cooldown_timer - delta, 0.0)
	invulnerability_timer = maxf(invulnerability_timer - delta, 0.0)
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
		velocity.x = move_toward(velocity.x, input_axis * move_speed, (ground_acceleration if is_on_floor() else air_acceleration) * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, (ground_friction if is_on_floor() else air_acceleration * 0.35) * delta)

	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.48

func _handle_combat() -> void:
	if Input.is_action_just_pressed("attack") and attack_cooldown_timer <= 0.0:
		_start_attack()

func _start_attack() -> void:
	attack_cooldown_timer = attack_cooldown
	attack_timer = attack_duration
	hit_targets.clear()
	attack_area.position.x = 38.0 * facing
	attack_area.set_deferred("monitoring", true)
	slash_visual.visible = true
	slash_visual.modulate.a = 1.0
	_fade_slash()

func _fade_slash() -> void:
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
	velocity = Vector2(direction * knockback_force, -150.0)
	health_changed.emit(health, max_health)
	body_visual.modulate = Color(1.0, 0.45, 0.45, 1.0)
	_restore_visual_after_hit()
	if health <= 0:
		health = max_health
		global_position = Vector2(-420, 250)
		velocity = Vector2.ZERO
		health_changed.emit(health, max_health)

func _restore_visual_after_hit() -> void:
	await get_tree().create_timer(0.12).timeout
	if is_instance_valid(body_visual):
		body_visual.modulate = Color.WHITE
