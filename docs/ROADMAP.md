# Roadmap — LEGENDS OF THE FRACTURED WORLD

Legenda: [x] implementação criada no repositório; [ ] pendente de implementação ou validação no Godot.

## Fase 0 — Fundação técnica
- [x] Criar projeto Godot 4 em `game/`.
- [x] Criar cena do mundo e protagonista Veyr.
- [x] Implementar movimento, gravidade e salto variável.
- [x] Adicionar coyote time, jump buffer e câmera suavizada.
- [ ] Executar no Godot 4.3+ e corrigir erros de importação.
- [ ] Testar controles, colisões, plataformas e câmera em execução real.

## Fase 1 — Primeiro combate
- [x] Implementar ataque corpo a corpo com hitbox e cooldown.
- [x] Implementar vida do jogador, dano, invulnerabilidade e knockback.
- [x] Criar Ashen Crawler com patrulha, vida e dano de contato.
- [x] Adicionar HUD de vida e inimigos ao cenário.
- [ ] Validar alcance e temporização da hitbox no Godot.
- [ ] Ajustar equilíbrio do dano, recarga, knockback e patrulha após playtest.
- [ ] Adicionar efeitos e animações de ataque e impacto.

## Fase 2 — Vertical slice
- [ ] Criar cura e checkpoints.
- [ ] Criar segundo tipo de inimigo com comportamento diferente.
- [ ] Criar arena e primeiro chefe com padrões telegráficos.
- [ ] Criar uma habilidade de exploração e uma rota bloqueada por ela.
- [ ] Criar NPC, diálogo e missão simples.
- [ ] Implementar salvamento e carregamento.

## Fase 3 — Estrutura metroidvania
- [ ] Salas conectadas, transições e portas.
- [ ] Mapa de mundo e registro de salas descobertas.
- [ ] Estados persistentes de alavancas, portas, itens e chefes.
- [ ] Habilidades desbloqueáveis e gates de progressão.
- [ ] Testes de rotas e prevenção de softlocks.

## Fase 4 — Conteúdo
- [ ] Construir regiões com identidade e ritmo distintos.
- [ ] Expandir catálogo de inimigos, chefes, NPCs e missões.
- [ ] Implementar segredos, itens e finais.
- [ ] Criar arte, animação, música e efeitos originais.

## Fase 5 — Qualidade e lançamento
- [ ] Acessibilidade e remapeamento de controles.
- [ ] Balanceamento e playtests.
- [ ] Testes de desempenho em PC modesto.
- [ ] Testes de salvamento, progressão e softlocks.
- [ ] Exportação para Windows e documentação final.

## Regra de conclusão
Código enviado ao GitHub não equivale a execução validada. Só marcar comportamento como testado após executá-lo no Godot e verificar os critérios de aceite.
