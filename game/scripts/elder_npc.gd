extends Area2D
class_name ElderNPC
var met: bool = false
var quest_resolved: bool = false
var epilogue: bool = false
func _ready() -> void:
	add_to_group("interactable")
func interact() -> String:
	var state_index := 0
	if epilogue: state_index = 5
	elif quest_resolved: state_index = 4
	elif met: state_index = 1
	met = true
	if state_index == 1: StoryQuestRegistry.start("orun")
	return NPCDialogueCatalog.line_for("orun", state_index)
