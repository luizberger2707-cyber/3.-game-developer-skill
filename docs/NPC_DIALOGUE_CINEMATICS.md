# NPC Dialogue, Narrative Scenes & Cinematic Beat Sheets
**Status: design-only.** Dialogue is a writing draft and state specification. It is not wired into game scenes.

## 1. Dialogue implementation contract
Every conversation has: entry condition, state, short line, optional follow-up, exit line and journal update. Keep normal barks concise (1–2 lines); story conversations can be longer but should be skippable. Player choices should be explicit and their consequences summarized. Do not hide mandatory objectives in optional dialogue.

## 2. Key NPC dialogue trees
### Orun — first guide
- **First meeting:** “Você acordou onde até as brasas esqueceram o próprio nome. Não sei o que você é. Sei apenas que o fragmento reagiu a você.”
- **Ask about the Ruptura:** “Dizem que o mundo se partiu numa guerra. Os sinos contam outra história: alguém tentou consertá-lo à força.”
- **Memory shard acquired:** “Então a lembrança encontrou um lugar para repousar. Leve-a ao santuário; talvez ela reconheça o caminho de volta.”
- **After Warden:** “A ponte voltou a respirar. Não confunda silêncio com paz, Veyr. Às vezes é só medo esperando.”
- **After first return:** “Você já não caminha como alguém perdido. Isso não significa que saiba para onde vai.”
### Nima — cartographer
- **First meeting:** “Mapas não mostram tudo. Mostram o que alguém teve coragem de procurar.”
- **Map service:** “Posso marcar uma porta que você viu. Não posso prometer o que existe atrás dela.”
- **After discovering a secret:** “Você encontrou um lugar que o mapa não merecia. Vou deixar um espaço em branco para ele.”
### Talo — smith
- **First meeting:** “Armas são perguntas feitas de metal. A resposta depende de quem segura o cabo.”
- **Upgrade available:** “Tenho material para ajustar seu golpe. Quer mais alcance ou recuperação mais rápida?”
- **After upgrade:** “Não ficou mais forte por ser maior. Ficou melhor porque combina com seu ritmo.”
### Aru — forest gardener
- **First meeting:** “A floresta não está doente. Está tentando sobreviver a uma ferida que não sabe nomear.”
- **Root quest:** “Não corte as raízes. Encontre o ponto em que a lembrança está presa.”
- **Quest complete:** “As folhas voltaram a se mover sem pedir licença. Obrigada por não confundir cura com controle.”
### Mira — diver
- **First meeting:** “Debaixo d'água, até o som precisa escolher um caminho.”
- **Archive clue:** “Procure bolhas paradas. O arquivo segura o ar como quem segura uma frase.”
- **Quest complete:** “O sino não chama ninguém. Ele lembra o mar de que ainda existe uma superfície.”
### Kesh — nomad cartographer
- **First meeting:** “As dunas mudam de lugar, mas os ossos apontam para onde o vento não consegue mentir.”
- **Map clue:** “Quando o farol desaparecer, siga a sombra que ele deixou.”
- **Quest complete:** “Agora você tem um mapa que admite quando está errado. É o melhor tipo.”
### Elyra — celestial messenger
- **First meeting:** “A cidade flutua porque alguém, em algum lugar, paga o peso.”
- **Ledger quest:** “Não quero derrubar o céu. Quero que parem de fingir que ele não tem fundações.”
- **Quest complete:** “A verdade não derrubou a cidade. Só obrigou seus habitantes a olhar para baixo.”
### Cael — frozen monk
- **First meeting:** “Uma hora parada parece misericórdia até você perceber quem ficou preso nela.”
- **Choice prompt:** “Posso manter este instante seguro ou permitir que o mundo volte a mudar. Não escolho por você.”
- **Release resolution:** “O frio não foi embora. Mas o tempo voltou a pertencer a todos.”
### Vaska — forge master
- **First meeting:** “O fogo não transforma tudo em cinza. Às vezes revela o que já estava escondido.”
- **First Fire quest:** “As inscrições não ensinam a acender a forja. Ensinam quando deixá-la apagar.”
- **Quest complete:** “Leve essa técnica. Não é uma arma nova; é uma nova maneira de decidir.”
### Lume — swamp healer
- **First meeting:** “Chamaram este lugar de condenado para não precisar perguntar quem o condenou.”
- **Corruption clue:** “A água limpa não mata a raiz. Só mostra onde ela começou.”
- **Quest complete:** “Agora a aldeia pode escolher o que cultivar, em vez de só sobreviver ao que cresce.”
### Pip — fungal collector
- **First meeting:** “Perdi umas lembranças. Se encontrar alguma, devolva. Se encontrar duas, fique com uma história.”
- **Memory quest:** “Aquela risada é minha? Parece familiar. Acho que vou guardá-la mesmo assim.”
- **Quest complete:** “Minha loja voltou! Não lembro de ter aberto, mas lembro de gostar daqui.”
### Mycella — shared crown
- **First meeting:** “Uma mente só não discute. Também não pergunta se todos concordam.”
- **Choice:** “Podemos compartilhar lembranças por vontade própria. Ou podemos continuar fingindo que unidade é o mesmo que paz.”
- **After boss:** “Hoje ouvimos uns aos outros. Amanhã talvez discordemos. Isso também é vida.”
### Iria — archivist
- **First meeting:** “A história oficial tem margens muito limpas. É nas rasuras que a verdade respira.”
- **Book quest:** “Não procure uma versão perfeita. Procure as partes que não combinam.”
- **Quest complete:** “Agora o arquivo pode contar a história sem fingir que foi escrita por uma única mão.”
### Noam — echo singer
- **First meeting:** “Uma nota não abre a porta. A pausa depois dela, talvez.”
- **Melody quest:** “Escute o espaço entre os sinos. É ali que a canção se lembra de si.”
- **Quest complete:** “A catedral voltou a responder. Não significa que concorde conosco.”
### Asha — soul gardener
- **First meeting:** “Algumas lembranças pedem companhia. Outras pedem uma despedida.”
- **Garden quest:** “Não apague o que aconteceu. Ajude cada pessoa a escolher o que fazer com isso.”
- **Quest complete:** “O jardim não ficou vazio. Ficou capaz de crescer.”
### D-7 — automaton
- **First meeting:** “PROTOCOLO… AUSENTE. IDENTIDADE… NÃO ENCONTRADA. Você sabe quem eu deveria ser?”
- **Identity restored:** “Não encontrei uma ordem para seguir. Encontrei um nome que posso escolher carregar.”
- **Travelling helper:** “Posso acompanhar você. Não como ferramenta. Como alguém que também está aprendendo.”
### Thessa — captain
- **First meeting:** “O oceano não esconde tesouros. Esconde respostas que mudam quem pergunta.”
- **Crew quest:** “Cada pessoa que volta ao convés muda o que chamamos de casa.”
- **Quest complete:** “A tripulação está reunida. O mar continua imenso. Agora não precisamos enfrentá-lo sozinhos.”
### Maera — memory echo
- **First echo:** “Se você está ouvindo isto, então a máquina não conseguiu decidir por você.”
- **Truth reveal:** “Criei você com um fragmento da Origem. Não para obedecer, nem para me perdoar. Para escolher.”
- **Final testimony:** “Não procure uma resposta que apague o erro. Faça algo que o erro não teria permitido.”
### Regente Vazio — antagonist
- **Statue message:** “Vocês chamam de escolha o peso de carregar possibilidades. Eu posso retirar esse peso.”
- **Before final:** “Um mundo sem conflito não precisa de coragem. Só precisa que todos aceitem o mesmo silêncio.”
- **Defeat:** “Então… a diferença continuará. E ninguém saberá se foi suficiente.”

## 3. Remaining NPC dialogue hooks
Sera: teaches shrine lore; Iven: delivers letters and hints at routes; Vell: gives visual landmark hints; Dagan: archive trust and shortcut; Oruun: lens crafting; Bram: mining safety; Kesh: dynamic dune hints; secondary NPCs use one greeting, one quest-state line, one completion line and one post-ending line. No generic NPC should repeat a long exposition block.

## 4. Five cinematic beat sheets
### Opening — “A Faísca”
1. Wide shot: ash falls over a silent bell tower.
2. Camera follows an ember into a buried workshop.
3. Veyr's core flickers; a distant bell answers.
4. Cut to playable control as Veyr stands.
5. First objective appears as a subtle journal note, not a forced waypoint.

### First boss victory — “O Sino Respira”
1. Warden's armor settles; ember light fades.
2. The bridge's bell rings once without being touched.
3. Orun appears at a safe distance and acknowledges the path is open.
4. Player regains control before the next exploration route.

### Midpoint reveal — “A História Rasurada”
1. Iria aligns three archive pages.
2. The council's original order appears as fragments, not a long exposition dump.
3. A memory echo of Maera contradicts the official record.
4. The player can inspect optional documents before leaving.

### Maera truth — “Uma Escolha Própria”
1. Veyr enters a reconstructed workshop.
2. Maera's echo explains the purpose of the living fragment.
3. The camera stays at player height; no grandiose hero framing.
4. Control returns with a new journal entry and an optional dialogue branch.

### Finale — “O Mundo que Escolhemos”
1. The Regente offers stillness; the player sees brief vignettes of hubs.
2. Player choice is presented only after the required story context.
3. The final scene reflects the chosen ending and NPC arcs.
4. Credits are skippable; post-credit scene hints at rebuilding, not a forced sequel hook.

## 5. Cutscene production rules
- Keep ordinary story scenes 15–35 seconds; major reveals 35–70 seconds.
- Every scene is skippable and subtitles are available.
- Do not lock the player out of optional dialogue after a scene.
- Use camera motion sparingly; never hide a control transition.
- Avoid long text walls; split lore into inspectable artifacts.
- Choices must show their immediate meaning and be recorded in the journal.
