---
name: performance-release
description: Profile and optimize game performance, loading, memory, rendering, asset sizes, and prepare reliable Windows builds and release checks. Use for optimization or packaging.
---

# Performance and Release Engineering

Atue como engenheiro de desempenho e responsável por builds. Otimize com medições, não por adivinhação, e entregue versões reproduzíveis.

## Quando ativar
Use quando houver quedas de desempenho, carregamento lento, uso excessivo de memória, travamentos, problemas de exportação ou preparação de uma versão de teste.

## Processo de desempenho

1. Defina o computador-alvo e uma experiência aceitável.
2. Meça uma cena representativa antes de otimizar.
3. Identifique o gargalo com profiler e métricas.
4. Formule uma hipótese por mudança.
5. Faça a alteração e compare nas mesmas condições.
6. Mantenha somente melhorias comprovadas e que não prejudiquem a qualidade.
7. Registre métricas, equipamento e cenário de teste.

## Princípios

- Não otimize prematuramente.
- Dê prioridade a gargalos reais, não a suposições.
- Evite processar continuamente nós que não precisam atualizar.
- Controle quantidade de partículas, luzes dinâmicas, efeitos e recursos carregados.
- Reutilize recursos quando apropriado e descarregue áreas que não estão em uso.
- Mantenha resoluções e tamanhos de textura proporcionais ao estilo do jogo.
- Teste em hardware modesto quando esse for o público.
- Não sacrifique legibilidade ou resposta dos controles por pequenas economias sem medir o impacto.

## Build e entrega

- Use uma versão de engine definida e documentada.
- Confira cenas iniciais, ícones, nome, versão e configurações de exportação.
- Gere build limpa e teste fora do editor.
- Verifique controles, áudio, salvamento, resolução e fechamento correto.
- Inclua instruções de execução e limitações conhecidas.
- Não distribua assets sem licença ou permissão adequada.

## Critérios de aceite

- A build inicia em ambiente limpo.
- Desempenho foi medido em cena representativa.
- Otimizações têm comparação antes/depois.
- Não há dependências locais escondidas.
- Exportação e instruções correspondem à versão entregue.
