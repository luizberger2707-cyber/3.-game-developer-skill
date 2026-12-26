extends Area2D
class_name BossHazard

@export var telegraph_duration: float = 0.68
@export var active_duration: float = 0.42
@export var damage: int = 1

var elapsed: float = 0.0
var armed: bool = false
var damaged_targets: Dictionary = {}

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	monitoring = false
	visual.modulate = Color(1.0, 0.35, 0.12, 0.42)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	elapsed += delta
	if not armed and elapsed >= telegraph_duration:
		armed = true
		monitoring = true
		visual.modulate = Color(1.0, 0.12, 0.06, 0.9)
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
