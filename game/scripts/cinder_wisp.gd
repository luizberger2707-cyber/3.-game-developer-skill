extends CharacterBody2D
class_name CinderWisp

@export var max_health: int = 2
@export var hover_height: float = 28.0
@export var drift_speed: float = 42.0
@export var contact_damage: int = 1

var health: int = 2
var origin: Vector2
var phase: float = 0.0
var hurt_timer: float = 0.0
var target: Node2D

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	health = max_health
	origin = global_position
	phase = randf() * TAU
	$ContactArea.body_entered.connect(_on_contact)

func _physics_process(delta: float) -> void:
	phase += delta
	var desired := origin + Vector2(sin(phase * 0.7) * 55.0, sin(phase * 1.8) * hover_height)
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		target = players[0] as Node2D
	if is_instance_valid(target) and global_position.distance_to(target.global_position) < 220.0:
		desired = target.global_position + Vector2(-signf(target.global_position.x - global_position.x) * 90.0, -48.0)
	velocity = (desired - global_position) * drift_speed * 0.035
	move_and_slide()
	hurt_timer = maxf(hurt_timer - delta, 0.0)
	if hurt_timer <= 0.0:
		visual.modulate = Color.WHITE

func take_damage(amount: int, attack_direction: int) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	hurt_timer = 0.16
	visual.modulate = Color(1.0, 0.5, 0.35, 1.0)
	velocity = Vector2(attack_direction * 210.0, -120.0)
	if health <= 0:
		QuestManager.report_enemy_defeated("cinder_wisp")
		queue_free()

func _on_contact(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(contact_damage, global_position)
