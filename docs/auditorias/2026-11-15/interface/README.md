# Auditoria visual final — 15/11/2026

Base `b5f2c4d`, incluindo o incremento local DEC-74 da parede integrada ao passa-pratos. Godot **4.6.3**, Linux, renderer **Compatibility/OpenGL Mesa llvmpipe**, resolução 1152×720 e diretórios XDG isolados.

**Resultado: 26 capturas renderizadas e inspecionadas; nenhum bug visual confirmado nos cenários abaixo.** A composição ainda depende de aceite humano. Não houve correção de código, modificação de assets originais ou publicação por esta auditoria.

## Fases e escalas

| Fase | 100% | 125% | 150% |
| --- | --- | --- | --- |
| Biblioteca | [PNG](capturas/mapa_1_100.png) | [PNG](capturas/mapa_1_125.png) | [PNG](capturas/mapa_1_150.png) |
| Parque/Praça | [PNG](capturas/mapa_2_100.png) | [PNG](capturas/mapa_2_125.png) | [PNG](capturas/mapa_2_150.png) |
| Cultural | [PNG](capturas/mapa_3_100.png) | [PNG](capturas/mapa_3_125.png) | [PNG](capturas/mapa_3_150.png) |
| Festival | [PNG](capturas/mapa_4_100.png) | [PNG](capturas/mapa_4_125.png) | [PNG](capturas/mapa_4_150.png) |

Verificados: HUD, personagens originais, balões de pedidos/paciência, ansiedade do aluno ENADE, indicação de acolhimento, recibos, materiais sobre bancadas, componentes depositados, duas mesas e jogadores, revestimento do balcão/laterais/base e aberturas dos três passa-pratos. Não foram observados pedidos cortados ou oclusão de rostos nos estados capturados.

[Kit entregue sobre o tampo](capturas/kit_no_passa_pratos.png) · [Fila de cinco em 150%](capturas/fila_cinco_150.png). O estado de sucesso, os demais pedidos e a capacidade visual permaneceram legíveis.

## Menus em 150%

| Tela | Início | Fim da rolagem |
| --- | --- | --- |
| Pausa | [PNG](capturas/pausa_150.png) | Tela inteira visível |
| Receitas do Festival | [PNG](capturas/receitas_festival_150.png) | [ENADE e Voltar](capturas/receitas_festival_150_final.png) |
| Opções | [PNG](capturas/opcoes_150.png) | [Teclas P2, restaurar e Voltar](capturas/opcoes_150_final.png) |
| Seleção | [PNG](capturas/selecao_150.png) | [Dispositivos e escolher fase](capturas/selecao_150_final.png) |
| Mapa | [PNG](capturas/mapa_150.png) | [Festival e ações](capturas/mapa_150_final.png) |
| Álbum | [PNG](capturas/album_150.png) | [Referências, pin bloqueado e Voltar](capturas/album_150_final.png) |
| Menu principal | [PNG](capturas/menu_150.png) | Conteúdo adicional acessível por rolagem |

O corte parcial de conteúdo fora da área de rolagem é esperado; receitas e ações finais foram alcançadas deslocando a barra. Não foi observado conteúdo essencial inacessível horizontalmente.

## Reprodução e limites

```sh
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://docs/auditorias/2026-11-15/interface/captura.gd
```

Exige sessão gráfica. [Script](captura.gd), [log do render](render.log) e [resultado estruturado](resultado.json). O único aviso do render é a indisponibilidade de V-Sync no driver de teste; não houve erro de script.

As fixtures preparam NPCs, pedidos, posição dos jogadores e progresso, suspendendo a simulação para a inspeção. Não representam uma campanha vencida por uma pessoa nem testam o balanceamento completo sob todos os eventos. O fluxo real de movimento/colisão pertence à auditoria de gameplay. Navegação com hardware, Windows e gamepads físicos não foram validados nesta revisão visual. Nenhuma aprovação artística humana foi inferida.
