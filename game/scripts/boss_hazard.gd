extends Area2D
class_name BossHazard

@export var telegraph_duration: float = 0.68
@export var active_duration: float = 0.42
@export var damage: int = 1

var phase_number: int = 1
var elapsed: float = 0.0
var armed: bool = false
var damaged_targets: Dictionary = {}

@onready var visual: Polygon2D = $Visual

static func telegraph_for_phase(base_duration: float, phase_value: int) -> float:
	return maxf(0.38, base_duration - 0.08 * float(maxi(0, phase_value - 1)))

static func width_scale_for_phase(phase_value: int) -> float:
	return 1.0 + 0.12 * float(maxi(0, phase_value - 1))

func configure_for_phase(phase_value: int) -> void:
	phase_number = maxi(1, phase_value)
	telegraph_duration = telegraph_for_phase(0.68, phase_number)
	scale = Vector2(width_scale_for_phase(phase_number), 1.0)

func _ready() -> void:
	monitoring = false
	visual.modulate = Color(1.0, 0.35, 0.12, 0.42)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	elapsed += delta
	if not armed and elapsed >= telegraph_duration:
		armed = true
		monitoring = true
		visual.modulate = Color(1.0, 0.12, 0.06, 0.9)\n\t\tvisual.scale = Vector2.ONE * (1.0 + 0.08 * float(maxi(0, phase_number - 1)))
	if armed and elapsed >= telegraph_duration + active_duration:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if not armed or not body.is_in_group("player"):
		return
	var target_id := body.get_instance_id()
	if damaged_targets.has(target_id):
		return
	damaged_targets[target_id] = true
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)
