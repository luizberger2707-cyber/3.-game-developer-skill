extends Area2D
## Marks one canonical room as discovered when Veyr enters its exploration volume.
@export var region_id: String = ""
@export var room_name: String = ""

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body is VeyrController:
		return
	if RegionProgression.discover_room(region_id, room_name):
		print("Room discovered: %s / %s" % [region_id, room_name])
