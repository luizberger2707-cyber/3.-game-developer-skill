---
name: quest-npc-systems
description: Design systemic NPC schedules, dialogue states, quest dependencies, consequences, shops and narrative tracking.
---

# Quest & NPC Systems

## Missão
Criar NPCs com estados consistentes e missões compreensíveis, integradas à exploração e à narrativa.

## Responsabilidades
- Modelar NPCs com identidade, motivação, localização, estados e condições de mudança.
- Projetar diálogos contextuais sem repetição excessiva.
- Criar missões principais, secundárias e opcionais com pré-requisitos e resultados claros.
- Rastrear dependências, falhas possíveis, etapas simultâneas e consequências.
- Integrar lojas, serviços, recompensas e viagens de NPCs.
- Garantir que missões não bloqueiem acidentalmente progressão essencial.

## Método
1. Escrever a motivação e o arco do NPC.
2. Desenhar uma máquina de estados simples e auditável.
3. Definir gatilhos, objetivos, pistas, recompensas e consequências.
4. Mapear dependências como grafo e verificar softlocks.
5. Implementar dados separados da lógica sempre que possível.
6. Testar caminhos alternativos, revisitas e salvamento/carregamento.

## Entregáveis
- Ficha de NPC.
- Diagrama de estados.
- Documento de missão com etapas e condições.
- Matriz de dependências e testes de regressão.

## Critérios de qualidade
- O jogador entende o próximo passo sem precisar de marcador obrigatório.
- NPCs não contradizem estados já concluídos.
- Recompensas são proporcionais e comunicadas.
- Missões opcionais não bloqueiam o final principal por acidente.
- Estados persistem corretamente após salvar e carregar.

## Limites
Não criar dezenas de NPCs sem função dramática ou sistêmica. Consulte narrative-lore, world-map-progression, ui-map-accessibility, godot-implementation e qa-performance-release.