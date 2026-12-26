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
 backdrop.visible=false
 queue_redraw()

func _draw() -> void:
 var base: Color = {"classic":Color(0.035,0.045,0.075),"emerald":Color(0.025,0.13,0.10),"abyss":Color(0.015,0.07,0.16),"ember":Color(0.18,0.055,0.035),"void":Color(0.075,0.025,0.12)}.get(SettingsManager.menu_background,Color(0.035,0.045,0.075))
 draw_rect(Rect2(Vector2.ZERO,size),base)
 var accent: Color = {"classic":Color(0.52,0.62,0.82,0.30),"emerald":Color(0.28,0.78,0.52,0.32),"abyss":Color(0.25,0.66,0.88,0.32),"ember":Color(0.95,0.42,0.18,0.32),"void":Color(0.70,0.42,0.92,0.32)}.get(SettingsManager.menu_background,Color(0.52,0.62,0.82,0.30))
 var center := Vector2(size.x*0.5,size.y*0.54)
 for i in range(5):
  draw_arc(center,180.0+float(i)*58.0,0.0,TAU,96,accent,1.4)
 var rng := RandomNumberGenerator.new()
 rng.seed = 314159
 for i in range(95):
  var pos := Vector2(rng.randf_range(0.0,size.x),rng.randf_range(0.0,size.y))
  var radius := rng.randf_range(0.8,2.1)
  draw_circle(pos,radius,Color(0.88,0.88,0.94,rng.randf_range(0.15,0.55)))
 draw_colored_polygon(PackedVector2Array([Vector2(0,size.y*0.78),Vector2(size.x*0.16,size.y*0.62),Vector2(size.x*0.28,size.y*0.82),Vector2(size.x*0.43,size.y*0.66),Vector2(size.x*0.58,size.y*0.84),Vector2(size.x*0.77,size.y*0.64),Vector2(size.x,size.y*0.8),Vector2(size.x,size.y),Vector2(0,size.y)]),Color(accent.r,accent.g,accent.b,0.22))
