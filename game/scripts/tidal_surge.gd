extends Area2D
class_name TidalSurge

enum TidePhase { FLOOD, SLACK, EBB }

@export var flood_duration: float = 3.2
@export var slack_duration: float = 0.8
@export var ebb_duration: float = 3.2
@export var flow_speed: float = 210.0
@export var flow_acceleration: float = 620.0

var phase: TidePhase = TidePhase.FLOOD
var phase_timer: float = 0.0

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_set_phase(TidePhase.FLOOD)

func _physics_process(delta: float) -> void:
	phase_timer += delta
	match phase:
		TidePhase.FLOOD:
			if phase_timer >= flood_duration:
				_set_phase(TidePhase.SLACK)
		TidePhase.SLACK:
			if phase_timer >= slack_duration:
				_set_phase(TidePhase.EBB)
		TidePhase.EBB:
			if phase_timer >= ebb_duration:
				_set_phase(TidePhase.FLOOD)
	for body in get_overlapping_bodies():
		if body is CharacterBody2D and body.is_in_group("player"):
			_apply_tide(body, delta)

func _apply_tide(body: CharacterBody2D, delta: float) -> void:
	if body == null or not body.is_in_group("player"):
		return
	var direction := 1.0
	if phase == TidePhase.EBB:
		direction = -1.0
	elif phase == TidePhase.SLACK:
		direction = 0.0
	if direction != 0.0 and body.has_method("has_ability") and body.has_ability("Maré Reversa"):
		direction *= -1.0
	var resistance := 0.4 if body.has_method("has_ability") and body.has_ability("Pulso de Maré") else 1.0
	body.velocity.x = move_toward(
		body.velocity.x,
		direction * flow_speed * resistance,
		flow_acceleration * resistance * delta
	)

func set_phase_for_test(next_phase: TidePhase) -> void:
	_set_phase(next_phase)

func _set_phase(next_phase: TidePhase) -> void:
	phase = next_phase
	phase_timer = 0.0
	match phase:
		TidePhase.FLOOD:
			visual.modulate = Color(0.25, 0.82, 1.0, 0.26)
		TidePhase.SLACK:
			visual.modulate = Color(0.55, 0.86, 0.92, 0.12)
		TidePhase.EBB:
			visual.modulate = Color(0.12, 0.42, 0.78, 0.3)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		visual.modulate.a = minf(visual.modulate.a + 0.12, 0.5)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_set_phase(phase)
