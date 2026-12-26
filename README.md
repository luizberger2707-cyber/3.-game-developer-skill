# LEGENDS OF THE FRACTURED WORLD

Projeto de um Metroidvania 2D original de fantasia sombria e aventura, desenvolvido em **Godot 4.3 + GDScript**.

## Visão do jogo

- Protagonista: Veyr.
- Mundo: Elyndra, fragmentado após A Ruptura.
- Rota principal planejada: 15 regiões conectadas por habilidades e atalhos.
- Escopo de design: 40 chefes, 80 inimigos, 25 NPCs importantes, 22 habilidades, 10 estilos de arma, 50 missões secundárias, 30 áreas secretas e 4 finais.
- Idiomas planejados: português, inglês, chinês, hindi, espanhol, francês, árabe, bengali, russo e urdu.
- Controles: teclado, mouse e gamepad, com remapeamento.

Os números acima descrevem o escopo de design. A existência de dados, cenas ou protótipos não significa que todo esse conteúdo esteja finalizado ou validado em jogabilidade.

## Estado técnico atual

O projeto Godot está em `game/`. A cena inicial é o menu principal.

Já existem implementações e protótipos para:
- Movimento de Veyr, pulo variável, coyote time, jump buffer, dash, cura e combate corpo a corpo.
- HUD, checkpoints, salvamento local e transição entre regiões.
- Manifesto com 15 regiões, salas planejadas, rota principal e atalhos condicionais.
- Cenas-base regionais e spawners reutilizáveis.
- Controlador compartilhado e cenas de dados para 40 chefes; cada encontro ainda precisa de identidade visual, mecânicas próprias, integração de arena e playtest.
- 25 NPCs, catálogo de diálogos por estado e APIs de objetivos/missões; integração narrativa e objetivos no mundo ainda incompletos.
- Menu, configurações, créditos, volume, temas visuais e remapeamento de controles.
- Primeira camada de interface localizada em 10 idiomas. Diálogos, missões, itens, história, fontes e qualidade RTL ainda precisam de cobertura completa.
- Protótipo de música procedural; trilha final, temas de chefes, efeitos sonoros e mixagem ainda pendentes.

## Verificação automatizada

O workflow **Godot validation** executa:
1. Auditoria de recompensas e economia.
2. Validação estrutural do manifesto das 15 regiões.
3. Importação do projeto e compilação de scripts.
4. Inicialização headless da cena principal.
5. Testes smoke de localização, controles, chefes, diálogos, progressão e conteúdo regional.

Um teste automatizado aprovado não substitui testes manuais de jogabilidade, acessibilidade, desempenho e builds finais. Consulte a aba Actions do GitHub para o resultado mais recente.

## Próximas prioridades

1. Manter toda a suíte de CI verde e corrigir erros de regressão.
2. Consolidar movimento, combate, colisões e feedback do jogador.
3. Integrar regiões em uma rota realmente jogável, com salas, gates, checkpoints e retornos.
4. Tornar chefes e inimigos distintos em comportamento, arenas, animação e áudio.
5. Conectar NPCs, missões, segredos, recompensas e finais aos eventos do mundo.
6. Completar localização, acessibilidade, arte, animação, música e efeitos.
7. Fazer playtests humanos, balanceamento, otimização e exportação para Windows.

## Skills e perfis de especialistas

A pasta `.agents/` contém instruções reutilizáveis para áreas como design de Metroidvania, gameplay, movimento, combate, chefes, level design, arte, áudio, narrativa, Godot, QA e produção. Os perfis são orientações de trabalho; não são processos autônomos executando continuamente.

## Estrutura

- `game/` — projeto Godot.
- `docs/` — design, roadmap, relatórios e especificações.
- `tools/` — validadores e auditorias automatizadas.
- `.agents/` — skills e perfis especializados.

**Regra de produção:** só marcar um recurso como concluído quando estiver implementado e houver evidência adequada de validação. Cenas placeholder e documentos de design não contam como conteúdo final.
