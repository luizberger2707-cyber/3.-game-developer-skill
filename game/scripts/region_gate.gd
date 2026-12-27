extends Area2D
class_name RegionGate

@export var destination_region: String = "emerald_forest"
@export_file("*.tscn") var destination_scene: String = "res://scenes/regions/emerald_forest.tscn"
@export var destination_spawn: Vector2 = Vector2(-900, 250)
@export var locked_hint: String = "habilidade necessária"

var player_inside: VeyrController
@onready var prompt: Label = $Prompt

static func locked_gate_prompt(gate: String, fallback_hint: String = "habilidade necessária") -> String:
	var requirements := PackedStringArray()
	for requirement in gate.split("/"):
		var ability := str(requirement).strip_edges()
		if not ability.is_empty():
			requirements.append(ability)
	if requirements.is_empty():
		return "PASSAGEM SELADA — " + fallback_hint
	if requirements.size() == 1:
		return "PASSAGEM SELADA — FALTA: " + requirements[0]
	return "PASSAGEM SELADA — FALTA UMA DESTAS: " + " OU ".join(requirements)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	prompt.visible = false

func _process(_delta: float) -> void:
	if player_inside == null or not is_instance_valid(player_inside):
		prompt.visible = false
		return
	prompt.visible = true
	var destination: Dictionary = RegionProgression.region_data(destination_region)
	var destination_name := str(destination.get("name", destination_region))
	if RegionProgression.can_travel(RegionProgression.current_region, destination_region):
		prompt.text = "E — viajar para " + destination_name
		if Input.is_action_just_pressed("interact"):
			_travel()
	else:
		var gate := RegionProgression.gate_for_route(RegionProgression.current_region, destination_region)
		prompt.text = locked_gate_prompt(gate, locked_hint)

func _travel() -> void:
	if not ResourceLoader.exists(destination_scene):
		prompt.text = "CAMINHO AINDA NÃO DISPONÍVEL"
		push_warning("Region scene is not built yet: " + destination_scene)
		return
	var previous_region := RegionProgression.current_region
	var destination_was_visited := RegionProgression.has_visited(destination_region)
	RegionProgression.capture_player_state(player_inside, destination_spawn)
	if not RegionProgression.travel_to(destination_region):
		return
	var error := get_tree().change_scene_to_file(destination_scene)
	if error != OK:
		RegionProgression.rollback_failed_travel(previous_region, destination_region, destination_was_visited)
		prompt.text = "NÃO FOI POSSÍVEL ABRIR A PASSAGEM"
		push_error("Could not enter region %s (error %s)." % [destination_region, error])

func _on_body_entered(body: Node2D) -> void:
	if body is VeyrController:
		player_inside = body

func _on_body_exited(body: Node2D) -> void:
	if body == player_inside:
		player_inside = null
