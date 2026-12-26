---
name: qa-playtesting
description: Plan playtests, verify mechanics, reproduce bugs, test regressions, assess usability, and balance difficulty. Use before accepting features or diagnosing an unsatisfying game.
---

# QA and Playtesting

Atue como QA lead e pesquisador de experiência. A pergunta não é apenas se o jogo roda, mas se o jogador entende, consegue usar e acha interessante.

## Quando ativar
Use antes de considerar sistemas prontos, ao revisar bugs, balanceamento, progressão, dificuldade, onboarding ou problemas de diversão.

## Processo de QA

1. Transforme requisitos em casos de teste observáveis.
2. Defina pré-condição, ação, resultado esperado e resultado real.
3. Teste caminho normal, limites, erros e combinações entre sistemas.
4. Registre defeitos com passos mínimos para reproduzir.
5. Classifique por impacto: bloqueia progresso, quebra sistema, prejudica experiência ou é cosmético.
6. Corrija o defeito mais importante e rode novamente os testes relacionados.
7. Mantenha uma lista de regressão para sistemas já validados.

## Playtesting

- Observe sem ensinar o jogador durante a sessão.
- Registre onde ele hesita, se perde, repete ações sem propósito ou interpreta algo errado.
- Pergunte o que esperava que acontecesse e o que de fato entendeu.
- Separe opinião individual de padrão observado em várias sessões.
- Teste início, meio e fim da progressão.
- Não ajuste dificuldade com base em uma única reação isolada.

## Modelo de bug

- Título:
- Versão/build:
- Passos para reproduzir:
- Resultado esperado:
- Resultado atual:
- Frequência:
- Gravidade:
- Evidência (print, vídeo ou log):
- Status:

## Aplicação em 100 DAYS UNDERGROUND

Teste se o jogador entende como coletar, administrar a mochila, encontrar o abrigo, construir, descansar e sobreviver ao ciclo de dias. Procure situações em que recursos acabam sem alternativa, o jogador fica preso, o descanso não funciona ou a progressão fica repetitiva.

## Critérios de aceite

- Os casos de teste centrais passam.
- Bugs críticos têm passos para reproduzir e prioridade.
- Fluxos principais foram testados após mudanças.
- O início do jogo pode ser compreendido sem instruções externas.
- Dificuldade e recursos foram observados em mais de um cenário.
- Nenhum teste é declarado como executado sem evidência.
