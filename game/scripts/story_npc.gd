extends Area2D
class_name StoryNPC
@export var npc_id: String = "orun"
var dialogue_state: int = 0
const SAVE_PATH := "user://elyndra_npc_flags.cfg"
func _ready() -> void:
	add_to_group("story_npcs")
	_load_state()
func display_name() -> String:
	return NPCDialogueCatalog.display_name(npc_id)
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
	var flag := NPCDialogueCatalog.quest_flag(npc_id)
	if not flag.is_empty():
		var config := ConfigFile.new()
		config.load(SAVE_PATH)
		config.set_value("flags", flag, true)
		var error := config.save(SAVE_PATH)
		if error != OK: push_warning("Quest flag save failed: %s" % error)
	_save_state()
func set_epilogue() -> void:
	dialogue_state = 5
	_save_state()
func record_choice(choice_id: String, value: String) -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("choices", choice_id, value)
	var error := config.save(SAVE_PATH)
	if error != OK: push_warning("Choice save failed: %s" % error)
func has_quest_flag() -> bool:
	var flag := NPCDialogueCatalog.quest_flag(npc_id)
	if flag.is_empty(): return false
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK: return false
	return bool(config.get_value("flags", flag, false))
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
