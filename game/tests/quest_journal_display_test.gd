extends SceneTree

const PLAYER_SCRIPT := preload("res://scripts/player.gd")

func _initialize() -> void:
	var lines := PLAYER_SCRIPT.quest_reward_display_lines({
		"currency": 40,
		"items": ["forest_seed", "secret_atlas"],
		"abilities": ["Gancho de Esporos"]
	})
	assert(lines == PackedStringArray([
		"Recompensa: +40 fragmentos",
		"Relíquia: Forest seed",
		"Relíquia: Secret atlas",
		"Habilidade: Gancho de Esporos"
	]), "The quest journal should explain every reward category in readable language.")

	var ability_only := PLAYER_SCRIPT.quest_reward_display_lines({"abilities": ["Asa de Retorno"]})
	assert(ability_only == PackedStringArray(["Habilidade: Asa de Retorno"]),
		"Ability-only rewards should remain visible without inventing currency or relics.")

	var empty_reward := PLAYER_SCRIPT.quest_reward_display_lines({})
	assert(empty_reward == PackedStringArray(["Recompensa: nenhuma registrada."]),
		"An empty reward should have a clear fallback rather than a blank journal section.")

	var invalid_values := PLAYER_SCRIPT.quest_reward_display_lines({
		"currency": -20,
		"items": ["", "  "],
		"abilities": [""]
	})
	assert(invalid_values == PackedStringArray(["Recompensa: nenhuma registrada."]),
		"Invalid or empty reward entries must not appear in the journal.")

	print("PASS: quest journal reward descriptions cover currency, relics, abilities and empty data.")
	quit(0)
