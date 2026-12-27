extends Area2D
class_name SecretCache

@export var secret_id: String = "forest_hidden_seed"
@export var currency_reward: int = 25
@export var item_id: String = "forest_seed"

signal opened(secret_id: String, currency_reward: int, item_id: String)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if RegionProgression.is_secret_discovered(secret_id):
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if not RegionProgression.discover_secret(secret_id, currency_reward, item_id):
		queue_free()
		return
	opened.emit(secret_id, currency_reward, item_id)
	queue_free()
