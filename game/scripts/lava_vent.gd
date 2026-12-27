extends Area2D
class_name LavaVent

enum VentPhase { DORMANT, WARNING, ERUPTING }

@export var warning_duration: float = 1.15
@export var eruption_duration: float = 0.72
@export var rest_duration: float = 2.1
@export var damage: int = 1

var phase: VentPhase = VentPhase.DORMANT
var phase_timer: float = 0.0
var armed: bool = false
var damaged_targets: Dictionary = {}

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = false
	body_entered.connect(_on_body_entered)
	_set_phase(VentPhase.DORMANT)

func _physics_process(delta: float) -> void:
	phase_timer += delta
	match phase:
		VentPhase.DORMANT:
			if phase_timer >= rest_duration:
				damaged_targets.clear()
				_set_phase(VentPhase.WARNING)
		VentPhase.WARNING:
			if phase_timer >= warning_duration:
				_set_phase(VentPhase.ERUPTING)
		VentPhase.ERUPTING:
			if phase_timer >= eruption_duration:
				_set_phase(VentPhase.DORMANT)

func _set_phase(next_phase: VentPhase) -> void:
	phase = next_phase
	phase_timer = 0.0
	armed = phase == VentPhase.ERUPTING
	set_deferred("monitoring", armed)
	match phase:
		VentPhase.DORMANT:
			visual.modulate = Color(0.65, 0.19, 0.07, 0.28)
		VentPhase.WARNING:
			visual.modulate = Color(1.0, 0.58, 0.12, 0.78)
		VentPhase.ERUPTING:
			visual.modulate = Color(1.0, 0.12, 0.025, 1.0)

func activate() -> void:
	damaged_targets.clear()
	_set_phase(VentPhase.ERUPTING)

func _on_body_entered(body: Node2D) -> void:
	if not armed or not body.is_in_group("player"):
		return
	if body.has_method("has_ability") and body.has_ability("Núcleo Térmico"):
		return
	var target_id := body.get_instance_id()
	if damaged_targets.has(target_id):
		return
	damaged_targets[target_id] = true
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)
