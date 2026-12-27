extends Node2D
class_name QuestObjectiveSpawner

@export var region_id: String = "ashen"
# Retained for compatibility with existing region scene overrides.
@export var spacing: float = 115.0
@export var start_position: Vector2 = Vector2(0, -90)

const OBJECTIVE_SCENE := preload("res://scenes/quest_objective.tscn")
const PICKUP_OFFSET := Vector2(48.0, -54.0)
const PICKUP_STEP := Vector2(24.0, -30.0)

func _ready() -> void:
	var npc_spawner := _find_npc_spawner()
	if npc_spawner == null:
		push_warning("Quest objectives for %s were not spawned: NPCRegionSpawner sibling is missing." % region_id)
		return

	var npcs_by_id: Dictionary = {}
	for child in npc_spawner.get_children():
		if child is StoryNPC:
			npcs_by_id[child.npc_id] = child

	for npc_id in NPCDialogueCatalog.ids_for_region(region_id):
		if npc_id == "orun" or QuestManager.has_quests_for_npc(npc_id):
			continue
		var npc: StoryNPC = npcs_by_id.get(npc_id)
		if npc == null:
			push_warning("Quest objective owner %s is missing from region %s." % [npc_id, region_id])
			continue

		var quest: Dictionary = StoryQuestRegistry.definition(npc_id)
		var target_count := int(quest.get("target", 0))
		for index in range(target_count):
			var objective: StoryQuestObjective = OBJECTIVE_SCENE.instantiate()
			objective.npc_id = npc_id
			objective.objective_index = index
			add_child(objective)
			objective.global_position = npc.global_position + PICKUP_OFFSET + PICKUP_STEP * float(index)

func _find_npc_spawner() -> NPCRegionSpawner:
	if get_parent() == null:
		return null
	for sibling in get_parent().get_children():
		if sibling is NPCRegionSpawner and sibling.region_id == region_id:
			return sibling
	return null
