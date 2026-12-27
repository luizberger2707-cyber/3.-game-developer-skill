extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/eternal_volcano.tscn") as PackedScene
	assert(packed != null, "Eternal Volcano scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var vent := region.get_node_or_null("CalderaVent") as LavaVent
	assert(vent != null, "Volcano must contain a timed lava vent")
	assert(not vent.armed, "Vent should begin dormant")
	assert(vent.warning_duration > 0.0 and vent.eruption_duration > 0.0,
		"Vent needs readable warning and active phases")
	assert(vent.get_node_or_null("CollisionShape2D") != null)
	assert(vent.get_node_or_null("Visual") != null)

	var player := region.get_node("Player") as VeyrController
	assert(player != null)
	player.health = player.max_health
	player.invulnerability_timer = 0.0
	var initial_health := player.health
	vent.activate()
	await physics_frame
	assert(vent.armed and vent.monitoring, "Activation must arm the damage zone")
	vent._on_body_entered(player)
	assert(player.health == initial_health - vent.damage,
		"Active lava vent should damage the player")
	var after_hit := player.health
	vent._on_body_entered(player)
	assert(player.health == after_hit, "One eruption must not hit the same player repeatedly")
	player.health = initial_health
	vent.damaged_targets.clear()
	RegionProgression.unlocked_abilities.append("Núcleo Térmico")
	vent._on_body_entered(player)
	assert(player.health == initial_health, "Thermal Core must protect Veyr from lava vent damage")
	RegionProgression.unlocked_abilities.erase("Núcleo Térmico")
	vent._set_phase(LavaVent.VentPhase.DORMANT)
	assert(not vent.armed, "Dormant phase must disarm the hitbox")

	print("PASS: Eternal Volcano vent telegraphs, erupts, respects Thermal Core, and returns to dormant.")
	quit(0)
