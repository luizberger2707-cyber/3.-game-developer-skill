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
			queue_free()
			return
		direction = to_owner.normalized()
		global_position += direction * speed * 1.25 * delta
	else:
		global_position += direction.normalized() * speed * delta
	remaining_lifetime -= delta
	if remaining_lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if impacted or not body.is_in_group("player"):
		return
	impacted = true
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)
	queue_free()
