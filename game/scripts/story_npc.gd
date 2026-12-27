extends Area2D
class_name StoryNPC
@export var npc_id: String = "orun"
var dialogue_state: int = 0
var quest_marker: Polygon2D
const SAVE_PATH := "user://elyndra_npc_flags.cfg"
func _ready() -> void:
	add_to_group("story_npcs")
	_load_state()
	quest_marker = Polygon2D.new()
	quest_marker.name = "QuestMarker"
	quest_marker.polygon = PackedVector2Array([Vector2(0, -10), Vector2(8, 0), Vector2(0, 10), Vector2(-8, 0)])
	quest_marker.position = Vector2(0, -60)
	quest_marker.z_index = 20
	add_child(quest_marker)
	QuestManager.quest_updated.connect(_on_quest_marker_update)
	_refresh_quest_marker()
func _on_quest_marker_update(_quest_id: String, _status: String) -> void:
	_refresh_quest_marker()

func _refresh_quest_marker() -> void:
	if not is_instance_valid(quest_marker):
		return
	var ready_to_claim := QuestManager.has_ready_to_claim_for_npc(npc_id)
	var available := QuestManager.has_available_for_npc(npc_id)
	var active := QuestManager.has_active_for_npc(npc_id)
	quest_marker.visible = ready_to_claim or available or active
	if ready_to_claim:
		quest_marker.color = Color(1.0, 0.78, 0.22, 1.0)
	elif available:
		quest_marker.color = Color(0.35, 0.95, 0.68, 1.0)
	else:
		quest_marker.color = Color(0.42, 0.72, 1.0, 1.0)

func display_name() -> String:
	return NPCDialogueCatalog.display_name(npc_id)
func interact() -> String:
	if QuestManager.has_quests_for_npc(npc_id):
		return _interact_with_quest_manager()
	var line := NPCDialogueCatalog.line_for(npc_id, dialogue_state)
	QuestManager.report_npc_spoken(npc_id)
	match dialogue_state:
		0:
			dialogue_state = 1
		1, 2:
			if StoryQuestRegistry.start(npc_id):
				dialogue_state = 3
		3:
			var status := quest_status()
			if int(status.get("progress", 0)) >= int(status.get("target", 1)) and resolve_quest():
				line = NPCDialogueCatalog.line_for(npc_id, 4)
		4:
			set_epilogue()
			line = NPCDialogueCatalog.line_for(npc_id, 5)
	_save_state()
	return line

func _interact_with_quest_manager() -> String:
	QuestManager.report_npc_spoken(npc_id)
	var line := NPCDialogueCatalog.line_for(npc_id, dialogue_state)
	if dialogue_state >= 1:
		QuestManager.start_available_for_npc(npc_id)
	if QuestManager.claim_ready_for_npc(npc_id) > 0:
		dialogue_state = 4
		line = NPCDialogueCatalog.line_for(npc_id, 4) + "\n\nMissão concluída! Recompensa recebida."
	elif dialogue_state == 0:
		dialogue_state = 1
	elif QuestManager.has_active_for_npc(npc_id):
		dialogue_state = 3
		line = NPCDialogueCatalog.line_for(npc_id, 2)
	elif dialogue_state >= 4:
		dialogue_state = 5
		line = NPCDialogueCatalog.line_for(npc_id, 5)
	else:
		line = NPCDialogueCatalog.line_for(npc_id, 1)
	_save_state()
	return line
func set_quest_available() -> void:
	dialogue_state = maxi(dialogue_state, 2)
	_save_state()
func set_quest_active() -> void:
	dialogue_state = maxi(dialogue_state, 3)
	StoryQuestRegistry.start(npc_id)
	_save_state()
func advance_quest(amount: int = 1) -> int:
	return StoryQuestRegistry.add_progress(npc_id, amount)
func resolve_quest() -> bool:
	if not StoryQuestRegistry.complete(npc_id): return false
	dialogue_state = maxi(dialogue_state, 4)
	_save_state()
	return true
func set_epilogue() -> void:
	if not has_quest_flag(): return
	dialogue_state = 5
	_save_state()
func record_choice(choice_id: String, value: String) -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("choices", choice_id, value)
	var error := config.save(SAVE_PATH)
	if error != OK: push_warning("Choice save failed: %s" % error)
func has_quest_flag() -> bool:
	return StoryQuestRegistry.is_complete(npc_id)
func quest_status() -> Dictionary:
	return StoryQuestRegistry.status(npc_id)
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
