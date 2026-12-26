extends Area2D
class_name StoryQuestObjective
@export var npc_id: String = "nima"
@export var objective_index: int = 0
const SAVE_PATH := "user://elyndra_quest_objectives.cfg"
func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK and bool(config.get_value("collected", _unique_id(), false)):
		queue_free()
		return
	body_entered.connect(_on_body_entered)
func _unique_id() -> String:
	return npc_id + "_" + str(objective_index)
func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"): return
	var progress := StoryQuestRegistry.add_progress(npc_id, 1)
	if progress <= 0: return
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("collected", _unique_id(), true)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Quest objective save failed: %s" % error)
		return
	queue_free()
