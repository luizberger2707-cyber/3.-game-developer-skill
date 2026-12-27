extends CanvasLayer
class_name WorldMapOverlay
## In-game world map. It displays only regions already present in the canonical manifest.
const MAP_ACTION := "world_map"

var backdrop: ColorRect
var panel: PanelContainer
var list: VBoxContainer
var summary: Label

static func is_region_fully_cleared(visited: bool, discovered_rooms: int, total_rooms: int, boss_defeated: bool) -> bool:
	return visited and total_rooms > 0 and discovered_rooms >= total_rooms and boss_defeated

static func format_exploration_milestone_status(claimed_count: int) -> String:
	return "MARCOS %d/4" % clampi(claimed_count, 0, 4)

static func format_gate_hint(gate: String) -> String:
	var requirements := PackedStringArray()
	for requirement in gate.split("/"):
		var ability := str(requirement).strip_edges()
		if not ability.is_empty():
			requirements.append(ability)
	if requirements.is_empty():
		return ""
	if requirements.size() == 1:
		return requirements[0]
	return "um destes: " + " ou ".join(requirements)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 30
	_build_ui()
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	var toggle_requested := event.is_action_pressed(MAP_ACTION)
	var close_requested := event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE
	if toggle_requested or (visible and close_requested):
		_set_map_open(not visible)
		get_viewport().set_input_as_handled()

func _set_map_open(open: bool) -> void:
	visible = open
	get_tree().paused = open
	if open:
		_refresh()

func _exit_tree() -> void:
	# Never leave the game paused if a region changes while the map is open.
	if is_inside_tree():
		get_tree().paused = false

func _build_ui() -> void:
	backdrop = ColorRect.new()
	backdrop.color = Color(0.015, 0.025, 0.045, 0.88)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	panel = PanelContainer.new()
	panel.anchor_left = 0.12
	panel.anchor_top = 0.08
	panel.anchor_right = 0.88
	panel.anchor_bottom = 0.92
	add_child(panel)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	panel.add_child(outer)

	var heading := Label.new()
	heading.text = LocaleManager.tr_key("map_title")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	outer.add_child(heading)

	summary = Label.new()
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(summary)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 7)
	scroll.add_child(list)

	var footer := Label.new()
	footer.text = LocaleManager.tr_key("map_close_hint")
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(footer)
	LocaleManager.apply_layout(panel)

func _refresh() -> void:
	for child in list.get_children():
		child.queue_free()
	var regions: Array = RegionProgression.manifest.get("regions", [])
	var discovered_total := RegionProgression.total_discovered_room_count()
	var room_total := RegionProgression.total_room_count()
	for region: Dictionary in regions:
		var region_id := str(region.get("id", ""))
		var rooms := RegionProgression.region_room_count(region_id)
		var found := RegionProgression.discovered_rooms_for_region(region_id).size()
		var is_current := RegionProgression.current_region == region_id
		var visited := RegionProgression.has_visited(region_id)
		var row := HBoxContainer.new()
		list.add_child(row)
		var name_label := Label.new()
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.text = ("▶ " if is_current else "● " if visited else "◇ ") + str(region.get("name", region_id))
		row.add_child(name_label)
		var progress_label := Label.new()
		progress_label.text = "EXPLORAÇÃO %d/%d • %d%%" % [found, rooms, RegionProgression.room_discovery_percentage(region_id)] if visited else LocaleManager.tr_key("map_not_explored")
		progress_label.custom_minimum_size.x = 180
		progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(progress_label)
		var claimed_milestones: Array = RegionProgression.exploration_milestones.get(region_id, [])
		var milestone_label := Label.new()
		milestone_label.text = format_exploration_milestone_status(claimed_milestones.size())
		milestone_label.custom_minimum_size.x = 90
		milestone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		milestone_label.modulate = Color(0.65, 0.9, 0.78) if claimed_milestones.size() >= 4 else Color(0.72, 0.78, 0.86)
		row.add_child(milestone_label)
		var boss_status := Label.new()
		var boss_id := str(region.get("boss_id", ""))
		if not boss_id.is_empty():
			var region_complete := is_region_fully_cleared(visited, found, rooms, RegionProgression.is_boss_defeated(boss_id))
			boss_status.text = "REGIÃO 100%" if region_complete else ("CHEFE DERROTADO" if RegionProgression.is_boss_defeated(boss_id) else "CHEFE PENDENTE")
			boss_status.modulate = Color(0.55, 0.95, 0.68) if RegionProgression.is_boss_defeated(boss_id) else Color(0.92, 0.72, 0.48)
			boss_status.custom_minimum_size.x = 150
			boss_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			row.add_child(boss_status)
		if visited:
			var room_grid := GridContainer.new()
			room_grid.columns = 2
			room_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			room_grid.add_theme_constant_override("h_separation", 18)
			room_grid.add_theme_constant_override("v_separation", 4)
			list.add_child(room_grid)
			var discovered_names := RegionProgression.discovered_rooms_for_region(region_id)
			var room_names: Variant = region.get("rooms", [])
			if room_names is Array:
				for room_name in room_names:
					var room_label := Label.new()
					room_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					var known := discovered_names.has(str(room_name))
					room_label.text = ("✓ " + str(room_name)) if known else "◇ ???"
					room_label.modulate = Color(0.65, 0.95, 0.78) if known else Color(0.48, 0.55, 0.62)
					room_grid.add_child(room_label)
	var percent := RegionProgression.world_discovery_percentage()
	var defeated_bosses := RegionProgression.total_defeated_boss_count()
	var total_bosses := RegionProgression.total_boss_count()
	summary.text = LocaleManager.tr_key("map_progress") % [discovered_total, room_total, percent]
	summary.text += "\nGUARDIÕES: %d/%d derrotados  •  %d%%" % [defeated_bosses, total_bosses, RegionProgression.boss_completion_percentage()]
	summary.text += "\nREGIÕES VISITADAS: %d/%d  •  %d%%" % [RegionProgression.total_visited_region_count(), RegionProgression.total_region_count(), RegionProgression.region_visit_percentage()]
	summary.text += "\nSEGREDOS DESCOBERTOS: %d" % RegionProgression.discovered_secrets.size()
	summary.text += "\nFRAGMENTOS DISPONÍVEIS: %d" % QuestManager.currency

	var abilities_heading := Label.new()
	abilities_heading.text = "HABILIDADES DESPERTADAS"
	abilities_heading.add_theme_font_size_override("font_size", 19)
	list.add_child(abilities_heading)
	var abilities_label := Label.new()
	abilities_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var unlocked: Array[String] = []
	for ability_id in RegionProgression.unlocked_abilities:
		unlocked.append(str(ability_id))
	abilities_label.text = " • ".join(unlocked) if not unlocked.is_empty() else "Nenhuma habilidade adicional despertada."
	list.add_child(abilities_label)

	var routes_heading := Label.new()
	routes_heading.text = LocaleManager.tr_key("map_routes")
	routes_heading.add_theme_font_size_override("font_size", 19)
	list.add_child(routes_heading)
	for link: Dictionary in RegionProgression.manifest.get("links", []):
		var from_id := str(link.get("from", ""))
		var to_id := str(link.get("to", ""))
		var from_name := str(RegionProgression.region_data(from_id).get("name", from_id))
		var to_name := str(RegionProgression.region_data(to_id).get("name", to_id))
		var route_type := LocaleManager.tr_key("map_shortcut") if str(link.get("type", "main")) == "shortcut" else LocaleManager.tr_key("map_main_route")
		var is_open := RegionProgression.can_travel(from_id, to_id)
		var gate := str(link.get("gate", ""))
		var route_row := Label.new()
		route_row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		route_row.text = "%s  %s → %s  •  %s" % [LocaleManager.tr_key("map_open") if is_open else LocaleManager.tr_key("map_sealed"), from_name, to_name, route_type]
		if not is_open and not gate.is_empty():
			route_row.text += "  •  " + (LocaleManager.tr_key("map_requires") % format_gate_hint(gate))
		list.add_child(route_row)
