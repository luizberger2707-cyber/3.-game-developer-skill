# LEGENDS OF THE FRACTURED WORLD — Game Design Document

**Versão:** 0.2 — visão ativa do projeto  
**Gênero:** Metroidvania 2D de ação e aventura  
**Engine:** Godot 4 / GDScript  
**Protagonista:** Veyr  
**Mundo:** Elyndra, fragmentado após A Ruptura

## Premissa
Veyr é uma criatura artificial criada a partir de um fragmento da Origem. Em Elyndra, um mundo partido pela Ruptura, ele desperta sem compreender quem o criou nem por que sua existência parece ligada às cicatrizes do mundo. A exploração revela civilizações, memórias e forças que disputam o futuro do que restou.

## Pilares
1. Movimento e combate precisos, responsivos e legíveis.
2. Exploração de um mundo interconectado com atalhos e caminhos alternativos.
3. Habilidades que abrem rotas e também ampliam opções de combate.
4. Chefes com padrões próprios, arenas memoráveis e leitura justa.
5. Regiões com identidade visual, sonora e ecológica distintas.
6. NPCs, missões e segredos que recompensam curiosidade.

## Loop principal
Explorar → encontrar obstáculos e personagens → lutar e descobrir segredos → obter habilidades ou chaves de progressão → abrir novas rotas → revisitar áreas com novas possibilidades.

## Escala desejada
15 regiões, aproximadamente 40 chefes, 80+ inimigos, 25 NPCs importantes, 20+ habilidades, 10 armas, 50 missões secundárias, 30+ áreas secretas e 4 finais. São metas de longo prazo, sujeitas a cortes e revisão após playtests; não representam conteúdo existente.

## Regiões planejadas
Reino das Cinzas; Floresta Esmeralda; Abismo Submerso; Deserto dos Ossos; Cidade Celestial; Montanhas Congeladas; Vulcão Eterno; Pântano dos Condenados; Reino dos Cogumelos; Catedral Esquecida; Jardim das Almas; Império Mecânico; Oceano Perdido; Dimensão Fragmentada; Trono dos Antigos.

## Primeira fatia jogável
A primeira entrega técnica valida a base de plataforma: Veyr, movimentação, salto, câmera e um cenário de teste. Combate, arte final, narrativa em jogo, inimigos e progressão entram em fatias posteriores.

## Direção visual
Fantasia sombria com escala épica, silhuetas fortes, contraste de leitura e ambientes em camadas. O protótipo usa formas geométricas temporárias; elas serão substituídas por arte original depois que a jogabilidade estiver validada.

## Restrições
- Não copiar personagens, mapas, arte, música ou conteúdo de jogos existentes.
- Priorizar qualidade e testes antes de multiplicar conteúdo.
- Não declarar sistemas como concluídos sem implementação e validação real.


## Design package status
The complete pre-production content package is documented in:
- [World Bible](WORLD_BIBLE.md): all 15 regions, narrative foundation, regional identities and world connectivity.
- [Characters, Bestiary & Bosses](CHARACTERS_BESTIARY_BOSSES.md): 25 important NPCs, 80 enemy variants and 40 boss encounters.
- [Progression, Quests & Systems](PROGRESSION_QUESTS_SYSTEMS.md): Veyr's character specification, 22 abilities, 10 weapons, 50 side quests, 30 secrets, four endings, UI and accessibility requirements.

These are design specifications, not implemented game content. The user explicitly requested that the remaining design work be prepared without creating/expanding the game itself. No gameplay code, scenes, sprites or levels were added in this design pass.


## Detailed pre-production package
- [Region Maps & Level Design](REGION_MAPS_LEVEL_DESIGN.md): room graphs and landmarks for all 15 regions.
- [Encounter AI & Balance](ENCOUNTER_AI_BALANCE.md): enemy AI archetypes, initial tuning targets and mechanical briefs for all 40 bosses.
- [NPC Dialogue & Cinematics](NPC_DIALOGUE_CINEMATICS.md): key dialogue trees, narrative state rules and five cinematic beat sheets.
- [Art, Audio & Production Bible](ART_AUDIO_PRODUCTION_BIBLE.md): visual identity, animation requirements, VFX, regional music direction and asset pipeline.

These are specifications only. They do not represent implemented content or final assets.


## Final review and production roles
- [Final Design & Prototype Review](FINAL_DESIGN_AND_PROTOTYPE_REVIEW.md): canonical world route, ability-gate matrix, static prototype findings and remaining acceptance gates.
- [16 Specialist Agent Profiles](../.agents/AGENTS_INDEX.md): reusable role instructions for future production. These profiles are not autonomous background processes.


## Complete design bible\n- [Complete Boss, NPC & Economy Design Bible](COMPLETE_BOSS_NPC_BALANCE_BIBLE.md): full written encounter sheets for all 40 bosses, state/dialogue coverage for all 25 important NPCs, and a first-pass numeric economy model. Costs and encounters remain unvalidated until simulation and playtests.
