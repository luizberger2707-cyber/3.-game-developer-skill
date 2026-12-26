extends CharacterBody2D
class_name AshenCrawler

signal defeated

@export var max_health: int = 3
@export var move_speed: float = 48.0
@export var patrol_range: float = 105.0
@export var gravity: float = 1500.0
@export var contact_damage: int = 1
@export var knockback_recovery: float = 0.16

var health: int = 3
var direction: int = -1
var start_x: float = 0.0
var hurt_flash_timer: float = 0.0
var knockback_timer: float = 0.0

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	health = max_health
	start_x = global_position.x
	$ContactArea.body_entered.connect(_on_contact_body_entered)

func _physics_process(delta: float) -> void:
	if knockback_timer > 0.0 or not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 900.0)
	else:
		velocity.y = 0.0

	if knockback_timer > 0.0:
		knockback_timer = maxf(knockback_timer - delta, 0.0)
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	else:
		if global_position.x < start_x - patrol_range:
			direction = 1
		elif global_position.x > start_x + patrol_range:
			direction = -1
		velocity.x = direction * move_speed

	move_and_slide()
	hurt_flash_timer = maxf(hurt_flash_timer - delta, 0.0)
	if hurt_flash_timer <= 0.0:
		visual.modulate = Color.WHITE

func take_damage(amount: int, attack_direction: int) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	knockback_timer = knockback_recovery
	velocity.x = attack_direction * 190.0
	velocity.y = -110.0
	hurt_flash_timer = 0.12
	visual.modulate = Color(1.0, 0.55, 0.35, 1.0)
	if health <= 0:
		defeated.emit()
		queue_free()

func _on_contact_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(contact_damage, global_position)
