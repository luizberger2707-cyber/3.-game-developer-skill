extends Area2D
class_name BogMire

@export_range(0.1, 1.0, 0.05) var movement_multiplier: float = 0.58

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or not body.has_method("set_movement_speed_multiplier"):
		return
	if body.has_method("has_ability") and body.has_ability("Sopro Purificador"):
		body.set_movement_speed_multiplier(1.0)
		return
	body.set_movement_speed_multiplier(movement_multiplier)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("set_movement_speed_multiplier"):
		body.set_movement_speed_multiplier(1.0)
