extends Control
var body: VBoxContainer
var status: Label
var binding_buttons: Dictionary = {}
func _ready() -> void:
 LocaleManager.apply_layout(self)
 body=$Panel/Scroll/Body
 _heading("settings")
 _heading("language")
 var langs := HBoxContainer.new(); body.add_child(langs)
 for code in LocaleManager.LANGUAGES:
  var b:=Button.new(); b.text=LocaleManager.LANGUAGES[code]; b.pressed.connect(func(): LocaleManager.set_language(code); SettingsManager.save_settings(); get_tree().reload_current_scene()); langs.add_child(b)
 _heading("audio")
 _slider("master",SettingsManager.master_volume,func(v): SettingsManager.master_volume=v; SettingsManager.save_settings())
 _slider("music",SettingsManager.music_volume,func(v): SettingsManager.music_volume=v; SettingsManager.save_settings())
 _slider("effects",SettingsManager.effects_volume,func(v): SettingsManager.effects_volume=v; SettingsManager.save_settings())
 _heading("visual")
 _heading("background")
 var themes:=OptionButton.new()
 for key in ["classic","emerald","abyss","ember","void"]: themes.add_item(LocaleManager.tr_key(key))
 themes.item_selected.connect(func(i): SettingsManager.menu_background=["classic","emerald","abyss","ember","void"][i]; SettingsManager.save_settings())
 themes.selected=["classic","emerald","abyss","ember","void"].find(SettingsManager.menu_background)
 body.add_child(themes)
 var fs:=CheckButton.new(); fs.text=LocaleManager.tr_key("fullscreen"); fs.button_pressed=SettingsManager.fullscreen
 fs.toggled.connect(func(v): SettingsManager.set_fullscreen(v)); body.add_child(fs)
 _heading("controls")
 for action in SettingsManager.ACTIONS:
  var row:=HBoxContainer.new(); body.add_child(row)
  var label:=Label.new(); label.text=LocaleManager.tr_key(action); label.size_flags_horizontal=Control.SIZE_EXPAND_FILL; row.add_child(label)
  var bind:=Button.new(); bind.text=_binding_text(action); binding_buttons[action]=bind; bind.pressed.connect(func(): SettingsManager.begin_rebind(action); status.text=LocaleManager.tr_key("press_key")); row.add_child(bind)
 var reset:=Button.new(); reset.text=LocaleManager.tr_key("reset"); reset.pressed.connect(func(): SettingsManager.reset_controls(); get_tree().reload_current_scene()); body.add_child(reset)
 status=Label.new(); status.text=LocaleManager.tr_key("saved"); body.add_child(status)
 var back:=Button.new(); back.text=LocaleManager.tr_key("back"); back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn")); body.add_child(back)
func _heading(key: String) -> void:
 var l:=Label.new(); l.text=LocaleManager.tr_key(key); l.add_theme_font_size_override("font_size",22); body.add_child(l)
func _slider(key: String,value: float,cb: Callable) -> void:
 var row:=HBoxContainer.new(); body.add_child(row)
 var l:=Label.new(); l.text=LocaleManager.tr_key(key); l.custom_minimum_size.x=180; row.add_child(l)
 var s:=HSlider.new(); s.min_value=0; s.max_value=1; s.step=0.01; s.value=value; s.size_flags_horizontal=Control.SIZE_EXPAND_FILL; s.value_changed.connect(cb); row.add_child(s)
func _binding_text(action: String) -> String:
 var labels: Array[String] = []
 for event in InputMap.action_get_events(action):
  labels.append(event.as_text())
 return " / ".join(labels) if not labels.is_empty() else "—"
func _process(_delta: float) -> void:
 for action in binding_buttons:
  var button: Button = binding_buttons[action]
  if is_instance_valid(button): button.text = _binding_text(str(action))
 if status != null and SettingsManager.waiting_action.is_empty(): status.text=LocaleManager.tr_key("saved")
