extends Area2D
class_name MushroomSpring

@export var bounce_velocity: float = -790.0
@export var minimum_fall_speed: float = -80.0

var launched_bodies: Dictionary = {}

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or not body is CharacterBody2D:
		return
	if body.velocity.y < minimum_fall_speed:
		return
	var body_id := body.get_instance_id()
	if launched_bodies.has(body_id):
		return
	launched_bodies[body_id] = true
	var bounce_multiplier := 1.18 if body.has_method("has_ability") and body.has_ability("Passo Micelial") else 1.0
	body.velocity.y = bounce_velocity * bounce_multiplier

func _on_body_exited(body: Node2D) -> void:
	launched_bodies.erase(body.get_instance_id())
