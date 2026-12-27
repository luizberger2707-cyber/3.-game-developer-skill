extends SceneTree

const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const PLAYER_SCENE := preload("res://scenes/player.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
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

	var player: Node = PLAYER_SCENE.instantiate()
	root.add_child(player)
	await process_frame
	var journal_scroll := player.get_node_or_null("GameplayUI/QuestJournal/QuestJournalScroll")
	assert(journal_scroll is ScrollContainer,
		"The quest journal should use a scroll container so long quest descriptions and rewards remain readable.")
	assert(journal_scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED,
		"The journal should scroll vertically without introducing horizontal clipping.")
	var journal_label := journal_scroll.get_node_or_null("QuestJournalText")
	assert(journal_label is Label, "The scrollable journal must retain its quest text label.")
	player.queue_free()
	print("PASS: quest journal reward descriptions and scrollable layout.")
	quit(0)
