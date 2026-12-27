extends Area2D
class_name FragmentPickup

signal collected(amount: int)

@export_range(1, 999, 1) var amount: int = 1
var taken: bool = false

static func normalized_amount(value: int) -> int:
	return clampi(value, 1, 999)

func _ready() -> void:
	amount = normalized_amount(amount)
	body_entered.connect(_on_body_entered)
	var pulse := create_tween().set_loops()
	pulse.tween_property($Visual, "scale", Vector2(1.12, 1.12), 0.55)
	pulse.tween_property($Visual, "scale", Vector2.ONE, 0.55)

func _on_body_entered(body: Node2D) -> void:
	if taken or not body.is_in_group("player"):
		return
	taken = true
	set_deferred("monitoring", false)
	QuestManager.add_currency(amount)
	collected.emit(amount)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property($Visual, "modulate:a", 0.0, 0.16)
	tween.tween_property($Visual, "scale", Vector2(0.35, 0.35), 0.16)
	tween.chain().tween_callback(queue_free)
