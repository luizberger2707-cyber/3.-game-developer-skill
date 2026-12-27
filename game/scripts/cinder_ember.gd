extends Area2D
class_name CinderEmber

@export var speed: float = 270.0
@export var damage: int = 1
@export var lifetime: float = 3.0

var direction: Vector2 = Vector2.RIGHT
var remaining_lifetime: float = 3.0
var spent: bool = false

func _ready() -> void:
	remaining_lifetime = lifetime
	body_entered.connect(_on_body_entered)

func configure(origin: Vector2, target_position: Vector2) -> void:
	global_position = origin
	direction = aim_direction(origin, target_position)

func _physics_process(delta: float) -> void:
	if spent:
		return
	global_position += direction * speed * delta
	remaining_lifetime -= delta
	if remaining_lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if spent or not body.is_in_group("player") or not body.has_method("take_damage"):
		return
	spent = true
	body.take_damage(damage, global_position)
	queue_free()

static func aim_direction(origin: Vector2, target_position: Vector2) -> Vector2:
	var offset := target_position - origin
	return offset.normalized() if offset.length_squared() > 0.0001 else Vector2.RIGHT

static func travel_offset(shot_direction: Vector2, projectile_speed: float, delta: float) -> Vector2:
	return shot_direction.normalized() * maxf(projectile_speed, 0.0) * maxf(delta, 0.0)
