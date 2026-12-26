# Progression, Quests & Systems Bible
**Status:** Design-only specification. Do not treat these systems as implemented.
This document completes the planned content design before gameplay production begins.

## 1. Veyr — protagonist design
**Silhouette:** Compact, agile artificial being; charcoal ceramic body plates, a warm amber core visible through a narrow chest seam, pale cloth mantle that moves independently, and a smooth mask with two expressive light slits. Keep proportions readable at gameplay scale.
**Personality:** Quiet, observant and curious. Veyr communicates through posture, gestures and short resonance tones; player choices define the emotional reading.
**Motivation:** Discover why Maera created him and decide what the Coração-Âncora should become.
**Animation states:** Idle, look-around, walk, run, start/stop, jump, fall, land, wall contact, dash, attack light/heavy, hurt, heal, interact, swim, climb, ability cast, death/respawn, victory.
**Readability rule:** Every action has anticipation, active frame and recovery. Core glow changes color/intensity for state feedback, never as the only indicator.

## 2. Abilities — 22 planned unlocks
Abilities should serve both traversal and combat where sensible. Mandatory gates are taught in a safe room before being required.

1. **Impulso** — short horizontal dash; initial mobility unlock.
2. **Gancho de Esporos** — grapple to marked organic nodes.
3. **Pulso de Maré** — redirects currents and activates water conduits.
4. **Véu de Areia** — passes through marked sand membranes.
5. **Asa de Retorno** — second controlled air burst; limited steering.
6. **Âncora Gravitacional** — cling to marked magnetic/gravity surfaces.
7. **Núcleo Térmico** — converts marked heat vents into launch pads.
8. **Sopro Purificador** — clears corrupted growth and exposes hidden symbols.
9. **Passo Micelial** — bounce-chain from fungal surfaces with aerial steering.
10. **Ressonância** — activates sound mechanisms and reveals echo traces.
11. **Passagem Etérea** — crosses marked spectral barriers for a short duration.
12. **Chave de Fase** — toggles designated machinery between two stable states.
13. **Maré Reversa** — reverses selected currents and moving hazards briefly.
14. **Síntese** — contextual combo of two equipped traversal abilities; endgame unlock.
15. **Escalada de Fenda** — wall cling on marked fracture stone.
16. **Mergulho de Pressão** — controlled underwater descent and pressure release.
17. **Salto de Cinza** — rebound from marked ash vents.
18. **Lente de Memória** — reveals hidden memory objects and false walls.
19. **Pulso de Âncora** — briefly stabilizes moving platforms.
20. **Passo de Eco** — short rewind to the last safe ground position; no combat damage rewind.
21. **Voo de Corrente** — ride marked wind/current streams for longer routes.
22. **Selo da Origem** — optional endgame ability that opens lore vaults; not needed to finish the main story.

### Ability acquisition and gate audit
- Every mandatory ability has a tutorial encounter before its first mandatory gate.
- The map records discovered gate symbols and indicates whether the player has the required ability.
- Optional abilities never become mandatory for a basic ending.
- If an ability can be missed, its acquisition location remains accessible later.
- Rebindable inputs and alternate accessibility mode must be supported.

## 3. Weapons — 10 planned styles
Veyr equips one primary weapon at a time. Weapons change range, rhythm and utility; no weapon is strictly best in every situation.

1. **Lâmina de Cinza** — balanced short blade; reliable starter.
2. **Lança de Raiz** — long reach, slower recovery; can strike distant switches.
3. **Lâminas Gêmeas** — fast short combo, lower stagger.
4. **Martelo de Forja** — slow heavy hit; breaks marked brittle objects.
5. **Arco de Maré** — ranged energy shot; limited charge, activates distant targets.
6. **Foice de Eco** — returning arc; can hit targets on both paths.
7. **Manoplas Miceliais** — close-range impact; interacts with bounce nodes.
8. **Estilete de Fase** — precise quick strike; briefly marks spectral enemies.
9. **Cetro de Âncora** — slow pulse; stabilizes certain combat hazards.
10. **Lâmina da Origem** — endgame balanced weapon; unlocks an alternate final animation, not a required power advantage.

Weapon upgrades should be horizontal: new move properties, alternate combos or utility, not endless damage inflation. The player can preview move timing before spending resources.

## 4. Core resources and upgrades
- **Fragmentos de Memória:** lore and optional upgrades; never required in large quantities to proceed.
- **Minério de Âncora:** weapon crafting and repairs; placed along exploration loops.
- **Marcas de Região:** unlock map annotations and hub services.
- **Cargas de Cura:** limited healing resource replenished at shrines; upgrades add capacity gradually.
- **Ecos:** optional currency for cosmetics, music memories and map hints.

Avoid random loot dependence. Bosses and quest rewards are fixed and communicated before major choices.

## 5. Main story — 5 acts
**Act I: A Faísca (Reino das Cinzas / Floresta)** — Veyr awakens, meets Orun and learns that a memory fragment reacts to his core. First hint that the Ruptura was deliberate.
**Act II: As Leis Partidas (Abismo / Deserto / Cidade / Montanhas / Vulcão)** — each region reveals a different physical law and a piece of the old council's decision. Veyr learns that the Anchors are not simply broken machines.
**Act III: O Preço da Ordem (Pântano / Cogumelos / Catedral / Jardim)** — the player sees communities choosing between safety and individuality. Maera's role becomes clear; the Regente is revealed as a former Arquiteto.
**Act IV: O Mundo que Escolhemos (Império / Oceano / Dimensão)** — the remaining Anchors converge. NPC arcs and optional memories shape who can help Veyr and what choices are available.
**Act V: A Última Âncora (Trono)** — Veyr confronts the Regente and chooses the future of Elyndra.

## 6. Four endings
1. **Final — Remendar o Mundo (standard):** Veyr reconnects the Anchors without erasing the differences between regions. Requires completing the main path and choosing restoration over control.
2. **Final — Um Só Silêncio:** Veyr accepts the Regente's offer; the world becomes stable but frozen in one imposed memory. This is a deliberate tragic route, not framed as a reward.
3. **Final — Mil Mundos Possíveis (true):** Veyr uses the complete memory archive and Maera's testimony to let communities choose how to share the Anchors. Requires the optional memory chain and key NPC resolutions; hints are discoverable in-world.
4. **Final — A Origem Livre (secret):** Veyr releases the Origem from the old machine entirely. Requires the Selo da Origem, all 15 regional memory seals and the Maera's Last Test encounter. The world changes, but the future is left open.

No ending should require a perfect run, no-hit boss fight or missable collectible without warning.

## 7. 50 side quests
Quest design standard: every quest has a clear giver, a visible clue, a finite objective and a reward. Multi-step quests update dialogue and the journal. No quest can softlock a main ability.

### Kingdom of Ash (1–4)
1. **Cinzas que Cantam** — Orun asks Veyr to recover a memory shard; unlocks the first lore entry.
2. **Sinos sem Voz** — Sera asks for three bell fragments; opens a safe shortcut.
3. **A Forja Adormecida** — Talo needs a forge pattern; unlocks starter weapon tuning.
4. **Cartas ao Braseiro** — Iven asks Veyr to deliver two letters; reveals a hidden rest point.

### Emerald Forest (5–7)
5. **Raiz Doente** — Aru asks to cleanse three root nodes; opens a healing pool.
6. **Luzes no Lago** — Vell asks to relight lanterns; reveals a hidden grove.
7. **O Cervo Perdido** — find the Verdant Stag and choose to cleanse or fight it; changes a later NPC scene.

### Sunken Abyss (8–10)
8. **Mapa Afogado** — Mira asks for three archive plates; unlocks a map layer.
9. **O Sino no Fundo** — recover the bell's missing clapper; grants a current marker.
10. **Sal para os Vivos** — Dagan needs a safe passage opened; creates a shortcut to the surface.

### Bone Desert (11–13)
11. **Dunas que Mudam** — Kesh asks for landmarks from three sand states; map hint reward.
12. **Vidro do Amanhã** — Oruun needs a rare lens; unlocks a light-puzzle hint.
13. **A Caravana Petrificada** — locate the caravan's route record; reveals an optional boss chamber.

### Celestial City (14–16)
14. **O Peso do Céu** — Elyra asks for energy ledgers; exposes the council's hidden cost.
15. **Elevadores em Greve** — restore three lift relays; opens a vertical shortcut.
16. **Um Distrito Esquecido** — find the unlisted district; grants a unique cosmetic.

### Frozen Mountains (17–19)
17. **A Hora Imóvel** — help Cael decide whether to release the frozen hour; changes the monastery hub.
18. **Minério Seguro** — Bram asks to clear a safe mining route; unlocks upgrade material.
19. **A Aurora Guardada** — align observatory lenses; reveals a memory echo.

### Eternal Volcano (20–22)
20. **O Primeiro Fogo** — Vaska asks for three forge inscriptions; unlocks a weapon technique.
21. **Válvulas do Caldeirão** — stabilize heat vents; creates a safe traversal loop.
22. **O Nome da Fornalha** — discover the volcano's original purpose; lore and cosmetic reward.

### Condemned Swamp (23–25)
23. **Máscaras de Barro** — Lume asks for three mask pieces; opens a cleansing pool.
24. **A Água que Cura** — find the source of the corruption; changes safe-zone ambience.
25. **Vozes no Poço** — record three echo voices; unlocks an optional chamber.

### Mushroom Kingdom (26–28)
26. **Memórias de Pip** — recover Pip's scattered memories; restores his shop.
27. **Um Reino, Muitas Vozes** — help Mycella hold a voluntary memory gathering; affects her boss dialogue.
28. **O Anel Pequeno** — find the hidden miniature village; grants a unique map stamp.

### Forgotten Cathedral (29–32)
29. **O Livro Rasurado** — Iria asks for missing history pages; reveals the truth about the council.
30. **A Canção Certa** — help Noam reconstruct a melody; unlocks resonance chambers.
31. **Nomes na Pedra** — read the names hidden in the crypt; grants a memory seal.
32. **O Bispo sem História** — uncover the bishop's original identity; changes optional boss context.

### Soul Garden (33–35)
33. **Deixar Ir** — help Asha guide three repeating memories to rest; unlocks a peaceful garden route.
34. **O Lago dos Nomes** — recover lost names; expands the lore archive.
35. **Uma Flor para Maera** — plant a memory seed; required clue for the true ending, never a hidden key.

### Mechanical Empire (36–38)
36. **Protocolo D-7** — restore D-7's identity; makes it a travelling helper.
37. **A Linha Parada** — repair three assembly relays; opens a shortcut.
38. **Ordens Antigas** — find the original command record; reveals why the machines remain active.

### Lost Ocean (39–42)
39. **Tripulação à Deriva** — reunite Thessa's crew; unlocks a safe port hub.
40. **Biblioteca de Sal** — recover three salt-sealed volumes; lore and map layer.
41. **O Porto Invertido** — stabilize the port's current; opens a return route.
42. **O Último Mergulho** — find the lost dive bell; grants an optional upgrade.

### Fractured Dimension (43–46)
43. **Duas Versões** — compare two versions of one room; reveals a shortcut.
44. **O Caminho Não Tomado** — find the alternate memory echo; lore reward.
45. **A Outra Veyr** — resolve the Unmade Veyr encounter; grants a cosmetic aura.
46. **Pontos de Costura** — stabilize three fracture seams; opens the route to the final region.

### Endgame / cross-region (47–50)
47. **O Testamento de Maera** — assemble her complete testimony; key to the true ending.
48. **As Quinze Âncoras** — discover all regional seals; unlocks the secret memory vault.
49. **A Última Prova** — complete Maera's Last Test; grants the Selo da Origem.
50. **Um Lugar para Recomeçar** — help at least five hubs prepare for the future; adds an epilogue scene to the standard and true endings.

## 8. Secret areas and collectibles
Plan at least 30 named secrets, two per region:
1. Oficina de Maera (Cinzas); 2. Torre do Sino Oco (Cinzas).
3. Árvore de Dentro (Floresta); 4. Clareira das Lanternas (Floresta).
5. Arquivo da Concha (Abismo); 6. Fenda do Eco (Abismo).
7. Túmulo em Movimento (Deserto); 8. Câmara do Vidro (Deserto).
9. Distrito sob as Nuvens (Cidade); 10. Varanda do Zênite (Cidade).
11. Gruta Morna (Montanhas); 12. Observatório Cego (Montanhas).
13. Tubo de Lava Fria (Vulcão); 14. Forja sem Chama (Vulcão).
15. Câmara do Sino (Pântano); 16. Ninho das Máscaras (Pântano).
17. Aldeia do Anel (Cogumelos); 18. Torre dos Chapéus (Cogumelos).
19. Câmara Mutável (Catedral); 20. Cripta dos Fundadores (Catedral).
21. Jardim Reconstruído (Jardim); 22. Estufa dos Ausentes (Jardim).
23. Piso dos Protótipos (Império); 24. Arquivo de Cerâmica (Império).
25. Cemitério de Navios (Oceano); 26. Biblioteca de Sal (Oceano).
27. Sala do Caminho Não Tomado (Dimensão); 28. Espelho da Origem (Dimensão).
29. Cofre das Quinze (Trono); 30. Câmara de Maera (Trono).

## 9. UI, accessibility and player comfort
- World map reveals explored rooms and shows known locked gates with symbol + required ability.
- Journal tracks main quest, side quests, NPC updates and discovered lore separately.
- Boss health appears only after the encounter begins; phase transitions are communicated visually and audibly.
- Options: text size, high-contrast interactables, reduced screen shake, reduced flashes, remappable controls, hold/toggle options, subtitle size/background, audio sliders and controller support.
- Never use color alone to communicate danger or puzzle states.
- Provide a practice room for advanced movement and boss pattern learning.
- Save after major quest flags, boss victories and checkpoint activation; preserve a backup save on interrupted writes.

## 10. Production gates — what “design ready” means
Before implementation begins, the design package must pass:
1. All 15 regions have identity, landmarks, traversal language, conflict, unlock and connections.
2. The world graph has no mandatory softlocks and every gate has a tutorial-before-test rule.
3. The 25 NPCs have purpose, location, state changes and quest links.
4. The 80 enemy variants have readable roles and belong to a region.
5. All 40 bosses have a unique lesson, arena language and fair retry flow.
6. The 22 abilities and 10 weapons have defined uses and no required circular dependency.
7. The 50 side quests have giver, objective and reward.
8. The four endings have explicit requirements and are not accidentally missable.
9. Accessibility and save-state requirements are included from the beginning.
10. Only after this design review should the user authorize implementation.