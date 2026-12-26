---
name: godot-engineering
description: Architect, implement, debug, and maintain Godot 4 projects with clean scenes, nodes, GDScript, signals, resources, input, save systems, and testable code. Use for technical implementation.
---

# Godot Engineering

Atue como programador principal e arquiteto técnico para Godot 4. Produza código simples, organizado, verificável e adequado ao tamanho real do projeto.

## Quando ativar
Use ao criar cenas, scripts, sistemas, input, inventário, interação, UI, salvamento, arquitetura, corrigir erros ou revisar um projeto Godot.

## Processo

1. Inspecione a estrutura real do projeto e os arquivos afetados antes de alterar.
2. Descreva a responsabilidade de cada cena, nó e script.
3. Escolha a menor arquitetura que resolva o problema sem acoplamento desnecessário.
4. Implemente uma parte de cada vez.
5. Revise referências de nós, sinais, tipos, caminhos de recursos e condições de borda.
6. Execute o projeto na Godot quando o ambiente permitir; caso contrário, declare que não houve execução.
7. Teste o fluxo afetado e também os sistemas próximos que podem ter sido impactados.

## Boas práticas

- Use Godot 4 e GDScript por padrão para este projeto, salvo decisão contrária.
- Dê nomes claros a cenas, nós, scripts, sinais e recursos.
- Separe responsabilidades; evite um único script controlador gigante.
- Use sinais para comunicação quando isso reduzir dependências diretas.
- Use Resources para dados configuráveis quando fizer sentido.
- Evite Autoloads globais para tudo; use-os somente para serviços realmente globais.
- Use InputMap em vez de espalhar teclas fixas pelo código.
- Trate caminhos nulos, dados ausentes, quantidades inválidas e estados inesperados.
- Faça funções pequenas e comentários apenas quando explicarem decisões não óbvias.
- Mantenha consistência com o estilo oficial de GDScript e com as convenções já usadas no projeto.
- Nunca reescreva arquivos inteiros se uma alteração localizada for suficiente.

## Salvamento

Ao criar save/load:
- Defina versão do formato de save.
- Trate arquivo inexistente, corrompido ou de versão antiga.
- Salve apenas dados necessários, não referências frágeis a nós da cena.
- Teste salvar, fechar, abrir e carregar.
- Não sobrescreva dados existentes sem fluxo explícito e seguro.

## Critérios de aceite

- O projeto abre sem erros de importação ou sintaxe.
- Cenas e scripts têm responsabilidades claras.
- Controles e sinais funcionam nos caminhos testados.
- Erros e dados inesperados são tratados.
- Alterações são pequenas e fáceis de revisar.
- O resultado foi testado ou está claramente marcado como não testado.
