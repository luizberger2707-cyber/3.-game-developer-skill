extends Area2D
class_name MemoryShard

signal collected

@export var resonance_radius_multiplier: float = 1.65
@export var idle_bob_height: float = 4.0
@export var idle_pulse_speed: float = 2.4
@export var collection_animation_duration: float = 0.22

var taken: bool = false
var _idle_time: float = 0.0
var _base_y: float = 0.0
var _resonance_active: bool = false

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Polygon2D = $Visual
@onready var core: Polygon2D = $Core
@onready var resonance_halo: Polygon2D = $ResonanceHalo

func _ready() -> void:
	_base_y = position.y
	body_entered.connect(_on_body_entered)
	RegionProgression.ability_unlocked.connect(_on_ability_unlocked)
	_update_resonance_state(true)

func _process(delta: float) -> void:
	if taken:
		return
	_idle_time += delta
	position.y = _base_y + sin(_idle_time * idle_pulse_speed) * idle_bob_height
	visual.rotation = sin(_idle_time * idle_pulse_speed * 0.55) * 0.08
	core.rotation = -visual.rotation * 1.4
	if resonance_halo.visible:
		var pulse := 1.0 + (sin(_idle_time * idle_pulse_speed) + 1.0) * 0.045
		resonance_halo.scale = Vector2.ONE * pulse


func _on_ability_unlocked(ability_id: String) -> void:
	if ability_id == "Ressonância":
		_update_resonance_state(true)

func _update_resonance_state(force: bool = false) -> void:
	var unlocked := RegionProgression.unlocked_abilities.has("Ressonância")
	if not force and unlocked == _resonance_active:
		return
	_resonance_active = unlocked
	collision_shape.scale = Vector2.ONE * (resonance_radius_multiplier if unlocked else 1.0)
	resonance_halo.visible = unlocked
	if unlocked:
		resonance_halo.modulate.a = 1.0

func _on_body_entered(body: Node2D) -> void:
	if taken or not body.is_in_group("player"):
		return
	taken = true
	set_deferred("monitoring", false)
	collision_shape.set_deferred("disabled", true)
	# Memory Shards restore one healing charge; Veyr's own method clamps the
	# reward to the inventory maximum and emits the HUD update.
	if body.has_method("add_heal_charge"):
		body.add_heal_charge()
	collected.emit()
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2.ZERO, collection_animation_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(visual, "modulate:a", 0.0, collection_animation_duration)
	tween.tween_property(core, "modulate:a", 0.0, collection_animation_duration)
	if resonance_halo.visible:
		tween.tween_property(resonance_halo, "modulate:a", 0.0, collection_animation_duration)
	tween.finished.connect(queue_free)
