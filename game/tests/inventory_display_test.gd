extends SceneTree

const PLAYER_SCRIPT := preload("res://scripts/player.gd")

func _initialize() -> void:
	var empty_lines: PackedStringArray = PLAYER_SCRIPT.inventory_display_lines(0, {}, [])
	assert(empty_lines[0] == "INVENTÁRIO", "Inventory panel must have a clear title.")
	assert(empty_lines.has("Fragmentos: 0"), "Inventory must show the current currency.")
	assert(empty_lines.has("Nenhuma relíquia encontrada."), "Empty inventory must explain that no relics have been found.")

	var owned := {
		"ashen_seal": 2,
		"living_sap": 1,
		"zero_quantity": 0
	}
	var lines: PackedStringArray = PLAYER_SCRIPT.inventory_display_lines(145, owned, ["Asa de Retorno", "Maré Reversa"], 4, 6, 1, 2)
	assert(lines.has("Fragmentos: 145"), "Inventory must show the saved currency total.")
	assert(lines.has("Vida: 4/6"), "Inventory must show the current health state.")
	assert(lines.has("Essência: 1/2"), "Inventory must show available healing charges.")
	assert(lines.has("Ashen seal  ×2"), "Inventory must display item names and stack quantities.")
	assert(lines.has("Living sap  ×1"), "Inventory must list every positive item stack.")
	assert(not lines.has("Zero quantity  ×0"), "Empty stacks must not clutter the inventory.")
	assert(lines.find("Ashen seal  ×2") < lines.find("Living sap  ×1"), "Inventory entries must have a stable sorted order.")
	assert(lines.has("HABILIDADES"), "Inventory must include a traversal ability section.")
	assert(lines.has("Forest seed  ×1") == false, "Inventory display helper must not invent relics absent from the owned-item data.")
	assert(lines.has("✦ Asa de Retorno") and lines.has("✦ Maré Reversa"), "Inventory must list unlocked abilities.")
	assert(lines.find("✦ Asa de Retorno") < lines.find("✦ Maré Reversa"), "Abilities must have a stable sorted order.")

	print("PASS: inventory shows currency, sorted relic stacks, and a useful empty state.")
	quit(0)
