extends SceneTree

func _initialize() -> void:
 call_deferred("_run")

func _run() -> void:
 var locale_manager = root.get_node_or_null("LocaleManager")
 var settings_manager = root.get_node_or_null("SettingsManager")
 assert(locale_manager != null, "LocaleManager autoload missing")
 assert(settings_manager != null, "SettingsManager autoload missing")
 var codes := ["pt","en","zh","hi","es","fr","ar","bn","ru","ur"]
 for code in codes:
  locale_manager.set_language(code)
  assert(not locale_manager.tr_key("start").is_empty(),"Missing start label for "+code)
  assert(not locale_manager.tr_key("settings").is_empty(),"Missing settings label for "+code)
  assert(not locale_manager.tr_key("health").is_empty(),"Missing HUD health label for "+code)
  assert(not locale_manager.tr_key("credits_title").is_empty(),"Missing credits title for "+code)
  for map_key in ["map_title","map_close_hint","map_not_explored","map_routes","map_shortcut","map_main_route","map_open","map_sealed","map_requires","map_progress","map_rooms"]:
   assert(not locale_manager.tr_key(map_key).is_empty(),"Missing world map translation "+map_key+" for "+code)
  assert(not (locale_manager.tr_key("map_progress") % [2, 140, 1]).is_empty(),"World map progress format failed for "+code)
 assert(settings_manager.ACTIONS.size() == 8)
 for action in settings_manager.ACTIONS:
  assert(InputMap.has_action(action),"Missing input action: "+action)
 assert(InputMap.action_get_events("move_left").size() >= 2,"Keyboard and controller bindings should exist")
 assert(InputMap.action_get_events("attack").size() >= 2,"Attack should support mouse and controller")
 # Regression test: rebinding a keyboard key must not erase mouse/gamepad inputs.
 const test_action := "__device_rebind_regression"
 InputMap.add_action(test_action)
 var original_key := InputEventKey.new()
 original_key.physical_keycode = KEY_A
 var original_mouse := InputEventMouseButton.new()
 original_mouse.button_index = MOUSE_BUTTON_LEFT
 var original_pad := InputEventJoypadButton.new()
 original_pad.button_index = JOY_BUTTON_A
 InputMap.action_add_event(test_action, original_key)
 InputMap.action_add_event(test_action, original_mouse)
 InputMap.action_add_event(test_action, original_pad)
 var replacement_key := InputEventKey.new()
 replacement_key.physical_keycode = KEY_D
 assert(settings_manager.replace_binding_for_device(test_action, replacement_key), "Keyboard rebind should be accepted")
 var remaining := InputMap.action_get_events(test_action)
 var has_mouse := false
 var has_pad := false
 var has_new_key := false
 var has_old_key := false
 for binding in remaining:
  if binding is InputEventMouseButton: has_mouse = true
  if binding is InputEventJoypadButton: has_pad = true
  if binding is InputEventKey and binding.physical_keycode == KEY_D: has_new_key = true
  if binding is InputEventKey and binding.physical_keycode == KEY_A: has_old_key = true
 assert(has_mouse, "Keyboard rebind erased mouse mapping")
 assert(has_pad, "Keyboard rebind erased gamepad mapping")
 assert(has_new_key, "New keyboard mapping was not added")
 assert(not has_old_key, "Old keyboard mapping should be replaced")
 var serialized: Dictionary = settings_manager._event_to_data(original_pad)
 var restored: InputEvent = settings_manager._event_from_data(serialized)
 assert(restored is InputEventJoypadButton, "Gamepad binding failed serialization round-trip")
 assert(settings_manager._event_to_data(restored) == serialized, "Gamepad binding changed during serialization")
 InputMap.erase_action(test_action)
 for path in ["res://scenes/main_menu.tscn","res://scenes/settings.tscn","res://scenes/credits.tscn"]:
  assert(ResourceLoader.exists(path),"Missing settings/menu/credits scene: "+path)
  assert(load(path) is PackedScene,"Scene failed to load: "+path)
 print("PASS: locale UI keys, input defaults, device-safe rebinding regression, input serialization, and menu/settings/credits scenes.")
 quit(0)
