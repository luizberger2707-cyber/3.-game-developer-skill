extends Area2D
class_name BossProjectile

@export var speed: float = 310.0
@export var damage: int = 1
@export var lifetime: float = 4.0
@export var parry_return_multiplier: float = 1.45
@export var return_spin_speed: float = 7.5

var direction: Vector2 = Vector2.LEFT
var remaining_lifetime: float
var impacted: bool = false
var return_target: Node2D
var source_boss: Node2D
var was_parried: bool = false
var return_delay: float = -1.0
var returning: bool = false
var return_visual_active: bool = false
var consumed: bool = false

@onready var visual: Polygon2D = $Visual
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

static func return_speed_multiplier(base_multiplier: float = 1.45) -> float:
	return clampf(base_multiplier, 1.0, 1.8)

static func return_velocity(projectile_position: Vector2, owner_position: Vector2, projectile_speed: float, speed_multiplier: float = 1.25) -> Vector2:
	var offset := owner_position - projectile_position
	if offset.length_squared() <= 0.001:
		return Vector2.ZERO
	return offset.normalized() * maxf(0.0, projectile_speed) * return_speed_multiplier(speed_multiplier)

static func can_damage_player(is_returning: bool) -> bool:
	return not is_returning

static func should_consume_on_body(is_player: bool, is_returning: bool, is_source: bool = false) -> bool:
	if is_source:
		return false
	if is_player and is_returning:
		return false
	return true

static func impact_fade_duration() -> float:
	return 0.16

static func orientation_for_direction(aim_direction: Vector2, fallback_direction: Vector2 = Vector2.RIGHT) -> float:
	var safe_direction := aim_direction.normalized()
	if safe_direction.length_squared() <= 0.001:
		safe_direction = fallback_direction.normalized()
	if safe_direction.length_squared() <= 0.001:
		safe_direction = Vector2.RIGHT
	return safe_direction.angle()

static func can_be_parried(is_returning: bool, has_impacted: bool, has_owner: bool) -> bool:
	return not is_returning and not has_impacted and has_owner

func configure_source(owner_node: Node2D) -> void:
	source_boss = owner_node

func configure_return_to(owner_node: Node2D, delay: float = 1.0) -> void:
	return_target = owner_node
	return_delay = maxf(0.0, delay)

func parry_from_player(_player_position: Vector2, _player_facing: int) -> bool:
	if not can_be_parried(returning, impacted, is_instance_valid(source_boss)):
		return false
	return_target = source_boss
	return_delay = -1.0
	returning = true
	was_parried = true
	_set_return_visual(true)
	return true

func _ready() -> void:
	remaining_lifetime = lifetime
	add_to_group("boss_projectiles")
	visual.rotation = orientation_for_direction(direction)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if consumed:
		return
	if return_delay >= 0.0:
		return_delay -= delta
		if return_delay <= 0.0:
			returning = true
			_set_return_visual(false)
	if returning:
		if not is_instance_valid(return_target):
			queue_free()
			return
		var to_owner := return_target.global_position - global_position
		if to_owner.length() <= 24.0:
			if was_parried and return_target.has_method("on_parried_projectile_returned"):
				return_target.on_parried_projectile_returned(self)
			elif return_target.has_method("on_signature_projectile_returned"):
				return_target.on_signature_projectile_returned(self)
			queue_free()
			return
		direction = to_owner.normalized()
		global_position += return_velocity(global_position, return_target.global_position, speed, parry_return_multiplier if was_parried else 1.25) * delta
		if return_visual_active:
			visual.rotation += return_spin_speed * delta
		else:
			visual.rotation = orientation_for_direction(direction)
	else:
		global_position += direction.normalized() * speed * delta
		if not return_visual_active:
			visual.rotation = orientation_for_direction(direction)
	remaining_lifetime -= delta
	if remaining_lifetime <= 0.0:
		_consume()

func _consume() -> void:
	if consumed:
		return
	consumed = true
	impacted = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	collision_shape.set_deferred("disabled", true)
	var fade := create_tween()
	fade.set_parallel(true)
	fade.tween_property(visual, "modulate", Color(1.0, 1.0, 1.0, 0.0), impact_fade_duration())
	fade.tween_property(visual, "scale", Vector2.ZERO, impact_fade_duration())
	fade.chain().tween_callback(queue_free)

func _set_return_visual(is_parry: bool) -> void:
	return_visual_active = true
	visual.color = Color(0.35, 0.88, 1.0, 1.0) if is_parry else Color(0.68, 0.86, 1.0, 1.0)
	visual.scale = Vector2.ONE * (1.28 if is_parry else 1.12)

func _on_body_entered(body: Node2D) -> void:
	if impacted or body == source_boss:
		return
	var is_player := body.is_in_group("player")
	if not should_consume_on_body(is_player, returning, body == source_boss):
		return
	if is_player and can_damage_player(returning) and body.has_method("take_damage"):
		body.take_damage(damage, global_position)
	# Outbound shots stop on the player or solid world geometry. Returned shots
	# ignore the player but still stop at walls, floors, and other solid bodies.
	_consume()
