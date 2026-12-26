extends Area2D
class_name ElderNPC

var met: bool = false

func _ready() -> void:
	add_to_group("interactable")

func interact() -> String:
	if not met:
		met = true
		return "ANCIÃO: A Ruptura partiu Elyndra. Encontre a memória cristalina e desperte o Santuário. O Guardião das Cinzas impede a passagem."
	return "ANCIÃO: A memória está perto do antigo marco. O Guardião só cairá quando você dominar o ritmo dos golpes."
