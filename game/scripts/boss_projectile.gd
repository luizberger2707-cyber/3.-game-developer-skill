extends Area2D
class_name BossProjectile

@export var speed: float = 310.0
@export var damage: int = 1
@export var lifetime: float = 4.0

var direction: Vector2 = Vector2.LEFT
var remaining_lifetime: float
var impacted: bool = false
var return_target: Node2D
var return_delay: float = -1.0
var returning: bool = false

static func return_velocity(projectile_position: Vector2, owner_position: Vector2, projectile_speed: float) -> Vector2:
	var offset := owner_position - projectile_position
	if offset.length_squared() <= 0.001:
		return Vector2.ZERO
	return offset.normalized() * maxf(0.0, projectile_speed) * 1.25

static func can_damage_player(is_returning: bool) -> bool:
	return not is_returning

func configure_return_to(owner_node: Node2D, delay: float = 1.0) -> void:
	return_target = owner_node
	return_delay = maxf(0.0, delay)

func _ready() -> void:
	remaining_lifetime = lifetime
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if return_delay >= 0.0:
		return_delay -= delta
		if return_delay <= 0.0:
			returning = true
	if returning:
		if not is_instance_valid(return_target):
			queue_free()
			return
		var to_owner := return_target.global_position - global_position
		if to_owner.length() <= 24.0:
			if return_target.has_method("on_signature_projectile_returned"):
				return_target.on_signature_projectile_returned(self)
			queue_free()
			return
		direction = to_owner.normalized()
		global_position += return_velocity(global_position, return_target.global_position, speed) * delta
	else:
		global_position += direction.normalized() * speed * delta
	remaining_lifetime -= delta
	if remaining_lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if impacted or not can_damage_player(returning) or not body.is_in_group("player"):
		return
	impacted = true
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)
	queue_free()
