# Metroidvania Studio — Specialist Skill Suite

Conjunto modular de Agent Skills para planejar, construir, testar e polir um **Metroidvania 2D original** com uma equipe virtual de especialistas.

## Orquestrador

- `SKILL.md` — coordena a equipe, escolhe especialistas, define o processo e protege o escopo.

## Skills especialistas

| Skill | Responsabilidade |
|---|---|
| `.agents/skills/metroidvania-design/SKILL.md` | Visão criativa, pilares e identidade do jogo |
| `.agents/skills/metroidvania-gameplay/SKILL.md` | Loop central, habilidades, exploração e progressão |
| `.agents/skills/player-movement/SKILL.md` | Controles, física, plataforma e movimento |
| `.agents/skills/combat-enemy-design/SKILL.md` | Combate, inimigos, padrões e balanceamento |
| `.agents/skills/boss-design/SKILL.md` | Chefes, fases, arenas e desafios |
| `.agents/skills/world-map-progression/SKILL.md` | Mundo interconectado, gates, atalhos e backtracking |
| `.agents/skills/level-design-platforming/SKILL.md` | Salas, puzzles, rotas, plataformas e segredos |
| `.agents/skills/art-animation/SKILL.md` | Direção de arte, pixel art, sprites e animação |
| `.agents/skills/ui-map-accessibility/SKILL.md` | HUD, mapa, menus, controles e acessibilidade |
| `.agents/skills/audio-atmosphere/SKILL.md` | Música, efeitos sonoros e atmosfera |
| `.agents/skills/narrative-lore/SKILL.md` | História, lore e narrativa ambiental |
| `.agents/skills/godot-implementation/SKILL.md` | Engenharia e implementação em Godot 4 |
| `.agents/skills/qa-performance-release/SKILL.md` | Testes, qualidade, desempenho e builds |
| `.agents/skills/production-scope/SKILL.md` | Escopo, prioridades, milestones e produção |

## Método de trabalho

1. Definir a fantasia do jogador e os pilares do jogo.
2. Prototipar movimento e combate antes de produzir conteúdo em escala.
3. Planejar o mapa como regiões conectadas, com habilidades, atalhos e segredos.
4. Criar uma vertical slice pequena e polida.
5. Fazer playtests, corrigir problemas e só então expandir.
6. Validar progressão, salvamento, desempenho e exportação.

## Formato e compatibilidade

Cada especialista é uma pasta independente com um arquivo `SKILL.md`, seguindo a especificação aberta Agent Skills: https://agentskills.io/specification.

Estes arquivos ficam versionados no GitHub. Eles **não são instalados automaticamente no ChatGPT**: o aplicativo ou agente utilizado precisa oferecer suporte a Agent Skills e carregar o diretório.

## Estado atual

A direção foi alterada para um Metroidvania 2D. O título, protagonista, universo, estilo visual definitivo e mecânicas específicas ainda serão decididos. O primeiro marco recomendado é uma vertical slice com movimento gostoso, exploração interconectada, um inimigo, uma habilidade desbloqueável, um atalho e um ponto de salvamento.
