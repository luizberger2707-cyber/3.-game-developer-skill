extends CharacterBody2D
class_name FracturedBoss
signal health_changed(current: int, maximum: int)
signal phase_changed(phase: int)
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
var target: Node2D
var defeated_once: bool = false
var attack_cooldown: float = 0.0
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
	visual.modulate = Color.from_hsv(float(BossRoster.all_ids().find(boss_id)) / 40.0, 0.48, 0.9)
	warning.visible = false
	attack_area.monitoring = false
	attack_shape.shape = attack_shape.shape.duplicate()
	health_changed.emit(health, health)
func _physics_process(delta: float) -> void:
	if defeated_once or definition.is_empty(): return
	if not is_on_floor(): velocity.y = minf(velocity.y + gravity * delta, 900.0)
	else: velocity.y = 0.0
	if target == null or not is_instance_valid(target):
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty(): target = players[0]
	timer -= delta
	attack_cooldown = maxf(attack_cooldown - delta, 0.0)
	match state:
		"idle":
			velocity.x = move_toward(velocity.x, 0.0, 950.0 * delta)
			if target and attack_cooldown <= 0.0 and global_position.distance_to(target.global_position) < 560.0:
				_begin_telegraph()
		"tell":
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			if target and is_instance_valid(target):
				facing = 1 if target.global_position.x > global_position.x else -1
				visual.scale.x = facing
			if timer <= 0.0: _activate_attack()
		"attack":
			var speed := float(definition.speed) * (1.0 + 0.12 * float(phase - 1))
			match str(definition.pattern):
				"charge","dive","burrow","mirror": velocity.x = facing * speed * 1.65
				"slam","vent","roots","gears","bounce": velocity.x = facing * speed * 0.35
				_: velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
			_damage_overlapping_targets()
			if timer <= 0.0:
				attack_area.set_deferred("monitoring", false)
				state = "recover"
				timer = 0.95 if phase == 1 else 0.78
				velocity.x = 0.0
				visual.modulate = Color.WHITE
		"recover":
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
			if timer <= 0.0:
				state = "idle"
				attack_cooldown = maxf(0.35, 1.05 - 0.12 * float(phase - 1))
				attack_area.set_deferred("monitoring", false)
	move_and_slide()
func _begin_telegraph() -> void:
	state = "tell"
	var pattern := str(definition.pattern)
	timer = 0.72 if phase == 1 else 0.58
	if pattern in ["pulse","resonance","tide","shards"]: timer = 0.9
	warning.visible = true
	warning.scale = Vector2(1.0 + float(phase - 1) * 0.2, 1.0)
	visual.modulate = Color(1.0, 0.55, 0.25, 1.0)
func _activate_attack() -> void:
	state = "attack"
	warning.visible = false
	visual.modulate = Color(1.0, 0.82, 0.52, 1.0)
	var pattern := str(definition.pattern)
	timer = 0.38 if pattern in ["charge","dive","burrow","mirror"] else 0.52
	var attack_size := Vector2(190, 90)
	var offset := 35.0
	match pattern:
		"charge":
			attack_size = Vector2(240, 92)
			offset = 120.0
		"dive":
			attack_size = Vector2(150, 140)
			offset = 70.0
		"burrow":
			attack_size = Vector2(260, 70)
			offset = 0.0
		"roots":
			attack_size = Vector2(300, 58)
			offset = 0.0
		"pulse", "resonance":
			attack_size = Vector2(280, 180)
			offset = 0.0
		"tide", "shards":
			attack_size = Vector2(320, 86)
			offset = 0.0
		"slam", "vent", "bounce":
			attack_size = Vector2(150, 150)
			offset = 65.0
		"projectile":
			attack_size = Vector2(100, 64)
			offset = 150.0
		"gears":
			attack_size = Vector2(210, 120)
			offset = 65.0
		"mirror", "echo":
			attack_size = Vector2(170, 105)
			offset = 90.0
		"linked", "stance":
			attack_size = Vector2(175, 110)
			offset = 55.0
		"trial", "regent":
			attack_size = Vector2(250, 130)
			offset = 25.0
	if phase >= 2:
		attack_size *= 1.12
	var rectangle := attack_shape.shape as RectangleShape2D
	if rectangle != null: rectangle.size = attack_size
	attack_area.position = Vector2(float(facing) * offset, -4.0)
	attack_area.set_deferred("monitoring", true)
func _damage_overlapping_targets() -> void:
	for body in attack_area.get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("take_damage"):
			body.take_damage(2 if phase >= 2 and str(definition.pattern) in ["slam","regent"] else 1, global_position)
func take_damage(amount: int, attack_direction: int) -> void:
	if defeated_once or amount <= 0: return
	health = maxi(0, health - amount)
	health_changed.emit(health, int(definition.hp))
	if health <= 0:
		defeated_once = true
		attack_area.set_deferred("monitoring", false)
		warning.visible = false
		defeated.emit(boss_id, str(definition.reward))
		queue_free()
		return
	var phase_count := int(definition.phases)
	var next_phase := mini(phase_count, 1 + int((1.0 - float(health) / float(definition.hp)) * float(phase_count)))
	if next_phase > phase:
		phase = next_phase
		phase_changed.emit(phase)
		state = "recover"
		timer = 1.35
		attack_area.set_deferred("monitoring", false)
		warning.visible = false
		visual.modulate = Color(1.0, 0.72, 0.32, 1.0)
		var tween := create_tween()
		tween.tween_property(visual, "modulate", Color.WHITE, 0.55)
