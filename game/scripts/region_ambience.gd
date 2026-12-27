extends Node2D
## Lightweight, deterministic atmospheric effects that follow the camera target.
## Every biome has its own particle language; this is visual ambience, not gameplay collision.
@export var region_id: String = "ashen"
@export var follow_target: Node2D
@export_range(12, 180, 1) var particle_count: int = 72
var particles: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var elapsed: float = 0.0
var viewport_half := Vector2(640.0, 360.0)

const BIOME := {
	"ashen": {"color": Color(0.95, 0.39, 0.17, 0.55), "accent": Color(1.0, 0.68, 0.32, 0.28), "kind": "ember"},
	"emerald_forest": {"color": Color(0.35, 0.95, 0.55, 0.42), "accent": Color(0.75, 1.0, 0.48, 0.25), "kind": "leaf"},
	"sunken_abyss": {"color": Color(0.35, 0.83, 1.0, 0.42), "accent": Color(0.12, 0.52, 0.83, 0.3), "kind": "bubble"},
	"bone_desert": {"color": Color(1.0, 0.77, 0.43, 0.48), "accent": Color(0.87, 0.59, 0.3, 0.3), "kind": "sand"},
	"sky_city": {"color": Color(0.74, 0.89, 1.0, 0.48), "accent": Color(0.55, 0.75, 1.0, 0.3), "kind": "cloud"},
	"frozen_mountains": {"color": Color(0.76, 0.93, 1.0, 0.58), "accent": Color(0.42, 0.72, 1.0, 0.28), "kind": "snow"},
	"eternal_volcano": {"color": Color(1.0, 0.31, 0.08, 0.62), "accent": Color(1.0, 0.67, 0.16, 0.3), "kind": "ember"},
	"cursed_swamp": {"color": Color(0.66, 0.91, 0.39, 0.48), "accent": Color(0.31, 0.72, 0.35, 0.28), "kind": "wisp"},
	"mushroom_kingdom": {"color": Color(0.91, 0.65, 1.0, 0.5), "accent": Color(0.47, 0.87, 0.93, 0.3), "kind": "spore"},
	"forgotten_cathedral": {"color": Color(0.88, 0.79, 0.59, 0.38), "accent": Color(0.63, 0.75, 0.91, 0.24), "kind": "dust"},
	"soul_garden": {"color": Color(1.0, 0.66, 0.83, 0.5), "accent": Color(0.63, 0.78, 1.0, 0.3), "kind": "petal"},
	"mechanical_empire": {"color": Color(0.47, 0.92, 0.9, 0.45), "accent": Color(1.0, 0.67, 0.29, 0.28), "kind": "spark"},
	"lost_ocean": {"color": Color(0.34, 0.86, 1.0, 0.44), "accent": Color(0.36, 0.6, 1.0, 0.28), "kind": "bubble"},
	"fractured_dimension": {"color": Color(0.85, 0.62, 1.0, 0.55), "accent": Color(0.49, 0.86, 1.0, 0.3), "kind": "shard"},
	"ancient_throne": {"color": Color(1.0, 0.81, 0.49, 0.45), "accent": Color(0.83, 0.66, 1.0, 0.28), "kind": "dust"}
}

func _ready() -> void:
	z_index = -7
	viewport_half = get_viewport_rect().size * 0.5
	rng.seed = region_id.hash()
	for index in range(particle_count):
		particles.append(_new_particle(true))
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	if is_instance_valid(follow_target):
		global_position = follow_target.global_position
	viewport_half = get_viewport_rect().size * 0.5
	var kind := str(BIOME.get(region_id, BIOME["ashen"])["kind"])
	for particle in particles:
		var velocity: Vector2 = particle["velocity"]
		if kind == "bubble":
			velocity.x += sin(elapsed * 1.7 + float(particle["phase"])) * 3.0 * delta
		elif kind == "sand" or kind == "cloud":
			velocity.y += sin(elapsed + float(particle["phase"])) * 2.0 * delta
		elif kind == "wisp" or kind == "spore":
			velocity.x += sin(elapsed * 1.3 + float(particle["phase"])) * 5.0 * delta
		particle["velocity"] = velocity
		particle["position"] = (particle["position"] as Vector2) + velocity * delta
		var point: Vector2 = particle["position"]
		if point.x < -viewport_half.x - 24.0: point.x = viewport_half.x + 24.0
		if point.x > viewport_half.x + 24.0: point.x = -viewport_half.x - 24.0
		if point.y < -viewport_half.y - 24.0: point.y = viewport_half.y + 24.0
		if point.y > viewport_half.y + 24.0: point.y = -viewport_half.y - 24.0
		particle["position"] = point
	queue_redraw()

func _new_particle(random_position: bool) -> Dictionary:
	var point := Vector2(
		rng.randf_range(-viewport_half.x, viewport_half.x),
		randf_range(-viewport_half.y, viewport_half.y)
	) if random_position else Vector2.ZERO
	var kind := str(BIOME.get(region_id, BIOME["ashen"])["kind"])
	var velocity := Vector2(randf_range(-8.0, 8.0), randf_range(-12.0, -3.0))
	match kind:
		"ember", "spark": velocity = Vector2(randf_range(-10.0, 10.0), randf_range(-34.0, -12.0))
		"sand", "cloud": velocity = Vector2(randf_range(12.0, 30.0), randf_range(-2.0, 2.0))
		"snow", "leaf", "petal": velocity = Vector2(randf_range(-13.0, 13.0), randf_range(10.0, 25.0))
		"bubble": velocity = Vector2(randf_range(-5.0, 5.0), randf_range(-24.0, -9.0))
		"shard": velocity = Vector2(randf_range(-18.0, 18.0), randf_range(-12.0, 12.0))
	return {"position": point, "velocity": velocity, "radius": randf_range(1.2, 3.8), "phase": randf_range(0.0, TAU), "rotation": randf_range(0.0, TAU)}

func _draw() -> void:
	var palette: Dictionary = BIOME.get(region_id, BIOME["ashen"])
	var primary: Color = palette["color"]
	var accent: Color = palette["accent"]
	var kind := str(palette["kind"])
	# Soft, sparse light shafts give the scene depth without hiding platforms.
	for index in range(5):
		var x := -viewport_half.x + float(index) * viewport_half.x * 0.5
		draw_line(Vector2(x, -viewport_half.y), Vector2(x + 95.0, viewport_half.y), Color(accent.r, accent.g, accent.b, 0.055), 18.0, true)
	for particle in particles:
		var point: Vector2 = particle["position"]
		var radius: float = particle["radius"]
		var phase: float = particle["phase"]
		var tint := primary
		match kind:
			"bubble":
				draw_arc(point, radius * 1.8, 0.0, TAU, 12, tint, 1.2, true)
				draw_circle(point + Vector2(-radius * 0.45, -radius * 0.5), radius * 0.35, accent)
			"leaf", "petal":
				var sway := sin(elapsed + phase) * radius * 1.4
				draw_colored_polygon(PackedVector2Array([point + Vector2(-radius, 0), point + Vector2(sway, -radius * 1.8), point + Vector2(radius, 0), point + Vector2(sway, radius * 1.8)]), tint)
			"shard":
				draw_colored_polygon(PackedVector2Array([point + Vector2(0, -radius * 2.2), point + Vector2(radius, 0), point + Vector2(0, radius * 2.2), point + Vector2(-radius, 0)]), tint)
			"spark":
				draw_line(point + Vector2(-radius * 2.0, 0), point + Vector2(radius * 2.0, 0), tint, 1.5, true)
				draw_line(point + Vector2(0, -radius * 2.0), point + Vector2(0, radius * 2.0), tint, 1.5, true)
			_:
				draw_circle(point, radius, tint)
				if kind == "ember" or kind == "wisp":
					draw_circle(point, radius * 2.5, Color(tint.r, tint.g, tint.b, 0.08))
