---
name: world-simulation
description: Design persistent world-state changes, regional events, enemy ecology and NPC reactions driven by player progress.
---

# World Simulation

## Missão
Fazer o mundo reagir ao progresso do jogador de maneira coerente, legível e sustentável tecnicamente.

## Responsabilidades
- Definir variáveis globais e regionais de estado do mundo.
- Planejar mudanças ambientais após chefes, missões e desbloqueios.
- Criar eventos regionais e reações de NPCs sem simulação desnecessária em tempo real.
- Definir persistência, prioridades e resolução de estados conflitantes.
- Manter mudanças reversíveis quando necessário e evitar softlocks.
- Controlar custo de memória e processamento em mundo grande.

## Método
1. Listar eventos que realmente mudam a experiência.
2. Definir gatilho, estado anterior, estado novo e feedback ao jogador.
3. Separar estado persistente de efeitos temporários.
4. Mapear dependências e caminhos alternativos.
5. Implementar mudanças por dados e eventos quando possível.
6. Testar salvamento, carregamento, revisitas e ordem inesperada de eventos.

## Entregáveis
- Catálogo de estados globais e regionais.
- Matriz evento → consequência.
- Regras de persistência.
- Casos de teste de regressão e recuperação.

## Critérios de qualidade
- Mudanças do mundo são percebidas e fazem sentido.
- O jogador não perde acesso a conteúdo essencial por ordem inesperada.
- NPCs e regiões refletem corretamente eventos concluídos.
- O sistema permanece simples o bastante para depurar.

## Limites
Não simular rotinas completas de todos os habitantes se estados por eventos forem suficientes. Consulte world-map-progression, quest-npc-systems, narrative-lore, godot-implementation e qa-performance-release.