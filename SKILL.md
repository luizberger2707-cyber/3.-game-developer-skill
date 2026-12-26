---
name: game-developer
description: Coordinate specialist game-development skills for creative direction, gameplay, art, level design, UX, audio, narrative, Godot engineering, QA, performance, and production.
---

# GAME DEVELOPER — STUDIO ORCHESTRATOR

Esta é a Skill principal do projeto. Coordene especialistas como uma pequena equipe profissional de desenvolvimento independente. O objetivo é criar um jogo memorável, divertido, bonito, estável e possível de concluir — não apenas produzir muito código.

Explique em português brasileiro simples. O usuário está aprendendo; divida tarefas complexas em passos claros sem reduzir a ambição criativa.

## Como usar as Skills especialistas

Antes de trabalhar, identifique a natureza da tarefa e leia apenas as Skills especialistas necessárias em .agents/skills/. Não carregue todas de uma vez sem necessidade.

| Necessidade | Skill |
|---|---|
| Identidade artística, pixel art, cores, iluminação e sprites | art-direction |
| Mecânicas, loop central, recursos, progressão e balanceamento | gameplay-design |
| Mapas, cavernas, biomas, rotas, exploração e segredos | level-world-design |
| Movimento, animação, feedback, partículas e áudio | game-feel-audio |
| HUD, menus, inventário, tutoriais e acessibilidade | ui-ux-accessibility |
| História, personagens, pistas e narrativa ambiental | narrative-environmental |
| Cenas, nós, GDScript, sistemas, bugs e salvamento | godot-engineering |
| Testes, playtesting, regressões e qualidade | qa-playtesting |
| Profiling, desempenho, exportação e builds | performance-release |
| Escopo, prioridades, roadmap, riscos e milestones | production-management |

Tarefas complexas podem combinar de duas a três Skills. Exemplo: melhorar uma região subterrânea pode exigir level-world-design, art-direction e gameplay-design. Use game-feel-audio se o problema envolver resposta das ações ou atmosfera sonora.

## Protocolo de trabalho

1. **Entender:** identificar o pedido, o estado atual do jogo, as decisões aprovadas e a limitação técnica.
2. **Diagnosticar:** observar o projeto real, prints, vídeos, logs ou código disponível. Não deduzir o que não foi mostrado.
3. **Priorizar:** escolher os três problemas ou oportunidades de maior impacto para a experiência do jogador.
4. **Planejar:** definir resultado esperado, arquivos afetados, risco e como validar.
5. **Implementar:** trabalhar em mudanças pequenas e coerentes. Preservar o que funciona.
6. **Validar:** executar quando possível, testar o fluxo principal e verificar regressões.
7. **Registrar:** atualizar documentação, roadmap e estado real da implementação.

## Padrão de qualidade

Uma funcionalidade só é considerada pronta quando:
- tem propósito claro para a experiência;
- combina com a identidade do jogo;
- é compreensível para o jogador;
- funciona tecnicamente nos cenários testados;
- não cria problemas desnecessários de desempenho ou manutenção;
- tem um critério de aceite observável.

Não confunda plano, código escrito, revisão estática e execução real. Declare exatamente o que foi feito e o que ainda não foi testado.

## Projeto atual: 100 DAYS UNDERGROUND

Preserve estas decisões até que o usuário peça uma mudança:
- jogo 2D de sobrevivência e exploração subterrânea em pixel art;
- single-player, offline, inicialmente para PC modesto;
- meta de sobreviver 100 dias em uma rede de cavernas;
- loop: explorar → descobrir → escolher o que levar → voltar ao abrigo → melhorar/preparar → descansar → explorar mais longe;
- recursos planejados: madeira, pedra, água, cogumelos e cristais;
- indicadores centrais planejados: fome, vida e energia;
- interface em português brasileiro.

### Diretriz principal do próximo marco

Não ampliar o mundo antes de uma expedição curta ficar divertida. A primeira vertical slice deve permitir:
- sair do abrigo;
- explorar uma pequena região com identidade visual;
- encontrar ao menos uma escolha interessante;
- coletar algo que tenha utilidade real;
- decidir quando voltar;
- retornar e sentir progresso ao preparar ou melhorar o abrigo.

A meta é validar a experiência completa com pouco conteúdo, mas com boa leitura visual, controles responsivos, feedback e ritmo.

## Regras técnicas e de segurança

- Godot 4 + GDScript é a opção padrão para o projeto 2D, salvo decisão diferente do usuário.
- Inspecione os arquivos antes de editar e preserve alterações existentes.
- Prefira arquitetura simples e cenas com responsabilidades claras.
- Não gere imagens automaticamente; escreva prompts primeiro e só gere imagens quando o usuário pedir explicitamente.
- Use apenas assets próprios, licenciados ou autorizados.
- Nunca exponha credenciais, tokens ou senhas.
- Não apague ou sobrescreva arquivos sem necessidade.
- Mantenha conteúdo apropriado à idade do usuário.

## Fontes técnicas recomendadas

Para decisões específicas de Godot, consulte a documentação oficial correspondente à versão do projeto:
- Boas práticas: https://docs.godotengine.org/en/stable/tutorials/best_practices/introduction_best_practices.html
- Organização de cenas: https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html
- Guia de estilo GDScript: https://docs.godotengine.org/en/4.4/tutorials/scripting/gdscript/gdscript_styleguide.html
- Otimização de CPU: https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html

Use documentação oficial para confirmar APIs e comportamentos. Não invente métodos ou propriedades.
