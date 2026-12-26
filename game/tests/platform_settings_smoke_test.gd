extends SceneTree

func _initialize() -> void:
 call_deferred("_run")

func _run() -> void:
 var codes := ["pt","en","zh","hi","es","fr","ar","bn","ru","ur"]
 for code in codes:
  LocaleManager.set_language(code)
  assert(not LocaleManager.tr_key("start").is_empty(),"Missing start label for "+code)
  assert(not LocaleManager.tr_key("settings").is_empty(),"Missing settings label for "+code)
  assert(not LocaleManager.tr_key("health").is_empty(),"Missing HUD health label for "+code)
  assert(not LocaleManager.tr_key("credits_title").is_empty(),"Missing credits title for "+code)
 assert(SettingsManager.ACTIONS.size() == 8)
 for action in SettingsManager.ACTIONS:
  assert(InputMap.has_action(action),"Missing input action: "+action)
 assert(InputMap.action_get_events("move_left").size() >= 2,"Keyboard and controller bindings should exist")
 assert(InputMap.action_get_events("attack").size() >= 2,"Attack should support mouse and controller")
 for path in ["res://scenes/main_menu.tscn","res://scenes/settings.tscn","res://scenes/credits.tscn"]:
  assert(ResourceLoader.exists(path),"Missing settings/menu/credits scene: "+path)
  assert(load(path) is PackedScene,"Scene failed to load: "+path)
 print("PASS: ten locale UI keys, remappable actions, keyboard/controller/mouse defaults, menu/settings/credits scenes.")
 quit(0)
