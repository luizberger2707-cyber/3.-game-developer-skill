extends Area2D
class_name StoryNPC
@export var npc_id: String = "orun"
var dialogue_state: int = 0
var quest_marker: Polygon2D
var quest_marker_tween: Tween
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
static func quest_summary_lines(definition: Dictionary, state: Dictionary) -> PackedStringArray:
	var lines := PackedStringArray()
	var title := str(definition.get("name", definition.get("title", "Missão")))
	lines.append("MISSÃO: " + title)
	var description := str(definition.get("description", "")).strip_edges()
	if not description.is_empty():
		lines.append(description)
	var status := str(state.get("status", "available"))
	if status == "ready_to_claim":
		lines.append("OBJETIVOS CONCLUÍDOS — VOLTE PARA RECEBER A RECOMPENSA.")
	elif status == "active":
		lines.append("PROGRESSO:")
	var objectives: Dictionary = state.get("objectives", {})
	if not objectives.is_empty():
		for objective_id in objectives.keys():
			var objective: Dictionary = objectives[objective_id]
			var current := int(objective.get("current", 0))
			var required := maxi(1, int(objective.get("required", 1)))
			var objective_description := str(objective.get("description", objective_id))
			lines.append("• %s (%d/%d)" % [objective_description, mini(current, required), required])
	else:
		for objective_value in definition.get("objectives", []):
			if not objective_value is Dictionary:
				continue
			var objective: Dictionary = objective_value
			var available_objective_description := str(objective.get("description", objective.get("id", "Objetivo")))
			var available_required := maxi(1, int(objective.get("required", 1)))
			lines.append("• %s (0/%d)" % [available_objective_description, available_required])
	var reward: Dictionary = definition.get("reward", {})
	var currency_reward := maxi(0, int(reward.get("currency", 0)))
	if currency_reward > 0:
		lines.append("RECOMPENSA: %d fragmentos" % currency_reward)
	for item_value in reward.get("items", []):
		var item_name := str(item_value).strip_edges().replace("_", " ").capitalize()
		if not item_name.is_empty():
			lines.append("Relíquia: " + item_name)
	for ability_value in reward.get("abilities", []):
		var ability_name := str(ability_value).strip_edges()
		if not ability_name.is_empty():
			lines.append("Habilidade: " + ability_name)
	return lines

func _quest_summary_for_npc() -> String:
	var definitions: Dictionary = QuestManager.catalog.get("quests", {})
	var quest_ids: Array = definitions.keys()
	quest_ids.sort()
	var summaries := PackedStringArray()
	for quest_value in quest_ids:
		var quest_id := str(quest_value)
		var definition: Dictionary = definitions[quest_id]
		if str(definition.get("giver", "")) != npc_id:
			continue
		var state := QuestManager.get_quest_state(quest_id)
		if str(state.get("status", "")) not in ["active", "ready_to_claim"]:
			continue
		for line in quest_summary_lines(definition, state):
			summaries.append(line)
	return "\n\n".join(summaries)

static func quest_marker_profile(status: String) -> Dictionary:
	match status:
		"ready_to_claim":
			return {"rise_height": 9.0, "duration": 0.34, "scale": 1.2}
		"available":
			return {"rise_height": 6.0, "duration": 0.58, "scale": 1.1}
		"active":
			return {"rise_height": 4.0, "duration": 0.82, "scale": 1.04}
		_:
			return {"rise_height": 0.0, "duration": 1.0, "scale": 1.0}

func _animate_quest_marker(status: String) -> void:
	if quest_marker_tween != null and quest_marker_tween.is_running():
		quest_marker_tween.kill()
	quest_marker.position = Vector2(0, -60)
	quest_marker.scale = Vector2.ONE
	if status.is_empty():
		return
	var profile := quest_marker_profile(status)
	var duration := float(profile.get("duration", 0.82))
	var raised_position := Vector2(0.0, -60.0 - float(profile.get("rise_height", 4.0)))
	var raised_scale := Vector2.ONE * float(profile.get("scale", 1.04))
	quest_marker_tween = create_tween().set_loops()
	quest_marker_tween.tween_property(quest_marker, "position", raised_position, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	quest_marker_tween.parallel().tween_property(quest_marker, "scale", raised_scale, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	quest_marker_tween.tween_property(quest_marker, "position", Vector2(0, -60), duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	quest_marker_tween.parallel().tween_property(quest_marker, "scale", Vector2.ONE, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_quest_marker_update(_quest_id: String, _status: String) -> void:
	_refresh_quest_marker()

func _refresh_quest_marker() -> void:
	if not is_instance_valid(quest_marker):
		return
	var ready_to_claim := QuestManager.has_ready_to_claim_for_npc(npc_id)
	var available := QuestManager.has_available_for_npc(npc_id)
	var active := QuestManager.has_active_for_npc(npc_id)
	quest_marker.visible = ready_to_claim or available or active
	var marker_status := "ready_to_claim" if ready_to_claim else ("available" if available else ("active" if active else ""))
	_animate_quest_marker(marker_status)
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
		var summary := _quest_summary_for_npc()
		line = summary if not summary.is_empty() else NPCDialogueCatalog.line_for(npc_id, 2)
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
