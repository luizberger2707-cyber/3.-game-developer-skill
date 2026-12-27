extends Area2D
class_name MemoryShard
signal collected

var taken: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if RegionProgression.unlocked_abilities.has("Ressonância"):
		$CollisionShape2D.scale = Vector2.ONE * 1.65

func _on_body_entered(body: Node2D) -> void:
	if taken or not body.is_in_group("player"):
		return
	taken = true
	collected.emit()
	queue_free()
