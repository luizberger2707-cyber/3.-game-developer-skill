extends StaticBody2D
class_name AncientSealGate

enum GatePhase { SEALED, UNSEALING, OPEN, RESEALING }

@export var sealed_duration: float = 3.0
@export var transition_duration: float = 0.35
@export var open_duration: float = 1.8

var phase: GatePhase = GatePhase.SEALED
var phase_timer: float = 0.0
var occupants: Array[Node2D] = []

@onready var visual: Polygon2D = $Visual
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	$OccupancyArea.body_entered.connect(_on_occupancy_body_entered)
	$OccupancyArea.body_exited.connect(_on_occupancy_body_exited)
	_set_phase(GatePhase.SEALED)

func _physics_process(delta: float) -> void:
	phase_timer += delta
	match phase:
		GatePhase.SEALED:
			if phase_timer >= sealed_duration:
				_set_phase(GatePhase.UNSEALING)
		GatePhase.UNSEALING:
			if phase_timer >= transition_duration:
				_set_phase(GatePhase.OPEN)
		GatePhase.OPEN:
			if phase_timer >= open_duration:
				_set_phase(GatePhase.RESEALING)
		GatePhase.RESEALING:
			if phase_timer >= transition_duration and occupants.is_empty():
				_set_phase(GatePhase.SEALED)

func _set_phase(next_phase: GatePhase) -> void:
	phase = next_phase
	phase_timer = 0.0
	var passable := phase == GatePhase.OPEN or phase == GatePhase.RESEALING
	collision.set_deferred("disabled", passable)
	collision_layer = 0 if passable else 1
	match phase:
		GatePhase.SEALED:
			visual.color = Color(0.9, 0.58, 0.22, 0.95)
		GatePhase.UNSEALING:
			visual.color = Color(1.0, 0.82, 0.48, 0.55)
		GatePhase.OPEN:
			visual.color = Color(0.95, 0.9, 0.68, 0.12)
		GatePhase.RESEALING:
			visual.color = Color(1.0, 0.82, 0.48, 0.55)

func set_phase_for_test(next_phase: GatePhase) -> void:
	_set_phase(next_phase)

func _on_occupancy_body_entered(body: Node2D) -> void:
	if body is VeyrController and not occupants.has(body):
		occupants.append(body)

func _on_occupancy_body_exited(body: Node2D) -> void:
	occupants.erase(body)
