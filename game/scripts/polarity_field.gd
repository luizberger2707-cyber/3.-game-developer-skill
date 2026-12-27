extends Area2D
class_name PolarityField

enum FieldPhase { ATTRACT_RIGHT, ATTRACT_LEFT, NEUTRAL }

@export var push_speed: float = 265.0
@export var acceleration: float = 720.0
@export var phase_duration: float = 1.8

var phase: FieldPhase = FieldPhase.ATTRACT_RIGHT
var phase_timer: float = 0.0

@onready var field_visual: Polygon2D = $FieldVisual

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	_set_phase(FieldPhase.ATTRACT_RIGHT)

func _physics_process(delta: float) -> void:
	phase_timer += delta
	if phase_timer >= phase_duration:
		match phase:
			FieldPhase.ATTRACT_RIGHT:
				_set_phase(FieldPhase.ATTRACT_LEFT)
			FieldPhase.ATTRACT_LEFT:
				_set_phase(FieldPhase.NEUTRAL)
			FieldPhase.NEUTRAL:
				_set_phase(FieldPhase.ATTRACT_RIGHT)
	for body in get_overlapping_bodies():
		_apply_field(body, delta)

func _set_phase(next_phase: FieldPhase) -> void:
	phase = next_phase
	phase_timer = 0.0
	match phase:
		FieldPhase.ATTRACT_RIGHT:
			field_visual.color = Color(0.2, 0.75, 0.85, 0.16)
		FieldPhase.ATTRACT_LEFT:
			field_visual.color = Color(0.85, 0.38, 0.28, 0.18)
		FieldPhase.NEUTRAL:
			field_visual.color = Color(0.7, 0.75, 0.78, 0.08)

func _apply_field(body: Node2D, delta: float) -> void:
	if not body.is_in_group("player") or not body is CharacterBody2D:
		return
	var direction := 0.0
	match phase:
		FieldPhase.ATTRACT_RIGHT:
			direction = 1.0
		FieldPhase.ATTRACT_LEFT:
			direction = -1.0
	if direction != 0.0:
		body.velocity.x = move_toward(body.velocity.x, direction * push_speed, acceleration * delta)

func set_phase_for_test(next_phase: FieldPhase) -> void:
	_set_phase(next_phase)

func _on_body_entered(body: Node2D) -> void:
	_apply_field(body, get_physics_process_delta_time())
