extends Node2D
class_name QuestObjectiveSpawner

@export var region_id: String = "ashen"
# Retained for existing region scene overrides; controls the safe edge margin.
@export var spacing: float = 115.0
@export var start_position: Vector2 = Vector2(0, -90)

const OBJECTIVE_SCENE := preload("res://scenes/quest_objective.tscn")

func _ready() -> void:
	var npc_spawner := _find_npc_spawner()
	if npc_spawner == null:
		push_warning("Quest objectives for %s were not spawned: NPCRegionSpawner sibling is missing." % region_id)
		return

	var npcs_by_id: Dictionary = {}
	for child in npc_spawner.get_children():
		if child is StoryNPC:
			npcs_by_id[child.npc_id] = child

	var objective_specs: Array[Dictionary] = []
	for npc_id in NPCDialogueCatalog.ids_for_region(region_id):
		# Orun and Aru use world-event quests instead of collectible evidence.
		if npc_id == "orun" or npc_id == "aru":
			continue
		if not npcs_by_id.has(npc_id):
			push_warning("Quest objective owner %s is missing from region %s." % [npc_id, region_id])
			continue
		var quest: Dictionary = StoryQuestRegistry.definition(npc_id)
		var target_count := int(quest.get("target", 0))
		for index in range(target_count):
			objective_specs.append({"npc_id": npc_id, "objective_index": index})

	var total := objective_specs.size()
	if total == 0:
		return
	var edge_margin := clampf(spacing * 0.5, 48.0, 120.0)
	var left_bound := -900.0 + edge_margin
	var right_bound := 900.0 - edge_margin
	var base_y := global_position.y + start_position.y
	for index in range(total):
		var spec: Dictionary = objective_specs[index]
		var objective: StoryQuestObjective = OBJECTIVE_SCENE.instantiate()
		objective.npc_id = str(spec.get("npc_id", ""))
		objective.objective_index = int(spec.get("objective_index", 0))
		add_child(objective)
		var progress := float(index + 1) / float(total + 1)
		var lane := index % 3
		var x_position := lerpf(left_bound, right_bound, progress)
		var y_position := base_y - float(lane) * 46.0
		objective.global_position = Vector2(x_position, y_position)

func _find_npc_spawner() -> NPCRegionSpawner:
	if get_parent() == null:
		return null
	for sibling in get_parent().get_children():
		if sibling is NPCRegionSpawner and sibling.region_id == region_id:
			return sibling
	return null
