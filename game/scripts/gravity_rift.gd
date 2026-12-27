extends Area2D
class_name GravityRift

@export_range(0.15, 1.0, 0.05) var gravity_scale: float = 0.32

var affected_players: Array[Node] = []

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or not body.has_method("set_gravity_multiplier"):
		return
	if body in affected_players:
		return
	affected_players.append(body)
	var effective_scale := 1.0 if body.has_method("has_ability") and body.has_ability("Âncora Gravitacional") else gravity_scale
	body.set_gravity_multiplier(effective_scale)

func _on_body_exited(body: Node2D) -> void:
	if not body in affected_players:
		return
	affected_players.erase(body)
	if is_instance_valid(body):
		body.set_gravity_multiplier(1.0)
