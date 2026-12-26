extends Node2D

@onready var player: VeyrController = $Player
@onready var health_label: Label = $HUD/Health

func _ready() -> void:
	player.health_changed.connect(_on_player_health_changed)
	_on_player_health_changed(player.health, player.max_health)

func _on_player_health_changed(current: int, maximum: int) -> void:
	health_label.text = "VIDA  " + "◆ ".repeat(current) + "◇ ".repeat(maximum - current)
