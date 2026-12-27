extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(FracturedBoss.signature_projectile_returns("salt_archivist", "orb_return"),
		"Salt Archivist's Orb Return must use a returning projectile.")
	assert(FracturedBoss.can_open_orb_return_window("salt_archivist", "orb_return", "attack", false),
		"The returning orb must open a punish window when caught by its living owner.")
	assert(not FracturedBoss.can_open_orb_return_window("salt_archivist", "orb_return", "defeated", true),
		"A defeated boss must not receive a return-catch callback.")
	assert(not FracturedBoss.can_open_orb_return_window("salt_archivist", "other_move", "attack", false),
		"Other Salt Archivist moves must not trigger the orb-return punish.")
	assert(not FracturedBoss.can_open_orb_return_window("white_ram", "orb_return", "attack", false),
		"Other bosses must not receive the Archivist's signature effect.")
	assert(is_equal_approx(FracturedBoss.orb_return_vulnerability_duration(), 1.35),
		"The catch must create a readable counterattack window.")
	assert(BossProjectile.can_damage_player(false),
		"The outbound orb must remain dangerous.")
	assert(not BossProjectile.can_damage_player(true),
		"The returning orb must not damage the player as it is caught.")

	var boss_scene := load("res://scenes/fractured_boss.tscn") as PackedScene
	assert(boss_scene != null, "Boss scene must load for the orb-return integration check.")
	var boss := boss_scene.instantiate() as FracturedBoss
	boss.boss_id = "salt_archivist"
	root.add_child(boss)
	boss.current_move = "orb_return"
	boss.state = "attack"
	var returned_orb := Node2D.new()
	root.add_child(returned_orb)
	boss.on_signature_projectile_returned(returned_orb)
	assert(boss.state == "recover" and boss.timer >= FracturedBoss.orb_return_vulnerability_duration(),
		"The Archivist's recovery must preserve the entire 1.35-second punish window.")
	assert(boss.vulnerability_timer >= FracturedBoss.orb_return_vulnerability_duration(),
		"The orb catch must expose the Archivist for the full advertised duration.")
	returned_orb.queue_free()
	boss.queue_free()

	print("PASS: Salt Archivist's returning orb interrupts its attack and preserves the full 1.35-second punish window.")
	quit(0)
