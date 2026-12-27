extends Area2D
class_name EnvironmentalCurrent

@export var current_direction: Vector2 = Vector2.RIGHT
@export_range(0.0, 500.0, 1.0) var current_speed: float = 185.0
@export_range(0.0, 2000.0, 10.0) var current_acceleration: float = 520.0

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is CharacterBody2D and body.is_in_group("player"):
			apply_current(body, delta)

func apply_current(body: CharacterBody2D, delta: float) -> void:
	if body == null or not body.is_in_group("player"):
		return
	var direction := current_direction.normalized()
	if direction == Vector2.ZERO:
		return
	body.velocity.x = move_toward(
		body.velocity.x,
		direction.x * current_speed,
		current_acceleration * delta
	)
	# A gentle vertical flow adds a readable underwater drift without taking
	# control away from the player's jump input.
	body.velocity.y = move_toward(
		body.velocity.y,
		direction.y * current_speed,
		current_acceleration * delta
	)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		visual.modulate = Color(0.55, 0.94, 1.0, 0.42)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		visual.modulate = Color(0.35, 0.78, 0.94, 0.22)
