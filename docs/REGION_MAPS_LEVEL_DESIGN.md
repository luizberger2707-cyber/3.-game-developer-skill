# Region Maps & Level Design Blueprint
**Status: design-only.** These are room-graph and encounter-layout specifications, not Godot scenes or playable maps.
**Map notation:** A → B means a normal connection; [gate] means an ability gate; (loop) means a shortcut returning to an earlier room. Every room should be independently readable and have a clear landmark.

## Global map architecture
Each region is a cluster of 8–12 named rooms with at least one safe/rest room, one traversal tutorial, one optional secret, one shortcut loop and one boss approach. The first-discovery route is readable, but cross-links open non-linearly. Use a consistent room grid for navigation, but vary room dimensions to create scale and pacing.

### 01. Reino das Cinzas — target 10 rooms
1. **Pórtico do Despertar** — safe introduction; Veyr wakes beside a dormant shrine.
2. **Rua das Cinzas** — flat movement tutorial; two low-risk crawler encounters.
3. **Pátio dos Sinos** — first vertical platforming; bell landmark visible in background.
4. **Viela do Carvão** — narrow combat room; teaches spacing against Sootlings.
5. **Forja Sepultada** — hub-adjacent NPC room; Talo's future forge.
6. **Galeria de Fuligem** — ceiling enemy tutorial; connects back to Pátio.
7. **Ponte dos Sinos** — first mini-encounter; collapsing but clearly signaled floor.
8. **Torre do Sino Oco** — optional secret; Bell-Eater side boss and lore cache.
9. **Santuário do Último Braseiro** — checkpoint and Elder Orun hub; connects to all early routes.
10. **Arena do Guardião Cinéreo** — Ashen Warden; short safe return from checkpoint.
Connections: 1→2→3→4→5→7→10; 3↔6↔5 loop; 7→8 secret; 5↔9 safe hub. Floresta gate opens from 7 after boss.

### 02. Floresta Esmeralda — target 10 rooms
1. **Trilha das Lanternas** — entry from Cinzas; landmark Raiz-Mãe visible.
2. **Clareira dos Saltos** — safe grapple tutorial using Gancho nodes after unlock.
3. **Raízes Suspensas** — vertical traversal; optional upper route.
4. **Lago das Lanternas** — hub with Aru and Vell; map station.
5. **Bosque dos Espinhos** — thorn hazard lanes with visible wind-up.
6. **Observatório Coberto** — puzzle room; opens a shortcut to 2.
7. **Ninho da Raiz-Mãe** — enemy ecology encounter and quest objective.
8. **Árvore de Dentro** — secret room; interior changes after a world-state flag.
9. **Jardim das Sementes** — Thornmother Vire arena; multiple safe platforms.
10. **Passagem do Brejo** — cross-link to Pântano, initially sealed by corruption.
Connections: 1→2→3→4→5→7→9; 3↔6↔4 loop; 2→8 secret; 7→10 cross-link after Sopro Purificador.

### 03. Abismo Submerso — target 9 rooms
1. **Doca Afogada** — entry and Mira's safe dock.
2. **Elevador Afogado** — vertical lift tutorial; current puzzle.
3. **Jardim de Coral** — broad swim room with safe air pockets.
4. **Túnel de Pressão** — teaches pressure doors before requiring them.
5. **Arquivo da Concha** — secret archive and lore.
6. **Fenda do Eco** — optional Echo Ray challenge and shortcut.
7. **Catedral de Coral** — main traversal gauntlet; sound ring hazards.
8. **Sino Submerso** — The Drowned Bell arena.
9. **Canal do Deserto** — exit toward Deserto after current mechanism.
Connections: 1→2→3→4→7→8→9; 3↔5 secret; 4↔6 loop; 9↔Oceano later.

### 04. Deserto dos Ossos — target 9 rooms
1. **Portão da Caravana** — Kesh's camp and map hub.
2. **Dunas Brancas** — wind lanes; safe route visible via fossil spines.
3. **Mar de Costelas** — large navigation room; sand state changes.
4. **Poço de Vidro** — light puzzle; Oruun lens quest.
5. **Túmulo em Movimento** — optional secret boss route.
6. **Cânion das Vértebras** — vertical climb and fossil archer tutorial.
7. **Farol de Vidro** — checkpoint and map landmark.
8. **Câmara do Colosso** — Ossuary Colossus arena.
9. **Elevador do Zênite** — exit to Cidade Celestial.
Connections: 1→2→3→6→7→8→9; 3↔4↔2 loop; 5 branches from 3.

### 05. Cidade Celestial — target 9 rooms
1. **Praça dos Elevadores** — central hub and Elyra.
2. **Distrito Suspenso** — wide platforming room with wind lanes.
3. **Arquivo dos Ventos** — map/lore room; wind puzzle.
4. **Ponte do Zênite** — narrow aerial challenge with generous checkpoints.
5. **Distrito sob as Nuvens** — hidden lower district.
6. **Torre dos Cabos** — vertical machinery puzzle.
7. **Jardins do Conselho** — combat room and story reveal.
8. **Plataforma do Serafim** — Seraph of the Broken Lift arena.
9. **Portal Boreal** — exit to Montanhas.
Connections: 1→2→4→7→8→9; 2↔3↔1 loop; 2→5 secret; 4↔6↔7 loop.

### 06. Montanhas Congeladas — target 9 rooms
1. **Passo do Degelo** — entry, Cael's monastery hub.
2. **Ponte de Gelo Azul** — sliding traversal tutorial.
3. **Gruta Morna** — optional safe community and secret.
4. **Observatório Boreal** — lens puzzle and memory clue.
5. **Encosta dos Carneiros** — charge enemy tutorial; breakable wall hint.
6. **Mosteiro da Hora Imóvel** — story hub and checkpoint.
7. **Galeria do Glaciar** — brittle ice platform route.
8. **Câmara da Hora** — The Frozen Hour arena.
9. **Túnel da Caldeira** — route to Vulcão.
Connections: 1→2→5→6→7→8→9; 2↔3 secret; 6↔4 loop.

### 07. Vulcão Eterno — target 9 rooms
1. **Mina Rubra** — Bram/Vaska support hub.
2. **Galeria Basáltica** — heat vent tutorial.
3. **Caldeira dos Reis** — broad hazard room with safe islands.
4. **Válvulas do Caldeirão** — multi-room mechanism; opens return shortcut.
5. **Forja sem Chama** — secret weapon technique.
6. **Tubo de Lava Fria** — secret traversal challenge.
7. **Câmara do Primeiro Fogo** — lore and checkpoint.
8. **Trono de Escória** — Cinder Sovereign arena.
9. **Elevador do Brejo** — cross-link to Pântano and late shortcut to Império.
Connections: 1→2→3→4→7→8→9; 3↔5 optional; 4↔6 secret.

### 08. Pântano dos Condenados — target 9 rooms
1. **Passarela das Máscaras** — Lume's hub.
2. **Brejo das Lanternas** — reed enemy tutorial.
3. **Poço das Vozes** — echo side quest and puzzle.
4. **Ponte dos Sapos** — floating-pad traversal.
5. **Câmara do Sino** — secret underwater bell room.
6. **Ninho das Máscaras** — optional Mask Collector encounter.
7. **Piscinas de Purificação** — safe zone and Sopro tutorial.
8. **Coração do Brejo** — Mire Matron arena.
9. **Anel Micelial** — exit to Mushroom Kingdom.
Connections: 1→2→4→7→8→9; 2↔3↔1 loop; 4→5 secret; 4→6 optional.

### 09. Reino dos Cogumelos — target 9 rooms
1. **Mercado Micelial** — Pip and Mycella hub.
2. **Campos de Chapéus** — bounce tutorial.
3. **Torre dos Chapéus** — vertical platform route.
4. **Anel Pequeno** — secret miniature village.
5. **Jardim de Esporos** — enemy ecology and quest.
6. **Ponte das Hifas** — shortcut puzzle.
7. **Salão das Muitas Vozes** — Mycella story scene.
8. **Coroa Compartilhada** — Mycella boss arena.
9. **Canais de Sal** — route to Oceano, opened later.
Connections: 1→2→3→5→7→8→9; 2↔4 secret; 5↔6↔1 loop.

### 10. Catedral Esquecida — target 10 rooms
1. **Escadaria Sem Nome** — entry from Cinzas late gate.
2. **Nave Sem Nome** — large central landmark and Iria.
3. **Galeria dos Ecos** — Ressonância tutorial.
4. **Cripta dos Fundadores** — secret lore vault.
5. **Campanário Partido** — vertical sound puzzle.
6. **Arquivo Rasurado** — NPC quest room.
7. **Pátio das Vidraças** — light combat and glass enemies.
8. **Câmara do Bispo** — Unwritten Bishop arena.
9. **Coro de Pedra** — optional Choir of One Hundred.
10. **Jardim dos Nomes** — connection to Jardim das Almas.
Connections: 1→2→3→5→7→8; 2↔6↔3 loop; 3→4 secret; 8→10; 7→9 optional.

### 11. Jardim das Almas — target 9 rooms
1. **Portão das Pétalas** — Asha hub.
2. **Lago dos Nomes** — memory collection and safe platforming.
3. **Estufa das Lembranças** — repeating-room puzzle.
4. **Árvore dos Ausentes** — major narrative scene.
5. **Jardim Reconstruído** — secret memory environment.
6. **Caminho das Flores Fásicas** — Passagem Etérea tutorial.
7. **Clareira do Remorso** — Asha's Regret arena.
8. **Arquivo Vivo** — Maera testimony quest.
9. **Passagem da Fratura** — connection to Dimensão.
Connections: 1→2→3→4→6→7→9; 2↔5 secret; 4↔8 loop.

### 12. Império Mecânico — target 10 rooms
1. **Estação Central** — D-7 and map hub.
2. **Linha de Montagem** — conveyor tutorial.
3. **Pátio dos Engrenagens** — gear timing.
4. **Arquivo de Cerâmica** — secret prototype lore.
5. **Oficina de Polaridade** — Chave de Fase tutorial.
6. **Torre do Motor** — vertical machinery gauntlet.
7. **Galeria Magnética** — magnet mite encounter and shortcut.
8. **Câmara do Regente** — Engine Regent arena.
9. **Piso dos Protótipos** — optional D-0 encounter.
10. **Doca de Sal** — route to Oceano.
Connections: 1→2→3→5→6→8→10; 2↔4 secret; 5↔7↔1 loop; 6→9 optional.

### 13. Oceano Perdido — target 10 rooms
1. **Porto Invertido** — Captain Thessa hub.
2. **Cemitério de Navios** — secret shipyard route.
3. **Biblioteca de Sal** — lore/quest room.
4. **Jardim de Kelp** — current tutorial.
5. **Trincheira Luminosa** — vertical pressure route.
6. **Boca do Leviatã** — large-scale traversal landmark.
7. **Doca das Correntes** — Maré Reversa tutorial.
8. **Câmara do Capitão** — Drowned Captain optional boss.
9. **Portão do Leviatã** — Leviathan of the Lost Port arena.
10. **Espelho Oceânico** — connection to Dimensão.
Connections: 1→4→5→6→7→9→10; 1↔2 secret; 4↔3 loop; 6→8 optional.

### 14. Dimensão Fragmentada — target 10 rooms
1. **Corredor das Possibilidades** — safe hub with alternate-world echoes.
2. **Praça Invertida** — gravity and phase orientation tutorial.
3. **Sala do Caminho Não Tomado** — secret memory room.
4. **Espelho da Origem** — major lore landmark.
5. **Ponte dos Dois Mundos** — mirrored room puzzle.
6. **Jardim de Geometria** — phase hound encounter.
7. **Câmara dos Gêmeos** — Fracture Twin arena.
8. **Arquivo de Maera** — optional testimony.
9. **Pontos de Costura** — final gate mechanism.
10. **Escadaria dos Primeiros** — route to Trono.
Connections: 1→2→5→6→7→9→10; 2↔3 secret; 5↔4↔1 loop; 7→8 optional.

### 15. Trono dos Antigos — target 8 rooms
1. **Escadaria dos Primeiros** — final approach; no new mandatory mechanic.
2. **Salão das Quinze** — all region motifs visible; optional lore.
3. **Cofre das Quinze** — secret collectible vault.
4. **Câmara de Maera** — secret ending requirements and testimony.
5. **Pátio do Regente** — final checkpoint.
6. **Câmara do Coração** — Prime Anchor guardian.
7. **Trono Vazio** — Empty Regent main encounter.
8. **Origem Desatada** — post-boss resolution and ending space.
Connections: 1→2→5→6→7→8; 2→3 secret; 2→4 secret. Return to previous regions remains possible until the player confirms the finale.

## Level-design acceptance checklist
- Each room has a primary purpose: teach, test, rest, reveal, reward or connect.
- A new hazard is introduced alone before being combined with enemies.
- Boss approach routes are short and checkpoints are nearby.
- Optional branches advertise their optional nature through landmarks and reward previews.
- Camera boundaries never hide active hazards or required platforms.
- No required jump depends on pixel-perfect execution; provide alternate routes or recovery ledges.
- Every secret has at least two clues (visual, audio, NPC, map or environmental).
- Room graphs are checked for unreachable nodes, one-way traps and ability-gate cycles before implementation.


## Final review authority
Use the canonical world route and 22-ability acquisition/gate matrix in [Final Design & Prototype Review](FINAL_DESIGN_AND_PROTOTYPE_REVIEW.md) as the source of truth when converting these room concepts into greybox levels. The room descriptions in this file are node/encounter briefs, not measured tilemaps or finished level geometry.
