# Metroidvania Studio — Specialist Skill Suite

Conjunto modular de Skills e perfis de agentes para planejar, construir, testar e polir **LEGENDS OF THE FRACTURED WORLD**, um Metroidvania 2D original de fantasia sombria + épica.

## Projeto

- Protagonista: Veyr.
- Mundo: Elyndra, fragmentado após A Ruptura.
- Engine planejada: Godot 4 + GDScript.
- Escala pretendida: 15 regiões, cerca de 40 chefes, 80+ inimigos, 25 NPCs importantes, 20+ habilidades, 10 armas, 50 missões secundárias, 30+ áreas secretas e 4 finais.
- Esses números são metas de design, não conteúdo implementado.

## Orquestrador

- `SKILL.md` — coordena especialistas, processo, decisões de projeto e critérios de qualidade.

## 20 Skills especialistas

| Skill | Responsabilidade |
|---|---|
| `.agents/skills/metroidvania-design/SKILL.md` | Visão criativa, pilares e identidade |
| `.agents/skills/metroidvania-gameplay/SKILL.md` | Loop central, habilidades e progressão |
| `.agents/skills/player-movement/SKILL.md` | Movimento e plataforma |
| `.agents/skills/combat-enemy-design/SKILL.md` | Combate e inimigos |
| `.agents/skills/boss-design/SKILL.md` | Chefes, fases e arenas |
| `.agents/skills/world-map-progression/SKILL.md` | Mapa, gates e atalhos |
| `.agents/skills/level-design-platforming/SKILL.md` | Salas, puzzles e segredos |
| `.agents/skills/art-animation/SKILL.md` | Arte, sprites e animação |
| `.agents/skills/ui-map-accessibility/SKILL.md` | HUD, mapa e acessibilidade |
| `.agents/skills/audio-atmosphere/SKILL.md` | Música e atmosfera |
| `.agents/skills/narrative-lore/SKILL.md` | História e narrativa ambiental |
| `.agents/skills/godot-implementation/SKILL.md` | Implementação em Godot 4 |
| `.agents/skills/qa-performance-release/SKILL.md` | Testes, desempenho e builds |
| `.agents/skills/production-scope/SKILL.md` | Escopo e produção |
| `.agents/skills/game-feel/SKILL.md` | Resposta dos controles e feedback |
| `.agents/skills/camera-director/SKILL.md` | Câmera 2D e enquadramento |
| `.agents/skills/quest-npc-systems/SKILL.md` | NPCs, diálogos e missões |
| `.agents/skills/vfx-specialist/SKILL.md` | Efeitos visuais 2D |
| `.agents/skills/game-economy-balance/SKILL.md` | Economia e balanceamento |
| `.agents/skills/world-simulation/SKILL.md` | Estados persistentes e eventos do mundo |

## 6 perfis de agentes personalizados

Em `.github/agents/`:
- `game-feel.agent.md`
- `camera-director.agent.md`
- `quest-npc-systems.agent.md`
- `vfx-specialist.agent.md`
- `game-economy-balance.agent.md`
- `world-simulation.agent.md`

Esses perfis podem ser usados por ambientes compatíveis com agentes customizados, como instruções de especialistas. Não são processos autônomos executando em segundo plano e não são instalados automaticamente no ChatGPT.

## Método de trabalho

1. Consolidar a visão e o mapa de progressão.
2. Prototipar movimento, câmera e combate.
3. Construir uma vertical slice integrada.
4. Testar, balancear e corrigir.
5. Expandir o mundo por etapas.
6. Validar progressão, salvamento, desempenho e exportação.

## Compatibilidade

As Skills seguem a estrutura aberta Agent Skills: https://agentskills.io/specification.

Os arquivos estão versionados no GitHub. Eles não são instalados automaticamente no ChatGPT: o ambiente ou agente utilizado precisa oferecer suporte e carregar as Skills.

## Estado atual

A equipe de design foi ampliada para 20 Skills e 6 perfis de agentes personalizados. Isso fortalece o planejamento, mas não significa que o jogo já esteja implementado. O próximo passo é inspecionar/criar o projeto Godot e começar pela fundação técnica: movimento, câmera, game feel e combate.
