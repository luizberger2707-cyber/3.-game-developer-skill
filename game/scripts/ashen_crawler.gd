extends CharacterBody2D
class_name AshenCrawler

signal defeated

enum AttackState { READY, WINDUP, LUNGE, RECOVERY }
enum AttackPattern { SINGLE, DOUBLE, HEAVY }

const ATTACK_PROFILES := {
	"AbyssalSkitter": {"range": 76.0, "windup": 0.24, "duration": 0.22, "recovery": 0.34, "cooldown": 0.95, "speed": 255.0, "pattern": AttackPattern.DOUBLE},
	"AnchorGuard": {"range": 62.0, "windup": 0.52, "duration": 0.28, "recovery": 0.62, "cooldown": 1.55, "speed": 210.0},
	"BogMaskling": {"range": 68.0, "windup": 0.38, "duration": 0.20, "recovery": 0.48, "cooldown": 1.25, "speed": 225.0},
	"BoneScuttler": {"range": 58.0, "windup": 0.42, "duration": 0.16, "recovery": 0.55, "cooldown": 1.35, "speed": 190.0},
	"BrineStalker": {"range": 82.0, "windup": 0.20, "duration": 0.24, "recovery": 0.38, "cooldown": 0.90, "speed": 285.0, "pattern": AttackPattern.DOUBLE},
	"Capling": {"range": 64.0, "windup": 0.16, "duration": 0.12, "recovery": 0.34, "cooldown": 1.00, "speed": 315.0},
	"FrostRam": {"range": 74.0, "windup": 0.62, "duration": 0.32, "recovery": 0.70, "cooldown": 1.70, "speed": 320.0, "pattern": AttackPattern.HEAVY},
	"PetalEcho": {"range": 60.0, "windup": 0.28, "duration": 0.14, "recovery": 0.36, "cooldown": 1.00, "speed": 265.0},
	"PhaseShade": {"range": 72.0, "windup": 0.18, "duration": 0.12, "recovery": 0.42, "cooldown": 1.10, "speed": 330.0},
	"PolarityDrone": {"range": 80.0, "windup": 0.34, "duration": 0.18, "recovery": 0.48, "cooldown": 1.20, "speed": 245.0},
	"SkySentinel": {"range": 70.0, "windup": 0.30, "duration": 0.16, "recovery": 0.46, "cooldown": 1.15, "speed": 250.0},
	"SlagWalker": {"range": 68.0, "windup": 0.58, "duration": 0.30, "recovery": 0.68, "cooldown": 1.60, "speed": 300.0, "pattern": AttackPattern.HEAVY},
	"VellumWisp": {"range": 88.0, "windup": 0.36, "duration": 0.22, "recovery": 0.52, "cooldown": 1.30, "speed": 230.0}

}

const PERCEPTION_PROFILES := {
	"AbyssalSkitter": {"detection": 205.0, "leash": 305.0},
	"AnchorGuard": {"detection": 155.0, "leash": 245.0},
	"BogMaskling": {"detection": 185.0, "leash": 285.0},
	"BoneScuttler": {"detection": 145.0, "leash": 225.0},
	"BrineStalker": {"detection": 285.0, "leash": 410.0},
	"Capling": {"detection": 215.0, "leash": 315.0},
	"FrostRam": {"detection": 195.0, "leash": 295.0},
	"PetalEcho": {"detection": 175.0, "leash": 270.0},
	"PhaseShade": {"detection": 265.0, "leash": 385.0},
	"PolarityDrone": {"detection": 250.0, "leash": 360.0},
	"SkySentinel": {"detection": 300.0, "leash": 430.0},
	"SlagWalker": {"detection": 165.0, "leash": 255.0},
	"VellumWisp": {"detection": 235.0, "leash": 345.0}
}

const COMBAT_APPROACH_PROFILES := {
	"AbyssalSkitter": {"flank": true, "distance": 58.0},
	"AnchorGuard": {"flank": false, "distance": 0.0},
	"BogMaskling": {"flank": true, "distance": 66.0},
	"BoneScuttler": {"flank": false, "distance": 0.0},
	"BrineStalker": {"flank": true, "distance": 48.0},
	"Capling": {"flank": false, "distance": 0.0},
	"FrostRam": {"flank": false, "distance": 0.0},
	"PetalEcho": {"flank": true, "distance": 72.0},
	"PhaseShade": {"flank": true, "distance": 54.0},
	"PolarityDrone": {"flank": false, "distance": 0.0},
	"SkySentinel": {"flank": false, "distance": 0.0},
	"SlagWalker": {"flank": false, "distance": 0.0},
	"VellumWisp": {"flank": true, "distance": 70.0}
}

const ALERT_PROFILES := {
	"AbyssalSkitter": {"hearing": 150.0, "broadcast": 0.0, "calls": false},
	"AnchorGuard": {"hearing": 230.0, "broadcast": 280.0, "calls": true},
	"BogMaskling": {"hearing": 180.0, "broadcast": 0.0, "calls": false},
	"BoneScuttler": {"hearing": 125.0, "broadcast": 0.0, "calls": false},
	"BrineStalker": {"hearing": 220.0, "broadcast": 0.0, "calls": false},
	"Capling": {"hearing": 145.0, "broadcast": 0.0, "calls": false},
	"FrostRam": {"hearing": 165.0, "broadcast": 0.0, "calls": false},
	"PetalEcho": {"hearing": 205.0, "broadcast": 0.0, "calls": false},
	"PhaseShade": {"hearing": 190.0, "broadcast": 0.0, "calls": false},
	"PolarityDrone": {"hearing": 260.0, "broadcast": 320.0, "calls": true},
	"SkySentinel": {"hearing": 300.0, "broadcast": 360.0, "calls": true},
	"SlagWalker": {"hearing": 140.0, "broadcast": 0.0, "calls": false},
	"VellumWisp": {"hearing": 240.0, "broadcast": 0.0, "calls": false}
}

@export var max_health: int = 3
@export var move_speed: float = 48.0
@export var patrol_range: float = 105.0
@export var gravity: float = 1500.0
@export var contact_damage: int = 1
@export var detection_range: float = 230.0
@export var lose_target_range: float = 340.0
@export var chase_speed: float = 96.0
@export var engage_distance: float = 44.0
@export var attack_range: float = 68.0
@export var attack_windup: float = 0.32
@export var attack_lunge_duration: float = 0.18
@export var attack_recovery: float = 0.42
@export var attack_cooldown: float = 1.15
@export var attack_lunge_speed: float = 240.0
@export var attack_pattern: AttackPattern = AttackPattern.SINGLE
@export var knockback_recovery: float = 0.16

var health: int = 3
var direction: int = -1
var start_x: float = 0.0
var target: Node2D
var flank_side: float = -1.0
var flank_target_instance_id: int = 0
var attack_warning: Polygon2D
var hurt_flash_timer: float = 0.0
var knockback_timer: float = 0.0
var attack_state: AttackState = AttackState.READY
var attack_timer: float = 0.0
var attack_cooldown_timer: float = 0.0
var attack_lunges_remaining: int = 0
var attack_committed_direction: int = 1
var attack_combo_pause: float = 0.10
var wall_recovery_timer: float = 0.0
var wall_recovery_direction: float = 0.0
var last_known_target_position: Vector2 = Vector2.ZERO
var has_last_known_target_position: bool = false
var investigate_timer: float = 0.0
var sentinel_guard_windup_timer: float = 0.0
var sentinel_guard_timer: float = 0.0
var sentinel_guard_cooldown_timer: float = 1.8
var vellum_phase_step_cooldown: float = 0.0
var anchor_guard_windup_timer: float = 0.0
var anchor_guard_timer: float = 0.0
var anchor_guard_cooldown_timer: float = 1.2
const ANCHOR_GUARD_WINDUP := 0.42
const ANCHOR_GUARD_DURATION := 0.48
const ANCHOR_GUARD_COOLDOWN := 3.2
const ANCHOR_GUARD_RANGE := 118.0
const SENTINEL_GUARD_WINDUP := 0.34
const SENTINEL_GUARD_DURATION := 0.62
const SENTINEL_GUARD_COOLDOWN := 4.4
const SENTINEL_GUARD_RANGE := 158.0
@export var investigate_duration: float = 2.2
@export var alert_hearing_range: float = 190.0
@export var alert_broadcast_range: float = 0.0
@export var can_call_reinforcements: bool = false
@export var uses_flanking_approach: bool = false
@export var preferred_flank_distance: float = 58.0

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	health = max_health
	start_x = global_position.x
	_apply_attack_profile()
	_apply_alert_profile()
	_apply_combat_approach_profile()
	add_to_group("common_enemies")
	_create_attack_warning()
	$ContactArea.body_entered.connect(_on_contact_body_entered)

static func is_target_in_attack_lane(enemy_position: Vector2, target_position: Vector2, horizontal_range: float, vertical_tolerance: float = 54.0) -> bool:
	return absf(target_position.x - enemy_position.x) <= horizontal_range and absf(target_position.y - enemy_position.y) <= vertical_tolerance

static func attack_warning_polygon(horizontal_range: float) -> PackedVector2Array:
	var length := clampf(horizontal_range - 18.0, 28.0, 110.0)
	return PackedVector2Array([
		Vector2(0.0, -4.0), Vector2(length, -4.0),
		Vector2(length, -10.0), Vector2(length + 12.0, 0.0),
		Vector2(length, 10.0), Vector2(length, 4.0), Vector2(0.0, 4.0)
	])

static func attack_warning_color(enemy_identifier: String) -> Color:
	match enemy_identifier:
		"PolarityDrone":
			return Color(0.35, 0.82, 1.0, 0.9)
		"FrostRam":
			return Color(0.62, 0.9, 1.0, 0.92)
		_:
			return Color(1.0, 0.68, 0.22, 0.88)

func _create_attack_warning() -> void:
	attack_warning = Polygon2D.new()
	attack_warning.name = "AttackDirectionWarning"
	attack_warning.z_index = 3
	attack_warning.polygon = attack_warning_polygon(attack_range)
	attack_warning.color = attack_warning_color(String(name))
	attack_warning.visible = false
	add_child(attack_warning)

func _update_attack_warning_visual() -> void:
	if not is_instance_valid(attack_warning):
		return
	var is_winding_up := attack_state == AttackState.WINDUP
	attack_warning.visible = is_winding_up
	if is_winding_up:
		attack_warning.polygon = attack_warning_polygon(attack_range)
		attack_warning.position = Vector2(float(direction) * 24.0, -8.0)
		attack_warning.scale = Vector2(float(direction), 1.0)
		attack_warning.color = attack_warning_color(String(name))

func _physics_process(delta: float) -> void:
	_update_target_state(get_tree().get_first_node_in_group("player") as Node2D)
	attack_cooldown_timer = maxf(attack_cooldown_timer - delta, 0.0)
	vellum_phase_step_cooldown = maxf(vellum_phase_step_cooldown - delta, 0.0)
	wall_recovery_timer = maxf(wall_recovery_timer - delta, 0.0)
	investigate_timer = maxf(investigate_timer - delta, 0.0)
	if sentinel_guard_windup_timer > 0.0:
		sentinel_guard_windup_timer = maxf(sentinel_guard_windup_timer - delta, 0.0)
		if sentinel_guard_windup_timer <= 0.0:
			sentinel_guard_timer = SENTINEL_GUARD_DURATION
	sentinel_guard_timer = maxf(sentinel_guard_timer - delta, 0.0)
	sentinel_guard_cooldown_timer = maxf(sentinel_guard_cooldown_timer - delta, 0.0)
	if anchor_guard_windup_timer > 0.0:
		anchor_guard_windup_timer = maxf(anchor_guard_windup_timer - delta, 0.0)
		if anchor_guard_windup_timer <= 0.0:
			anchor_guard_timer = ANCHOR_GUARD_DURATION
	anchor_guard_timer = maxf(anchor_guard_timer - delta, 0.0)
	anchor_guard_cooldown_timer = maxf(anchor_guard_cooldown_timer - delta, 0.0)
	_try_start_sentinel_guard()
	_try_start_anchor_guard()
	if is_instance_valid(target) and knockback_timer <= 0.0 and sentinel_guard_timer <= 0.0 and sentinel_guard_windup_timer <= 0.0 and anchor_guard_timer <= 0.0 and anchor_guard_windup_timer <= 0.0 and attack_state == AttackState.READY and attack_cooldown_timer <= 0.0:
		if is_target_in_attack_lane(global_position, target.global_position, attack_range) and _has_group_attack_priority():
			_start_attack()
	if knockback_timer > 0.0 or not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 900.0)
	else:
		velocity.y = 0.0

	if knockback_timer > 0.0:
		knockback_timer = maxf(knockback_timer - delta, 0.0)
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	else:
		if sentinel_guard_timer > 0.0 or sentinel_guard_windup_timer > 0.0 or anchor_guard_timer > 0.0 or anchor_guard_windup_timer > 0.0:
			velocity.x = 0.0
		elif _advance_attack_state(delta):
			pass
		elif is_instance_valid(target):
			if uses_flanking_approach:
				_select_flank_side(target)
			direction = 1 if target.global_position.x > global_position.x else -1
			if wall_recovery_timer > 0.0:
				velocity.x = wall_recovery_velocity(wall_recovery_direction, chase_speed * 0.55)
			else:
				velocity.x = _chase_velocity(target.global_position) + _group_spacing_velocity()
		elif has_last_known_target_position and investigate_timer > 0.0:
			velocity.x = investigation_velocity(global_position.x, last_known_target_position.x, chase_speed * 0.72)
			if absf(last_known_target_position.x - global_position.x) > 12.0:
				direction = 1 if last_known_target_position.x > global_position.x else -1
		else:
			if global_position.x < start_x - patrol_range:
				direction = 1
			elif global_position.x > start_x + patrol_range:
				direction = -1
			velocity.x = direction * move_speed

	var requested_horizontal_direction := signf(velocity.x)
	move_and_slide()
	var wall_collision: KinematicCollision2D = get_last_slide_collision() if is_on_wall() else null
	if wall_collision != null:
		var wall_collider := wall_collision.get_collider() as Node
		var collider_is_player := is_instance_valid(wall_collider) and wall_collider.is_in_group("player")
		if heavy_attack_wall_impact_should_stagger(String(name), attack_state, wall_collision.get_normal(), direction, collider_is_player):
			attack_state = AttackState.RECOVERY
			attack_timer = heavy_attack_wall_recovery_duration(String(name))
			attack_cooldown_timer = maxf(attack_cooldown_timer, 1.4)
			attack_lunges_remaining = 0
			velocity.x = 0.0
			hurt_flash_timer = 0.18
			visual.modulate = Color(0.55, 0.88, 1.0, 1.0) if String(name) == "FrostRam" else Color(1.0, 0.68, 0.32, 1.0)
	if is_on_wall() and is_instance_valid(target) and attack_state == AttackState.READY and requested_horizontal_direction != 0.0 and wall_recovery_timer <= 0.0:
		wall_recovery_direction = requested_horizontal_direction
		wall_recovery_timer = 0.32
	hurt_flash_timer = maxf(hurt_flash_timer - delta, 0.0)
	if sentinel_guard_timer > 0.0:
		visual.modulate = Color(0.42, 0.86, 1.0, 1.0)
	elif sentinel_guard_windup_timer > 0.0:
		visual.modulate = Color(1.0, 0.78, 0.28, 1.0)
	elif anchor_guard_timer > 0.0:
		visual.modulate = Color(0.55, 0.92, 0.72, 1.0)
	elif anchor_guard_windup_timer > 0.0:
		visual.modulate = Color(1.0, 0.68, 0.3, 1.0)
	elif hurt_flash_timer <= 0.0 and attack_state != AttackState.WINDUP:
		visual.modulate = Color.WHITE
	elif attack_state == AttackState.WINDUP and String(name) == "PolarityDrone":
		visual.modulate = Color(0.42, 0.86, 1.0, 1.0)
	elif attack_state == AttackState.WINDUP:
		visual.modulate = Color(1.0, 0.78, 0.28, 1.0)
	_update_attack_warning_visual()

func _try_start_sentinel_guard() -> void:
	if String(name) != "SkySentinel" or not is_instance_valid(target):
		return
	if sentinel_guard_cooldown_timer > 0.0 or sentinel_guard_timer > 0.0 or sentinel_guard_windup_timer > 0.0:
		return
	if attack_state != AttackState.READY or knockback_timer > 0.0:
		return
	if global_position.distance_to(target.global_position) > SENTINEL_GUARD_RANGE:
		return
	sentinel_guard_windup_timer = SENTINEL_GUARD_WINDUP
	sentinel_guard_cooldown_timer = SENTINEL_GUARD_COOLDOWN
	visual.modulate = Color(1.0, 0.78, 0.28, 1.0)

static func is_front_guard_hit(enemy_facing: int, incoming_attack_direction: int) -> bool:
	return signi(incoming_attack_direction) == -signi(enemy_facing) and enemy_facing != 0

static func dash_strike_is_blocked(sentinel_guard_active: bool, anchor_guard_active: bool, enemy_facing: int, attack_direction: int) -> bool:
	return sentinel_guard_active or (anchor_guard_active and is_front_guard_hit(enemy_facing, attack_direction))

func can_receive_dash_strike(attack_direction: int) -> bool:
	return not dash_strike_is_blocked(
		sentinel_guard_timer > 0.0,
		anchor_guard_timer > 0.0,
		direction,
		attack_direction
	)


func _try_start_anchor_guard() -> void:
	if String(name) != "AnchorGuard" or not is_instance_valid(target):
		return
	if anchor_guard_cooldown_timer > 0.0 or anchor_guard_timer > 0.0 or anchor_guard_windup_timer > 0.0:
		return
	if attack_state != AttackState.READY or knockback_timer > 0.0:
		return
	if global_position.distance_to(target.global_position) > ANCHOR_GUARD_RANGE:
		return
	anchor_guard_windup_timer = ANCHOR_GUARD_WINDUP
	anchor_guard_cooldown_timer = ANCHOR_GUARD_COOLDOWN
	visual.modulate = Color(1.0, 0.68, 0.3, 1.0)

func _apply_attack_profile() -> void:
	var profile: Dictionary = ATTACK_PROFILES.get(String(name), {})
	if profile.is_empty():
		return
	var perception: Dictionary = PERCEPTION_PROFILES.get(String(name), {})
	if not perception.is_empty():
		detection_range = perception["detection"]
		lose_target_range = perception["leash"]
	attack_range = profile["range"]
	attack_windup = profile["windup"]
	attack_lunge_duration = profile["duration"]
	attack_recovery = profile["recovery"]
	attack_cooldown = profile["cooldown"]
	attack_lunge_speed = profile["speed"]
	attack_pattern = profile.get("pattern", AttackPattern.SINGLE)

func _apply_alert_profile() -> void:
	var profile: Dictionary = ALERT_PROFILES.get(String(name), {})
	if profile.is_empty():
		return
	alert_hearing_range = profile["hearing"]
	alert_broadcast_range = profile["broadcast"]
	can_call_reinforcements = profile["calls"]

func _apply_combat_approach_profile() -> void:
	var profile: Dictionary = COMBAT_APPROACH_PROFILES.get(String(name), {})
	if profile.is_empty():
		return
	uses_flanking_approach = profile["flank"]
	preferred_flank_distance = profile["distance"]

static func flank_goal_x(target_x: float, side: float, distance: float) -> float:
	var safe_side := -1.0 if side < 0.0 else 1.0
	return target_x + safe_side * absf(distance)

func _select_flank_side(target_node: Node2D) -> void:
	if not is_instance_valid(target_node):
		return
	var target_id := target_node.get_instance_id()
	if flank_target_instance_id == target_id:
		return
	flank_target_instance_id = target_id
	flank_side = -1.0 if global_position.x <= target_node.global_position.x else 1.0

func _start_attack() -> void:
	attack_state = AttackState.WINDUP
	attack_lunges_remaining = 2 if attack_pattern == AttackPattern.DOUBLE else 1
	attack_timer = attack_windup
	velocity.x = 0.0
	_update_attack_warning_visual()
	if String(name) == "PolarityDrone":
		visual.modulate = Color(0.42, 0.86, 1.0, 1.0)
	elif String(name) == "FrostRam":
		visual.modulate = Color(0.55, 0.88, 1.0, 1.0)
	else:
		visual.modulate = Color(1.0, 0.78, 0.28, 1.0)

func _apply_polarity_pull(delta: float) -> void:
	if String(name) != "PolarityDrone" or not is_instance_valid(target) or not target is CharacterBody2D:
		return
	if absf(target.global_position.y - global_position.y) > 110.0 or global_position.distance_to(target.global_position) > 230.0:
		return
	var player_body := target as CharacterBody2D
	var pull_direction := signf(global_position.x - player_body.global_position.x)
	if pull_direction == 0.0:
		return
	player_body.velocity.x = move_toward(player_body.velocity.x, pull_direction * 220.0, 520.0 * delta)

static func committed_lunge_direction(attack_direction: int) -> int:
	var safe_direction := signi(attack_direction)
	return 1 if safe_direction == 0 else safe_direction

func _advance_attack_state(delta: float) -> bool:
	if attack_state == AttackState.READY:
		return false
	attack_timer = maxf(attack_timer - delta, 0.0)
	match attack_state:
		AttackState.WINDUP:
			velocity.x = 0.0
			if attack_timer <= 0.0:
				# Lock the telegraphed direction for this lunge so it can be dodged.
				attack_committed_direction = committed_lunge_direction(direction)
				attack_state = AttackState.LUNGE
				attack_timer = attack_lunge_duration
				if String(name) == "FrostRam":
					visual.modulate = Color(0.78, 0.96, 1.0, 1.0)
		AttackState.LUNGE:
			velocity.x = float(attack_committed_direction) * attack_lunge_speed
			_apply_polarity_pull(delta)
			if attack_timer <= 0.0:
				attack_lunges_remaining -= 1
				if attack_lunges_remaining > 0:
					attack_state = AttackState.WINDUP
					attack_timer = attack_combo_pause
					visual.modulate = Color(1.0, 0.55, 0.22, 1.0)
				else:
					attack_state = AttackState.RECOVERY
					attack_timer = attack_recovery
					attack_cooldown_timer = attack_cooldown
		AttackState.RECOVERY:
			velocity.x = 0.0
			if attack_timer <= 0.0:
				attack_state = AttackState.READY
				visual.modulate = Color.WHITE
	_update_attack_warning_visual()
	return true

static func wall_recovery_velocity(chase_direction: float, recovery_speed: float) -> float:
	return -signf(chase_direction) * absf(recovery_speed)

static func investigation_velocity(current_x: float, last_known_x: float, speed: float, arrival_tolerance: float = 12.0) -> float:
	var distance := last_known_x - current_x
	if absf(distance) <= arrival_tolerance:
		return 0.0
	return signf(distance) * absf(speed)

static func group_attack_is_blocked(enemy_position: Vector2, active_attacker_positions: Array[Vector2], coordination_radius: float = 260.0) -> bool:
	for attacker_position in active_attacker_positions:
		if enemy_position.distance_to(attacker_position) <= coordination_radius:
			return true
	return false

static func is_closest_attack_candidate(enemy_position: Vector2, target_position: Vector2, other_enemy_positions: Array[Vector2]) -> bool:
	var own_distance := enemy_position.distance_to(target_position)
	for other_position in other_enemy_positions:
		var other_distance := other_position.distance_to(target_position)
		if other_distance < own_distance - 0.01:
			return false
		if is_equal_approx(other_distance, own_distance) and other_position.x < enemy_position.x:
			return false
	return true

static func group_spacing_velocity(enemy_position: Vector2, other_positions: Array[Vector2], minimum_distance: float = 76.0, strength: float = 0.7) -> float:
	var push := 0.0
	for other_position in other_positions:
		var horizontal_delta := enemy_position.x - other_position.x
		var distance := enemy_position.distance_to(other_position)
		if distance < minimum_distance and absf(horizontal_delta) > 0.01:
			var weight := 1.0 - distance / minimum_distance
			push += signf(horizontal_delta) * weight * strength
	return clampf(push, -1.0, 1.0)

func _group_spacing_velocity() -> float:
	var nearby_positions: Array[Vector2] = []
	for node in get_tree().get_nodes_in_group("common_enemies"):
		if node == self or not is_instance_valid(node):
			continue
		if node is AshenCrawler and global_position.distance_to(node.global_position) < 100.0:
			nearby_positions.append(node.global_position)
	return group_spacing_velocity(global_position, nearby_positions) * chase_speed

func _has_group_attack_priority() -> bool:
	var active_positions: Array[Vector2] = []
	var ready_candidates: Array[Vector2] = []
	for node in get_tree().get_nodes_in_group("common_enemies"):
		if node == self or not is_instance_valid(node) or not node is AshenCrawler:
			continue
		var other := node as AshenCrawler
		if other.target != target:
			continue
		if other.attack_state == AttackState.WINDUP or other.attack_state == AttackState.LUNGE:
			active_positions.append(other.global_position)
		elif other.attack_state == AttackState.READY and other.attack_cooldown_timer <= 0.0 and is_target_in_attack_lane(other.global_position, target.global_position, other.attack_range):
			ready_candidates.append(other.global_position)
	if group_attack_is_blocked(global_position, active_positions):
		return false
	return is_closest_attack_candidate(global_position, target.global_position, ready_candidates)

func _chase_velocity(target_position: Vector2) -> float:
	var goal_x := target_position.x
	if uses_flanking_approach:
		goal_x = flank_goal_x(target_position.x, flank_side, preferred_flank_distance)
	var horizontal_distance := goal_x - global_position.x
	if absf(horizontal_distance) <= engage_distance:
		return 0.0
	return signf(horizontal_distance) * chase_speed

func _update_target_state(candidate: Node2D) -> void:
	if is_instance_valid(target):
		last_known_target_position = target.global_position
		has_last_known_target_position = true
		if global_position.distance_to(target.global_position) > lose_target_range:
			target = null
			investigate_timer = investigate_duration
	elif is_instance_valid(candidate) and global_position.distance_to(candidate.global_position) <= detection_range:
		target = candidate
		last_known_target_position = candidate.global_position
		has_last_known_target_position = true
		investigate_timer = 0.0
		_alert_nearby_enemies(candidate.global_position)
	if is_instance_valid(target):
		direction = 1 if target.global_position.x > global_position.x else -1
		visual.scale.x = absf(visual.scale.x) * float(direction)

static func is_within_alert_range(enemy_position: Vector2, alert_position: Vector2, hearing_range: float) -> bool:
	return enemy_position.distance_to(alert_position) <= hearing_range

func _alert_nearby_enemies(alert_position: Vector2) -> void:
	if not can_call_reinforcements or alert_broadcast_range <= 0.0:
		return
	for node in get_tree().get_nodes_in_group("common_enemies"):
		if node == self or not is_instance_valid(node):
			continue
		if node is AshenCrawler and is_within_alert_range((node as AshenCrawler).global_position, global_position, alert_broadcast_range):
			(node as AshenCrawler).receive_alert(alert_position)

func receive_alert(alert_position: Vector2) -> bool:
	if is_instance_valid(target) or not is_within_alert_range(global_position, alert_position, alert_hearing_range):
		return false
	last_known_target_position = alert_position
	has_last_known_target_position = true
	investigate_timer = maxf(investigate_timer, investigate_duration)
	return true

static func dash_strike_velocity(attack_direction: int, horizontal_force: float = 285.0, vertical_force: float = -135.0) -> Vector2:
	var direction_sign := signi(attack_direction)
	if direction_sign == 0:
		direction_sign = 1
	return Vector2(float(direction_sign) * clampf(absf(horizontal_force), 210.0, 340.0), clampf(vertical_force, -190.0, -90.0))

func apply_dash_strike(attack_direction: int) -> void:
	if health <= 0:
		return
	velocity = dash_strike_velocity(attack_direction)
	knockback_timer = maxf(knockback_timer, knockback_recovery * 1.2)
	attack_state = AttackState.READY
	attack_timer = 0.0
	attack_lunges_remaining = 0
	_update_attack_warning_visual()
	attack_cooldown_timer = maxf(attack_cooldown_timer, knockback_timer)
	hurt_flash_timer = 0.16
	visual.modulate = Color(0.48, 0.78, 1.0, 1.0)

static func combo_finisher_velocity(attack_direction: int, horizontal_force: float = 270.0, vertical_force: float = -155.0) -> Vector2:
	var direction_sign := signi(attack_direction)
	if direction_sign == 0:
		direction_sign = 1
	return Vector2(float(direction_sign) * clampf(absf(horizontal_force), 190.0, 320.0), clampf(vertical_force, -210.0, -110.0))

static func combo_finisher_stagger(base_duration: float, multiplier: float = 1.35) -> float:
	return clampf(base_duration * clampf(multiplier, 1.0, 1.6), 0.1, 1.4)

static func aerial_combo_finisher_velocity(attack_direction: int, horizontal_force: float = 205.0, vertical_force: float = -245.0) -> Vector2:
	var direction_sign := signi(attack_direction)
	if direction_sign == 0:
		direction_sign = 1
	return Vector2(float(direction_sign) * clampf(absf(horizontal_force), 150.0, 260.0), clampf(vertical_force, -300.0, -190.0))

func apply_aerial_combo_finisher(attack_direction: int) -> void:
	if health <= 0:
		return
	velocity = aerial_combo_finisher_velocity(attack_direction)
	knockback_timer = combo_finisher_stagger(knockback_recovery, 1.5)
	attack_state = AttackState.READY
	attack_timer = 0.0
	attack_lunges_remaining = 0
	_update_attack_warning_visual()
	attack_cooldown_timer = maxf(attack_cooldown_timer, knockback_timer)
	hurt_flash_timer = 0.22
	visual.modulate = Color(0.55, 0.88, 1.0, 1.0)

static func combo_finisher_breaks_guard(enemy_identifier: String, guard_active: bool, guard_winding_up: bool) -> bool:
	return enemy_identifier in ["SkySentinel", "AnchorGuard"] and (guard_active or guard_winding_up)

func apply_combo_finisher(attack_direction: int) -> void:
	if health <= 0:
		return
	var enemy_identifier := String(name)
	if combo_finisher_breaks_guard(enemy_identifier, sentinel_guard_timer > 0.0, sentinel_guard_windup_timer > 0.0):
		sentinel_guard_timer = 0.0
		sentinel_guard_windup_timer = 0.0
	if combo_finisher_breaks_guard(enemy_identifier, anchor_guard_timer > 0.0, anchor_guard_windup_timer > 0.0):
		anchor_guard_timer = 0.0
		anchor_guard_windup_timer = 0.0
	velocity = combo_finisher_velocity(attack_direction)
	knockback_timer = combo_finisher_stagger(knockback_recovery)
	attack_state = AttackState.READY
	attack_timer = 0.0
	attack_lunges_remaining = 0
	_update_attack_warning_visual()
	attack_cooldown_timer = maxf(attack_cooldown_timer, knockback_timer)
	hurt_flash_timer = 0.18
	visual.modulate = Color(1.0, 0.82, 0.42, 1.0)

static func normalized_damage_amount(amount: int) -> int:
	return maxi(amount, 0)

static func memory_shard_drop_chance(enemy_identifier: String) -> float:
	var normalized := enemy_identifier.strip_edges().to_lower()
	if normalized in ["anchor_guard", "frost_ram", "slag_walker", "sky_sentinel", "polarity_drone", "brine_stalker", "vellum_wisp"]:
		return 0.24
	return 0.12

static func should_drop_memory_shard(enemy_identifier: String, roll: float) -> bool:
	return roll >= 0.0 and roll < memory_shard_drop_chance(enemy_identifier)

func _spawn_memory_shard_drop(enemy_identifier: String, roll: float) -> bool:
	if not should_drop_memory_shard(enemy_identifier, roll):
		return false
	var drop_parent := get_parent()
	if drop_parent == null:
		return false
	var shard_scene := load("res://scenes/memory_shard.tscn") as PackedScene
	if shard_scene == null:
		push_warning("Memory Shard scene could not be loaded for enemy drop.")
		return false
	var shard := shard_scene.instantiate() as MemoryShard
	if shard == null:
		return false
	drop_parent.add_child(shard)
	shard.global_position = global_position
	return true

static func fragment_drop_chance(enemy_identifier: String) -> float:
	if enemy_identifier in ["anchor_guard", "frost_ram", "slag_walker", "sky_sentinel", "polarity_drone", "brine_stalker", "vellum_wisp"]:
		return 0.78
	return 0.52

static func fragment_drop_amount(roll: float) -> int:
	if roll < 0.0 or roll >= 1.0:
		return 0
	return 1 + mini(2, int(floor(roll * 3.0)))

static func should_drop_fragments(enemy_identifier: String, roll: float) -> bool:
	return roll >= 0.0 and roll < fragment_drop_chance(enemy_identifier)

func _spawn_fragment_drop(enemy_identifier: String, chance_roll: float, amount_roll: float) -> bool:
	if not should_drop_fragments(enemy_identifier, chance_roll):
		return false
	var amount := fragment_drop_amount(amount_roll)
	if amount <= 0 or get_parent() == null:
		return false
	var pickup_scene := load("res://scenes/fragment_pickup.tscn") as PackedScene
	if pickup_scene == null:
		push_warning("Fragment pickup scene could not be loaded for enemy loot.")
		return false
	var pickup := pickup_scene.instantiate() as FragmentPickup
	if pickup == null:
		return false
	pickup.amount = amount
	get_parent().add_child(pickup)
	pickup.global_position = global_position
	return true

func take_damage(amount: int, attack_direction: int) -> void:
	var safe_amount := normalized_damage_amount(amount)
	if health <= 0 or safe_amount <= 0:
		return
	if sentinel_guard_windup_timer > 0.0:
		sentinel_guard_windup_timer = 0.0
	if sentinel_guard_timer > 0.0:
		hurt_flash_timer = 0.08
		visual.modulate = Color(0.7, 0.94, 1.0, 1.0)
		return
	if String(name) == "VellumWisp" and vellum_phase_step_cooldown <= 0.0:
		var phase_step := vellum_phase_step_offset(attack_direction)
		if not test_move(global_transform, phase_step):
			global_position += phase_step
			vellum_phase_step_cooldown = 2.8
	if anchor_guard_windup_timer > 0.0:
		anchor_guard_windup_timer = 0.0
	if anchor_guard_timer > 0.0:
		if is_front_guard_hit(direction, attack_direction):
			hurt_flash_timer = 0.08
			visual.modulate = Color(0.72, 1.0, 0.82, 1.0)
			return
		# A successful flank breaks the shield for the rest of its active window.
		anchor_guard_timer = 0.0
	health = maxi(health - safe_amount, 0)
	attack_state = AttackState.READY
	attack_timer = 0.0
	attack_lunges_remaining = 0
	_update_attack_warning_visual()
	attack_cooldown_timer = maxf(attack_cooldown_timer, 0.25)
	knockback_timer = knockback_recovery
	velocity.x = attack_direction * 190.0
	velocity.y = -110.0
	hurt_flash_timer = 0.12
	visual.modulate = Color(1.0, 0.55, 0.35, 1.0)
	if health <= 0:
		var enemy_id := scene_file_path.get_file().get_basename()
		if not enemy_id.is_empty():
			QuestManager.report_enemy_defeated(enemy_id)
			_spawn_memory_shard_drop(enemy_id, randf())
			_spawn_fragment_drop(enemy_id, randf(), randf())
		defeated.emit()
		queue_free()

static func vellum_phase_step_offset(incoming_attack_direction: int, distance: float = 82.0) -> Vector2:
	var retreat_direction := -signi(incoming_attack_direction)
	if retreat_direction == 0:
		retreat_direction = -1
	return Vector2(float(retreat_direction) * absf(distance), 0.0)

static func heavy_attack_wall_impact_should_stagger(enemy_identifier: String, current_attack_state: AttackState, collision_normal: Vector2, facing_direction: int, collider_is_player: bool = false) -> bool:
	var is_heavy_enemy := enemy_identifier == "FrostRam" or enemy_identifier == "SlagWalker"
	return is_heavy_enemy and current_attack_state == AttackState.LUNGE and not collider_is_player and collision_normal.x * float(facing_direction) <= -0.7

static func heavy_attack_wall_recovery_duration(enemy_identifier: String) -> float:
	if enemy_identifier == "FrostRam":
		return 0.85
	if enemy_identifier == "SlagWalker":
		return 0.58
	return 0.0

static func frost_ram_wall_impact_should_stagger(enemy_identifier: String, current_attack_state: AttackState, collision_normal: Vector2, facing_direction: int, collider_is_player: bool = false) -> bool:
	return enemy_identifier == "FrostRam" and heavy_attack_wall_impact_should_stagger(enemy_identifier, current_attack_state, collision_normal, facing_direction, collider_is_player)

static func frost_ram_wall_recovery_duration() -> float:
	return heavy_attack_wall_recovery_duration("FrostRam")

static func frost_ram_impact_velocity(player_position: Vector2, ram_position: Vector2, ram_facing: int) -> Vector2:
	var horizontal_direction := signf(player_position.x - ram_position.x)
	if is_zero_approx(horizontal_direction):
		horizontal_direction = 1.0 if ram_facing >= 0 else -1.0
	return Vector2(horizontal_direction * 420.0, -240.0)

static func heavy_attack_impact_velocity(player_position: Vector2, enemy_position: Vector2, enemy_identifier: String, facing_direction: int) -> Vector2:
	if enemy_identifier == "FrostRam":
		return frost_ram_impact_velocity(player_position, enemy_position, facing_direction)
	var horizontal_direction := signf(player_position.x - enemy_position.x)
	if is_zero_approx(horizontal_direction):
		horizontal_direction = 1.0 if facing_direction >= 0 else -1.0
	if enemy_identifier == "SlagWalker":
		return Vector2(horizontal_direction * 350.0, -195.0)
	return Vector2(horizontal_direction * 300.0, -160.0)

func _on_contact_body_entered(body: Node2D) -> void:
	if not body.has_method("take_damage"):
		return
	body.take_damage(contact_damage, global_position)
	if attack_pattern == AttackPattern.HEAVY and attack_state == AttackState.LUNGE and body is CharacterBody2D:
		(body as CharacterBody2D).velocity = heavy_attack_impact_velocity(
			body.global_position, global_position, String(name), direction
		)
