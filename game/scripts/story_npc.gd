extends Area2D
class_name StoryNPC
@export var npc_id: String = "orun"
@export_range(0, 3) var dialogue_state: int = 0
func _ready() -> void:
	add_to_group("interactable")
func interact() -> String:
	return NPCDialogueCatalog.line_for(npc_id, dialogue_state)
func set_dialogue_state(state_index: int) -> void:
	dialogue_state = clampi(state_index, 0, 3)
