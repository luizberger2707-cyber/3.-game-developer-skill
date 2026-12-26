# Final Design & Prototype Review — LEGENDS OF THE FRACTURED WORLD
**Review type:** static design/document/code review. No game build was launched and no human playtest was performed.
**Decision:** strong creative foundation; not yet production-complete. The planning is coherent enough to move into a controlled vertical-slice implementation once the user authorizes it, but not enough to promise all 15 regions/40 bosses at full quality without iterative validation.

## 1. Executive review
| Area | Review | Reason |
|---|---|---|
| Core premise and themes | PASS | Veyr, Maera, the Origem, the Anchors and the Regente support one consistent central conflict. |
| Regional identity | PASS with corrections | All 15 regions have distinct traversal, visual and audio concepts. The cross-region graph needed a canonical route table. |
| Ability progression | NEEDS DETAIL | 22 abilities are named, but acquisition rooms and first mandatory gates were not consistently mapped. A canonical matrix is below. |
| Room maps | PASS AS GREYBOX BRIEFS | All regions have room concepts and local connections; exact geometry, platform coordinates, dimensions and full cross-region door placement remain future level-design work. |
| Enemy roster | PASS AS ROSTER | 80 variants have regional roles; individual stat tables and full state machines still need implementation/playtest tuning. |
| Boss roster | PARTIAL | 15 regional bosses have phase-level briefs. The other 25 have initial mechanics only and still need full attack/phase/reward sheets. |
| NPCs and quests | PARTIAL | The 25 NPC roster and 50 quest concepts exist. Dialogue samples cover the core cast, while six secondary NPCs still have hook-level notes rather than complete state trees. |
| Economy and balance | INITIAL TARGETS ONLY | Resource roles and baseline combat targets exist; prices, upgrade costs, damage curves and reward pacing need spreadsheet/simulation and playtests. |
| Visual/audio direction | PASS AS ART DIRECTION | The art and audio identity is coherent on paper. No final art, animation, music or sound assets exist yet, so actual beauty/polish cannot honestly be rated. |
| Accessibility and saves | REQUIRE IMPLEMENTATION TESTS | Requirements are listed, but controller remapping, settings, save migration, backups and regression tests are not yet proven in-game. |
| Prototype foundation | PROMISING, NEEDS PLAYTEST | Existing scripts provide movement, dash, melee, healing, two enemy types, one boss, NPC, collectible, checkpoint and local save. This is still a small prototype. |

## 2. Canonical world route — authoritative
The intended first-discovery route is:
**Reino das Cinzas → Floresta Esmeralda → Abismo Submerso → Deserto dos Ossos → Cidade Celestial → Montanhas Congeladas → Vulcão Eterno → Pântano dos Condenados → Reino dos Cogumelos → Catedral Esquecida → Jardim das Almas → Império Mecânico → Oceano Perdido → Dimensão Fragmentada → Trono dos Antigos.**

This is a recommended critical route, not a one-way linear game. The following cross-links are optional or late shortcuts:
- Floresta ↔ Pântano.
- Floresta ↔ Jardim das Almas (late memory gate).
- Abismo ↔ Oceano (pressure route, unlocked later).
- Deserto ↔ Montanhas (wind/ice loop).
- Cidade ↔ Dimensão (late phase gate).
- Vulcão ↔ Império (thermal lift).
- Cogumelos ↔ Oceano (bounce/current route).
- Catedral ↔ Reino das Cinzas (late resonance gate).
- Jardim ↔ Dimensão (spectral route).

**Correction to earlier shorthand:** region descriptions that mention only neighboring regions describe local links, not the complete critical path. The route above and the cross-link list are the source of truth for future map implementation.

## 3. Canonical ability acquisition and gate audit
All 22 abilities remain in the design. The first 14 form the primary progression vocabulary; the remaining eight are optional or secret-ending tools. A tutorial/test must occur before the first mandatory gate.

| Ability | Acquisition room / source | Safe first test | First mandatory gate |
|---|---|---|---|
| Impulso | Pátio dos Sinos, Reino das Cinzas | Pátio dos Sinos practice nook | Ponte dos Sinos exit |
| Gancho de Esporos | Clareira dos Saltos, Floresta | Raízes Suspensas | Main-route root gap into Lago das Lanternas |
| Pulso de Maré | Doca Afogada, Abismo | Elevador Afogado | Túnel de Pressão |
| Véu de Areia | Poço de Vidro, Deserto | Poço de Vidro practice membrane | Cânion das Vértebras |
| Asa de Retorno | Arquivo dos Ventos, Cidade | Distrito Suspenso | Ponte do Zênite |
| Âncora Gravitacional | Observatório Boreal, Montanhas | Observatório Boreal practice surface | Galeria do Glaciar |
| Núcleo Térmico | Câmara do Primeiro Fogo, Vulcão | Câmara do Primeiro Fogo | Trono de Escória approach |
| Sopro Purificador | Piscinas de Purificação, Pântano | Piscinas de Purificação | Anel Micelial route |
| Passo Micelial | Mercado Micelial, Cogumelos | Campos de Chapéus | Torre dos Chapéus upper route |
| Ressonância | Nave Sem Nome, Catedral | Galeria dos Ecos | Campanário Partido |
| Passagem Etérea | Lago dos Nomes, Jardim | Estufa das Lembranças | Caminho das Flores Fásicas |
| Chave de Fase | Oficina de Polaridade, Império | Oficina de Polaridade | Torre do Motor |
| Maré Reversa | Doca das Correntes, Oceano | Doca das Correntes | Espelho Oceânico |
| Síntese | Espelho da Origem, Dimensão | Ponte dos Dois Mundos | Pontos de Costura |
| Escalada de Fenda | Secret in Dimensão Fragmentada | Marked fracture wall | Optional only |
| Mergulho de Pressão | Fenda do Eco, Abismo | Safe pressure pocket | Optional only |
| Salto de Cinza | Torre do Sino Oco, Cinzas | Marked ash vent | Optional only |
| Lente de Memória | Oruun's lens quest, Deserto | Hidden object in Poço de Vidro | Optional only |
| Pulso de Âncora | Arquivo de Cerâmica, Império | Stabilize one moving platform | Optional only |
| Passo de Eco | Jardim Reconstruído, Jardim | Short safe-ground rewind | Optional only |
| Voo de Corrente | Cemitério de Navios, Oceano | Marked current stream | Optional only |
| Selo da Origem | Câmara de Maera / Cofre das Quinze | Lore-vault interaction | Secret ending only |

**Rules:** baseline swimming is available before Mergulho de Pressão; the latter is a precision descent/release tool, not a key to basic water navigation. No optional ability is required for the standard ending. Selo da Origem is required only for the secret ending. Each mandatory gate must be checked against the actual room graph before a level is accepted.

## 4. Continuity and naming fixes to preserve
- Use **The Empty Regent / Regente Vazio** for the main final boss and **Regente Vazio, Forma da Origem** for the optional true-form encounter; they are two encounters with the same antagonist, not two unrelated villains.
- Use **Abismo Submerso** as the region name; **Oceano Perdido** is a separate late-game region.
- Rename the Mushroom Kingdom landmark currently called **Jardim do Rei Pálido** to **Jardim do Chapéu Antigo** to avoid an unnecessary resemblance to a famous existing game term.
- Keep Portuguese naming consistent in UI, journal and dialogue; English boss names may remain as deliberate proper names if the game adopts a bilingual naming style.
- Treat boss 16–40 descriptions as briefs until each has a complete arena, moveset, phase transitions, counterplay, reward and retry design.
- Treat six secondary NPC dialogue hooks as incomplete until Sera, Iven, Vell, Dagan, Oruun and Bram receive full state-based dialogue.
- Keep Mycella's choice about voluntary memory sharing separate from the boss's mechanical fairness; story choices must not secretly alter hitboxes or difficulty.

## 5. Static review of the current Godot prototype
Reviewed player.gd, world.gd, ashen_warden.gd and project.godot as text. This is not a runtime test.

### What is already present
- Godot 4.3 project configuration and keyboard input actions.
- Player acceleration, air control, variable jump, coyote time and jump buffer.
- Dash, melee hit area, health, healing charges, damage invulnerability and knockback.
- Ashen Crawler, Cinder Wisp, Elder NPC, Memory Shard, checkpoint and Ashen Warden.
- Local ConfigFile save for quest flags, boss state, health, charges and position.

### Issues to address before expanding the prototype
1. **Boss phase mismatch:** the design describes a two-phase Ashen Warden, but the current script only loops through IDLE/WINDUP/CHARGE/RECOVER. Implement phase transition and second pattern only after movement and hitboxes are playtested.
2. **Boss visual state:** the Warden's visual is tinted during wind-up but the script does not visibly restore its normal tint after the charge. Reset the visual state on recovery.
3. **Death flow:** player health resets immediately at zero. Add a deliberate defeat/respawn state, short input lock and checkpoint feedback before calling the system polished.
4. **Save robustness:** add versioned save data, backup/atomic-write strategy and validation of loaded positions/flags before adding many more persistent quests.
5. **Progression persistence:** future world flags, unlocked abilities, weapon upgrades, NPC states and discovered rooms need a centralized save schema rather than adding unrelated keys ad hoc.
6. **Input coverage:** only keyboard actions are currently mapped in the project config. Add controller support and remapping before release.
7. **Healing reward clarity:** memory pickup and delivery both call the charge reward method, but the capacity cap currently hides the second increment. Decide whether pickup or delivery grants the charge and communicate it once.
8. **Gameplay feel:** current movement values are starting values only. Test jump distance, landing control, dash recovery, attack reach and enemy contact against actual room geometry.
9. **Boss combat:** attack-direction argument is currently unused by the Warden, and the current boss is a prototype encounter rather than the full designed moveset.
10. **World scope:** current save/load and scene structure are adequate only for the first small chapter; they should be refactored before 15 regions and hundreds of persistent state changes.

## 6. Art and polish assessment
The written direction is promising: painterly environments, strong silhouettes, regional motifs, restrained glow, parallax, clear attack telegraphs and distinct music identities. However, the repository still uses geometric placeholder visuals in its prototype. It is not possible to say the game is already beautiful or polished. The Art Director, Environment Artist, Animation Director, VFX Specialist and Audio Designer must produce and review actual assets in-engine.

## 7. Production risks and mitigation
- **Scope risk:** 15 regions, 40 bosses, 80 enemies and 50 quests are a very large target for a small project. Build one polished vertical slice first; expand only after it proves fun.
- **Content repetition:** use enemy families and reusable AI patterns, but vary silhouette, movement, telegraphs and room context.
- **Ability overload:** introduce one major traversal ability at a time; optional abilities should enrich exploration rather than become mandatory chores.
- **Narrative overload:** distribute lore through NPCs, environments and optional records; preserve a clear main objective.
- **Performance:** profile effects, particles, enemies and boss arenas together, not in empty rooms.
- **Quality control:** every region and boss needs a playable acceptance checklist and regression pass.

## 8. Final acceptance gate before full production
- [ ] User approves this canonical world route and ability-gate matrix.
- [ ] Complete boss sheets exist for all 40 encounters.
- [ ] All 25 NPCs have complete dialogue/state coverage.
- [ ] Every region has a tile/room greybox with measured geometry and tested traversal.
- [ ] Economy and upgrade costs are numerically balanced.
- [ ] A vertical slice is playtested and accepted before expanding scope.
- [ ] Save schema, controller support and accessibility settings are designed and tested.
- [ ] Final art/audio assets are reviewed in-engine.
- [ ] CI and Windows export are validated; manual playtest evidence is recorded.

**Final verdict:** the concept and high-level design are strong and internally understandable after the canonical corrections above. The project is ready for a vertical-slice production plan, not yet a claim of complete production-ready content. Keep implementation paused until the user explicitly authorizes it.
