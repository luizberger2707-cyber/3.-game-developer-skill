extends Node
var menu_background := "classic"
var master_volume := 0.85
var music_volume := 0.7
var effects_volume := 0.8
var fullscreen := false
var waiting_action := ""
var pause_layer: CanvasLayer
const ACTIONS := ["move_left","move_right","jump","attack","interact","dash","heal","pause"]
const DEFAULTS := {
 "move_left":[KEY_A,KEY_LEFT],"move_right":[KEY_D,KEY_RIGHT],"jump":[KEY_SPACE],"attack":[KEY_J],
 "interact":[KEY_E],"dash":[KEY_SHIFT],"heal":[KEY_Q],"pause":[KEY_ESCAPE]
}
func _ready() -> void:
 if AudioServer.get_bus_index("Music") < 0:
  AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1,"Music")
 if AudioServer.get_bus_index("SFX") < 0:
  AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1,"SFX")
 _ensure_controller_defaults()
 _load_settings()
 _apply_volumes()
func _ensure_controller_defaults() -> void:
 var joy := {
  "pause":InputEventJoypadButton.new(),
  "move_left":InputEventJoypadMotion.new(),"move_right":InputEventJoypadMotion.new(),
  "jump":InputEventJoypadButton.new(),"attack":InputEventJoypadButton.new(),
  "interact":InputEventJoypadButton.new(),"dash":InputEventJoypadButton.new(),"heal":InputEventJoypadButton.new()
 }
 joy.move_left.axis = JOY_AXIS_LEFT_X; joy.move_left.axis_value = -1.0
 joy.move_right.axis = JOY_AXIS_LEFT_X; joy.move_right.axis_value = 1.0
 joy.pause.button_index = JOY_BUTTON_START
 joy.jump.button_index = JOY_BUTTON_A; joy.attack.button_index = JOY_BUTTON_X
 joy.interact.button_index = JOY_BUTTON_Y; joy.dash.button_index = JOY_BUTTON_B
 joy.heal.button_index = JOY_BUTTON_RIGHT_SHOULDER
 for action in joy:
  if not InputMap.has_action(action): InputMap.add_action(action)
  var has_joy := false
  for ev in InputMap.action_get_events(action):
   if ev is InputEventJoypadButton or ev is InputEventJoypadMotion: has_joy = true
  if not has_joy: InputMap.action_add_event(action, joy[action])
 var mouse := InputEventMouseButton.new()
 mouse.button_index = MOUSE_BUTTON_LEFT
 if not _has_mouse_binding("attack"): InputMap.action_add_event("attack", mouse)
func _has_mouse_binding(action: String) -> bool:
 for ev in InputMap.action_get_events(action):
  if ev is InputEventMouseButton: return true
 return false

func _has_equivalent_binding(action: String, candidate: InputEvent) -> bool:
 var candidate_data := _event_to_data(candidate)
 for existing in InputMap.action_get_events(action):
  if _event_to_data(existing) == candidate_data:
   return true
 return false

func _binding_device_type(event: InputEvent) -> String:
 if event is InputEventKey: return "key"
 if event is InputEventMouseButton: return "mouse"
 if event is InputEventJoypadButton: return "joy_button"
 if event is InputEventJoypadMotion: return "joy_axis"
 return "unknown"

## Replaces one mapping from the same input-device class without touching
## the user's mappings for other device classes.
func replace_binding_for_device(action: String, event: InputEvent) -> bool:
 if not InputMap.has_action(action):
  return false
 var device_type := _binding_device_type(event)
 if device_type == "unknown" or _has_equivalent_binding(action, event):
  return false
 for existing in InputMap.action_get_events(action):
  if _binding_device_type(existing) == device_type:
   InputMap.action_erase_event(action, existing)
   break
 InputMap.action_add_event(action, event.duplicate(true))
 return true
func _load_settings() -> void:
 var c := ConfigFile.new()
 if c.load("user://settings.cfg") != OK: return
 menu_background = str(c.get_value("visual","background","classic"))
 master_volume = float(c.get_value("audio","master",0.85))
 music_volume = float(c.get_value("audio","music",0.7))
 effects_volume = float(c.get_value("audio","effects",0.8))
 var binds: Dictionary = c.get_value("controls","bindings",{})
 for action in binds:
  if not InputMap.has_action(str(action)): continue
  # Merge saved bindings with platform defaults. Older config files may contain
  # only one device because an earlier rebind implementation erased other devices.
  for item in binds[action]:
   if not item is Dictionary: continue
   var ev := _event_from_data(item)
   if ev != null and not _has_equivalent_binding(str(action), ev):
    InputMap.action_add_event(str(action), ev)
func save_settings() -> void:
 var c := ConfigFile.new()
 c.set_value("visual","background",menu_background)
 c.set_value("visual","fullscreen",fullscreen)
 c.set_value("audio","master",master_volume); c.set_value("audio","music",music_volume); c.set_value("audio","effects",effects_volume)
 c.set_value("accessibility","language",LocaleManager.language)
 var binds := {}
 for action in ACTIONS:
  var rows := []
  for ev in InputMap.action_get_events(action): rows.append(_event_to_data(ev))
  binds[action] = rows
 c.set_value("controls","bindings",binds)
 c.save("user://settings.cfg")
 _apply_volumes()
func _apply_display_mode() -> void:
 if DisplayServer.get_name() == "headless":
  return
 DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
func set_fullscreen(enabled: bool) -> void:
 fullscreen = enabled
 _apply_display_mode()
 save_settings()
func _apply_volumes() -> void:
 AudioServer.set_bus_volume_db(0,linear_to_db(maxf(master_volume,0.001)))
 var idx := AudioServer.get_bus_index("Music")
 if idx >= 0: AudioServer.set_bus_volume_db(idx,linear_to_db(maxf(music_volume,0.001)))
 var sfx := AudioServer.get_bus_index("SFX")
 if sfx >= 0: AudioServer.set_bus_volume_db(sfx,linear_to_db(maxf(effects_volume,0.001)))
func _event_to_data(ev: InputEvent) -> Dictionary:
 if ev is InputEventKey: return {"type":"key","code":ev.keycode,"physical":ev.physical_keycode}
 if ev is InputEventMouseButton: return {"type":"mouse","button":ev.button_index}
 if ev is InputEventJoypadButton: return {"type":"joy_button","button":ev.button_index}
 if ev is InputEventJoypadMotion: return {"type":"joy_axis","axis":ev.axis,"value":ev.axis_value}
 return {}
func _event_from_data(d: Dictionary) -> InputEvent:
 match str(d.get("type","")):
  "key":
   var e := InputEventKey.new(); e.keycode = int(d.get("code",0)); e.physical_keycode = int(d.get("physical",0)); return e
  "mouse":
   var e := InputEventMouseButton.new(); e.button_index = int(d.get("button",1)); return e
  "joy_button":
   var e := InputEventJoypadButton.new(); e.button_index = int(d.get("button",0)); return e
  "joy_axis":
   var e := InputEventJoypadMotion.new(); e.axis = int(d.get("axis",0)); e.axis_value = float(d.get("value",1)); return e
 return null
func begin_rebind(action: String) -> void: waiting_action = action
func _input(event: InputEvent) -> void:
 if waiting_action != "":
  if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton or event is InputEventJoypadMotion:
   if event is InputEventKey and event.keycode == KEY_ESCAPE: waiting_action = ""; return
   if event is InputEventKey and not event.pressed: return
   if event is InputEventMouseButton and not event.pressed: return
   if event is InputEventJoypadButton and not event.pressed: return
   if event is InputEventJoypadMotion and absf(event.axis_value) < 0.55: return
   var action := waiting_action
   replace_binding_for_device(action, event)
   waiting_action = ""
   save_settings()
   get_viewport().set_input_as_handled()
  return
 if event.is_action_pressed("pause") and not event.is_echo():
  if get_tree().current_scene != null and get_tree().current_scene.scene_file_path.ends_with("world.tscn") or (get_tree().current_scene != null and get_tree().current_scene.scene_file_path.contains("/regions/")):
   _toggle_pause()
func _toggle_pause() -> void:
 if pause_layer != null:
  get_tree().paused = false; pause_layer.queue_free(); pause_layer = null; return
 get_tree().paused = true
 pause_layer = CanvasLayer.new(); pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
 get_tree().root.add_child(pause_layer)
 var panel := PanelContainer.new(); panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER); panel.custom_minimum_size = Vector2(390,300); pause_layer.add_child(panel)
 var box := VBoxContainer.new(); panel.add_child(box)
 var title := Label.new(); title.text = "ELYNDRA  /  PAUSE"; title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; box.add_child(title)
 _add_pause_button(box,LocaleManager.tr_key("resume"),func(): _toggle_pause())
 _add_pause_button(box,LocaleManager.tr_key("settings"),func(): get_tree().paused=false; pause_layer.queue_free(); pause_layer=null; get_tree().change_scene_to_file("res://scenes/settings.tscn"))
 _add_pause_button(box,LocaleManager.tr_key("return_menu"),func(): _return_to_title())
func _add_pause_button(parent: VBoxContainer,label_text: String,cb: Callable) -> void:
 var b := Button.new(); b.text=label_text; b.pressed.connect(cb); parent.add_child(b)
func reset_controls() -> void:
 for action in DEFAULTS:
  InputMap.action_erase_events(action)
  for code in DEFAULTS[action]:
   var e := InputEventKey.new(); e.physical_keycode = int(code); InputMap.action_add_event(action,e)
 _ensure_controller_defaults(); save_settings()

func _return_to_title() -> void:
 get_tree().paused = false
 if pause_layer != null: pause_layer.queue_free(); pause_layer = null
 get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
