extends Control
func _ready() -> void:
 LocaleManager.apply_layout(self)
 var label: Label=$Scroll/CreditsText
 label.text=LocaleManager.tr_key("credits_title")+"\n\nLEGENDS OF THE FRACTURED WORLD\n\nGAME DESIGN & WORLD\nThe Elyndra development project\n\nPROGRAMMING\nGodot 4 / GDScript\n\nMUSIC & SOUND\nOriginal procedural score prototype\n\nSPECIAL THANKS\nTo every player who crossed the fractured lands.\n\n"+LocaleManager.tr_key("thanks")+"\n\n"+LocaleManager.tr_key("ending")
 var tween:=create_tween()
 tween.tween_property($Scroll/CreditsText,"position:y",-760.0,48.0)
 await tween.finished
 $Return.visible=true
 $Return.text=LocaleManager.tr_key("return_menu")
 $Return.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
