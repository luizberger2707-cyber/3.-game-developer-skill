extends SceneTree

const STORY_NPC_SCRIPT := preload("res://scripts/story_npc.gd")

func _initialize() -> void:
	var definition := {
		"name": "A Chave das Cinzas",
		"description": "Encontre os sinais esquecidos.",
		"objectives": [
			{"id": "marks", "required": 3, "description": "Encontre três marcas"}
		],
		"reward": {
			"currency": 45,
			"items": ["ash_key"],
			"abilities": ["Impulso"]
		}
	}
	var active_state := {
		"status": "active",
		"objectives": {
			"marks": {
				"current": 2,
				"required": 3,
				"description": "Encontre três marcas"
			}
		}
	}
	var active_lines: PackedStringArray = STORY_NPC_SCRIPT.quest_summary_lines(definition, active_state)
	assert(active_lines.has("MISSÃO: A Chave das Cinzas"), "NPC dialogue should identify the active quest.")
	assert(active_lines.has("Encontre os sinais esquecidos."), "NPC dialogue should preserve the quest's story context.")
	assert(active_lines.has("• Encontre três marcas (2/3)"), "NPC dialogue should show exact objective progress.")
	assert(active_lines.has("RECOMPENSA: 45 fragmentos"), "NPC dialogue should preview fragment rewards.")
	assert(active_lines.has("Relíquia: Ash key"), "NPC dialogue should preview relic rewards.")
	assert(active_lines.has("Habilidade: Impulso"), "NPC dialogue should preview ability rewards.")

	var ready_lines: PackedStringArray = STORY_NPC_SCRIPT.quest_summary_lines(definition, {
		"status": "ready_to_claim",
		"objectives": {
			"marks": {"current": 3, "required": 3, "description": "Encontre três marcas"}
		}
	})
	assert(ready_lines.has("OBJETIVOS CONCLUÍDOS — VOLTE PARA RECEBER A RECOMPENSA."),
		"Completed objectives should tell the player to return to the quest giver.")
	assert(ready_lines.has("• Encontre três marcas (3/3)"),
		"Completed objective progress should be capped at its requirement.")

	var available_lines: PackedStringArray = STORY_NPC_SCRIPT.quest_summary_lines(definition, {})
	assert(available_lines.has("• Encontre três marcas (0/3)"),
		"An available quest should show its initial objective target.")

	var no_reward_lines: PackedStringArray = STORY_NPC_SCRIPT.quest_summary_lines({
		"name": "Sem recompensa",
		"objectives": []
	}, {})
	assert(not no_reward_lines.has("RECOMPENSA: 0 fragmentos"),
		"Empty reward categories should not create misleading reward text.")

	print("PASS: NPC quest summaries show story, objective progress and rewards.")
	quit(0)
