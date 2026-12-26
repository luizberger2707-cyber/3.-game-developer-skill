extends RefCounted
class_name NPCDialogueCatalog
const LINES := {
"maera":["Se você está ouvindo isto, a máquina não conseguiu decidir por você.","Reúna as partes, mas não transforme minha memória numa ordem.","Criei você com um fragmento da Origem. Não para obedecer, nem para me perdoar. Para escolher.","Faça algo que o erro não teria permitido."],
"orun":["Você acordou onde até as brasas esqueceram o próprio nome.","A lembrança encontrou um lugar para repousar. Leve-a ao santuário.","A ponte voltou a respirar. Não confunda silêncio com paz.","Você já não caminha como alguém perdido."],
"nima":["Mapas mostram o que alguém teve coragem de procurar.","Marcarei a porta que você viu; o que existe atrás dela ainda é seu.","Seu mapa agora tem espaço para o desconhecido.","Deixei algumas margens em branco."],
"talo":["Armas são perguntas feitas de metal.","Traga o padrão da forja; posso ajustar o ritmo.","O golpe ficou melhor porque combina com seu ritmo.","Guardei um molde para o próximo começo."],
"sera":["Um santuário não é dono de quem descansa nele.","Reúna os três fragmentos do sino e a passagem ficará segura.","Qualquer viajante pode parar aqui sem pedir licença.","Ninguém precisa jurar lealdade para receber abrigo."],
"iven":["Carrego cartas porque as estradas não contam tudo.","Entregue estas duas cartas; uma resposta pode abrir uma rota.","As respostas chegaram. O caminho entre abrigos voltou a existir.","Agora levo notícias, não ordens."],
"aru":["A floresta tenta sobreviver a uma ferida que não sabe nomear.","Não corte as raízes. Encontre onde a lembrança está presa.","As folhas voltaram a se mover sem pedir licença.","Aprendi a não podar todos os caminhos."],
"vell":["A luz revela apenas o próximo lugar seguro.","Acenda as lanternas e observe para onde cada sombra aponta.","A clareira estava aqui; faltava alguém olhar.","Deixei uma lanterna acesa para quem vier."],
"mira":["Debaixo d'água, até o som escolhe um caminho.","Procure bolhas paradas. O arquivo segura o ar como uma frase.","O sino lembra o mar de que existe uma superfície.","Agora podemos decidir o que merece ser lembrado."],
"dagan":["Protejo este arquivo porque alguém precisa lembrar quem ficou.","Abra uma passagem segura. Preciso que volte.","Você ganhou minha confiança. A rota de superfície está aberta.","O arquivo já não precisa de um guardião solitário."],
"kesh":["As dunas mudam, mas os ossos apontam para onde o vento não mente.","Registre os três marcos em estados diferentes da tempestade.","Seu mapa admite quando está errado. É o melhor tipo.","As rotas mudam; continuarei desenhando."],
"oruun_vidreiro":["A luz não mente; nossas lentes escolhem o que deixar passar.","Traga o vidro raro. Farei uma lente que revela a costura.","Agora você pode ver o que a parede escondia.","Minha oficina ficará na cidade."],
"elyra":["A cidade flutua porque alguém paga o peso.","Reúna os registros. Quero que todos vejam as fundações.","A verdade não derrubou a cidade.","O conselho agora presta contas a quem sustenta a cidade."],
"cael":["Uma hora parada parece misericórdia até perceber quem ficou preso.","Posso manter este instante ou permitir que o mundo mude. Não escolho por você.","O frio não foi embora. Mas o tempo voltou a pertencer a todos.","Mantivemos um abrigo para quem ainda precisa de tempo."],
"bram":["Minério nenhum vale uma estrada sem volta.","Limpe os três desabamentos e marque uma rota de retirada.","A equipe sabe onde trabalhar e onde parar.","A mina funciona em turnos seguros."],
"vaska":["O fogo às vezes revela o que estava escondido.","As inscrições ensinam quando deixar a forja apagar.","Não é uma arma nova; é uma nova maneira de decidir.","A forja aceita aprendizes, não juramentos."],
"lume":["Chamaram este lugar de condenado para não perguntar quem o condenou.","A água limpa não mata a raiz. Mostra onde começou.","A aldeia pode escolher o que cultivar.","As piscinas continuam abertas."],
"pip":["Perdi umas lembranças. Se encontrar duas, fique com uma história.","Aquela risada parece familiar. Talvez seja minha.","Minha loja voltou! Não lembro de abrir, mas lembro de gostar daqui.","Vendo mapas, fungos e histórias."],
"mycella":["Uma mente só não discute. Também não pergunta se todos concordam.","Podemos compartilhar lembranças por vontade própria.","Hoje ouvimos uns aos outros. Amanhã talvez discordemos.","A coroa representa muitas vozes."],
"iria":["A história oficial tem margens muito limpas.","Não procure uma versão perfeita. Procure partes que não combinam.","O arquivo pode contar a história sem uma única mão.","As novas páginas terão mais de uma assinatura."],
"noam":["Uma nota não abre a porta. A pausa depois dela, talvez.","Escute o espaço entre os sinos.","A catedral voltou a responder.","Cada pessoa pode cantar uma parte."],
"asha":["Algumas lembranças pedem companhia. Outras pedem despedida.","Não apague o que aconteceu. Ajude cada pessoa a escolher.","O jardim não ficou vazio. Ficou capaz de crescer.","Há espaço para quem ainda não está pronto."],
"d7":["PROTOCOLO AUSENTE. IDENTIDADE NÃO ENCONTRADA. Você sabe quem eu deveria ser?","Qual registro parece uma escolha, não uma ordem?","Encontrei um nome que posso escolher carregar.","Posso acompanhar viajantes, não como ferramenta."],
"thessa":["O oceano esconde respostas que mudam quem pergunta.","Reúna a tripulação. Cada pessoa muda o que chamamos de casa.","Agora não precisamos enfrentar o mar sozinhos.","O porto recebe quem precisa de passagem."],
"empty_regent":["Vocês chamam de escolha o peso de carregar possibilidades. Eu posso retirar esse peso.","Um mundo sem conflito só precisa que todos aceitem o mesmo silêncio.","Então a diferença continuará. Ninguém saberá se foi suficiente.","Sua escolha ficará registrada, não será apagada."]
}
static func line_for(npc_id: String, state_index: int) -> String:
	var lines: Array = LINES.get(npc_id, [])
	if lines.is_empty(): return "Ainda não há nada a dizer."
	return str(lines[clampi(state_index, 0, lines.size() - 1)])
