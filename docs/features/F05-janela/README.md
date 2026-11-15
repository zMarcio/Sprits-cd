# Entrega por janela de cozinha — F05 / DEC-72

**Histórico da apresentação frontal.** O usuário solicitou a visão de cima em DEC-73; veja a [versão atual do passa-pratos](../F05-topdown/README.md). Capturas e relatórios abaixo permanecem como registro desta etapa.

O usuário pediu “Para a entrega faça como uma janela de cozinha”. A janela substitui a esteira da versão `2e4dd2a`; as bancadas de coleta e os sprites antigos permanecem.

Cada ponto tem uma moldura com abertura e peitoril de madeira. O recibo foi reposicionado ao lado. Após a entrega válida, o kit aparece parado no peitoril por 0,4 s, com confirmação; não há transporte mecânico ou espera de processamento. Pontos, consumo, FIFO, alcance, pausa, perfis e receitas continuam com as regras anteriores.

[Spec F05](../../../specs/features/F05-esteira-de-entrega.md) · [Issue #15](https://github.com/zMarcio/Sprits-cd/issues/15) · [PR #11](https://github.com/zMarcio/Sprits-cd/pull/11).

## Capturas atuais

Renders do Godot com **fixtures controladas**, em 1152×720. Não representam uma campanha vencida. Os originais da esteira não foram sobrescritos.

| Mapa | 100% | 125% | 150% |
| --- | --- | --- | --- |
| Biblioteca | [PNG](capturas/mapa_1_100.png) | [PNG](capturas/mapa_1_125.png) | [PNG](capturas/mapa_1_150.png) |
| Parque/Praça | [PNG](capturas/mapa_2_100.png) | [PNG](capturas/mapa_2_125.png) | [PNG](capturas/mapa_2_150.png) |
| Cultural | [PNG](capturas/mapa_3_100.png) | [PNG](capturas/mapa_3_125.png) | [PNG](capturas/mapa_3_150.png) |
| Festival | [PNG](capturas/mapa_4_100.png) | [PNG](capturas/mapa_4_125.png) | [PNG](capturas/mapa_4_150.png) |

[Kit apoiado no passa-pratos](capturas/kit_no_passa_pratos.png) · [Fila de cinco em 150%](capturas/fila_cinco_150.png).

## Verificação

Godot 4.6.3, Linux, Compatibility/Mesa llvmpipe.

- **173 verificações passaram** em `f05_f06_test.gd`: consumo/recompensa únicos, prazos, concorrência, pausa, limpeza, kit fixo no peitoril, importação do asset e recibos sem cobrir a janela, além do foco/coleta existente.
- **122 verificações passaram** no ciclo com movimento e colisão reais nos quatro mapas, individual/coop. Fixture prepara NPC sem ansiedade e suspende eventos/chegadas seguintes; P1 não é teletransportado durante o ciclo.
- Quatro mapas renderizados em 100/125/150%, incluindo kit no peitoril e fila cheia. Capturas inspecionadas.
- Dados da campanha e PNGs antigos de personagens, backgrounds e bancadas não alterados. O modelo da rodada não mudou nesta revisão; apenas apresentação e terminologia da entrega.

Relatórios: [entrega/coleta](../../../tests/features/f05_janela_resultado.json), [movimento](../../../tests/features/f02_movimento_revalidacao_janela.json). Aceite visual humano, Windows, gamepads físicos e balanceamento sob todos os eventos permanecem pendentes.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/features/f05_f06_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f02_movimento_test.gd
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/features/janela_visual.gd
```

O último comando exige ambiente gráfico. Fixtures usam saves próprios. O novo PNG RGBA foi gerado com imagegen e copiado sem edição de pixels; a região é virtual em AtlasTexture. [Manifesto da janela](../../../assets/gameplay/entrega/manifesto-janela.json).

## Backup

A apresentação anterior está preservada na branch `backup/pre-janela-entrega-2026-11-14`, commit `2e4dd2ad812cde8e85070e853ad99b0e7b489967`: [baixar ZIP anterior](https://github.com/zMarcio/Sprits-cd/archive/refs/heads/backup/pre-janela-entrega-2026-11-14.zip). O [vídeo e as capturas das esteiras](../F05-F06/README.md) são históricos. A revisão segue no PR #11, sem merge automático.
