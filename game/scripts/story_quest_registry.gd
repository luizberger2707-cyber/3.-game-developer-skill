extends RefCounted
class_name StoryQuestRegistry
const SAVE_PATH := "user://elyndra_story_quests.cfg"
const QUESTS := {
"maera":{"title":"Testemunho de Maera","objective":"Reúna ecos de memória","target":3},
"orun":{"title":"A Memória Cristalina","objective":"Recupere e entregue a memória","target":1},
"nima":{"title":"Cartografia do Desconhecido","objective":"Descubra salas secretas","target":3},
"talo":{"title":"Padrão da Forja","objective":"Encontre o molde de arma","target":1},
"sera":{"title":"Os Três Fragmentos do Sino","objective":"Encontre fragmentos do sino","target":3},
"iven":{"title":"Cartas Cruzadas","objective":"Entregue as cartas","target":2},
"aru":{"title":"Raízes Feridas","objective":"Purifique nós de raiz","target":3},
"vell":{"title":"Luzes na Clareira","objective":"Acenda lanternas antigas","target":3},
"mira":{"title":"Placas Afogadas","objective":"Recupere placas do arquivo","target":3},
"dagan":{"title":"Confiança do Arquivo","objective":"Conclua tarefas de confiança","target":2},
"kesh":{"title":"Marcos da Tempestade","objective":"Registre marcos do deserto","target":3},
"oruun_vidreiro":{"title":"Lente da Costura","objective":"Encontre vidro raro","target":1},
"elyra":{"title":"O Preço da Cidade","objective":"Reúna registros da cidade","target":3},
"cael":{"title":"A Hora de Escolher","objective":"Investigue os registros da hora","target":2},
"bram":{"title":"Rota Segura","objective":"Limpe desabamentos","target":3},
"vaska":{"title":"Inscrições do Primeiro Fogo","objective":"Encontre inscrições da forja","target":3},
"lume":{"title":"A Origem da Corrupção","objective":"Encontre a fonte do brejo","target":1},
"pip":{"title":"Lembranças Pequenas","objective":"Encontre lembranças perdidas","target":3},
"mycella":{"title":"Vozes da Coroa","objective":"Reúna vozes voluntárias","target":3},
"iria":{"title":"Páginas Contraditórias","objective":"Encontre páginas do arquivo","target":3},
"noam":{"title":"A Melodia Ausente","objective":"Encontre partes da melodia","target":3},
"asha":{"title":"Ecos Acompanhados","objective":"Ajude ecos do jardim","target":3},
"d7":{"title":"Um Nome Escolhido","objective":"Recupere registros de identidade","target":3},
"thessa":{"title":"Tripulação do Porto","objective":"Reúna tripulantes","target":3},
"empty_regent":{"title":"A Última Escolha","objective":"Reúna provas antes da decisão final","target":3}
}
static func definition(npc_id: String) -> Dictionary:
	return QUESTS.get(npc_id, {})
static func start(npc_id: String) -> bool:
	if not QUESTS.has(npc_id): return false
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	var state := str(config.get_value("quests", npc_id + ".state", "available"))
	if state == "complete": return true
	config.set_value("quests", npc_id + ".state", "active")
	if not config.has_section_key("quests", npc_id + ".progress"):
		config.set_value("quests", npc_id + ".progress", 0)
	return config.save(SAVE_PATH) == OK
static func add_progress(npc_id: String, amount: int = 1) -> int:
	var data := definition(npc_id)
	if data.is_empty() or amount <= 0: return 0
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	if str(config.get_value("quests", npc_id + ".state", "available")) != "active": return 0
	var current := int(config.get_value("quests", npc_id + ".progress", 0))
	var updated := mini(int(data.target), current + amount)
	config.set_value("quests", npc_id + ".progress", updated)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Quest progress save failed for %s: %s" % [npc_id, error])
		return -1
	return updated
static func complete(npc_id: String) -> bool:
	var data := definition(npc_id)
	if data.is_empty(): return false
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK: return false
	var current := int(config.get_value("quests", npc_id + ".progress", 0))
	if current < int(data.target): return false
	config.set_value("quests", npc_id + ".state", "complete")
	config.set_value("flags", NPCDialogueCatalog.quest_flag(npc_id), true)
	return config.save(SAVE_PATH) == OK
static func is_complete(npc_id: String) -> bool:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK: return false
	return str(config.get_value("quests", npc_id + ".state", "available")) == "complete"
static func status(npc_id: String) -> Dictionary:
	var data := definition(npc_id)
	if data.is_empty(): return {}
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	return {"state":str(config.get_value("quests", npc_id + ".state", "available")),"progress":int(config.get_value("quests", npc_id + ".progress", 0)),"target":int(data.target),"title":str(data.title),"objective":str(data.objective)}
