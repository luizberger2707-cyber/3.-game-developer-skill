extends Node2D
class_name NPCRegionSpawner
@export var region_id: String = "ashen"
@export var spacing: float = 150.0
const NPC_SCENE = preload("res://scenes/story_npc.tscn")
func _ready() -> void:
	var ids := NPCDialogueCatalog.ids_for_region(region_id)
	for index in range(ids.size()):
		if ids[index] == "orun": continue
		var npc: StoryNPC = NPC_SCENE.instantiate()
		npc.npc_id = ids[index]
		npc.position = Vector2(index * spacing, 0)
		add_child(npc)
