extends RefCounted
class_name BossRoster
# id, display name, region, hp, speed, pattern, phase count, reward
const ROWS := [
["ashen_warden","Guardião das Cinzas","ashen",14,185,"charge",2,"Selo das Cinzas"],
["thornmother_vire","Thornmother Vire","emerald_forest",18,145,"roots",2,"Selo Raiz-Mãe"],
["drowned_bell","O Sino Afogado","sunken_abyss",20,125,"pulse",2,"Selo da Maré"],
["ossuary_colossus","Colosso Ossuário","bone_desert",22,115,"slam",2,"Selo Ossuário"],
["seraph_broken_lift","Serafim do Elevador Partido","sky_city",18,170,"dive",2,"Selo Zênite"],
["frozen_hour","A Hora Congelada","frozen_mountains",20,135,"shards",2,"Selo da Hora"],
["cinder_sovereign","Soberano das Cinzas Vivas","eternal_volcano",24,155,"vent",2,"Selo do Primeiro Fogo"],
["mire_matron","Matriarca do Brejo","cursed_swamp",20,120,"spores",2,"Selo do Brejo"],
["mycella_shared_crown","Mycella, Coroa Compartilhada","mushroom_kingdom",22,150,"linked",2,"Selo Micelial"],
["unwritten_bishop","Bispo Não Escrito","forgotten_cathedral",22,145,"resonance",2,"Selo da Nave"],
["ashas_regret","O Arrependimento de Asha","soul_garden",20,155,"echo",2,"Selo do Jardim"],
["engine_regent","Regente da Engrenagem","mechanical_empire",26,175,"gears",2,"Selo do Motor"],
["leviathan_lost_port","Leviatã do Porto Perdido","lost_ocean",28,160,"tide",2,"Selo do Porto"],
["fracture_twin","Gêmeo da Fratura","fractured_dimension",24,190,"mirror",2,"Selo da Fratura"],
["empty_regent","Regente Vazio","ancient_throne",34,170,"regent",3,"Resolução do Final"],
["bell_eater","Devorador de Sinos","hollow_bell_tower",16,175,"pulse",2,"Eco do Sino"],
["verdant_stag","Cervo Esmeralda","emerald_clearing",18,210,"charge",2,"Memória do Bosque"],
["salt_archivist","Arquivista do Sal","drowned_archive",19,135,"projectile",2,"Mapa do Arquivo"],
["dune_cartographer","Cartógrafo das Dunas","moving_tomb",20,165,"burrow",2,"Bússola"],
["glasswing_matriarch","Matriarca Asa-de-Vidro","sky_subcity",20,185,"dive",2,"Técnica de Arma"],
["white_ram","Carneiro Branco","frozen_pass",18,230,"charge",2,"Atalho da Montanha"],
["forgeheart_twin","Gêmeos Coração-da-Forja","volcano_chamber",24,160,"linked",2,"Minério de Âncora"],
["mask_collector","Colecionador de Máscaras","mask_nest",20,175,"stance",2,"Máscara Cosmética"],
["capless_king","Rei Sem Chapéu","mycelial_ring",18,195,"bounce",2,"Insígnia de Prova"],
["choir_hundred","Coro de Cem Vozes","cathedral_crypt",22,145,"resonance",2,"Memória de Ressonância"],
["namekeeper","Guardião dos Nomes","soul_name_archive",21,150,"echo",2,"Memória de NPC"],
["d0_first_automaton","D-0, Primeiro Autômato","prototype_vault",22,165,"gears",2,"Material de Polaridade"],
["drowned_captain","Capitão Afogado","ship_graveyard",22,175,"tide",2,"Marcador de Corrente"],
["unmade_veyr","Veyr Não Criado","untaken_path",24,185,"mirror",2,"Aura de Memória"],
["maeras_last_test","Último Teste de Maera","memory_chamber",20,160,"trial",2,"Selo da Origem"],
["anchorless","Sem Âncora","fractured_dimension",22,155,"shards",2,"Registro de Fratura"],
["first_architect","Primeiro Arquiteto","founder_crypt",25,150,"resonance",2,"História do Conselho"],
["root_beneath_roots","Raiz Sob as Raízes","deep_forest",24,145,"roots",2,"Selo da Floresta"],
["tide_without_shore","Maré Sem Margem","deep_ocean",26,145,"tide",2,"Selo do Oceano"],
["furnace_remembers","Forja que se Lembra","eternal_volcano",26,165,"vent",2,"Registro da Forja"],
["silent_choir","Coro Silencioso","sound_crypt",24,140,"resonance",2,"Material de Maestria"],
["fourfold_sentinel","Sentinela Quádruplo","fractured_dimension",28,180,"trial",4,"Emblema Quádruplo"],
["hollowed_maera","Maera Esvaziada","maera_chamber",26,135,"echo",2,"Testemunho Final"],
["prime_anchor","Âncora Primordial","fifteen_anchors_vault",32,165,"trial",3,"Selo da Âncora Primordial"],
["origin_regent","Regente Vazio, Forma da Origem","origin_vault",38,180,"regent",3,"Final Secreto"]
]
const MOVESETS := {
"ashen_warden":["two_part_sweep","wall_charge","ember_lane"],
"thornmother_vire":["root_sweep","seed_fan","lane_eruption"],
"drowned_bell":["sound_ring","paired_rings","current_drift"],
"ossuary_colossus":["arm_slam","bone_sweep","falling_debris"],
"seraph_broken_lift":["gust_cone","marked_dive","crosswind"],
"frozen_hour":["frost_chime","ice_sweep","shard_line"],
"cinder_sovereign":["vent_burst","marked_stomp","heated_armor"],
"mire_matron":["spore_arc","slow_sweep","cloud_gap"],
"mycella_shared_crown":["crown_sweep","spore_orb","delayed_repeat"],
"unwritten_bishop":["resonance_wave","staff_arc","glass_beam"],
"ashas_regret":["echo_dash","petal_arc","double_projection"],
"engine_regent":["conveyor_push","gear_sweep","piston_strike"],
"leviathan_lost_port":["current_surge","tail_sweep","wreck_shift"],
"fracture_twin":["delayed_mirror","mirror_strike","orientation_swap"],
"empty_regent":["measured_melee","retreat_pulse","regional_motif"],
"bell_eater":["low_pulse","high_pulse","short_hop"],
"verdant_stag":["barricade_charge","shockwave","root_cleansing"],
"salt_archivist":["memory_orb","shelf_sweep","orb_return"],
"dune_cartographer":["sand_spiral","line_projectile","marked_burrow"],
"glasswing_matriarch":["dive_arc","wing_gust","glass_columns"],
"white_ram":["long_charge","short_feint","snow_puff"],
"forgeheart_twin":["hammer_arc","vent_pulse","active_swap"],
"mask_collector":["wide_sweep","spore_arc","short_dash"],
"capless_king":["bounce_slam","cap_projectile","ground_roll"],
"choir_hundred":["sound_lane","rhythm_repeat","silence_window"],
"namekeeper":["decoy_echo","floor_wave","true_echo"],
"d0_first_automaton":["slow_piston","polarity_pull","gear_roll"],
"drowned_captain":["deck_tilt","anchor_toss","cutlass_arc"],
"unmade_veyr":["skill_copy","basic_melee","cooldown_feint"],
"maeras_last_test":["traversal_trial","combat_trial","memory_choice"],
"anchorless":["fragment_fan","ground_pulse","unstable_shift"],
"first_architect":["projectile_grid","staff_sweep","open_lane"],
"root_beneath_roots":["root_sweep","delayed_tendril","spore_reveal"],
"tide_without_shore":["current_reverse","water_blade","bubble_column"],
"furnace_remembers":["vent_stomp","cooled_core","ember_ring"],
"silent_choir":["sound_lanes","silence_pillar","echo_burst"],
"fourfold_sentinel":["dash_trial","gravity_pulse","mirror_step"],
"hollowed_maera":["memory_echo","defensive_pulse","listening_pause"],
"prime_anchor":["ability_test","pattern_pair","anchor_pulse"],
"origin_regent":["origin_melee","regional_sequence","safe_corridor"]
}

static func get_boss(boss_id: String) -> Dictionary:
	for row in ROWS:
		if row[0] == boss_id:
			return {"id":row[0],"name":row[1],"region":row[2],"hp":row[3],"speed":row[4],"pattern":row[5],"phases":row[6],"reward":row[7],"moves":MOVESETS.get(boss_id, [])}
	return {}
static func all_ids() -> Array[String]:
	var result: Array[String] = []
	for row in ROWS: result.append(str(row[0]))
	return result
