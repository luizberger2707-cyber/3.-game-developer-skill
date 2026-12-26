extends CharacterBody2D
class_name VeyrController

signal health_changed(current: int, maximum: int)

@export_category("Movement")
@export var move_speed: float = 310.0
@export var ground_acceleration: float = 2200.0
@export var air_acceleration: float = 1350.0
@export var ground_friction: float = 2600.0
@export var jump_velocity: float = -610.0
@export var gravity: float = 1650.0
@export var max_fall_speed: float = 950.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.14

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var facing: int = 1

func _physics_process(delta: float) -> void:
	var input_axis := Input.get_axis("move_left", "move_right")
	if input_axis != 0.0:
		facing = 1 if input_axis > 0.0 else -1
		velocity.x = move_toward(velocity.x, input_axis * move_speed, (ground_acceleration if is_on_floor() else air_acceleration) * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, (ground_friction if is_on_floor() else air_acceleration * 0.35) * delta)

	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer = maxf(coyote_timer - delta, 0.0)
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

	# Soltar o botão reduz a altura do salto e dá controle ao jogador.
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.48

	move_and_slide()
