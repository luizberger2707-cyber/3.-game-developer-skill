extends Area2D
class_name BossHazard

@export var telegraph_duration: float = 0.68
@export var active_duration: float = 0.42
@export var damage: int = 1

var phase_number: int = 1
var elapsed: float = 0.0
var armed: bool = false
var finished: bool = false
var damaged_targets: Dictionary = {}
var move_width_scale: float = 1.0
var base_telegraph_duration: float = 0.68
var base_warning_color: Color = Color(1.0, 0.35, 0.12, 0.42)
var active_elapsed: float = 0.0
var warning_pulse_strength: float = 0.075
var configured_move_name: String = ""
var encounter_owner: Node2D

static func telegraph_duration_for_move(move_name: String) -> float:
	var move := move_name.to_lower()
	if move == "silence_pillar":
		return 0.96
	if move == "marked_stomp":
		return 1.02
	if move == "ice_sweep":
		return 0.88
	if move == "current_drift":
		return 0.84
	if move == "delayed_mirror":
		return 0.94
	if move.contains("crosswind"):
		return 0.9
	if move.contains("lane") or move.contains("column") or move.contains("bubble"):
		return 0.82
	if move.contains("ring") or move.contains("pulse") or move.contains("wave"):
		return 0.62
	if move.contains("root") or move.contains("tendril") or move.contains("eruption"):
		return 0.74
	return 0.68

static func warning_color_for_move(move_name: String) -> Color:
	var move := move_name.to_lower()
	if move == "silence_pillar":
		return Color(0.32, 0.82, 1.0, 0.58)
	if move == "marked_stomp":
		return Color(1.0, 0.82, 0.18, 0.58)
	if move == "ice_sweep":
		return Color(0.42, 0.82, 1.0, 0.58)
	if move == "current_drift":
		return Color(0.22, 0.86, 0.82, 0.56)
	if move == "delayed_mirror":
		return Color(0.72, 0.46, 1.0, 0.58)
	if move.contains("crosswind"):
		return Color(0.35, 0.82, 1.0, 0.56)
	if move.contains("column") or move.contains("bubble"):
		return Color(0.28, 0.72, 1.0, 0.48)
	if move.contains("root") or move.contains("tendril") or move.contains("spore"):
		return Color(0.35, 0.9, 0.38, 0.48)
	if move.contains("ring") or move.contains("pulse") or move.contains("wave"):
		return Color(0.9, 0.48, 1.0, 0.48)
	if move.contains("lane") or move.contains("eruption"):
		return Color(1.0, 0.35, 0.12, 0.48)
	return Color(1.0, 0.58, 0.2, 0.48)

static func width_for_move(move_name: String) -> float:
	var move := move_name.to_lower()
	if move == "marked_stomp":
		return 0.84
	if move.contains("crosswind"):
		return 1.8
	if move.contains("lane") or move.contains("tendril") or move.contains("eruption"):
		return 1.65
	if move.contains("column") or move.contains("bubble"):
		return 0.72
	if move.contains("ring") or move.contains("pulse") or move.contains("wave"):
		return 1.35
	if move.contains("root") or move.contains("spore"):
		return 1.15
	return 1.0

static func sequence_delay_for_move(move_name: String, hazard_index: int) -> float:
	var move := move_name.to_lower()
	if move == "silence_pillar":
		return 0.2 * float(maxi(0, hazard_index))
	if move == "high_pulse":
		return 0.3 * float(maxi(0, hazard_index))
	if move == "ice_sweep":
		return 0.18 * float(maxi(0, hazard_index))
	if move == "current_drift":
		return 0.28 * float(maxi(0, hazard_index))
	if move == "delayed_mirror":
		return 0.24 * float(maxi(0, hazard_index))
	if move == "shockwave":
		return 0.24 * float(maxi(0, hazard_index))
	if hazard_index <= 0:
		return 0.0
	if move.contains("paired_rings") or move.contains("delayed_repeat"):
		return minf(0.24 * float(hazard_index), 0.48)
	if move.contains("falling_debris"):
		return minf(0.28 * float(hazard_index), 0.56)
	if move.contains("lane_eruption"):
		return minf(0.16 * float(hazard_index), 0.64)
	if move.contains("rhythm") or move.contains("sequence"):
		return minf(0.18 * float(hazard_index), 0.36)
	return 0.0

static func active_duration_for_move(move_name: String) -> float:
	var move := move_name.to_lower()
	if move == "silence_pillar":
		return 0.46
	if move == "marked_stomp":
		return 0.3
	if move == "ice_sweep":
		return 0.68
	if move == "current_drift":
		return 0.56
	if move == "delayed_mirror":
		return 0.5
	if move.contains("lane") or move.contains("column") or move.contains("bubble"):
		return 0.58
	if move.contains("pulse") or move.contains("ring") or move.contains("wave"):
		return 0.34
	if move.contains("crosswind"):
		return 0.56
	if move.contains("root") or move.contains("tendril") or move.contains("eruption"):
		return 0.5
	return 0.42

static func frost_slow_duration_for_phase(phase_value: int) -> float:
	return 1.2 + 0.15 * float(clampi(phase_value - 1, 0, 3))

static func frost_slow_multiplier_for_phase(phase_value: int) -> float:
	return 0.74 - 0.03 * float(clampi(phase_value - 1, 0, 3))

static func warning_pulse_scale(time_seconds: float, strength: float = 0.075) -> float:
	return 1.0 + sin(maxf(0.0, time_seconds) * TAU * 2.2) * clampf(strength, 0.0, 0.16)

static func active_warning_alpha(active_time: float, duration: float) -> float:
	if duration <= 0.0:
		return 0.45
	var progress := clampf(active_time / duration, 0.0, 1.0)
	return lerpf(0.9, 0.48, progress)

static func active_color_for_move(move_name: String) -> Color:
	var color := warning_color_for_move(move_name)
	return Color(color.r, color.g, color.b, 0.9)

func configure_encounter_owner(owner_node: Node2D) -> void:
	encounter_owner = owner_node

func configure_for_move(move_name: String) -> void:
	configured_move_name = move_name
	move_width_scale = width_for_move(move_name)
	active_duration = active_duration_for_move(move_name)
	base_telegraph_duration = telegraph_duration_for_move(move_name)
	telegraph_duration = base_telegraph_duration
	base_warning_color = warning_color_for_move(move_name)
	if is_node_ready():
		visual.modulate = base_warning_color

@onready var visual: Polygon2D = $Visual
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

static func telegraph_for_phase(base_duration: float, phase_value: int) -> float:
	return maxf(0.38, base_duration - 0.08 * float(maxi(0, phase_value - 1)))

static func width_scale_for_phase(phase_value: int) -> float:
	return 1.0 + 0.12 * float(maxi(0, phase_value - 1))

func configure_for_phase(phase_value: int) -> void:
	phase_number = maxi(1, phase_value)
	telegraph_duration = telegraph_for_phase(base_telegraph_duration, phase_number)
	scale = Vector2(width_scale_for_phase(phase_number) * move_width_scale, 1.0)

func configure_sequence(move_name: String, index: int) -> void:
	elapsed = -sequence_delay_for_move(move_name, index)


func _ready() -> void:
	monitoring = false
	visual.modulate = base_warning_color
	add_to_group("boss_hazards")
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if finished:
		return
	elapsed += delta
	if not armed:
		var phase_scale := 1.0 + 0.08 * float(maxi(0, phase_number - 1))
		var warning_pulse := warning_pulse_scale(maxf(0.0, elapsed), warning_pulse_strength)
		visual.scale = Vector2.ONE * phase_scale * warning_pulse
		if elapsed >= telegraph_duration:
			armed = true
			active_elapsed = 0.0
			monitoring = true
			visual.modulate = active_color_for_move(configured_move_name)
	else:
		active_elapsed += delta
		var active_color := visual.modulate
		active_color.a = active_warning_alpha(active_elapsed, active_duration)
		visual.modulate = active_color
		var active_pulse := warning_pulse_scale(active_elapsed, 0.035)
		visual.scale = Vector2.ONE * (1.0 + 0.08 * float(maxi(0, phase_number - 1))) * active_pulse
	if armed and elapsed >= telegraph_duration + active_duration:
		_finish_hazard()

func _finish_hazard() -> void:
	if finished:
		return
	finished = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	collision_shape.set_deferred("disabled", true)
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if finished or not armed or not body.is_in_group("player"):
		return
	var target_id := body.get_instance_id()
	if damaged_targets.has(target_id):
		return
	damaged_targets[target_id] = true
	if configured_move_name == "ice_sweep" and body.has_method("apply_frost_slow"):
		body.apply_frost_slow(frost_slow_duration_for_phase(phase_number), frost_slow_multiplier_for_phase(phase_number))
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)
