extends Area2D
class_name EnvironmentalCurrent

@export var current_direction: Vector2 = Vector2.RIGHT
@export_range(0.0, 500.0, 1.0) var current_speed: float = 185.0
@export_range(0.0, 2000.0, 10.0) var current_acceleration: float = 520.0
@export_range(0.0, 0.6, 0.05) var exit_momentum_ratio: float = 0.35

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

static func adjusted_direction(base_direction: Vector2, reverse_current: bool) -> Vector2:
	var direction := base_direction.normalized()
	return -direction if reverse_current else direction

static func adjusted_strength(base_strength: float, has_tide_pulse: bool) -> float:
	return maxf(0.0, base_strength) * (0.4 if has_tide_pulse else 1.0)

static func exit_momentum(base_direction: Vector2, base_speed: float, reverse_current: bool, has_tide_pulse: bool, ratio: float = 0.35) -> Vector2:
	var direction := adjusted_direction(base_direction, reverse_current)
	var strength := adjusted_strength(base_speed, has_tide_pulse)
	return direction * strength * clampf(ratio, 0.0, 0.6)

func apply_exit_momentum(body: CharacterBody2D) -> void:
	if body == null or not body.is_in_group("player"):
		return
	var reverse_current := body.has_method("has_ability") and body.has_ability("Maré Reversa")
	var has_tide_pulse := body.has_method("has_ability") and body.has_ability("Pulso de Maré")
	body.velocity += exit_momentum(current_direction, current_speed, reverse_current, has_tide_pulse, exit_momentum_ratio)

func apply_current(body: CharacterBody2D, delta: float) -> void:
	if body == null or not body.is_in_group("player"):
		return
	var reverse_current := body.has_method("has_ability") and body.has_ability("Maré Reversa")
	var has_tide_pulse := body.has_method("has_ability") and body.has_ability("Pulso de Maré")
	var direction := adjusted_direction(current_direction, reverse_current)
	if direction == Vector2.ZERO:
		return
	var strength := adjusted_strength(current_speed, has_tide_pulse)
	var acceleration := adjusted_strength(current_acceleration, has_tide_pulse)
	body.velocity.x = move_toward(
		body.velocity.x,
		direction.x * strength,
		acceleration * delta
	)
	# A gentle vertical flow adds a readable underwater drift without taking
	# control away from the player's jump input.
	body.velocity.y = move_toward(
		body.velocity.y,
		direction.y * strength,
		acceleration * delta
	)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		visual.modulate = Color(0.55, 0.94, 1.0, 0.42)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		apply_exit_momentum(body as CharacterBody2D)
		visual.modulate = Color(0.35, 0.78, 0.94, 0.22)
