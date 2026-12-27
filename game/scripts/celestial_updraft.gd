extends Area2D
class_name CelestialUpdraft

@export var lift_speed: float = 285.0
@export var lift_acceleration: float = 760.0
@export var horizontal_drift: float = 35.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true

func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		_apply_lift(body, delta)

func _apply_lift(body: Node2D, delta: float) -> void:
	if not body is CharacterBody2D or not body.is_in_group("player"):
		return
	body.velocity.y = move_toward(body.velocity.y, -lift_speed, lift_acceleration * delta)
	body.velocity.x = move_toward(body.velocity.x, horizontal_drift, lift_acceleration * 0.35 * delta)

func reset_horizontal_drift(body: CharacterBody2D) -> void:
	if body.is_in_group("player"):
		body.velocity.x = move_toward(body.velocity.x, 0.0, lift_acceleration * 0.35 * get_physics_process_delta_time())
