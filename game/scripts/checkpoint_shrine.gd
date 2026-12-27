extends Area2D
class_name CheckpointShrine
signal activated(spawn_position: Vector2)

const SPAWN_OFFSET := Vector2(0, -42)
const ACTIVE_COLOR := Color(0.35, 0.9, 0.78, 1)
const INACTIVE_COLOR := Color(0.25, 0.55, 0.6, 1)

var active: bool = false

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	active = matches_saved_checkpoint(global_position, RegionProgression.has_checkpoint, RegionProgression.checkpoint_position)
	_update_visual()

static func matches_saved_checkpoint(shrine_position: Vector2, has_checkpoint: bool, saved_position: Vector2) -> bool:
	return has_checkpoint and saved_position.distance_squared_to(shrine_position + SPAWN_OFFSET) <= 1.0

func _update_visual() -> void:
	visual.color = ACTIVE_COLOR if active else INACTIVE_COLOR

func _on_body_entered(body: Node2D) -> void:
	if active or not body.is_in_group("player"):
		return
	active = true
	activated.emit(global_position + SPAWN_OFFSET)
	_update_visual()
