extends Area2D
class_name FragmentPickup

signal collected(amount: int)

@export_range(1, 999, 1) var amount: int = 1
var taken: bool = false
var pulse_tween: Tween
@onready var feedback: Label = $Feedback

static func normalized_amount(value: int) -> int:
	return clampi(value, 1, 999)

func _ready() -> void:
	amount = normalized_amount(amount)
	feedback.visible = false
	body_entered.connect(_on_body_entered)
	pulse_tween = create_tween().set_loops()
	pulse_tween.tween_property($Visual, "scale", Vector2(1.12, 1.12), 0.55)
	pulse_tween.tween_property($Visual, "scale", Vector2.ONE, 0.55)

func _on_body_entered(body: Node2D) -> void:
	if taken or not body.is_in_group("player"):
		return
	taken = true
	if is_instance_valid(pulse_tween):
		pulse_tween.kill()
	set_deferred("monitoring", false)
	QuestManager.add_currency(amount)
	collected.emit(amount)
	feedback.text = "+%d FRAGMENTOS" % amount
	feedback.visible = true
	var visual_tween := create_tween().set_parallel(true)
	visual_tween.tween_property($Visual, "modulate:a", 0.0, 0.16)
	visual_tween.tween_property($Visual, "scale", Vector2(0.35, 0.35), 0.16)
	var feedback_tween := create_tween()
	feedback_tween.tween_property(feedback, "position", feedback.position + Vector2(0.0, -34.0), 0.48)
	feedback_tween.parallel().tween_property(feedback, "modulate:a", 0.0, 0.48)
	feedback_tween.tween_callback(queue_free)
