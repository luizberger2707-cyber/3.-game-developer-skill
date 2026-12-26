extends Node2D
var damage_received: int = 0

func _ready() -> void:
	add_to_group("player")

func take_damage(amount: int, _source_position: Vector2) -> void:
	damage_received += amount
