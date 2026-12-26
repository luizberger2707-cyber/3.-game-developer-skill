# Complete Boss, NPC & Economy Design Bible
**Status:** Complete written pre-production specification; design-only, not implemented or playtested.

## 1. Global encounter contract
- Every attack has anticipation, active window, recovery, sound cue and a visual cue that does not rely on color alone.
- No boss attacks during camera transitions, forced dialogue or phase changes. Phase changes create a safe reposition window.
- No mandatory boss requires an optional ability or a particular weapon. All required mechanics are taught before use.
- Normal baseline: 6 player health units; common boss hits deal 1; a high-commitment hit may deal 2 only with a long tell and generous escape space.
- Regional boss target: 60–110 seconds for a first clear after learning. Optional/late bosses: 75–150 seconds. Checkpoint-to-arena runback under 20 seconds.
- Later phases remix taught patterns. Introduce no more than one new rule at a time.

## 2. Forty complete boss sheets
Each entry defines arena, pattern/phase escalation, readable counterplay and fixed reward. P1 is the opening phase; P2 begins around half health unless noted.

### Regional anchors
1. **Ashen Warden — Reino das Cinzas.** Arena: broad bell-foundry floor, central safe lane, low walls. P1: two-part sweep, then straight charge that locks direction after its tell and staggers at a wall. P2: delayed charge feint and one glowing ember lane. Read: shoulder lowers before charge; floor seams glow before ember line. Counter: bait wall impact, cross behind, punish recovery. Reward: Ashen Sigil and bell-bridge access; Impulso remains in a separate reward room. Retry: antechamber shrine.
2. **Thornmother Vire — Floresta Esmeralda.** Arena: root chamber, three stable islands, destructible pods. P1: one-sided root sweep and fixed three-seed fan. P2: marked floor-lane eruptions; destroying pods preserves safe islands. Read: bark plates open before fan; roots lift before eruption. Counter: relocate to stable island, punish rooted recovery. Reward: Raiz-Mãe Sigil and lift shortcut. Retry: lantern alcove.
3. **The Drowned Bell — Abismo Submerso.** Arena: submerged vault, three current pockets and dry ledges. P1: expanding sound rings at alternating heights. P2: delayed paired rings and gentle current drift, never overlapping the same height band. Read: rope tightens before ring; bubbles show current. Counter: move between pockets, strike housing during recoil. Reward: Maré Sigil and archive route. Retry: airlock.
4. **Ossuary Colossus — Deserto dos Ossos.** Arena: fossil amphitheatre, two raised shelves. P1: arm slam, opposite sweep, exposed core after head dip. P2: ribs shift platforms; falling debris has dust/ceiling-crack warning. Counter: use shelves, avoid marked debris, punish core. Reward: Ossuary Sigil and caravan route. Retry: fossil lift.
5. **Seraph of the Broken Lift — Cidade Celestial.** Arena: three broad lift platforms and fixed camera bounds. P1: visible gust cones and marked landing dive. P2: platforms rotate in a fixed order, then delayed crosswind. Read: wing angle and halo contraction. Counter: wait on stable ledge, punish after dive. Reward: Zênite Sigil and lift network. Retry: upper-district station.
6. **The Frozen Hour — Montanhas Congeladas.** Arena: ice observatory, stationary floors plus moving platforms. P1: frost chime freezes one platform, followed by ice sweep. P2: platforms resume in reverse order and a marked shard line appears. No attacks during transitions. Counter: use stationary floors and punish sweep recovery. Reward: Hora Sigil and glacier route. Retry: warm room.
7. **Cinder Sovereign — Vulcão Eterno.** Arena: basalt ring, four vents, safe outer stone. P1: heated armor, vent burst, marked stomp. P2: armor cools after heavy attacks and exposes core; one vent emits a warned plume. Counter: lure stomp, leave glowing basalt, punish cooled core. Reward: Primeiro Fogo Sigil and forge lift. Retry: cooled forge.
8. **The Mire Matron — Pântano dos Condenados.** Arena: shallow water, drifting pads, two permanently safe cleansing pools. P1: spore arcs and slow sweep. P2: pads drift on fixed paths; expanding cloud leaves a visible safe gap. Counter: stay near pool, cross gap, punish sweep. Reward: Brejo Sigil and settlement route. Retry: Lume's pool.
9. **Mycella, Shared Crown — Reino dos Cogumelos.** Arena: circular fungal court, stable platforms and bounce nodes. P1: two linked forms alternate sweep and spore orb, shared health. P2: one form repeats the previous attack after a clear delay; only one active at once. Read: active crown glow plus unique sound. Counter: use stable platform and punish active form. Voluntary memory-sharing choice changes scene only, never combat fairness. Reward: Coroa Micelial Sigil. Retry: market lift.
10. **The Unwritten Bishop — Catedral Esquecida.** Arena: nave with four glyph lanes and bells. P1: resonance wave along one lane, then slow staff arc. P2: stained-glass panels rotate a beam; bell creates counter pulse. Read: glyphs illuminate in travel order. Counter: use unlit lane and ring bell during exposure. Reward: Nave Sigil and crypt access. Retry: side chapel.
11. **Asha's Regret — Jardim das Almas.** Arena: reflective garden, clear foreground/background and central safe path. P1: projection repeats Veyr's dash after a delay; Asha sends petal arc. P2: two projections, but original has stable core shimmer and unique tone. Counter: identify original, avoid decoy, punish after arc. Reward: Jardim Sigil and memory-lake path. Retry: pavilion.
12. **The Engine Regent — Império Mecânico.** Arena: conveyor lane, stationary platforms and overhead gear. P1: conveyor push, gear sweep, piston strike. P2: piston exposes core and conveyor pauses; gear direction changes only after warning. Counter: leave lane before piston and punish core. Reward: Motor Sigil and central lift. Retry: maintenance bay.
13. **Leviathan of the Lost Port — Oceano Perdido.** Arena: shipyard pool, two wreck shelters and fixed eddies. P1: current surge across one lane, then tail sweep opposite. P2: wreck shifts after creak; safe cover remains visible, camera stays still. Counter: shelter during surge, strike head after sweep. Reward: Porto Sigil and deep route. Retry: dock air chamber.
14. **The Fracture Twin — Dimensão Fragmentada.** Arena: mirrored room, stable center and side ledges. P1: twin copies horizontal movement after fixed delay. P2: arena orientation swaps only after border cue and neutral pause; never reverses input instantly. Counter: stay center through swap and punish landing. Reward: Fracture Sigil and seam network. Retry: mirror chamber.
15. **The Empty Regent — Trono dos Antigos.** Arena: spacious throne hall, three separated lanes, no lethal pit. P1: measured melee, sweep and retreating pulse. P2: fixed sequence of three previously taught regional motifs, one at a time. P3: pause for choice already established by story flags; resumed combat uses simplified P1. Counter: use familiar cues and recovery. Reward: main ending resolution. Retry: throne antechamber.

### Optional and branching bosses
16. **Bell-Eater — Torre do Sino Oco.** Circular tower, two ledges. Alternates low/high sound pulses and short hop; core opens after a missed pulse. Switch ledges by pulse height; strike during quiet ring. Reward: Echo cache and bell lore. Retry: tower landing.
17. **Verdant Stag — Clareira Esmeralda.** Clearing with root wall and cleanse node. Charge breaks its own barricade; short shockwave follows stop. Sidestep, let wall break, then cleanse or punish. Choice changes grove scene; both outcomes give fixed reward. Retry: grove lantern.
18. **The Salt Archivist — Arquivo Afogado.** Rotating stacks around safe center. Uses slow memory orb, shelf sweep and paired orb return. Stay center during shelf movement; punish after return. Reward: map layer and lore. Retry: airlock.
19. **Dune Cartographer — Túmulo em Movimento.** Two layouts: sand floor and fossil walkway. Sand spiral warns layout swap; slow line projectile and marked burrow. Move to corner anchors, punish emergence. Reward: compass cosmetic and map markers. Retry: tomb entrance.
20. **Glasswing Matriarch — Subcidade Celestial.** Aerial chamber with three landing ledges. Dive arc, wing gust and marked falling-glass columns. Stay on ledge during gust; move between columns; punish landing. Reward: weapon technique pattern. Retry: undercity lift.
21. **The White Ram — Passagem Congelada.** Broad pass, brittle walls optional. Long charge, short feint, snow puff after impact. Dodge to either open side; wall break is never required. Reward: shortcut and ore cache. Retry: mountain camp.
22. **Forgeheart Twin — Câmara do Vulcão.** Twin platforms and safe center bridge. Guardians alternate active states; active one uses hammer arc or vent pulse, inactive one harmless. Chime marks switch; attack active target only. Reward: upgrade materials and forge lore. Retry: side room.
23. **The Mask Collector — Ninho das Máscaras.** Dry circular arena, three mask stands. One style at a time: wide sweep, spore arc or short dash. Mask silhouette and symbol announce style. Punish after committed move. Reward: cosmetic mask and Echo cache. Retry: mask alcove.
24. **The Capless King — Anel Micelial.** Bounce course with recovery platforms. Bounce slam, cap projectile and ground roll. Bounce timing is clear; missed bounce lands on recovery platform, not unavoidable damage. Reward: trial badge/cosmetic. Retry: course entrance.
25. **Choir of One Hundred — Cripta da Catedral.** Four sound lanes and two safe gaps. Lanes activate in rhythm; later one lane repeats after delay. Glyphs preview sequence; never activate all lanes together. Strike core during silence. Reward: resonance memory. Retry: crypt stair.
26. **The Namekeeper — Jardim das Almas.** Name archive with fixed center platform. Decoy echoes move in pairs; true target has unique chime and solid shadow; slow floor wave follows. Identify true target, jump wave, punish dispersal. Reward: NPC memory resolution. Retry: archive gate.
27. **D-0, First Automaton — Cofre de Protótipos.** Magnet floor, neutral platforms and polarity indicators. Slow piston, polarity pull, gear roll. Indicators warn attraction/repulsion; use neutral platforms and punish piston lock. Reward: polarity material and D-7 dialogue. Retry: service hatch.
28. **The Drowned Captain — Cemitério de Navios.** Stable ship deck with bounded tilt. Bell warns deck tilt, then anchor toss and cutlass arc. Brace on marked uphill area, avoid anchor circle, punish recovery. Reward: crew scene/current marker. Retry: ship airlock.
29. **The Unmade Veyr — Sala do Caminho Não Tomado.** Mirrored duel room. Copies one equipped traversal skill at a time, with visible cooldown ring, plus basic melee. Symbol announces copy; bait use and punish landing. Reward: memory aura/codex. Retry: mirror checkpoint.
30. **Maera's Last Test — Câmara de Memória.** Three short rooms: traversal, combat, reflection; checkpoint between rooms. Tests taught skill pair, two familiar enemy patterns, then a clear memory choice. No new combat mechanic or hidden penalty. Reward: Selo da Origem when stated prerequisites are met. Retry: per-room checkpoint.

### Late guardians and rematches
31. **The Anchorless — Dimensão.** Stable/unstable arena halves; floor pattern warns shifts. Slow fragment fan and ground pulse. Stand on stable half, punish after pulse. Reward: lore/cosmetic. Retry: fracture shelter.
32. **The First Architect — Cripta dos Fundadores.** Geometric chamber with broad center lane. Projectile grid always leaves a visible open lane, then staff sweep. Cross open lane and punish sweep. Reward: council history and upgrade material. Retry: crypt seal.
33. **The Root Beneath Roots — Floresta profunda.** Root cavern with three spore-lit safe pockets. Marked root sweep, delayed tendril and spore reveal. Move to revealed pocket, attack exposed node. Reward: forest seal/shortcut. Retry: deep grove shrine.
34. **The Tide Without Shore — Oceano profundo.** Current chamber with three fixed eddies. Current reverses after long audible cue; water blade and rising bubbles follow. Shelter in eddy, avoid blade, punish after column. Reward: ocean seal. Retry: pressure chamber.
35. **The Furnace That Remembers — Vulcão.** Familiar basalt ring and expanded safe rim. Combines vent and stomp cycles, never more than two patterns. Read independent cues, bait stomp, punish cooled window. Reward: mastery cosmetic/forge record. Retry: cooled forge.
36. **The Silent Choir — Catedral.** Sound crypt with floor glyphs and three source pillars. Previewed sound lanes; one pillar can be silenced. Read glyph order and cross quiet lane. Reward: mastery entry/material. Retry: choir antechamber.
37. **The Fourfold Sentinel — Dimensão.** Four compact rooms, checkpoint after each. Phase 1 dash, phase 2 gravity pulse, phase 3 mirror step, phase 4 one familiar pair. Each tests a previously taught mechanic. Reward: emblem/cosmetic. Retry: current phase.
38. **The Hollowed Maera — Câmara de Maera.** Wide memory workshop, no lethal hazards. Slow memory echoes and defensive pulse with deliberate listening pauses. Avoid echo lanes; waiting is always safe. Reward: final testimony/true-ending flag. Retry: workshop threshold.
39. **The Prime Anchor — Cofre das Quinze.** Spacious circular vault with traversal stations. Tests major abilities one at a time, then combines two known patterns with a gap. Each station previews requirement and is independently retryable. Reward: Prime Anchor seal. Retry: vault hub.
40. **Regente Vazio, Forma da Origem — Cofre da Origem.** Three stable platforms around central core. P1: enhanced but familiar Empty Regent melee/pulse. P2: fixed sequence of three regional motifs, one at a time. P3: slow expanding field with visible safe corridor; resolution follows established ending flags. No random unseen attacks. Reward: secret ending/codex. Retry: origin antechamber.

## 3. Complete state/dialogue coverage for 25 important NPCs
Shared states: Unmet → Introduced → QuestAvailable → QuestActive → QuestResolved → Epilogue. Every transition must have a line, visible animation or journal update. Optional arcs never block main progression. Services remain available at a hub or documented alternate vendor. Quest flags below are persistent IDs.

1. **Maera:** Introduced “Se você está ouvindo isto, a máquina não conseguiu decidir por você.” Active “Reúna as partes, mas não transforme minha memória numa ordem.” Resolved “Criei você com um fragmento da Origem. Não para obedecer, nem para me perdoar. Para escolher.” Epilogue “Faça algo que o erro não teria permitido.” Flags: maera_echo_1, maera_testimony_complete; testimony gates true ending only.
2. **Ancião Orun:** Introduced “Você acordou onde até as brasas esqueceram o próprio nome.” Active “A lembrança encontrou um lugar para repousar. Leve-a ao santuário.” Resolved “A ponte voltou a respirar. Não confunda silêncio com paz.” Epilogue “Você já não caminha como alguém perdido.” Flags: orun_memory_delivered, ashen_warden_defeated.
3. **Nima:** Introduced “Mapas mostram o que alguém teve coragem de procurar.” Active “Marcarei a porta que você viu; o que existe atrás dela ainda é seu.” Resolved “Seu mapa agora tem espaço para o desconhecido.” Epilogue “Deixei algumas margens em branco.” Flags: nima_map_service_unlocked, secret_discovered_count; service relocates to hub.
4. **Talo:** Introduced “Armas são perguntas feitas de metal.” Active “Traga o padrão da forja; posso ajustar o ritmo.” Resolved “O golpe ficou melhor porque combina com seu ritmo.” Epilogue “Guardei um molde para o próximo começo.” Flags: talo_pattern_found, weapon_tuning_unlocked; preview before purchase.
5. **Sera:** Introduced “Um santuário não é dono de quem descansa nele.” Active “Reúna os três fragmentos do sino e a passagem ficará segura.” Resolved “Qualquer viajante pode parar aqui sem pedir licença.” Epilogue “Ninguém precisa jurar lealdade para receber abrigo.” Flags: sera_bell_fragments_3, sera_shortcut_open.
6. **Iven:** Introduced “Carrego cartas porque as estradas não contam tudo.” Active “Entregue estas duas cartas; uma resposta pode abrir uma rota.” Resolved “As respostas chegaram. O caminho entre abrigos voltou a existir.” Epilogue “Agora levo notícias, não ordens.” Flags: iven_letter_a, iven_letter_b, iven_route_hint; letters persist across region changes.
7. **Aru:** Introduced “A floresta tenta sobreviver a uma ferida que não sabe nomear.” Active “Não corte as raízes. Encontre onde a lembrança está presa.” Resolved “As folhas voltaram a se mover sem pedir licença.” Epilogue “Aprendi a não podar todos os caminhos.” Flags: aru_root_nodes_3, verdant_stag_resolution; both stag outcomes acknowledged.
8. **Vell:** Introduced “A luz revela apenas o próximo lugar seguro.” Active “Acenda as lanternas e observe para onde cada sombra aponta.” Resolved “A clareira estava aqui; faltava alguém olhar.” Epilogue “Deixei uma lanterna acesa para quem vier.” Flags: vell_lanterns_3, vell_grove_revealed; hints reference visible landmarks.
9. **Mira:** Introduced “Debaixo d'água, até o som escolhe um caminho.” Active “Procure bolhas paradas. O arquivo segura o ar como uma frase.” Resolved “O sino lembra o mar de que existe uma superfície.” Epilogue “Agora podemos decidir o que merece ser lembrado.” Flags: mira_archive_plates_3, drowned_bell_clapper; optional quest never gates basic swimming.
10. **Dagan:** Introduced “Protejo este arquivo porque alguém precisa lembrar quem ficou.” Active “Abra uma passagem segura. Preciso que volte.” Resolved “Você ganhou minha confiança. A rota de superfície está aberta.” Epilogue “O arquivo já não precisa de um guardião solitário.” Flags: dagan_trust 0–2, dagan_surface_shortcut; trust affects shortcut/dialogue only.
11. **Kesh:** Introduced “As dunas mudam, mas os ossos apontam para onde o vento não mente.” Active “Registre os três marcos em estados diferentes da tempestade.” Resolved “Seu mapa admite quando está errado. É o melhor tipo.” Epilogue “As rotas mudam; continuarei desenhando.” Flags: kesh_landmarks_3; hints never target inaccessible rooms.
12. **Oruun, vidreiro:** Introduced “A luz não mente; nossas lentes escolhem o que deixar passar.” Active “Traga o vidro raro. Farei uma lente que revela a costura.” Resolved “Agora você pode ver o que a parede escondia.” Epilogue “Minha oficina ficará na cidade.” Flags: oruun_lens_crafted, memory_lens_hint; optional clue has environmental alternative.
13. **Elyra:** Introduced “A cidade flutua porque alguém paga o peso.” Active “Reúna os registros. Quero que todos vejam as fundações.” Resolved “A verdade não derrubou a cidade.” Epilogue “O conselho agora presta contas a quem sustenta a cidade.” Flags: elyra_ledgers_3, city_energy_truth; changes ambience/epilogue only.
14. **Irmão Cael:** Introduced “Uma hora parada parece misericórdia até perceber quem ficou preso.” Active “Posso manter este instante ou permitir que o mundo mude. Não escolho por você.” Resolved-release “O frio não foi embora. Mas o tempo voltou a pertencer a todos.” Epilogue-preserve “Mantivemos um abrigo para quem ainda precisa de tempo.” Choice flag cael_hour_choice=release|preserve; equal-value rewards and services.
15. **Bram:** Introduced “Minério nenhum vale uma estrada sem volta.” Active “Limpe os três desabamentos e marque uma rota de retirada.” Resolved “A equipe sabe onde trabalhar e onde parar.” Epilogue “A mina funciona em turnos seguros.” Flags: bram_safe_route, anchor_ore_reward.
16. **Vaska:** Introduced “O fogo às vezes revela o que estava escondido.” Active “As inscrições ensinam quando deixar a forja apagar.” Resolved “Não é uma arma nova; é uma nova maneira de decidir.” Epilogue “A forja aceita aprendizes, não juramentos.” Flags: vaska_first_fire_complete, weapon_technique_unlocked; horizontal upgrade only.
17. **Lume:** Introduced “Chamaram este lugar de condenado para não perguntar quem o condenou.” Active “A água limpa não mata a raiz. Mostra onde começou.” Resolved “A aldeia pode escolher o que cultivar.” Epilogue “As piscinas continuam abertas.” Flags: lume_corruption_source, swamp_pool_safe.
18. **Pip:** Introduced “Perdi umas lembranças. Se encontrar duas, fique com uma história.” Active “Aquela risada parece familiar. Talvez seja minha.” Resolved “Minha loja voltou! Não lembro de abrir, mas lembro de gostar daqui.” Epilogue “Vendo mapas, fungos e histórias.” Flags: pip_memories_3, pip_shop_restored.
19. **Rainha Mycella:** Introduced “Uma mente só não discute. Também não pergunta se todos concordam.” Active “Podemos compartilhar lembranças por vontade própria.” Resolved “Hoje ouvimos uns aos outros. Amanhã talvez discordemos.” Epilogue “A coroa representa muitas vozes.” Choice mycella_memory_accord=voluntary|separate; scene only, no combat or ending lock.
20. **Iria:** Introduced “A história oficial tem margens muito limpas.” Active “Não procure uma versão perfeita. Procure partes que não combinam.” Resolved “O arquivo pode contar a história sem uma única mão.” Epilogue “As novas páginas terão mais de uma assinatura.” Flags: iria_pages_3, council_history_revealed.
21. **Noam:** Introduced “Uma nota não abre a porta. A pausa depois dela, talvez.” Active “Escute o espaço entre os sinos.” Resolved “A catedral voltou a responder.” Epilogue “Cada pessoa pode cantar uma parte.” Flags: noam_melody_complete, echo_chambers_open; audio clue also has visual glyph/subtitle.
22. **Asha:** Introduced “Algumas lembranças pedem companhia. Outras pedem despedida.” Active “Não apague o que aconteceu. Ajude cada pessoa a escolher.” Resolved “O jardim não ficou vazio. Ficou capaz de crescer.” Epilogue “Há espaço para quem ainda não está pronto.” Flags: asha_echoes_3, garden_route_open.
23. **D-7:** Introduced “PROTOCOLO AUSENTE. IDENTIDADE NÃO ENCONTRADA. Você sabe quem eu deveria ser?” Active “Qual registro parece uma escolha, não uma ordem?” Resolved “Encontrei um nome que posso escolher carregar.” Epilogue “Posso acompanhar viajantes, não como ferramenta.” Flags: d7_identity_restored, d7_travelling_helper; helper is never mandatory.
24. **Capitã Thessa:** Introduced “O oceano esconde respostas que mudam quem pergunta.” Active “Reúna a tripulação. Cada pessoa muda o que chamamos de casa.” Resolved “Agora não precisamos enfrentar o mar sozinhos.” Epilogue “O porto recebe quem precisa de passagem.” Flags: thessa_crew_3, safe_port_hub.
25. **Regente Vazio:** Introduced-statue “Vocês chamam de escolha o peso de carregar possibilidades. Eu posso retirar esse peso.” Active “Um mundo sem conflito só precisa que todos aceitem o mesmo silêncio.” Resolved “Então a diferença continuará. Ninguém saberá se foi suficiente.” Epilogue: no friendly hub state; final line enters codex. Flags: regent_statue_seen, empty_regent_defeated, ending_choice; ending requirements reviewable before commitment.

## 4. First-pass numeric economy

### Resource roles and caps
| Resource | Start | Cap | Sources / use |
|---|---:|---:|---|
| Fragmentos de Memória (FM) | 0 | 99 | fixed lore objects; selected permanent upgrades |
| Minério de Âncora (MA) | 0 | 99 | fixed caches, quests, bosses; weapon tuning |
| Ecos (E) | 0 | 999 | secrets, side quests, optional bosses; cosmetics/hints |
| Marcas de Região (MR) | 0 | 15 flags | regional anchors; map/hub milestones |
| Health units | 6 | 10 | four fixed milestones |
| Heal charges | 2 | 5 | three named shrine milestones |

Rules: no mandatory main-path purchase; no random loot dependency; common enemies do not provide repeatable currency. If a capped unique reward is collected, preserve it in its source chest/journal rather than silently discarding it.

### Weapon tuning (same curve for all ten weapons)
| Rank | Cost | Design effect |
|---|---|---|
| 1 | 3 MA + 1 FM | alternate light-chain finisher or utility |
| 2 | 5 MA + 2 FM | heavy follow-up or recovery option |
| 3 | 8 MA + 3 FM | weapon-specific technique |
Respec is free at a hub. Preview every move before purchase. Total raw damage increase across all ranks is capped at +10%; upgrades are horizontal, and the starter weapon remains viable.

### Health and healing milestones
| Upgrade | Cost / condition | Effect |
|---|---|---|
| Health 1 | 2 FM + first regional seal | +1 health |
| Health 2 | 4 FM + 5 regional seals | +1 health |
| Health 3 | 6 FM + 10 regional seals | +1 health |
| Health 4 | 8 FM + 15 regional seals | +1 health, cap 10 |
| Heal charge | fixed shrine quest in Acts II, III, IV | +1 charge, cap 5 |
| Shrine refill | free | restore current charges |
No health/heal upgrade is sold for Ecos or required to defeat a boss.

### Optional Ecos price bands
| Purchase | Cost |
|---|---:|
| Small map hint | 8 E |
| Music memory | 15 E |
| Basic cosmetic recolor | 20 E |
| Regional cosmetic | 35 E |
| Unique aura/trail | 60 E |
| Full regional map annotations | 25 E |
Gameplay-critical map information is always discoverable without spending Ecos. A curious player finding about half of optional caches and completing 8–12 side quests should afford several cosmetics and a few hints, not every item.

### Reward budgets
- Common enemy: no guaranteed currency; any cache is fixed and one-time, 1–2 MA.
- Elite: one-time cache of 1–2 MA or 3–5 E, not both by default.
- Regional anchor: 2 MA, 2 FM, one MR flag and fixed story/route reward.
- Optional boss: 3–5 E plus one themed reward; selected bosses may instead grant 1–2 MA.
- Side quest: 1–2 FM, or 2–4 MA, or 5–12 E depending on purpose; do not award all resources for every quest.
- Secret room: one primary reward plus one lore reward, avoiding stacked permanent power.
- Main-route fixed rewards should total at least 30 MA and 30 FM before optional content, enough for one full weapon tune path and several health milestones without grinding.
- Ecos remain cosmetic-focused and cannot trivialize combat.

### Shop and persistence safeguards
Prices are fixed and shown before confirmation. No randomized progression stock. Unique required items cannot be permanently missed. If resources are insufficient, show exact shortfall and at least one nearby fixed source. Weapon tuning is reversible; cosmetic purchases are permanent. Quest rewards use unique persistent IDs. Save totals and transaction flags atomically to prevent duplication/loss.

## 5. Validation plan — still required
1. Build a resource spreadsheet/simulation across the 15-region critical route and all fixed rewards.
2. Simulate critical-path, curious explorer (8–12 side quests) and completionist profiles; none may need grind.
3. Playtest each boss at 6, 8 and 10 health; record time-to-clear, hits taken, death source and healing windows.
4. Test every boss with starter weapon and no optional ability.
5. Test controller, keyboard, reduced-flash, high-contrast and visual alternatives to audio cues.
6. Revisit all numbers after vertical-slice playtests.

## 6. Completion status
- [x] All 40 bosses have arena, phases/moves, tells, counterplay, reward and retry design.
- [x] All 25 NPCs have state-based dialogue, persistent flags and epilogue behavior.
- [x] Economy has resource roles, caps, cost curves, reward budgets and anti-grind rules.
- [ ] Numerical simulation and in-engine playtests validate the proposed values.
- [ ] Dialogue and encounters are implemented and reviewed in context.

**This completes written design only. It does not mean bosses, NPCs, economy, art, levels or balance are implemented or verified in the running game.**


## 7. Runtime implementation status — 2026-12-26
The prototype now includes 40 individual boss scene resources backed by a shared data-driven controller, plus 25 individual NPC scenes, six dialogue states per NPC, persistent quest objective tracking, and region-level spawn helpers. The shared boss controller currently implements pattern families and common combat states; it is not yet 40 bespoke, fully animated encounter implementations. NPC quest objective data and persistence are implemented, but each objective still needs to be wired to its specific in-world collectibles, triggers, choices and endings. All scenes and data require a successful CI run and human playtesting before production approval.


## 8. Final prototype test result
Godot CI run 137 passed on commit `05b1c42f43b3514bedfa0b5b89f9fdf73968c978`. It imported the project, launched the main scene, initialized all 40 individual boss scenes and all 25 individual NPC scenes, validated 150 dialogue lines, exercised persistent quest progression, and checked the Empty Regent phase/defeat flow. See `docs/BOSS_NPC_RUNTIME_TEST_REPORT.md` for details.

This is a successful prototype/runtime validation, not a production-completion claim. Bosses still share a controller and placeholder art; NPC quest pickups and story branches are not yet placed and wired throughout the other 14 region levels. Human playtesting and final animation/audio/visual work remain.
