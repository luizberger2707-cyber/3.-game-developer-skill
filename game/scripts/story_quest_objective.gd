extends Area2D
class_name StoryQuestObjective

@export var npc_id: String = "nima"
@export var objective_index: int = 0

const SAVE_PATH := "user://elyndra_quest_objectives.cfg"
const PICKUP_FEEDBACK_DURATION := 0.48
const EVIDENCE_COLORS := [
	Color(0.52, 0.88, 0.84, 1.0),
	Color(0.72, 0.78, 1.0, 1.0),
	Color(1.0, 0.78, 0.48, 1.0),
	Color(0.82, 0.68, 1.0, 1.0),
	Color(0.72, 0.94, 0.58, 1.0)
]

var taken: bool = false
var idle_tween: Tween

@onready var visual: Polygon2D = $Visual
@onready var glow: Polygon2D = $Glow
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK and bool(config.get_value("collected", _unique_id(), false)):
		queue_free()
		return
	body_entered.connect(_on_body_entered)
	_apply_identity_color()
	_start_idle_animation()

static func evidence_color_for_npc(owner_id: String) -> Color:
	var palette_index := posmod(owner_id.hash(), EVIDENCE_COLORS.size())
	return EVIDENCE_COLORS[palette_index]

func _apply_identity_color() -> void:
	var identity_color := evidence_color_for_npc(npc_id)
	visual.color = identity_color
	var glow_color := identity_color
	glow_color.a = 0.18
	glow.color = glow_color

func _unique_id() -> String:
	return npc_id + "_" + str(objective_index)

func _start_idle_animation() -> void:
	if not is_instance_valid(visual):
		return
	idle_tween = create_tween().set_loops()
	idle_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	idle_tween.tween_property(visual, "scale", Vector2(1.12, 1.12), 0.62)
	idle_tween.parallel().tween_property(visual, "rotation", 0.16, 0.62)
	idle_tween.tween_property(visual, "scale", Vector2.ONE, 0.62)
	idle_tween.parallel().tween_property(visual, "rotation", -0.16, 0.62)

func _on_body_entered(body: Node2D) -> void:
	if taken or not body.is_in_group("player"):
		return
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

	var progressed := false
	if QuestManager.has_quests_for_npc(npc_id):
		progressed = QuestManager.report_event("npc_objective:" + npc_id) > 0
	else:
		progressed = StoryQuestRegistry.add_progress(npc_id, 1) > 0
	if not progressed:
		config.set_value("collected", _unique_id(), false)
		var rollback_error := config.save(SAVE_PATH)
		if rollback_error != OK:
			push_warning("Quest objective rollback failed: %s" % rollback_error)
		return

	taken = true
	monitoring = false
	monitorable = false
	if is_instance_valid(collision_shape):
		collision_shape.set_deferred("disabled", true)
	if idle_tween != null and idle_tween.is_running():
		idle_tween.kill()
	_play_collection_feedback()

func _play_collection_feedback() -> void:
	var feedback := Label.new()
	feedback.name = "CollectionFeedback"
	feedback.text = NPCDialogueCatalog.display_name(npc_id).to_upper() + " • EVIDÊNCIA"
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.position = Vector2(-112.0, -48.0)
	feedback.size = Vector2(224.0, 24.0)
	feedback.z_index = 30
	feedback.add_theme_font_size_override("font_size", 13)
	feedback.add_theme_color_override("font_color", Color(0.72, 1.0, 0.91, 1.0))
	feedback.add_theme_color_override("font_outline_color", Color(0.035, 0.07, 0.09, 0.95))
	feedback.add_theme_constant_override("outline_size", 4)
	add_child(feedback)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(visual, "scale", Vector2(1.65, 1.65), PICKUP_FEEDBACK_DURATION)
	tween.tween_property(visual, "modulate:a", 0.0, PICKUP_FEEDBACK_DURATION)
	tween.tween_property(feedback, "position:y", -82.0, PICKUP_FEEDBACK_DURATION)
	tween.tween_property(feedback, "modulate:a", 0.0, PICKUP_FEEDBACK_DURATION)
	tween.chain().tween_callback(queue_free)
