extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var progression_script := load("res://scripts/region_progression.gd")
	assert(progression_script != null, "Region progression script must load")
	var progression: Variant = progression_script.new()
	progression.save_path = "user://exploration_milestone_test.cfg"
	var test_save_path := ProjectSettings.globalize_path(progression.save_path)
	if FileAccess.file_exists(progression.save_path):
		DirAccess.remove_absolute(test_save_path)
	root.add_child(progression)
	await process_frame

	var original_currency := QuestManager.currency
	var rewards: Array[String] = []
	var discovery_was_saved_before_reward: Array[bool] = []
	QuestManager.currency_changed.connect(func(_total: int) -> void:
		var durable_discovery := ConfigFile.new()
		var loaded_ok := durable_discovery.load(progression.save_path) == OK
		var persisted_rooms: Dictionary = durable_discovery.get_value("world", "discovered_rooms", {}) if loaded_ok else {}
		discovery_was_saved_before_reward.append(
			loaded_ok and persisted_rooms.get("ashen", []).size() > 0
		)
	)
	progression.exploration_milestone_rewarded.connect(
		func(region_id: String, percent: int, fragments: int) -> void:
			rewards.append("%s:%d:%d" % [region_id, percent, fragments])
	)
	var rooms: Array = progression.region_data("ashen").get("rooms", [])
	assert(rooms.size() == 10, "Ashen region should expose ten canonical rooms")
	assert(RegionProgression.exploration_milestone_reward(25) == 5)
	assert(RegionProgression.exploration_milestone_reward(50) == 10)
	assert(RegionProgression.exploration_milestone_reward(75) == 15)
	assert(RegionProgression.exploration_milestone_reward(100) == 25)
	assert(RegionProgression.exploration_milestone_reward(40) == 0)
	assert(not RegionProgression.milestone_threshold_reached(2, 10, 25))
	assert(RegionProgression.milestone_threshold_reached(3, 10, 25))
	assert(not RegionProgression.milestone_threshold_reached(0, 0, 25))

	for room_name in rooms:
		assert(progression.discover_room("ashen", str(room_name)), "Each canonical room should be discoverable once")
	assert(rewards == [
		"ashen:25:5",
		"ashen:50:10",
		"ashen:75:15",
		"ashen:100:25"
	], "Every exploration threshold should award exactly once")
	assert(QuestManager.currency == original_currency + 20 + 55,
		"Ten rooms should award 20 discovery fragments plus 55 milestone fragments")
	assert(discovery_was_saved_before_reward.size() == 14,
		"Each room and milestone reward should emit exactly one currency update.")
	assert(discovery_was_saved_before_reward.all(func(was_saved: bool) -> bool: return was_saved),
		"Every discovery must be durable before its currency reward is emitted.")
	assert(progression.exploration_milestones.get("ashen", []) == [25, 50, 75, 100])

	for room_name in rooms:
		assert(not progression.discover_room("ashen", str(room_name)), "Revisiting rooms must not repeat discovery or milestone rewards")
	assert(rewards.size() == 4)
	assert(QuestManager.currency == original_currency + 75)

	progression.save_progress()
	var restored: Variant = progression_script.new()
	restored.save_path = progression.save_path
	root.add_child(restored)
	await process_frame
	assert(restored.exploration_milestones.get("ashen", []) == [25, 50, 75, 100],
		"Claimed exploration milestones must survive save/load")
	assert(restored.discovered_rooms_for_region("ashen").size() == 10)
	QuestManager.currency = original_currency
	QuestManager.save_progress()
	if FileAccess.file_exists(progression.save_path):
		DirAccess.remove_absolute(test_save_path)
	print("PASS: exploration milestone rewards, anti-farming and persistence.")
	quit(0)
