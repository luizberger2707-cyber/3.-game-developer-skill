extends Area2D
class_name CheckpointShrine
signal activated(spawn_position: Vector2)

const SPAWN_OFFSET := Vector2(0, -42)
const ACTIVE_COLOR := Color(0.35, 0.9, 0.78, 1)
const INACTIVE_COLOR := Color(0.25, 0.55, 0.6, 1)

var active: bool = false
const HEAL_CHARGE_COST := 8
var player_inside: VeyrController

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	$Prompt.visible = false
	active = matches_saved_checkpoint(global_position, RegionProgression.has_checkpoint, RegionProgression.checkpoint_position)
	_update_visual()

func _process(_delta: float) -> void:
	if player_inside == null or not is_instance_valid(player_inside):
		$Prompt.visible = false
		return
	$Prompt.visible = true
	if player_inside.heal_charges >= player_inside.max_heal_charges:
		$Prompt.text = "ESSÊNCIA COMPLETA"
	elif not can_purchase_heal_charge(QuestManager.currency, player_inside.heal_charges, player_inside.max_heal_charges):
		$Prompt.text = "E — ESSÊNCIA (+1) • %d/%d FRAGMENTOS" % [QuestManager.currency, HEAL_CHARGE_COST]
	else:
		$Prompt.text = "E — COMPRAR ESSÊNCIA (+1) • %d FRAGMENTOS" % HEAL_CHARGE_COST
		if Input.is_action_just_pressed("interact") and purchase_heal_charge(player_inside):
			$Prompt.text = "ESSÊNCIA RESTAURADA!"

func purchase_heal_charge(player: VeyrController) -> bool:
	if player == null or not can_purchase_heal_charge(QuestManager.currency, player.heal_charges, player.max_heal_charges):
		return false
	if not QuestManager.spend_currency(HEAL_CHARGE_COST):
		return false
	player.add_heal_charge()
	# Currency is saved by spend_currency(); persist the matching player snapshot
	# too, otherwise a reload refunds neither the fragments nor the purchased charge.
	RegionProgression.capture_player_snapshot(player)
	return true

static func can_purchase_heal_charge(currency_total: int, current_charges: int, maximum_charges: int, cost: int = HEAL_CHARGE_COST) -> bool:
	return cost > 0 and currency_total >= cost and maximum_charges > 0 and current_charges < maximum_charges

static func matches_saved_checkpoint(shrine_position: Vector2, has_checkpoint: bool, saved_position: Vector2) -> bool:
	return has_checkpoint and saved_position.distance_squared_to(shrine_position + SPAWN_OFFSET) <= 1.0

func _update_visual() -> void:
	visual.color = ACTIVE_COLOR if active else INACTIVE_COLOR

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or not (body is VeyrController):
		return
	player_inside = body
	if active:
		return
	active = true
	activated.emit(global_position + SPAWN_OFFSET)
	_update_visual()

func _on_body_exited(body: Node2D) -> void:
	if body == player_inside:
		player_inside = null
