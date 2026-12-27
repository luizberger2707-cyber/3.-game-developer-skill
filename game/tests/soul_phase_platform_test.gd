extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/regions/soul_garden.tscn") as PackedScene
	assert(packed != null, "Soul Garden scene must load")
	var region := packed.instantiate()
	root.add_child(region)
	await physics_frame

	var platform := region.get_node_or_null("SoulPhasePlatform") as SoulPhasePlatform
	assert(platform != null, "Soul Garden needs its shifting spirit platform")
	assert(platform.present_duration > 0.0 and platform.absent_duration > 0.0)
	assert(platform.collision_layer == 1 and not platform.collision.disabled,
		"Present platform must be solid")
	platform.set_phase_for_test(SoulPhasePlatform.Phase.FADING)
	assert(platform.collision_layer == 1, "Fading platform remains solid briefly")
	platform.set_phase_for_test(SoulPhasePlatform.Phase.ABSENT)
	await physics_frame
	assert(platform.collision_layer == 0 and platform.collision.disabled,
		"Absent platform must not collide")
	platform.set_phase_for_test(SoulPhasePlatform.Phase.RETURNING)
	assert(platform.collision_layer == 0, "Returning platform appears before becoming solid")
	platform.set_phase_for_test(SoulPhasePlatform.Phase.PRESENT)
	await physics_frame
	assert(platform.collision_layer == 1 and not platform.collision.disabled,
		"Present platform must restore collision")

	print("PASS: Soul Garden spirit platform cycles visibility and collision safely.")
	quit(0)
