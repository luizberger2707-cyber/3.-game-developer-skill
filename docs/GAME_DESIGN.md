# 100 DAYS UNDERGROUND — Game Design Document

**Versão:** 0.1  
**Gênero:** sobrevivência e exploração 2D  
**Modo:** single-player, offline  
**Plataforma inicial:** PC  
**Visual:** pixel art subterrânea  
**Engine principal:** Godot 4 / GDScript

## Premissa
O jogador desperta em uma grande rede de cavernas e precisa sobreviver por 100 dias. A exploração revela recursos, áreas escondidas e pistas sobre a origem do lugar. O abrigo é a base para descansar, guardar materiais e preparar expedições.

## Pilares
1. Explorar cavernas e descobrir novas regiões.
2. Coletar e administrar recursos limitados.
3. Construir e melhorar um abrigo.
4. Sobreviver e progredir dia após dia.
5. Descobrir a história do mundo subterrâneo.

## Loop principal
Explorar → coletar → retornar ao abrigo → fabricar ou construir → descansar → avançar o dia → explorar mais longe.

## Escopo do primeiro protótipo
- Movimento em visão superior.
- Mapa de caverna delimitado.
- Recursos coletáveis: madeira, pedra, água, cogumelos e cristais.
- Mochila/inventário simples.
- Barras de fome, vida e energia.
- Abrigo básico construído com recursos.
- Descanso no abrigo para avançar o dia.
- Condição de vitória após 100 dias e condição de derrota.

## Controles planejados
- WASD / setas: mover.
- E: coletar recurso próximo.
- C: construir abrigo.
- F: dormir perto do abrigo.
- Q: comer cogumelo.
- R: beber água.
- I: abrir/fechar mochila.

## Recursos
- Madeira: construção.
- Pedra: construção e melhorias.
- Água: recuperar energia.
- Cogumelo: alimento para recuperar fome.
- Cristal: material raro para melhorias futuras.

## Próximas fases
1. Ferramentas e receitas de criação.
2. Armazenamento e melhorias do abrigo.
3. Novas regiões: minas, bosque de fungos, lago subterrâneo e ruínas.
4. Eventos ambientais e personagens amistosos.
5. Salvamento, configurações, áudio e arte final.

## Direção de arte
Pixel art com paleta escura, contraste suficiente para leitura, pontos de luz quentes no abrigo e cores fáceis de distinguir para recursos. Toda a interface deve estar em português brasileiro.

## Restrições de produção
Primeiro validar a jogabilidade com formas provisórias. Evitar sistemas online e requisitos gráficos altos. Recursos futuros não devem ser apresentados como implementados antes de existirem.
