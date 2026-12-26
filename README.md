# Game Developer — Specialist Skill Suite

Um conjunto modular de Agent Skills para planejar e desenvolver jogos com uma equipe virtual de especialistas. Foco inicial: **100 DAYS UNDERGROUND**, jogo 2D de sobrevivência subterrânea em pixel art, single-player, offline e voltado a PCs modestos.

## Estrutura

- `SKILL.md` — orquestrador principal, que escolhe os especialistas adequados.
- `.agents/skills/art-direction/SKILL.md` — direção de arte e pixel art.
- `.agents/skills/gameplay-design/SKILL.md` — mecânicas, loop, progressão e balanceamento.
- `.agents/skills/level-world-design/SKILL.md` — mapas, biomas, rotas e exploração.
- `.agents/skills/game-feel-audio/SKILL.md` — movimento, animação, feedback e áudio.
- `.agents/skills/ui-ux-accessibility/SKILL.md` — interface, experiência e acessibilidade.
- `.agents/skills/narrative-environmental/SKILL.md` — história e narrativa ambiental.
- `.agents/skills/godot-engineering/SKILL.md` — arquitetura e implementação em Godot 4.
- `.agents/skills/qa-playtesting/SKILL.md` — testes, bugs, playtesting e qualidade.
- `.agents/skills/performance-release/SKILL.md` — desempenho, profiling e builds.
- `.agents/skills/production-management/SKILL.md` — escopo, prioridades e produção.

## Como a equipe virtual trabalha

1. O orquestrador identifica a tarefa.
2. Ativa apenas os especialistas necessários.
3. Faz diagnóstico antes de propor mudanças.
4. Implementa uma fatia pequena e verificável.
5. Testa o resultado e registra limitações.

O conjunto evita ativar todas as especialidades para tarefas simples. Uma revisão visual pode chamar direção de arte e UX; uma mecânica nova pode chamar gameplay design e engenharia Godot; uma nova região pode combinar level design, arte e narrativa.

## Formato

Cada especialista é uma pasta independente com um arquivo `SKILL.md`, seguindo o formato aberto Agent Skills: metadados YAML com `name` e `description`, seguidos de instruções de trabalho. A documentação do formato está em https://agentskills.io/specification.

## Importante

Estes arquivos organizam e versionam as instruções no GitHub. Eles **não são instalados automaticamente no ChatGPT**: cada aplicativo/agente precisa oferecer suporte a Agent Skills e carregar o diretório correspondente.

## Projeto

Veja `docs/GAME_DESIGN.md` para o conceito do jogo e `docs/ROADMAP.md` para a sequência de produção.
