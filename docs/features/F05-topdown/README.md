# Passa-pratos visto de cima — F05 / DEC-73

Estas capturas registram o passa-pratos antes da integração do revestimento da parede. Veja a [revisão local atual — DEC-74](../F05-paredes/README.md); as imagens abaixo foram preservadas.

O usuário solicitou a visão de cima da janela de entrega. Os três pontos agora usam um tampo horizontal de madeira com abertura entre segmentos curtos de parede, em planta superior. O kit aparece sobre o tampo por 0,4 s após a entrega aceita. A versão frontal permanece preservada.

[Spec F05](../../../specs/features/F05-esteira-de-entrega.md) · [Issue #15](https://github.com/zMarcio/Sprits-cd/issues/15) · [PR #11](https://github.com/zMarcio/Sprits-cd/pull/11).

## Capturas no jogo

Renders do Godot em 1152×720, com fixtures controladas. Mostram a apresentação, sem representar uma campanha vencida.

| Mapa | 100% | 125% | 150% |
| --- | --- | --- | --- |
| Biblioteca | [PNG](capturas/mapa_1_100.png) | [PNG](capturas/mapa_1_125.png) | [PNG](capturas/mapa_1_150.png) |
| Parque/Praça | [PNG](capturas/mapa_2_100.png) | [PNG](capturas/mapa_2_125.png) | [PNG](capturas/mapa_2_150.png) |
| Cultural | [PNG](capturas/mapa_3_100.png) | [PNG](capturas/mapa_3_125.png) | [PNG](capturas/mapa_3_150.png) |
| Festival | [PNG](capturas/mapa_4_100.png) | [PNG](capturas/mapa_4_125.png) | [PNG](capturas/mapa_4_150.png) |

[Kit apoiado no tampo](capturas/kit_no_passa_pratos.png) · [Fila de cinco em 150%](capturas/fila_cinco_150.png).

## Verificação desta revisão

Godot 4.6.3, Linux, renderer Compatibility/Mesa llvmpipe:

- **173 verificações passaram**, sem falhas: importação, consumo e recompensa únicos, concorrência, prazo, alcance, recusa, pausa, limpeza, kit fixo e foco/coleta. [Relatório atual](../../../tests/features/f05_topdown_resultado.json).
- Quatro mapas renderizados em 100/125/150%, além de kit entregue e fila de cinco. Amostras dos quatro locais e da fila cheia foram inspecionadas visualmente.
- A revisão muda apenas a apresentação da entrega e a posição cosmética do kit. Dados, modelo da rodada, geometria/colisão, PNGs antigos, bancadas de coleta e personagens permanecem.

O ciclo de movimento com 122 verificações pertence à [revisão frontal anterior](../F05-janela/README.md); não foi reexecutado nesta troca de arte. Aceite visual humano, Windows e gamepads físicos continuam pendentes. Os renders usam fixtures; não validam balanceamento sob todos os eventos.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/features/f05_f06_test.gd
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/features/entrega_topdown_visual.gd
```

O segundo comando exige sessão gráfica. O script reutiliza as fixtures anteriores e salva em uma galeria própria. Os testes usam saves próprios; diretórios XDG isolados foram usados nesta execução.

## Asset e backup

Novo PNG RGBA gerado com imagegen, copiado integralmente e delimitado virtualmente por AtlasTexture. [Origem, dimensões e hash](../../../assets/gameplay/entrega/manifesto-topdown.json). A camada escura da janela frontal foi removida.

Antes desta revisão: branch `backup/pre-entrega-topdown-2026-11-14`, commit `9f8d82d6bd2c0b4684e6d64e4c5246594b9ad405`. [Baixar ZIP da versão frontal](https://github.com/zMarcio/Sprits-cd/archive/refs/heads/backup/pre-entrega-topdown-2026-11-14.zip). As [capturas anteriores](../F05-janela/README.md) e os assets originais foram preservados. Atualização no PR #11, sem merge automático no main.
