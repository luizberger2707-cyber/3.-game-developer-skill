extends Area2D
class_name IceSurface

@export_range(0.05, 1.0, 0.05) var friction_multiplier: float = 0.22

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("set_surface_friction_multiplier"):
		body.set_surface_friction_multiplier(friction_multiplier)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("set_surface_friction_multiplier"):
		body.set_surface_friction_multiplier(1.0)
