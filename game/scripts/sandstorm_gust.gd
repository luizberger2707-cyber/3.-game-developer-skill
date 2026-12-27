extends Area2D
class_name SandstormGust

enum GustPhase { CALM, WARNING, GUSTING }

@export var warning_duration: float = 0.85
@export var gust_duration: float = 1.25
@export var calm_duration: float = 2.0
@export var wind_direction: Vector2 = Vector2.RIGHT
@export var wind_speed: float = 230.0
@export var wind_acceleration: float = 680.0

var phase: GustPhase = GustPhase.CALM
var phase_timer: float = 0.0
var active: bool = false

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body_entered)
	_set_phase(GustPhase.CALM)

func _physics_process(delta: float) -> void:
	phase_timer += delta
	match phase:
		GustPhase.CALM:
			if phase_timer >= calm_duration:
				_set_phase(GustPhase.WARNING)
		GustPhase.WARNING:
			if phase_timer >= warning_duration:
				_set_phase(GustPhase.GUSTING)
		GustPhase.GUSTING:
			for body in get_overlapping_bodies():
				apply_gust(body, delta)
			if phase_timer >= gust_duration:
				_set_phase(GustPhase.CALM)

func _set_phase(next_phase: GustPhase) -> void:
	phase = next_phase
	phase_timer = 0.0
	active = phase == GustPhase.GUSTING
	match phase:
		GustPhase.CALM:
			visual.modulate = Color(0.83, 0.68, 0.42, 0.12)
		GustPhase.WARNING:
			visual.modulate = Color(0.96, 0.78, 0.46, 0.42)
		GustPhase.GUSTING:
			visual.modulate = Color(1.0, 0.88, 0.63, 0.72)

func apply_gust(body: Node2D, delta: float) -> void:
	if not active or not body.is_in_group("player") or not body is CharacterBody2D:
		return
	var direction := wind_direction.normalized()
	if direction == Vector2.ZERO:
		return
	var resistance := 0.5 if body.has_method("has_ability") and body.has_ability("Véu de Areia") else 1.0
	var target := direction * wind_speed * resistance
	body.velocity.x = move_toward(body.velocity.x, target.x, wind_acceleration * resistance * delta)
	body.velocity.y = move_toward(body.velocity.y, target.y, wind_acceleration * resistance * delta)

func activate_gust() -> void:
	_set_phase(GustPhase.GUSTING)

func _on_body_entered(body: Node2D) -> void:
	if active:
		apply_gust(body, get_physics_process_delta_time())
