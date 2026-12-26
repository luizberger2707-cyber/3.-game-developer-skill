extends Area2D
class_name StoryNPC
@export var npc_id: String = "orun"
var dialogue_state: int = 0
const SAVE_PATH := "user://elyndra_npc_flags.cfg"
func _ready() -> void:
	add_to_group("story_npcs")
	_load_state()
func display_name() -> String:
	return npc_id.replace("_", " ").capitalize()
func interact() -> String:
	var line := NPCDialogueCatalog.line_for(npc_id, dialogue_state)
	if dialogue_state == 0: dialogue_state = 1
	_save_state()
	return line
func set_quest_available() -> void:
	dialogue_state = maxi(dialogue_state, 2)
	_save_state()
func set_quest_active() -> void:
	dialogue_state = maxi(dialogue_state, 3)
	_save_state()
func resolve_quest() -> void:
	dialogue_state = maxi(dialogue_state, 4)
	_save_state()
func set_epilogue() -> void:
	dialogue_state = 5
	_save_state()
func _save_state() -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("npcs", npc_id, dialogue_state)
	var error := config.save(SAVE_PATH)
	if error != OK: push_warning("NPC save failed: %s" % error)
func _load_state() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		dialogue_state = clampi(int(config.get_value("npcs", npc_id, 0)), 0, 5)
