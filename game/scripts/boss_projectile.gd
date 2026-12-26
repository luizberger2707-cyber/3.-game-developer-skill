extends Area2D
class_name BossProjectile

@export var speed: float = 310.0
@export var damage: int = 1
@export var lifetime: float = 4.0

var direction: Vector2 = Vector2.LEFT
var remaining_lifetime: float
var impacted: bool = false

func _ready() -> void:
	remaining_lifetime = lifetime
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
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
