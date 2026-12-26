extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var progression: Node = root.get_node("RegionProgression")
	assert(progression.region_exists("ashen"))
	assert(progression.region_exists("emerald_forest"))
	assert(not progression.region_exists("not_a_region"))
	assert(progression.current_region == "ashen")
	assert(progression.can_travel("ashen", "emerald_forest"), "Starting Impulso should open the forest route")
	assert(not progression.can_travel("emerald_forest", "sunken_abyss"), "The forest exit must remain gated")
	assert(progression.unlock_ability("Gancho de Esporos"))
	assert(progression.can_travel("emerald_forest", "sunken_abyss"))
	assert(not progression.unlock_ability("Gancho de Esporos"), "Abilities must not be duplicated")
	assert(not progression.can_travel("ashen", "sunken_abyss"), "Travel must follow an explicit graph edge")
	assert(progression.travel_to("emerald_forest"))
	assert(progression.current_region == "emerald_forest")
	assert(progression.has_visited("ashen"))
	assert(progression.has_visited("emerald_forest"))
	assert(not progression.travel_to("ancient_throne"), "Locked or non-adjacent travel must fail")
	print("PASS: region manifest lookup, ability gates, explicit adjacency, visited regions and persistent progression API.")
	quit(0)
