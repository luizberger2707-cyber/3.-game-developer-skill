extends Node2D
class_name BossEncounterSpawner
signal boss_health_changed(current: int, maximum: int)
signal boss_phase_changed(phase: int)
signal boss_defeated(boss_id: String, reward: String)
@export var boss_id: String = "ashen_warden"
@export var spawn_offset: Vector2 = Vector2.ZERO
var boss: FracturedBoss
func _ready() -> void:
	if RegionProgression.is_boss_defeated(boss_id):
		return
	var path := "res://scenes/bosses/%s.tscn" % boss_id
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("Missing boss scene: " + path)
		return
	boss = packed.instantiate()
	boss.position = spawn_offset
	# Subscribe before entering the tree: FracturedBoss emits its initial health
	# from _ready(), so connecting after add_child() silently loses the first HUD update.
	boss.health_changed.connect(func(current: int, maximum: int) -> void: boss_health_changed.emit(current, maximum))
	boss.phase_changed.connect(func(current_phase: int) -> void: boss_phase_changed.emit(current_phase))
	boss.defeated.connect(func(id: String, reward: String) -> void: boss_defeated.emit(id, reward))
	add_child(boss)
