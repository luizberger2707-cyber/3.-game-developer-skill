extends Control
@onready var title: Label = $Center/Stack/Title
@onready var stack: VBoxContainer = $Center/Stack
@onready var backdrop: ColorRect = $Backdrop
func _ready() -> void:
 LocaleManager.apply_layout(self)
 _apply_background()
 MusicDirector.play_region("ashen")
 title.text=LocaleManager.tr_key("game_title")
 _button("start",func(): get_tree().change_scene_to_file("res://scenes/world.tscn"))
 _button("settings",func(): get_tree().change_scene_to_file("res://scenes/settings.tscn"))
 _button("credits",func(): get_tree().change_scene_to_file("res://scenes/credits.tscn"))
 _button("quit",func(): get_tree().quit())
func _button(key: String,cb: Callable) -> void:
 var b:=Button.new(); b.text=LocaleManager.tr_key(key); b.custom_minimum_size=Vector2(310,52); b.pressed.connect(cb); stack.add_child(b)
func _apply_background() -> void:
 var colors={"classic":Color(0.035,0.045,0.075),"emerald":Color(0.025,0.13,0.10),"abyss":Color(0.015,0.07,0.16),"ember":Color(0.18,0.055,0.035),"void":Color(0.075,0.025,0.12)}
 backdrop.color=colors.get(SettingsManager.menu_background,colors.classic)
