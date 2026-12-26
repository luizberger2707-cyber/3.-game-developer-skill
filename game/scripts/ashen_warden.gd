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

@onready var visual: Polygon2D = $Visual
@onready var warning: Polygon2D = $Warning

func _ready() -> void:
	health = max_health
	warning.visible = false
	$ContactArea.body_entered.connect(_on_contact)
	health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
	if defeated_once:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 900.0)
	else:
		velocity.y = 0.0

	if target == null or not is_instance_valid(target):
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty():
			target = players[0]

	state_timer -= delta
	match state:
		State.IDLE:
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
			if target and global_position.distance_to(target.global_position) < 390.0 and state_timer <= 0.0:
				_begin_windup()
		State.WINDUP:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			if target:
				direction = 1 if target.global_position.x > global_position.x else -1
				visual.scale.x = float(direction)
				warning.position.x = 110.0 * direction
				warning.scale.x = float(direction)
			if state_timer <= 0.0:
				state = State.CHARGE
				state_timer = 0.48
				warning.visible = false
		State.CHARGE:
			velocity.x = direction * move_speed * 2.35
			if state_timer <= 0.0:
				state = State.RECOVER
				state_timer = 0.85
				velocity.x = 0.0
		State.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
			if state_timer <= 0.0:
				state = State.IDLE
				state_timer = 0.55
	move_and_slide()

func _begin_windup() -> void:
	state = State.WINDUP
	state_timer = 0.72
	warning.visible = true
	visual.modulate = Color(1.0, 0.45, 0.28, 1.0)

func take_damage(amount: int, attack_direction: int) -> void:
	if defeated_once:
		return
	health = maxi(health - amount, 0)
	visual.modulate = Color(1.0, 0.8, 0.45, 1.0)
	health_changed.emit(health, max_health)
	if health <= 0:
		defeated_once = true
		velocity = Vector2.ZERO
		defeated.emit()
		queue_free()
	else:
		var tween := create_tween()
		tween.tween_property(visual, "modulate", Color.WHITE, 0.18)

func _on_contact(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(contact_damage, global_position)
