extends StaticBody2D
class_name SoulPhasePlatform

enum Phase { PRESENT, FADING, ABSENT, RETURNING }

@export var present_duration: float = 2.4
@export var fading_duration: float = 0.45
@export var absent_duration: float = 1.1
@export var returning_duration: float = 0.45

var phase: Phase = Phase.PRESENT
var phase_timer: float = 0.0

@onready var visual: Polygon2D = $Visual
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	absent_duration = adjusted_absent_duration(absent_duration, RegionProgression.unlocked_abilities.has("Chave de Fase"))
	_set_phase(Phase.PRESENT)

static func adjusted_absent_duration(base_duration: float, has_phase_key: bool) -> float:
	if not has_phase_key:
		return base_duration
	return maxf(base_duration * 0.4, 0.3)

func _physics_process(delta: float) -> void:
	phase_timer += delta
	match phase:
		Phase.PRESENT:
			if phase_timer >= present_duration:
				_set_phase(Phase.FADING)
		Phase.FADING:
			if phase_timer >= fading_duration:
				_set_phase(Phase.ABSENT)
		Phase.ABSENT:
			if phase_timer >= absent_duration:
				_set_phase(Phase.RETURNING)
		Phase.RETURNING:
			if phase_timer >= returning_duration:
				_set_phase(Phase.PRESENT)

func _set_phase(next_phase: Phase) -> void:
	phase = next_phase
	phase_timer = 0.0
	var solid := phase == Phase.PRESENT or phase == Phase.FADING
	collision.set_deferred("disabled", not solid)
	collision_layer = 1 if solid else 0
	match phase:
		Phase.PRESENT:
			visual.modulate = Color(1.0, 0.72, 0.9, 0.88)
		Phase.FADING:
			visual.modulate = Color(1.0, 0.72, 0.9, 0.32)
		Phase.ABSENT:
			visual.modulate = Color(0.55, 0.35, 0.7, 0.08)
		Phase.RETURNING:
			visual.modulate = Color(1.0, 0.82, 0.95, 0.58)

func set_phase_for_test(next_phase: Phase) -> void:
	_set_phase(next_phase)
