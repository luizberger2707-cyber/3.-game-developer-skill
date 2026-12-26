extends Area2D
class_name ElderNPC
var met: bool = false
var quest_resolved: bool = false
var epilogue: bool = false
func _ready() -> void:
	add_to_group("interactable")
	var status := StoryQuestRegistry.status("orun")
	met = str(status.get("state", "available")) != "available"
	quest_resolved = StoryQuestRegistry.is_complete("orun")
func interact() -> String:
	if StoryQuestRegistry.is_complete("orun"): quest_resolved = true
	var state_index := 0
	if epilogue: state_index = 5
	elif quest_resolved: state_index = 4
	elif met: state_index = 1
	met = true
	if state_index == 1: StoryQuestRegistry.start("orun")
	return NPCDialogueCatalog.line_for("orun", state_index)
