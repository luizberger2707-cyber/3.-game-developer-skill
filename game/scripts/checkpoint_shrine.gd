extends Area2D
class_name CheckpointShrine
signal activated(spawn_position: Vector2)

var active: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if active or not body.is_in_group("player"):
		return
	active = true
	activated.emit(global_position + Vector2(0, -42))
	$Visual.color = Color(0.35, 0.9, 0.78, 1)
