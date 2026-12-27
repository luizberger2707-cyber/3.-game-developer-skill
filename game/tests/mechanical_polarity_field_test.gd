extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/mechanical_empire.tscn") as PackedScene
	assert(packed != null, "Mechanical Empire scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var field := region.get_node_or_null("PolarityField") as PolarityField
	assert(field != null, "Mechanical Empire needs its polarity field")
	assert(field.monitoring and field.get_node_or_null("CollisionShape2D") != null)
	assert(field.phase_duration > 0.0 and field.push_speed > 0.0)
	var player := region.get_node("Player") as CharacterBody2D
	assert(player != null)
	player.velocity = Vector2.ZERO
	field.set_phase_for_test(PolarityField.FieldPhase.ATTRACT_RIGHT)
	field._apply_field(player, 0.25)
	assert(player.velocity.x > 0.0 and player.velocity.x <= field.push_speed)
	player.velocity = Vector2.ZERO
	field.set_phase_for_test(PolarityField.FieldPhase.ATTRACT_LEFT)
	field._apply_field(player, 0.25)
	assert(player.velocity.x < 0.0 and player.velocity.x >= -field.push_speed)
	player.velocity = Vector2.ZERO
	field.set_phase_for_test(PolarityField.FieldPhase.NEUTRAL)
	field._apply_field(player, 0.25)
	assert(is_zero_approx(player.velocity.x), "Neutral phase must not add force")
	var other := CharacterBody2D.new()
	root.add_child(other)
	field.set_phase_for_test(PolarityField.FieldPhase.ATTRACT_RIGHT)
	field._apply_field(other, 0.25)
	assert(is_zero_approx(other.velocity.x), "Field must only affect Veyr")

	print("PASS: Mechanical Empire polarity field alternates direction and has a neutral phase.")
	quit(0)
