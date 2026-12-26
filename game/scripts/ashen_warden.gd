extends CharacterBody2D
class_name AshenWarden
signal health_changed(current: int, maximum: int)
signal defeated
@export var max_health: int = 14
@export var move_speed: float = 185.0
@export var gravity: float = 1500.0
@export var contact_damage: int = 1
enum State { IDLE, WINDUP, CHARGE, RECOVER }
var state: State = State.IDLE
var health: int = 14
var state_timer: float = 1.0
var direction: int = -1
var target: Node2D
var defeated_once: bool = false
var phase: int = 1
var attack_index: int = 0
var _base_modulate: Color = Color.WHITE
@onready var visual: Polygon2D = $Visual
@onready var warning: Polygon2D = $Warning
func _ready() -> void:
	health = max_health
	_base_modulate = visual.modulate
	warning.visible = false
	$ContactArea.body_entered.connect(_on_contact)
	health_changed.emit(health, max_health)
func _physics_process(delta: float) -> void:
	if defeated_once: return
	if not is_on_floor(): velocity.y = minf(velocity.y + gravity * delta, 900.0)
	else: velocity.y = 0.0
	if target == null or not is_instance_valid(target):
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty(): target = players[0]
	state_timer -= delta
	match state:
		State.IDLE:
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
			if target and global_position.distance_to(target.global_position) < 390.0 and state_timer <= 0.0: _begin_windup()
		State.WINDUP:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			if state_timer <= 0.0:
				state = State.CHARGE
				state_timer = 0.48 if phase == 1 else 0.42
				warning.visible = false
				visual.modulate = _base_modulate
		State.CHARGE:
			velocity.x = direction * move_speed * (2.35 if phase == 1 else 2.55)
			if state_timer <= 0.0:
				state = State.RECOVER
				state_timer = 0.85 if phase == 1 else 0.95
				velocity.x = 0.0
		State.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
			if state_timer <= 0.0:
				state = State.IDLE
				state_timer = 0.55 if phase == 1 else 0.35
				attack_index += 1
	move_and_slide()
func _begin_windup() -> void:
	state = State.WINDUP
	if target:
		direction = 1 if target.global_position.x > global_position.x else -1
	visual.scale.x = float(direction)
	warning.position.x = 110.0 * direction
	warning.scale = Vector2(float(direction), 1.0)
	# Phase two occasionally uses a longer, delayed tell before the same charge.
	var delayed := phase == 2 and attack_index % 3 == 2
	state_timer = 0.95 if delayed else (0.72 if phase == 1 else 0.62)
	warning.visible = true
	visual.modulate = Color(1.0, 0.45, 0.28, 1.0)
func take_damage(amount: int, attack_direction: int) -> void:
	if defeated_once or amount <= 0: return
	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health)
	if health <= 0:
		defeated_once = true
		velocity = Vector2.ZERO
		warning.visible = false
		defeated.emit()
		queue_free()
		return
	if phase == 1 and health <= int(ceil(float(max_health) * 0.5)):
		phase = 2
		state = State.RECOVER
		state_timer = 1.1
		velocity.x = 0.0
		warning.visible = false
		visual.modulate = Color(1.0, 0.68, 0.32, 1.0)
		var phase_tween := create_tween()
		phase_tween.tween_property(visual, "modulate", _base_modulate, 0.45)
	else:
		var hit_tween := create_tween()
		hit_tween.tween_property(visual, "modulate", Color(1.0, 0.8, 0.45, 1.0), 0.05)
		hit_tween.tween_property(visual, "modulate", _base_modulate, 0.18)
func _on_contact(body: Node2D) -> void:
	if body.has_method("take_damage"): body.take_damage(contact_damage, global_position)
