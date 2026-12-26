extends Node2D
class_name NPCRegionSpawner
@export var region_id: String = "ashen"
@export var spacing: float = 150.0
func _ready() -> void:
	var ids := NPCDialogueCatalog.ids_for_region(region_id)
	for index in range(ids.size()):
		if ids[index] == "orun": continue
		var path := "res://scenes/npcs/%s.tscn" % ids[index]
		var packed := load(path) as PackedScene
		if packed == null:
			push_error("Missing NPC scene: " + path)
			continue
		var npc: StoryNPC = packed.instantiate()
		npc.position = Vector2(index * spacing, 0)
		add_child(npc)
