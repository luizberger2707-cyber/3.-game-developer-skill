extends Node2D
class_name QuestObjectiveSpawner
@export var region_id: String = "ashen"
@export var spacing: float = 115.0
@export var start_position: Vector2 = Vector2(0, -90)
const OBJECTIVE_SCENE = preload("res://scenes/quest_objective.tscn")
func _ready() -> void:
	var npc_ids := NPCDialogueCatalog.ids_for_region(region_id)
	var slot := 0
	for npc_id in npc_ids:
		if npc_id == "orun": continue
		var quest: Dictionary = StoryQuestRegistry.definition(npc_id)
		var target_count := int(quest.get("target", 0))
		for index in range(target_count):
			var objective: StoryQuestObjective = OBJECTIVE_SCENE.instantiate()
			objective.npc_id = npc_id
			objective.objective_index = index
			objective.position = start_position + Vector2(float(slot) * spacing, 0)
			add_child(objective)
			slot += 1
