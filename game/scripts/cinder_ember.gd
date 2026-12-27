extends Area2D
class_name CinderEmber

@export var speed: float = 270.0
@export var damage: int = 1
@export var lifetime: float = 3.0

var direction: Vector2 = Vector2.RIGHT
var remaining_lifetime: float = 3.0
var spent: bool = false
var flight_time: float = 0.0

@onready var visual: Polygon2D = $Visual
@onready var core: Polygon2D = $Core
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	remaining_lifetime = lifetime
	body_entered.connect(_on_body_entered)

func configure(origin: Vector2, target_position: Vector2) -> void:
	global_position = origin
	direction = aim_direction(origin, target_position)
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	if spent:
		return
	global_position += direction * speed * delta
	flight_time += delta
	visual.scale = Vector2.ONE * (1.0 + sin(flight_time * 18.0) * 0.07)
	core.rotation += delta * 5.0
	remaining_lifetime -= delta
	if remaining_lifetime <= 0.0:
		_consume()

func _on_body_entered(body: Node2D) -> void:
	if not should_consume_on_collision(spent):
		return
	if should_damage_body(body.is_in_group("player"), body.has_method("take_damage")):
		body.take_damage(damage, global_position)
	_consume()

func _consume() -> void:
	if spent:
		return
	spent = true
	set_deferred("monitoring", false)
	collision_shape.set_deferred("disabled", true)
	var fade := create_tween().set_parallel(true)
	fade.tween_property(visual, "scale", Vector2.ZERO, impact_fade_duration())
	fade.tween_property(visual, "modulate:a", 0.0, impact_fade_duration())
	fade.tween_property(core, "scale", Vector2.ZERO, impact_fade_duration())
	fade.tween_property(core, "modulate:a", 0.0, impact_fade_duration())
	fade.chain().tween_callback(queue_free)

static func should_damage_body(is_player: bool, can_take_damage: bool) -> bool:
	return is_player and can_take_damage

static func should_consume_on_collision(already_spent: bool) -> bool:
	return not already_spent

static func impact_fade_duration() -> float:
	return 0.14

static func aim_direction(origin: Vector2, target_position: Vector2) -> Vector2:
	var offset := target_position - origin
	return offset.normalized() if offset.length_squared() > 0.0001 else Vector2.RIGHT

static func travel_offset(shot_direction: Vector2, projectile_speed: float, delta: float) -> Vector2:
	return shot_direction.normalized() * maxf(projectile_speed, 0.0) * maxf(delta, 0.0)
