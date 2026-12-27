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
	if QuestManager.has_quests_for_npc("orun"):
		met = met or QuestManager.get_quest_status("embers_on_the_road") != "available"
		quest_resolved = QuestManager.get_quest_status("embers_on_the_road") == "completed"

func interact() -> String:
	if QuestManager.has_quests_for_npc("orun"):
		return _interact_with_quest_manager()
	if StoryQuestRegistry.is_complete("orun"):
		quest_resolved = true
	var state_index := 0
	if epilogue:
		state_index = 5
	elif quest_resolved:
		state_index = 4
	elif met:
		state_index = 1
	met = true
	if state_index == 1:
		StoryQuestRegistry.start("orun")
	return NPCDialogueCatalog.line_for("orun", state_index)

func _interact_with_quest_manager() -> String:
	QuestManager.report_npc_spoken("orun")
	var started: Array[String] = []
	if met:
		started = QuestManager.start_available_for_npc("orun")
	var claimed := QuestManager.claim_ready_for_npc("orun")
	if claimed > 0:
		met = true
		quest_resolved = true
		return NPCDialogueCatalog.line_for("orun", 4) + "\n\nMissão concluída! Recompensa recebida."
	if not met:
		met = true
		return NPCDialogueCatalog.line_for("orun", 0)
	if not started.is_empty():
		return NPCDialogueCatalog.line_for("orun", 3)
	if QuestManager.has_active_for_npc("orun"):
		return NPCDialogueCatalog.line_for("orun", 2)
	if quest_resolved:
		epilogue = true
		return NPCDialogueCatalog.line_for("orun", 5)
	return NPCDialogueCatalog.line_for("orun", 1)
