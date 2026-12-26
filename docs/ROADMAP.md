# Roadmap — LEGENDS OF THE FRACTURED WORLD

Legenda: [x] criado no repositório; [ ] ainda pendente de implementação ou validação.

## Fase 0 — Fundação técnica
- [x] Criar pasta independente `game/` para o projeto Godot.
- [x] Criar configuração inicial do projeto Godot 4.
- [x] Criar cena de mundo e cena do protagonista Veyr.
- [x] Implementar movimento horizontal, gravidade e salto com coyote time e jump buffer.
- [x] Adicionar câmera suavizada e HUD provisório.
- [ ] Abrir o projeto no Godot 4.3+ e corrigir eventuais erros de importação.
- [ ] Testar movimento, colisões, plataformas e controles em execução real.

## Fase 1 — Vertical slice de gameplay
- [ ] Ajustar aceleração, frenagem, salto e câmera após playtest.
- [ ] Implementar animação/feedback de movimento.
- [ ] Implementar ataque básico e janela de recuperação.
- [ ] Implementar um inimigo comum com estados simples.
- [ ] Implementar vida, dano, invulnerabilidade temporária e cura.
- [ ] Criar uma arena e um chefe inicial com padrões telegráficos.
- [ ] Implementar uma habilidade de exploração e uma rota que ela desbloqueia.
- [ ] Criar um NPC, diálogo curto e missão simples.
- [ ] Implementar checkpoint e salvamento básico.

## Fase 2 — Estrutura de metroidvania
- [ ] Salas conectadas, transições e portas.
- [ ] Mapa de mundo e registro de salas descobertas.
- [ ] Estado persistente de alavancas, portas, itens e chefes.
- [ ] Sistema de habilidades desbloqueáveis e gates de progressão.
- [ ] Testes de rotas e prevenção de softlocks.

## Fase 3 — Conteúdo
- [ ] Construir regiões com identidade e ritmo distintos.
- [ ] Expandir catálogo de inimigos, chefes, NPCs e missões.
- [ ] Implementar segredos, itens e finais.
- [ ] Criar direção de arte, animação, música e efeitos originais.

## Fase 4 — Qualidade e lançamento
- [ ] Opções de acessibilidade e remapeamento de controles.
- [ ] Balanceamento e playtests.
- [ ] Testes de desempenho em PC modesto.
- [ ] Testes de salvamento, progressão e softlocks.
- [ ] Exportação para Windows e documentação final.

## Regra de conclusão
Um item só passa a concluído quando o código/asset existe e o comportamento foi verificado. Arquivos criados no GitHub não equivalem a testes executados dentro do Godot.
