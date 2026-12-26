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
	if not body.is_in_group("player"):
		return
	# Persist collection first so a reload cannot award the same pickup twice.
	var config := ConfigFile.new()
	var load_error := config.load(SAVE_PATH)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		push_warning("Quest objective data could not be loaded: %s" % load_error)
		return
	config.set_value("collected", _unique_id(), true)
	var save_error := config.save(SAVE_PATH)
	if save_error != OK:
		push_warning("Quest objective save failed: %s" % save_error)
		return
	var progress := StoryQuestRegistry.add_progress(npc_id, 1)
	if progress <= 0:
		# The quest was not active (or progress could not be saved); make the
		# pickup available again rather than silently consuming it.
		config.set_value("collected", _unique_id(), false)
		var rollback_error := config.save(SAVE_PATH)
		if rollback_error != OK:
			push_warning("Quest objective rollback failed: %s" % rollback_error)
		return
	queue_free()
