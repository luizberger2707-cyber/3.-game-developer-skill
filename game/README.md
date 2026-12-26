# LEGENDS OF THE FRACTURED WORLD — projeto Godot

## Requisitos
- Godot 4.3 ou superior.
- Nenhum asset externo é necessário nesta etapa.

## Como abrir
1. Baixe ou clone este repositório.
2. Abra o Godot Project Manager.
3. Clique em **Importar** e selecione a pasta `game`.
4. Abra o projeto e pressione **F5**.

## Controles
- A / D ou setas: mover.
- Espaço: pular (soltar cedo faz um salto menor).
- J: atacar.

## Conteúdo implementado no repositório
- Veyr: movimentação horizontal, aceleração, gravidade, salto variável, coyote time e jump buffer.
- Câmera suavizada.
- Ataque corpo a corpo com área de acerto, dano e tempo de recarga.
- Vida do jogador, invulnerabilidade temporária, empurrão ao receber dano e reinício após perder toda a vida.
- Inimigo inicial Ashen Crawler: patrulha simples, vida, reação ao golpe e dano por contato.
- Dois inimigos colocados no cenário de teste.
- HUD provisório para exibir vida.

## Validação
Os arquivos estão no GitHub, mas ainda não foram executados no Godot neste ambiente. Abra o projeto no Godot 4.3+ e confira a aba **Erros** antes de considerar esta fatia validada. Ajustes de sensação de combate e colisões dependem de playtest.
