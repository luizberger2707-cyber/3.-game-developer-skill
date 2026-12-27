extends CharacterBody2D
class_name FracturedBoss

const BOSS_PROJECTILE_SCENE: PackedScene = preload("res://scenes/boss_projectile.tscn")
const BOSS_HAZARD_SCENE: PackedScene = preload("res://scenes/boss_hazard.tscn")
signal health_changed(current: int, maximum: int)
signal phase_changed(phase: int)
signal vulnerability_changed(is_vulnerable: bool)
signal defeated(boss_id: String, reward: String)
@export var boss_id: String = "ashen_warden"
@export var gravity: float = 1500.0
var definition: Dictionary
var health: int
var max_health: int = 14
var phase: int = 1
var state: String = "idle"
var timer: float = 1.0
var facing: int = -1
var attack_committed_facing: int = -1
var attack_committed_target_position: Vector2 = Vector2.ZERO
var has_attack_committed_target_position: bool = false
var attack_committed_projectile_direction: Vector2 = Vector2.RIGHT
var has_attack_committed_projectile_direction: bool = false
var target: Node2D
var defeated_once: bool = false
var phase_transitioning: bool = false
var attack_cooldown: float = 0.0
var vulnerability_timer: float = 0.0
var parry_vulnerability_bonus: bool = false
var attack_index: int = 0
var current_move: String = ""
var previous_move: String = ""
var previous_family: String = ""
var echo_replay_timer: float = -1.0
var echo_replay_active: bool = false
var copied_player_action: String = ""
var copied_player_action_age: float = INF
var skill_copy_action: String = "melee"
# One hit per player per attack prevents a single overlap from draining health every frame.
var hit_targets: Dictionary = {}
var base_visual_color: Color = Color.WHITE
@onready var visual: Polygon2D = $Visual
@onready var warning: Polygon2D = $Warning
@onready var attack_area: Area2D = $AttackArea
@onready var attack_shape: CollisionShape2D = $AttackArea/CollisionShape2D
func _ready() -> void:
	definition = BossRoster.get_boss(boss_id)
	if definition.is_empty():
		push_error("Unknown boss id: " + boss_id)
		queue_free()
		return
	health = int(definition.hp)
	max_health = health
	base_visual_color = Color.from_hsv(float(BossRoster.all_ids().find(boss_id)) / 40.0, 0.48, 0.9)
	visual.modulate = _phase_visual_color()
	warning.visible = false
	attack_area.monitoring = false
	attack_shape.shape = attack_shape.shape.duplicate()
	health_changed.emit(health, health)
static func phase_visual_tint(phase_number: int) -> Color:
	match phase_number:
		2: return Color(1.0, 0.68, 0.32, 1.0)
		3: return Color(0.72, 0.58, 1.0, 1.0)
		4: return Color(0.48, 0.88, 1.0, 1.0)
		_: return Color.WHITE

func _play_phase_transition_effect() -> void:
	var ring := Line2D.new()
	ring.name = "PhaseTransitionRing"
	ring.width = 4.0
	ring.default_color = Color(0.68, 0.88, 1.0, 0.92)
	ring.closed = true
	ring.z_index = 3
	var points := PackedVector2Array()
	for index in range(25):
		var angle := TAU * float(index) / 24.0
		points.append(Vector2(cos(angle), sin(angle)) * 48.0)
	ring.points = points
	ring.scale = Vector2.ONE * 0.55
	add_child(ring)
	var effect := create_tween()
	effect.set_parallel(true)
	effect.tween_property(ring, "scale", Vector2.ONE * 2.35, 0.62).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	effect.tween_property(ring, "modulate:a", 0.0, 0.62)
	effect.tween_property(ring, "width", 1.2, 0.62)
	effect.chain().tween_callback(ring.queue_free)

func _phase_visual_color() -> Color:
	return base_visual_color * phase_visual_tint(phase)

static func phase_warning_scale(phase_number: int) -> float:
	return 1.0 + float(maxi(0, phase_number - 1)) * 0.18

static func attack_reach_scale_for_phase(phase_number: int) -> float:
	match phase_number:
		2: return 1.12
		3: return 1.2
		4: return 1.28
		_: return 1.0

static func attack_speed_scale_for_phase(phase_number: int) -> float:
	return 1.0 + 0.12 * float(clampi(phase_number - 1, 0, 3))

static func warning_offset_for_facing(direction: int) -> Vector2:
	var sign_x := -1.0 if direction < 0 else 1.0
	# The warning polygon spans roughly 205 px, so position it beyond the boss body.
	return Vector2(sign_x * 100.0, -4.0)

static func warning_scale_for_facing(direction: int, phase_number: int) -> Vector2:
	var sign_x := -1.0 if direction < 0 else 1.0
	return Vector2(sign_x * (1.0 + float(maxi(0, phase_number - 1)) * 0.2), 1.0)

static func area_hazard_anchor(committed_target_position: Vector2, fallback_position: Vector2, has_committed_target: bool) -> Vector2:
	return committed_target_position if has_committed_target else fallback_position

static func projectile_aim_direction(origin: Vector2, target_position: Vector2, target_velocity: Vector2, projectile_speed: float) -> Vector2:
	var predicted_position := predict_target_position(target_position - origin, target_velocity, projectile_speed)
	return predicted_position.normalized() if predicted_position.length_squared() > 0.001 else Vector2.RIGHT

static func projectile_spawn_position(boss_position: Vector2, aim_direction: Vector2, facing_direction: int, lane_offset: Vector2 = Vector2.ZERO, spawn_distance: float = 42.0) -> Vector2:
	var safe_direction := aim_direction.normalized()
	if safe_direction.length_squared() <= 0.001:
		safe_direction = Vector2(-1.0 if facing_direction < 0 else 1.0, 0.0)
	return boss_position + safe_direction * maxf(0.0, spawn_distance) + lane_offset

static func move_index_for_phase(index: int, phase_number: int, move_count: int) -> int:
	if move_count <= 0:
		return 0
	if phase_number <= 1:
		return posmod(index, move_count)
	return posmod(index * 2 + phase_number - 2, move_count)

static func phase_family_repeat_penalty(phase_number: int) -> float:
	match phase_number:
		2: return 2.0
		3: return 2.6
		4: return 3.1
		_: return 1.5

static func phase_family_variety_bonus(phase_number: int) -> float:
	return 0.75 + 0.25 * float(clampi(phase_number - 1, 0, 3))

static func choose_move_index(moves: Array, phase_number: int, attack_number: int, target_distance: float, last_move: String = "", last_family: String = "") -> int:
	if moves.is_empty():
		return 0
	var best_index := move_index_for_phase(attack_number, phase_number, moves.size())
	var best_score := -INF
	for candidate in range(moves.size()):
		var candidate_index := posmod(best_index + candidate, moves.size())
		var move_name := str(moves[candidate_index])
		var family := move_family(move_name)
		var score := 0.0
		if target_distance > 300.0 and family in ["ranged", "area", "trick"]:
			score += 2.0
		elif target_distance <= 300.0 and family in ["rush", "sweep", "slam"]:
			score += 2.0
		if move_name == last_move:
			score -= 5.0
		if not last_family.is_empty():
			if family == last_family:
				score -= phase_family_repeat_penalty(phase_number)
			else:
				score += phase_family_variety_bonus(phase_number)
		# Stable tie-breaking rotates with attack_number instead of repeating a fixed opener.
		score -= float(candidate) * 0.01
		if score > best_score:
			best_score = score
			best_index = candidate_index
	return best_index

static func idle_reposition_velocity(family: String, distance: float, direction_to_player: float, move_speed: float) -> float:
	if family in ["ranged", "area", "trick"] and distance < 155.0:
		return -signf(direction_to_player) * move_speed * 0.55
	if family in ["rush", "sweep", "slam", "precision"] and distance > 245.0:
		return signf(direction_to_player) * move_speed * 0.45
	return 0.0

static func preferred_distance_for_pattern(pattern: String) -> float:
	match pattern:
		"projectile", "resonance", "spores", "shards":
			return 230.0
		"charge", "slam", "burrow":
			return 115.0
		"roots", "tide", "pulse":
			return 185.0
		"mirror", "echo", "dive":
			return 165.0
		_:
			return 175.0

static func pattern_reposition_velocity(pattern: String, distance: float, direction_to_player: float, move_speed: float) -> float:
	var preferred := preferred_distance_for_pattern(pattern)
	if distance < preferred - 45.0:
		return -signf(direction_to_player) * move_speed * 0.42
	if distance > preferred + 65.0:
		return signf(direction_to_player) * move_speed * 0.34
	return 0.0

static func predict_target_position(target_position: Vector2, target_velocity: Vector2, projectile_speed: float) -> Vector2:
	if projectile_speed <= 0.0:
		return target_position
	# A short, capped lead rewards movement without making shots unavoidable.
	var lead_time := clampf(target_position.length() / projectile_speed * 0.18, 0.0, 0.22)
	return target_position + target_velocity * lead_time

static func veyr_clone_positions(target_position: Vector2, clone_count: int = 2) -> Array[Vector2]:
	var positions: Array[Vector2] = []
	var count := clampi(clone_count, 0, 3)
	for index in range(count):
		var side := -1.0 if index % 2 == 0 else 1.0
		var ring := 125.0 + 70.0 * float(index / 2)
		positions.append(target_position + Vector2(side * ring, 0.0))
	return positions

static func veyr_clone_attack_destination(target_position: Vector2, clone_index: int) -> Vector2:
	var side := -1.0 if clone_index % 2 == 0 else 1.0
	return target_position + Vector2(-side * 82.0, 0.0)

static func copyable_player_action(attack_active: bool, dash_active: bool, jump_active: bool = false) -> String:
	if dash_active:
		return "dash"
	if attack_active:
		return "melee"
	if jump_active:
		return "jump"
	return ""

static func is_copy_memory_fresh(action_age: float, max_age: float = 1.1) -> bool:
	return action_age >= 0.0 and action_age <= max_age

static func signature_spawns_echo_decoys(boss_identifier: String, move_name: String) -> bool:
	return boss_identifier == "namekeeper" and move_name == "decoy_echo"

static func is_echo_repeat_move(move_name: String) -> bool:
	var move := move_name.to_lower()
	return _contains_any(move, ["echo", "repeat", "projection", "delayed_mirror", "two_part", "rhythm"])

static func has_phase_followup(boss_identifier: String, move_name: String, phase_number: int) -> bool:
	if boss_identifier == "origin_regent" and move_name == "regional_sequence":
		return phase_number >= 2
	if boss_identifier == "fourfold_sentinel" and move_name == "dash_trial":
		return phase_number >= 3
	return false

static func signature_followup_facing(boss_identifier: String, current_facing: int) -> int:
	if boss_identifier == "fourfold_sentinel":
		return -1 if current_facing >= 0 else 1
	return 1 if current_facing >= 0 else -1

static func signature_followup_delay(boss_identifier: String, phase_number: int) -> float:
	if boss_identifier == "origin_regent":
		return maxf(0.26, 0.38 - 0.04 * float(maxi(0, phase_number - 2)))
	if boss_identifier == "fourfold_sentinel":
		return maxf(0.22, 0.34 - 0.04 * float(maxi(0, phase_number - 3)))
	return echo_replay_delay(phase_number)

static func echo_replay_delay(phase_number: int) -> float:
	return maxf(0.22, 0.42 - 0.04 * float(maxi(0, phase_number - 1)))

static func echo_replay_duration(phase_number: int) -> float:
	return minf(0.28, 0.18 + 0.025 * float(maxi(0, phase_number - 1)))

static func is_mirror_step_move(move_name: String) -> bool:
	var move := move_name.to_lower()
	return move.contains("mirror_step") or move.contains("orientation_swap") or move.contains("delayed_mirror")

static func mirror_step_destination(boss_position: Vector2, target_position: Vector2, direction: int) -> Vector2:
	var forward := 1.0 if direction >= 0 else -1.0
	return target_position + Vector2(forward * 105.0, 0.0)

static func move_family(move_name: String) -> String:
	var move := move_name.to_lower()
	if _contains_any(move, ["charge", "dive", "dash", "burrow", "roll", "hop"]):
		return "rush"
	if _contains_any(move, ["projectile", "orb", "fan", "shard", "beam", "bolt", "grid"]):
		return "ranged"
	if _contains_any(move, ["sweep", "arc", "strike", "melee", "cutlass", "staff"]):
		return "sweep"
	if _contains_any(move, ["slam", "stomp", "piston", "hammer", "toss"]):
		return "slam"
	if _contains_any(move, ["pulse", "ring", "wave", "lane", "column", "eruption", "vent", "root", "tendril", "spore", "gust", "shockwave", "crosswind"]):
		return "area"
	if _contains_any(move, ["mirror", "echo", "feint", "repeat", "swap", "shift", "current", "polarity", "silence", "sequence", "trial", "choice", "corridor", "window", "cleansing", "armor", "core", "drift", "tilt", "orientation", "projection", "memory", "skill_copy", "regional", "safe"]):
		return "trick"
	return "precision"

static func _contains_any(value: String, terms: Array) -> bool:
	for term in terms:
		if value.contains(str(term)):
			return true
	return false

static func signature_projectile_returns(boss_identifier: String, move_name: String) -> bool:
	return boss_identifier == "salt_archivist" and move_name == "orb_return"

static func can_open_orb_return_window(boss_identifier: String, move_name: String, boss_state: String, boss_defeated: bool) -> bool:
	return boss_identifier == "salt_archivist" and move_name == "orb_return" and boss_state != "defeated" and not boss_defeated

static func orb_return_vulnerability_duration() -> float:
	return 1.35


func on_parried_projectile_returned(projectile: Node) -> void:
	if projectile == null or not is_instance_valid(projectile) or defeated_once or phase_transitioning:
		return
	velocity.x = 0.0
	state = "recover"
	var punish_duration := parry_vulnerability_duration()
	timer = maxf(timer, punish_duration)
	attack_cooldown = maxf(attack_cooldown, punish_duration)
	attack_area.set_deferred("monitoring", false)
	warning.visible = false
	hit_targets.clear()
	_set_vulnerable(punish_duration)
	parry_vulnerability_bonus = true
	visual.modulate = Color(0.32, 0.92, 1.0, 1.0)

func on_signature_projectile_returned(projectile: Node) -> void:
	if projectile == null or not is_instance_valid(projectile):
		return
	if not can_open_orb_return_window(boss_id, current_move, state, defeated_once):
		return
	# Catching its own returning orb briefly disrupts the Archivist's focus.
	velocity.x = 0.0
	state = "recover"
	var punish_duration := orb_return_vulnerability_duration()
	timer = maxf(timer, punish_duration)
	attack_cooldown = maxf(attack_cooldown, punish_duration)
	attack_area.set_deferred("monitoring", false)
	warning.visible = false
	hit_targets.clear()
	_set_vulnerable(punish_duration)
	visual.modulate = Color(0.42, 0.88, 1.0, 1.0)

static func signature_projectile_count(boss_identifier: String, move_name: String) -> int:
	if boss_identifier == "mycella_shared_crown" and move_name == "spore_orb":
		return 3
	return projectile_count_for_move(move_name)

static func signature_projectile_spread(boss_identifier: String, move_name: String) -> float:
	if boss_identifier == "mycella_shared_crown" and move_name == "spore_orb":
		return 0.42
	return projectile_spread_for_move(move_name)

static func signature_projectile_offset(boss_identifier: String, move_name: String, projectile_index: int, projectile_total: int) -> Vector2:
	if boss_identifier == "first_architect" and move_name == "projectile_grid":
		var lane := float(projectile_index) - float(projectile_total - 1) * 0.5
		return Vector2(0.0, lane * 48.0)
	return Vector2.ZERO

static func projectile_count_for_move(move_name: String) -> int:
	var move := move_name.to_lower()
	if _contains_any(move, ["fan", "grid", "shards"]):
		return 3
	if _contains_any(move, ["paired", "double", "echo"]):
		return 2
	return 1

static func projectile_spread_for_move(move_name: String) -> float:
	var move := move_name.to_lower()
	if move.contains("fan"):
		return 0.34
	if move.contains("grid"):
		return 0.22
	if move.contains("shard"):
		return 0.16
	if move.contains("paired") or move.contains("echo"):
		return 0.26
	return 0.0

static func projectile_speed_for_move(move_name: String) -> float:
	var move := move_name.to_lower()
	if move.contains("memory") or move.contains("spore") or move.contains("orb"):
		return 245.0
	if move.contains("line") or move.contains("beam") or move.contains("bolt"):
		return 390.0
	if move.contains("shard") or move.contains("fan"):
		return 330.0
	return 310.0

static func hazard_count_for_move(move_name: String) -> int:
	var move := move_name.to_lower()
	if move == "high_pulse":
		return 2
	if move == "ice_sweep":
		return 3
	if move == "current_drift":
		return 2
	if move == "delayed_mirror":
		return 2
	if move == "shockwave":
		return 3
	if move.contains("lane_eruption"):
		return 5
	if move.contains("paired_rings"):
		return 2
	if move.contains("falling_debris"):
		return 3
	if _contains_any(move, ["lanes", "columns", "grid", "roots", "tendril", "eruption"]):
		return 3
	return 1

static func telegraph_duration_for_move(move_name: String, phase_number: int) -> float:
	var base := 0.72
	match move_family(move_name):
		"rush": base = 0.62
		"ranged": base = 0.92
		"area": base = 0.84
		"trick": base = 1.0
		"sweep", "slam": base = 0.76
		_: base = 0.72
	return maxf(0.42, base - 0.08 * float(maxi(0, phase_number - 1)))

static func attack_duration_for_move(move_name: String, phase_number: int) -> float:
	var base := 0.5
	match move_family(move_name):
		"rush": base = 0.38
		"ranged": base = 0.58
		"area": base = 0.56
		"trick": base = 0.46
		"sweep": base = 0.52
		"slam": base = 0.48
		_: base = 0.5
	return base + 0.04 * float(maxi(0, phase_number - 1))

static func recovery_duration_for_move(move_name: String, phase_number: int) -> float:
	var base := 0.86
	match move_family(move_name):
		"rush": base = 0.78
		"ranged": base = 0.96
		"area": base = 1.02
		"trick": base = 0.9
		"sweep": base = 0.74
		"slam": base = 0.92
		_: base = 0.86
	return maxf(0.54, base - 0.08 * float(maxi(0, phase_number - 1)))

static func followup_cooldown_for_move(move_name: String, phase_number: int) -> float:
	var base := 1.0
	match move_family(move_name):
		"rush", "sweep", "slam": base = 0.92
		"ranged": base = 1.12
		"area": base = 1.18
		"trick": base = 1.04
		_: base = 1.0
	var phase_scale := 1.0 - 0.12 * float(maxi(0, phase_number - 1))
	return maxf(0.48, base * phase_scale)

static func cooldown_for_boss_pattern(pattern: String, phase_number: int) -> float:
	var base := 1.0
	match pattern:
		"charge", "echo", "mirror", "dive", "burrow":
			base = 0.82
		"roots", "spores", "shards", "tide":
			base = 1.28
		"slam", "resonance", "pulse", "vent":
			base = 1.12
		"gears", "linked", "trial":
			base = 1.0
		"regent":
			base = 1.18
	return maxf(0.58, base - 0.08 * float(maxi(0, phase_number - 1)))

static func telegraph_duration_for_boss_pattern(pattern: String, move_name: String, phase_number: int) -> float:
	var multiplier := 1.0
	match pattern:
		"charge", "dive", "burrow", "bounce":
			multiplier = 0.9
		"roots", "spores", "tide", "shards":
			multiplier = 1.12
		"mirror", "echo", "stance", "linked":
			multiplier = 1.18
		"trial", "regent":
			multiplier = 1.24
	return maxf(0.48, telegraph_duration_for_move(move_name, phase_number) * multiplier)

static func vulnerability_duration_for_pattern(pattern: String) -> float:
	match pattern:
		"slam", "charge", "trial":
			return 0.9
		"pulse", "resonance", "gears":
			return 0.78
		"roots", "vent", "tide", "spores":
			return 0.7
		"dive", "shards", "linked", "echo", "mirror":
			return 0.62
		"regent":
			return 0.74
		_:
			return 0.68

static func vulnerability_duration_for_move(move_name: String, pattern: String) -> float:
	var base := vulnerability_duration_for_pattern(pattern)
	var adjustment := 0.0
	match move_family(move_name):
		"rush", "slam": adjustment = 0.06
		"sweep": adjustment = 0.02
		"area": adjustment = -0.04
		"ranged": adjustment = -0.08
		"trick": adjustment = -0.1
	return clampf(base + adjustment, 0.5, 0.98)

static func vulnerability_damage_multiplier() -> float:
	return 1.5

static func parry_damage_multiplier() -> float:
	return 1.2

static func parry_vulnerability_duration() -> float:
	return 0.95

func _set_vulnerable(duration: float) -> void:
	var was_vulnerable := vulnerability_timer > 0.0
	vulnerability_timer = maxf(duration, 0.0)
	if vulnerability_timer <= 0.0:
		parry_vulnerability_bonus = false
	if was_vulnerable != (vulnerability_timer > 0.0):
		vulnerability_changed.emit(vulnerability_timer > 0.0)

func _physics_process(delta: float) -> void:
	if defeated_once or definition.is_empty(): return
	if not is_on_floor(): velocity.y = minf(velocity.y + gravity * delta, 900.0)
	else: velocity.y = 0.0
	if target == null or not is_instance_valid(target):
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty(): target = players[0]
	if target != null and is_instance_valid(target):
		var player_is_jumping := target is CharacterBody2D and (target as CharacterBody2D).velocity.y < -120.0
		var observed_action := copyable_player_action(float(target.get("attack_timer")) > 0.0, float(target.get("dash_timer")) > 0.0, player_is_jumping)
		if not observed_action.is_empty():
			copied_player_action = observed_action
			copied_player_action_age = 0.0
		elif not copied_player_action.is_empty():
			copied_player_action_age += delta
			if not is_copy_memory_fresh(copied_player_action_age):
				copied_player_action = ""
				copied_player_action_age = INF
	timer -= delta
	attack_cooldown = maxf(attack_cooldown - delta, 0.0)
	if vulnerability_timer > 0.0:
		vulnerability_timer = maxf(vulnerability_timer - delta, 0.0)
		if vulnerability_timer == 0.0:
			parry_vulnerability_bonus = false
			vulnerability_changed.emit(false)
	if echo_replay_timer >= 0.0:
		echo_replay_timer -= delta
		if echo_replay_timer <= 0.0:
			if echo_replay_active:
				attack_area.set_deferred("monitoring", false)
				echo_replay_active = false
				echo_replay_timer = -1.0
			else:
				hit_targets.clear()
				if has_phase_followup(boss_id, current_move, phase):
					facing = signature_followup_facing(boss_id, facing)
					visual.scale.x = float(facing)
					attack_area.position.x = absf(attack_area.position.x) * float(facing)
				attack_area.set_deferred("monitoring", true)
				echo_replay_active = true
				echo_replay_timer = echo_replay_duration(phase)
	if echo_replay_active:
		_damage_overlapping_targets()
	match state:
		"idle":
			velocity.x = move_toward(velocity.x, 0.0, 950.0 * delta)
			if target and is_instance_valid(target):
				var to_player := target.global_position - global_position
				var distance := to_player.length()
				if distance > 0.001:
					facing = 1 if to_player.x > 0.0 else -1
					visual.scale.x = float(facing)
					if distance < 420.0:
						velocity.x = pattern_reposition_velocity(str(definition.pattern), distance, to_player.x, float(definition.speed))
				if attack_cooldown <= 0.0 and distance < 560.0:
					_begin_telegraph()
		"tell":
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			_update_telegraph_warning()
			if timer <= 0.0: _activate_attack()
		"attack":
			var speed := float(definition.speed) * attack_speed_scale_for_phase(phase)
			var family := move_family(current_move)
			if current_move == "skill_copy" and skill_copy_action == "dash":
				velocity.x = facing * speed * 1.85
			elif current_move == "skill_copy" and skill_copy_action == "jump":
				velocity.x = facing * speed * 0.72
			elif boss_id == "white_ram" and current_move == "long_charge":
				velocity.x = signature_attack_velocity(boss_id, current_move, facing, speed)
			elif boss_id == "ashen_warden" and current_move == "wall_charge":
				velocity.x = signature_attack_velocity(boss_id, current_move, facing, speed)
			elif family == "rush":
				velocity.x = facing * speed * 1.65
			elif family == "sweep" or family == "slam":
				velocity.x = facing * speed * 0.35
			elif boss_id == "drowned_bell" and current_move == "current_drift":
				velocity.x = signature_attack_velocity(boss_id, current_move, facing, speed)
			elif boss_id == "engine_regent" and current_move == "conveyor_push":
				velocity.x = signature_attack_velocity(boss_id, current_move, facing, speed)
			elif boss_id == "frozen_hour" and current_move == "ice_sweep":
				velocity.x = signature_attack_velocity(boss_id, current_move, facing, speed)
			elif boss_id == "dune_cartographer" and current_move == "marked_burrow":
				velocity.x = signature_attack_velocity(boss_id, current_move, facing, speed)
			elif boss_id == "mask_collector" and current_move == "short_dash":
				velocity.x = signature_attack_velocity(boss_id, current_move, facing, speed)
			elif boss_id == "leviathan_lost_port" and current_move == "current_surge":
				velocity.x = signature_attack_velocity(boss_id, current_move, facing, speed)
			else:
				velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
			if boss_id == "d0_first_automaton" and current_move == "polarity_pull" and target is CharacterBody2D:
				var pull_target := target as CharacterBody2D
				if pull_target.global_position.distance_to(global_position) <= 360.0:
					pull_target.velocity = polarity_pull_velocity(pull_target.velocity, pull_target.global_position.x, global_position.x)
			if boss_id == "drowned_bell" and current_move == "current_drift" and target is CharacterBody2D:
				var undertow_target := target as CharacterBody2D
				if undertow_target.global_position.distance_to(global_position) <= 400.0:
					var tide_resistance := 0.4 if RegionProgression.unlocked_abilities.has("Tide Pulse") else 1.0
					undertow_target.velocity = drowned_bell_undertow_velocity(undertow_target.velocity, undertow_target.global_position.x, global_position.x, delta, phase, tide_resistance)
			if boss_id == "tide_without_shore" and current_move == "current_reverse" and target is CharacterBody2D:
				var current_target := target as CharacterBody2D
				if current_target.global_position.distance_to(global_position) <= 420.0:
					current_target.velocity = reverse_current_velocity(current_target.velocity, current_target.global_position.x, global_position.x)
			if boss_id == "seraph_broken_lift" and current_move == "crosswind" and target is CharacterBody2D:
				var wind_target := target as CharacterBody2D
				if wind_target.global_position.distance_to(global_position) <= 460.0:
					wind_target.velocity = crosswind_velocity(wind_target.velocity, wind_target.global_position.x, global_position.x, 360.0 * delta)
			_damage_overlapping_targets()
			if timer <= 0.0:
				attack_area.set_deferred("monitoring", false)
				state = "recover"
				timer = recovery_duration_for_move(current_move, phase)
				_set_vulnerable(vulnerability_duration_for_move(current_move, str(definition.pattern)))
				velocity.x = 0.0
				visual.modulate = _phase_visual_color()
		"recover":
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
			if timer <= 0.0:
				state = "idle"
				visual.modulate = _phase_visual_color()
				_set_vulnerable(0.0)
				phase_transitioning = false
				attack_index += 1
				attack_cooldown = followup_cooldown_for_move(current_move, phase)
				if not echo_replay_active:
					attack_area.set_deferred("monitoring", false)
	move_and_slide()
	_handle_signature_wall_impact()

static func wall_impact_should_stagger(boss_identifier: String, move_name: String, collision_normal: Vector2, facing_direction: int, collider_is_player: bool = false) -> bool:
	if boss_identifier != "ashen_warden" or move_name != "wall_charge" or collider_is_player:
		return false
	var direction := 1.0 if facing_direction >= 0 else -1.0
	return collision_normal.x * direction <= -0.7

static func wall_impact_vulnerability_duration() -> float:
	return 1.55

static func wall_impact_recovery_duration() -> float:
	return 1.65

func _handle_signature_wall_impact() -> void:
	if state != "attack" or boss_id != "ashen_warden" or current_move != "wall_charge":
		return
	for collision_index in range(get_slide_collision_count()):
		var collision := get_slide_collision(collision_index)
		var collider := collision.get_collider()
		var collider_is_player := collider is Node and (collider as Node).is_in_group("player")
		if not wall_impact_should_stagger(boss_id, current_move, collision.get_normal(), facing, collider_is_player):
			continue
		# A missed charge into arena geometry leaves the Warden open to a punish.
		velocity.x = 0.0
		state = "recover"
		timer = wall_impact_recovery_duration()
		attack_cooldown = maxf(attack_cooldown, 0.85)
		_set_vulnerable(wall_impact_vulnerability_duration())
		attack_area.set_deferred("monitoring", false)
		warning.visible = false
		hit_targets.clear()
		visual.modulate = Color(0.45, 0.88, 1.0, 1.0)
		return

func _begin_telegraph() -> void:
	state = "tell"
	has_attack_committed_target_position = false
	has_attack_committed_projectile_direction = false
	if target != null and is_instance_valid(target):
		facing = 1 if target.global_position.x > global_position.x else -1
		attack_committed_target_position = target.global_position
		has_attack_committed_target_position = true
	attack_committed_facing = 1 if facing >= 0 else -1
	visual.scale.x = float(attack_committed_facing)
	var moves: Array = definition.get("moves", [])
	var pattern := str(definition.pattern)
	var target_distance := global_position.distance_to(target.global_position) if target != null and is_instance_valid(target) else 0.0
	var chosen_index := choose_move_index(moves, phase, attack_index, target_distance, previous_move, previous_family)
	current_move = str(moves[chosen_index]) if not moves.is_empty() else pattern
	if target != null and is_instance_valid(target) and move_family(current_move) == "ranged":
		var target_velocity := Vector2.ZERO
		if target is CharacterBody2D:
			target_velocity = (target as CharacterBody2D).velocity
		attack_committed_projectile_direction = projectile_aim_direction(global_position, target.global_position, target_velocity, projectile_speed_for_move(current_move))
		has_attack_committed_projectile_direction = true
	previous_move = current_move
	previous_family = move_family(current_move)
	timer = telegraph_duration_for_boss_pattern(pattern, current_move, phase)
	warning.visible = true
	warning.position = warning_offset_for_facing(facing)
	warning.scale = warning_scale_for_facing(attack_committed_facing, phase)
	visual.modulate = Color(1.0, 0.55, 0.25, 1.0)

func _update_telegraph_warning() -> void:
	# The wind-up is a readable commitment: movement after the warning begins
	# must not rotate the hitbox or make the attack track the player for free.
	facing = attack_committed_facing
	visual.scale.x = float(attack_committed_facing)
	warning.position = warning_offset_for_facing(attack_committed_facing)
	warning.scale = warning_scale_for_facing(attack_committed_facing, phase)

func _activate_attack() -> void:
	hit_targets.clear()
	if current_move == "skill_copy":
		skill_copy_action = copied_player_action if is_copy_memory_fresh(copied_player_action_age) else "melee"
		copied_player_action = ""
		copied_player_action_age = INF
		if skill_copy_action == "jump":
			velocity.y = -390.0
	if boss_id == "capless_king" and current_move == "bounce_slam":
		velocity = signature_vertical_impulse(velocity, boss_id, current_move)
	if boss_id == "forgeheart_twin" and current_move == "active_swap" and target != null and is_instance_valid(target):
		_spawn_mirror_afterimage()
		global_position = signature_swap_destination(boss_id, current_move, target.global_position, facing, phase)
		facing = -facing
		visual.scale.x = float(facing)
	if is_mirror_step_move(current_move) and target != null and is_instance_valid(target):
		_spawn_mirror_afterimage()
		global_position = mirror_step_destination(global_position, target.global_position, facing)
		facing = -facing
		visual.scale.x = float(facing)
	state = "attack"
	warning.visible = false
	visual.modulate = Color(1.0, 0.82, 0.52, 1.0) * phase_visual_tint(phase)
	timer = attack_duration_for_move(current_move, phase)
	var attack_size := Vector2(190, 90)
	var offset := 35.0
	match current_move:
		"two_part_sweep", "bone_sweep", "tail_sweep", "wide_sweep", "staff_sweep", "cutlass_arc":
			attack_size = Vector2(230, 100)
			offset = 65.0
		"wall_charge", "barricade_charge", "long_charge":
			attack_size = Vector2(270, 90)
			offset = 130.0
		"ember_lane", "lane_eruption", "sound_lane", "sound_lanes", "water_blade", "fragment_fan":
			attack_size = Vector2(330, 65)
			offset = 0.0
		"sound_ring", "paired_rings", "low_pulse", "high_pulse", "resonance_wave", "ground_pulse", "retreat_pulse":
			attack_size = Vector2(300, 170)
			offset = 0.0
		"arm_slam", "marked_stomp", "bounce_slam", "hammer_arc", "anchor_toss", "piston_strike":
			attack_size = Vector2(150, 155)
			offset = 75.0
		"seed_fan", "spore_arc", "petal_arc", "memory_orb", "line_projectile", "cap_projectile", "projectile_grid":
			attack_size = Vector2(145, 70)
			offset = 140.0
		"marked_dive", "dive_arc", "gust_cone":
			attack_size = Vector2(175, 145)
			offset = 70.0
		"falling_debris", "glass_columns", "shard_line", "bubble_column":
			attack_size = Vector2(210, 170)
			offset = 35.0
		"gear_sweep", "gear_roll", "conveyor_push":
			attack_size = Vector2(260, 100)
			offset = 0.0
		"echo_dash", "delayed_mirror", "mirror_step", "short_dash":
			attack_size = Vector2(185, 100)
			offset = 95.0
		"spore_orb", "true_echo", "decoy_echo", "memory_echo":
			attack_size = Vector2(120, 120)
			offset = 110.0
		"polarity_pull", "current_surge", "current_reverse", "cloud_gap", "crosswind":
			attack_size = Vector2(420, 155)
			offset = 0.0
		"trial_strike", "origin_melee", "measured_melee", "basic_melee":
			attack_size = Vector2(175, 100)
			offset = 65.0
	if attack_size == Vector2(190, 90):
		if current_move.contains("sweep") or current_move.contains("arc") or current_move.contains("melee") or current_move.contains("strike"):
			attack_size = Vector2(230, 105)
			offset = 65.0
		elif current_move.contains("charge") or current_move.contains("dash") or current_move.contains("dive") or current_move.contains("roll") or current_move.contains("burrow"):
			attack_size = Vector2(260, 90)
			offset = 125.0
		elif current_move.contains("pulse") or current_move.contains("ring") or current_move.contains("wave") or current_move.contains("lane") or current_move.contains("column") or current_move.contains("field"):
			attack_size = Vector2(300, 155)
			offset = 0.0
		elif current_move.contains("projectile") or current_move.contains("orb") or current_move.contains("fan") or current_move.contains("shard") or current_move.contains("echo"):
			attack_size = Vector2(140, 78)
			offset = 135.0
		elif current_move.contains("root") or current_move.contains("eruption") or current_move.contains("vent") or current_move.contains("stomp") or current_move.contains("piston"):
			attack_size = Vector2(220, 135)
			offset = 25.0
		elif current_move.contains("shift") or current_move.contains("mirror") or current_move.contains("swap") or current_move.contains("repeat"):
			attack_size = Vector2(190, 115)
			offset = 85.0
	if str(definition.pattern) in ["roots", "pulse", "resonance", "tide", "shards", "spores"]:
		timer = maxf(timer, 0.5)
	attack_size *= attack_reach_scale_for_phase(phase)
	var rectangle := attack_shape.shape as RectangleShape2D
	if rectangle != null: rectangle.size = attack_size
	attack_area.position = Vector2(float(facing) * offset, -4.0)
	match move_family(current_move):
		"ranged":
			_spawn_projectiles()
			attack_area.set_deferred("monitoring", false)
		"area":
			_spawn_area_hazards()
			attack_area.set_deferred("monitoring", false)
		_:
			# Signature follow-ups keep the boss's main attack while adding readable arena pressure.
			if (boss_id == "frozen_hour" and current_move == "ice_sweep") or (boss_id == "drowned_bell" and current_move == "current_drift"):
				_spawn_area_hazards()
			attack_area.set_deferred("monitoring", true)
	if (is_echo_repeat_move(current_move) or has_phase_followup(boss_id, current_move, phase)) and move_family(current_move) not in ["ranged", "area"]:
		var followup_delay := signature_followup_delay(boss_id, phase) if has_phase_followup(boss_id, current_move, phase) else echo_replay_delay(phase)
		echo_replay_timer = timer + followup_delay
		echo_replay_active = false
	if boss_id == "unmade_veyr" and current_move == "cooldown_feint" and target != null and is_instance_valid(target):
		_spawn_veyr_clones()
	elif signature_spawns_echo_decoys(boss_id, current_move) and target != null and is_instance_valid(target):
		_spawn_veyr_clones()

static func hazard_rotation_for_move(move_name: String) -> float:
	var move := move_name.to_lower()
	if move.contains("column") or move.contains("vertical") or move.contains("bubble"):
		return PI * 0.5
	return 0.0

static func hazard_spacing_for_move(move_name: String) -> float:
	var move := move_name.to_lower()
	if move.contains("lane") or move.contains("root") or move.contains("tendril"):
		return 150.0
	if move.contains("column") or move.contains("bubble"):
		return 105.0
	return 125.0

static func hazard_spacing_for_phase(move_name: String, phase_number: int) -> float:
	var phase_scale := minf(1.0 + float(maxi(0, phase_number - 1)) * 0.08, 1.24)
	return hazard_spacing_for_move(move_name) * phase_scale

static func signature_hazard_offset(boss_identifier: String, move_name: String, index: int, count: int, spacing: float) -> Vector2:
	if boss_identifier == "glasswing_matriarch" and move_name == "glass_columns" and count > 1:
		var centered_lane := float(index) - float(count - 1) * 0.5
		return Vector2(centered_lane * spacing * 0.35, centered_lane * 64.0)
	if boss_identifier == "silent_choir" and move_name == "silence_pillar" and count > 1:
		var centered_pillar := float(index) - float(count - 1) * 0.5
		var vertical_stagger := 54.0 if index % 2 == 0 else -54.0
		return Vector2(centered_pillar * spacing * 0.55, vertical_stagger)
	if boss_identifier == "fracture_twin" and move_name == "delayed_mirror" and count > 1:
		var centered_echo := float(index) - float(count - 1) * 0.5
		var vertical_echo := -38.0 if index % 2 == 0 else 38.0
		return Vector2(centered_echo * spacing * 0.72, vertical_echo)
	return hazard_offset_for_move(move_name, index, count, spacing)

static func hazard_offset_for_move(move_name: String, index: int, count: int, spacing: float) -> Vector2:
	if count <= 1:
		return Vector2.ZERO
	var move := move_name.to_lower()
	var centered_index := float(index) - float(count - 1) * 0.5
	if move == "lane_eruption":
		var vertical_offset := -32.0 if index % 2 == 0 else 32.0
		return Vector2(centered_index * spacing, vertical_offset)
	if _contains_any(move, ["root", "tendril", "spore"]):
		var vertical_step := 42.0 if index % 2 == 0 else -42.0
		return Vector2(centered_index * spacing, vertical_step)
	if _contains_any(move, ["shard", "debris", "falling"]):
		return Vector2(centered_index * spacing, absf(centered_index) * 24.0)
	if _contains_any(move, ["grid", "columns", "lanes", "eruption"]):
		return Vector2(centered_index * spacing, 0.0)
	return Vector2(centered_index * spacing, 0.0)

func _clear_active_boss_hazards() -> void:
	# Temporary combat objects are tagged with their owning boss. Keep cleanup
	# scoped to this encounter so simultaneous/adjacent encounters cannot cancel
	# each other's attacks.
	for hazard_node in get_tree().get_nodes_in_group("boss_hazards"):
		if is_instance_valid(hazard_node) and hazard_node.get("encounter_owner") == self and hazard_node.has_method("_finish_hazard"):
			hazard_node._finish_hazard()
	for echo_clone in get_tree().get_nodes_in_group("boss_echo_clones"):
		if is_instance_valid(echo_clone) and int(echo_clone.get_meta("boss_owner_instance_id", -1)) == get_instance_id():
			echo_clone.queue_free()
	for echo_effect in get_tree().get_nodes_in_group("boss_echo_effects"):
		if is_instance_valid(echo_effect) and int(echo_effect.get_meta("boss_owner_instance_id", -1)) == get_instance_id():
			echo_effect.queue_free()
	for projectile_node in get_tree().get_nodes_in_group("boss_projectiles"):
		if is_instance_valid(projectile_node) and projectile_node.get("source_boss") == self and projectile_node.has_method("_consume"):
			projectile_node._consume()

func _spawn_area_hazards() -> void:
	var hazard_count := hazard_count_for_move(current_move)
	var fallback_anchor := global_position + Vector2(float(facing) * 100.0, 42.0)
	if target != null and is_instance_valid(target):
		fallback_anchor = target.global_position + Vector2(0.0, 42.0)
	# Area attacks target the location shown when the warning began, not the
	# player's later position. Moving during the tell is a real dodge option.
	var hazard_anchor := area_hazard_anchor(attack_committed_target_position, fallback_anchor, has_attack_committed_target_position)
	var center_x := hazard_anchor.x
	var center_y := hazard_anchor.y
	var parent := get_tree().current_scene
	if parent == null:
		parent = get_tree().root
	for index in range(hazard_count):
		var hazard := BOSS_HAZARD_SCENE.instantiate() as BossHazard
		if hazard == null:
			continue
		hazard.configure_for_move(current_move)
		hazard.configure_encounter_owner(self)
		hazard.configure_for_phase(phase)
		hazard.configure_sequence(current_move, index)
		parent.add_child(hazard)
		hazard.rotation = hazard_rotation_for_move(current_move)
		var spacing := hazard_spacing_for_phase(current_move, phase)
		var arena_offset := signature_hazard_offset(boss_id, current_move, index, hazard_count, spacing)
		hazard.global_position = Vector2(center_x, center_y) + arena_offset

func _spawn_projectiles() -> void:
	var projectile_count := signature_projectile_count(boss_id, current_move)
	var base_direction := Vector2(float(facing), 0.0)
	if has_attack_committed_projectile_direction:
		base_direction = attack_committed_projectile_direction
	elif target != null and is_instance_valid(target):
		var target_velocity := Vector2.ZERO
		if target is CharacterBody2D:
			target_velocity = (target as CharacterBody2D).velocity
		base_direction = projectile_aim_direction(global_position, target.global_position, target_velocity, projectile_speed_for_move(current_move))
	var parent := get_tree().current_scene
	if parent == null:
		parent = get_tree().root
	for index in range(projectile_count):
		var projectile := BOSS_PROJECTILE_SCENE.instantiate() as BossProjectile
		if projectile == null:
			continue
		var spread_index := float(index) - float(projectile_count - 1) * 0.5
		projectile.direction = base_direction.rotated(spread_index * signature_projectile_spread(boss_id, current_move))
		projectile.speed = projectile_speed_for_move(current_move)
		projectile.configure_source(self)
		parent.add_child(projectile)
		var lane_offset := signature_projectile_offset(boss_id, current_move, index, projectile_count)
		projectile.global_position = projectile_spawn_position(global_position + Vector2(0.0, -18.0), base_direction, attack_committed_facing, lane_offset)
		if signature_projectile_returns(boss_id, current_move):
			projectile.configure_return_to(self, 1.05)

func _spawn_veyr_clones() -> void:
	var parent := get_tree().current_scene
	if parent == null:
		parent = get_tree().root
	var target_position := target.global_position
	var clone_positions := veyr_clone_positions(target_position, 2)
	for index in range(clone_positions.size()):
		var clone := Node2D.new()
		clone.add_to_group("boss_echo_clones")
		clone.set_meta("boss_owner_instance_id", get_instance_id())
		clone.z_index = 1
		parent.add_child(clone)
		clone.global_position = clone_positions[index]
		var side := -1.0 if index % 2 == 0 else 1.0
		var clone_visual := Polygon2D.new()
		clone_visual.polygon = visual.polygon
		clone_visual.color = Color(0.42, 0.88, 1.0, 0.48)
		clone_visual.scale = Vector2(-side, 1.0)
		clone.add_child(clone_visual)
		var clone_area := Area2D.new()
		clone_area.collision_layer = 0
		clone_area.collision_mask = 1
		clone_area.monitoring = false
		clone.add_child(clone_area)
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(76.0, 92.0)
		collision.shape = shape
		clone_area.add_child(collision)
		clone_area.body_entered.connect(func(body: Node2D) -> void:
			if body.is_in_group("player") and body.has_method("take_damage"):
				body.take_damage(1, clone.global_position)
		)
		var destination := veyr_clone_attack_destination(target_position, index)
		var tween := clone.create_tween()
		tween.tween_interval(0.34 + float(index) * 0.12)
		tween.tween_callback(func() -> void:
			if is_instance_valid(clone_area):
				clone_area.set_deferred("monitoring", true)
		)
		tween.tween_property(clone, "global_position", destination, 0.24)
		tween.tween_interval(0.16)
		tween.tween_callback(clone.queue_free)

func _spawn_mirror_afterimage() -> void:
	var parent := get_tree().current_scene
	if parent == null:
		parent = get_tree().root
	# The Fracture Twin leaves two delayed strike zones at its original position.
	# Veyr can dodge the teleport and then punish the echo's clearly marked burst.
	if boss_id == "fracture_twin" and current_move == "delayed_mirror":
		var hazard_count := hazard_count_for_move(current_move)
		for index in range(hazard_count):
			var hazard := BOSS_HAZARD_SCENE.instantiate() as BossHazard
			if hazard == null:
				continue
			hazard.configure_for_move(current_move)
			hazard.configure_encounter_owner(self)
			hazard.configure_for_phase(phase)
			hazard.configure_sequence(current_move, index)
			parent.add_child(hazard)
			var offset := signature_hazard_offset(boss_id, current_move, index, hazard_count, 125.0)
			hazard.global_position = global_position + offset
	var echo := Polygon2D.new()
	echo.add_to_group("boss_echo_effects")
	echo.set_meta("boss_owner_instance_id", get_instance_id())
	echo.polygon = visual.polygon
	echo.color = visual.color
	echo.color.a = 0.48
	echo.position = visual.position
	echo.rotation = visual.rotation
	echo.scale = visual.scale
	parent.add_child(echo)
	echo.global_position = global_position + visual.position
	var tween := create_tween()
	tween.tween_property(echo, "modulate:a", 0.0, 0.32)
	tween.tween_callback(echo.queue_free)

func _damage_overlapping_targets() -> void:
	for body in attack_area.get_overlapping_bodies():
		if not body.is_in_group("player") or not body.has_method("take_damage"):
			continue
		if not _register_target_hit(body.get_instance_id()):
			continue
		var damage := 2 if phase >= 2 and current_move.contains("slam") else 1
		body.take_damage(damage, global_position)
static func signature_attack_velocity(boss_identifier: String, move_name: String, facing_direction: int, move_speed: float) -> float:
	var direction := 1.0 if facing_direction >= 0 else -1.0
	if boss_identifier == "dune_cartographer" and move_name == "marked_burrow":
		return direction * move_speed * 2.35
	if boss_identifier == "mask_collector" and move_name == "short_dash":
		return direction * move_speed * 2.45
	if boss_identifier == "leviathan_lost_port" and move_name == "current_surge":
		return direction * move_speed * 1.75
	if boss_identifier == "drowned_bell" and move_name == "current_drift":
		return -direction * move_speed * 1.2
	if boss_identifier == "engine_regent" and move_name == "conveyor_push":
		return direction * move_speed * 0.9
	if boss_identifier == "frozen_hour" and move_name == "ice_sweep":
		return direction * move_speed * 0.85
	if boss_identifier == "white_ram" and move_name == "long_charge":
		return direction * move_speed * 2.15
	if boss_identifier == "ashen_warden" and move_name == "wall_charge":
		return direction * move_speed * 2.0
	return 0.0

static func signature_vertical_impulse(current_velocity: Vector2, boss_identifier: String, move_name: String, impulse: float = -420.0) -> Vector2:
	if boss_identifier == "capless_king" and move_name == "bounce_slam":
		return Vector2(current_velocity.x, minf(current_velocity.y, impulse))
	return current_velocity

static func signature_swap_destination(boss_identifier: String, move_name: String, target_position: Vector2, facing_direction: int, phase_number: int) -> Vector2:
	if boss_identifier != "forgeheart_twin" or move_name != "active_swap":
		return target_position
	var direction := 1.0 if facing_direction >= 0 else -1.0
	var distance := 135.0 + 20.0 * float(clampi(phase_number - 1, 0, 3))
	return target_position + Vector2(direction * distance, 0.0)

static func drowned_bell_undertow_strength(phase_number: int) -> float:
	return 170.0 + 55.0 * float(clampi(phase_number - 1, 0, 2))

static func drowned_bell_undertow_velocity(current_velocity: Vector2, target_x: float, boss_x: float, delta: float, phase_number: int = 1, resistance: float = 1.0) -> Vector2:
	var direction := signf(boss_x - target_x)
	if is_zero_approx(direction):
		return current_velocity
	var safe_resistance := clampf(resistance, 0.0, 1.0)
	var acceleration := (480.0 + 80.0 * float(clampi(phase_number - 1, 0, 2))) * safe_resistance
	var horizontal := move_toward(current_velocity.x, direction * drowned_bell_undertow_strength(phase_number) * safe_resistance, acceleration * maxf(delta, 0.0))
	return Vector2(horizontal, current_velocity.y)

static func reverse_current_velocity(current_velocity: Vector2, target_x: float, boss_x: float, current_strength: float = 220.0) -> Vector2:
	var direction := signf(target_x - boss_x)
	if is_zero_approx(direction):
		return current_velocity
	return Vector2(move_toward(current_velocity.x, direction * current_strength, current_strength), current_velocity.y)

static func polarity_pull_velocity(current_velocity: Vector2, target_x: float, boss_x: float, pull_strength: float = 260.0) -> Vector2:
	var direction := signf(boss_x - target_x)
	if is_zero_approx(direction):
		return current_velocity
	return Vector2(move_toward(current_velocity.x, direction * pull_strength, pull_strength), current_velocity.y)

static func crosswind_velocity(current_velocity: Vector2, target_x: float, boss_x: float, acceleration: float = 18.0, wind_speed: float = 300.0) -> Vector2:
	var direction := signf(target_x - boss_x)
	if is_zero_approx(direction):
		return current_velocity
	return Vector2(move_toward(current_velocity.x, direction * wind_speed, maxf(0.0, acceleration)), current_velocity.y)

static func flank_damage_multiplier(boss_facing: int, attack_direction: int) -> float:
	if boss_facing == 0 or attack_direction == 0:
		return 1.0
	return 1.22 if signi(boss_facing) == signi(attack_direction) else 1.0

static func incoming_damage_multiplier(boss_identifier: String, move_name: String, boss_state: String) -> float:
	if boss_state == "attack":
		if boss_identifier == "cinder_sovereign" and move_name == "heated_armor":
			return 0.6
		if boss_identifier == "ossuary_colossus" and move_name == "arm_slam":
			return 0.75
		if boss_identifier == "choir_hundred" and move_name == "silence_window":
			return 0.5
		if boss_identifier == "mask_collector" and move_name == "short_dash":
			return 0.45
		if boss_identifier == "furnace_remembers" and move_name == "cooled_core":
			return 0.35
	return 1.0

func _spawn_victory_memory_shard() -> void:
	var drop_parent := get_parent()
	if drop_parent == null:
		return
	var shard_scene := load("res://scenes/memory_shard.tscn") as PackedScene
	if shard_scene == null:
		push_warning("Memory Shard scene could not be loaded for boss victory reward.")
		return
	var shard := shard_scene.instantiate() as MemoryShard
	if shard == null:
		return
	drop_parent.add_child(shard)
	shard.global_position = global_position

func _spawn_victory_fragment_drop() -> void:
	if get_parent() == null:
		return
	var pickup_scene := load("res://scenes/fragment_pickup.tscn") as PackedScene
	if pickup_scene == null:
		push_warning("Fragment pickup scene could not be loaded for boss reward.")
		return
	var pickup := pickup_scene.instantiate() as FragmentPickup
	if pickup == null:
		return
	pickup.amount = 12
	get_parent().add_child(pickup)
	pickup.global_position = global_position

func take_damage(amount: int, attack_direction: int) -> void:
	if defeated_once or phase_transitioning or amount <= 0: return
	var applied_damage := maxi(1, int(floor(float(amount) * incoming_damage_multiplier(boss_id, current_move, state))))
	# The player's attack direction matching the boss facing means the hit came from behind.
	applied_damage = maxi(1, int(ceil(float(applied_damage) * flank_damage_multiplier(facing, attack_direction))))
	if vulnerability_timer > 0.0:
		var damage_multiplier := vulnerability_damage_multiplier()
		if parry_vulnerability_bonus:
			damage_multiplier *= parry_damage_multiplier()
		applied_damage = maxi(1, int(ceil(float(applied_damage) * damage_multiplier)))
	health = maxi(0, health - applied_damage)
	health_changed.emit(health, max_health)
	if health <= 0:
		defeated_once = true
		_clear_active_boss_hazards()
		_set_vulnerable(0.0)
		attack_area.set_deferred("monitoring", false)
		warning.visible = false
		# Persist the encounter completion before notifying region listeners.
		# If the game closes during the reward callback, loading the region will
		# still suppress this boss and restore its traversal ability.
		RegionProgression.mark_boss_defeated(boss_id)
		defeated.emit(boss_id, str(definition.reward))
		QuestManager.report_boss_defeated(boss_id)
		_spawn_victory_memory_shard()
		_spawn_victory_fragment_drop()
		queue_free()
		return
	var phase_count := int(definition.phases)
	var next_phase := mini(phase_count, 1 + int((1.0 - float(health) / float(max_health)) * float(phase_count)))
	if next_phase > phase:
		_clear_active_boss_hazards()
		phase = next_phase
		phase_transitioning = true
		_set_vulnerable(0.0)
		attack_index = 0
		previous_move = ""
		previous_family = ""
		hit_targets.clear()
		phase_changed.emit(phase)
		_play_phase_transition_effect()
		state = "recover"
		timer = 1.35
		attack_area.set_deferred("monitoring", false)
		warning.visible = false
		visual.modulate = Color(1.0, 0.72, 0.32, 1.0)
		var tween := create_tween()
		tween.tween_property(visual, "modulate", _phase_visual_color(), 0.55)

# Returns true only the first time a target is hit during the current attack.
func _register_target_hit(target_id: int) -> bool:
	if hit_targets.has(target_id):
		return false
	hit_targets[target_id] = true
	return true
