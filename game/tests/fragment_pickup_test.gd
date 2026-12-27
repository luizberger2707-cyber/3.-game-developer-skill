extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var original_currency := QuestManager.currency
	var collector := Node2D.new()
	collector.add_to_group("player")
	root.add_child(collector)
	var pickup_scene := load("res://scenes/fragment_pickup.tscn") as PackedScene
	assert(pickup_scene != null, "Fragment pickup scene must load.")
	var pickup := pickup_scene.instantiate() as FragmentPickup
	pickup.amount = 7
	root.add_child(pickup)
	await process_frame
	var events := [0]
	QuestManager.currency_changed.connect(func(total: int) -> void: events[0] = total)
	var wrong_collector := Node2D.new()
	root.add_child(wrong_collector)
	pickup._on_body_entered(wrong_collector)
	assert(not pickup.taken and QuestManager.currency == original_currency,
		"Non-player bodies must not collect fragment currency.")
	wrong_collector.queue_free()
	var collected := [0]
	pickup.collected.connect(func(amount: int) -> void: collected[0] += amount)
	pickup._on_body_entered(collector)
	assert(pickup.taken, "A player should collect the fragment pickup exactly once.")
	assert(QuestManager.currency == original_currency + 7,
		"Collected fragments should increase persistent quest currency.")
	assert(events[0] == QuestManager.currency,
		"Currency collection should refresh inventory and journal listeners.")
	assert(collected[0] == 7, "Pickup should emit the exact collected amount.")
	assert(pickup.get_node("Feedback").visible and pickup.get_node("Feedback").text == "+7 FRAGMENTOS",
		"Pickup should show the exact currency amount collected.")
	pickup._on_body_entered(collector)
	assert(QuestManager.currency == original_currency + 7 and collected[0] == 7,
		"Repeated overlap must not duplicate currency.")
	assert(FragmentPickup.normalized_amount(0) == 1)
	assert(FragmentPickup.normalized_amount(1200) == 999)
	assert(QuestManager.add_currency(-10) == original_currency + 7,
		"Negative currency awards must be ignored.")
	assert(not QuestManager.spend_currency(0))
	assert(not QuestManager.spend_currency(QuestManager.currency + 1))
	assert(QuestManager.spend_currency(7))
	assert(QuestManager.currency == original_currency)
	QuestManager.currency = original_currency
	QuestManager.save_progress()
	collector.queue_free()
	pickup.queue_free()
	await process_frame
	print("PASS: Fragment pickups award persistent currency exactly once and reject invalid values.")
	quit(0)
