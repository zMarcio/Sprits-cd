# Parede integrada ao passa-pratos — F05 / DEC-74

Revisão sobre `b5f2c4d`, em 15/11/2026, publicada na branch do PR #11 conforme DEC-75. Parede e balcão agora usam os azulejos claros, o acabamento azul e a madeira do próprio passa-pratos. O tampo continua entre os três módulos, enquanto o revestimento para nas aberturas. Laterais, base e cantos usam o mesmo acabamento em planta superior.

Pisos, fundos e decoração continuam identificando cada mapa. O PNG do asset foi preservado integralmente: o desenho reutiliza duas regiões da textura, sem criar uma variante ou editar pixels. Colisões e regras de atendimento permanecem.

[Spec F05](../../../specs/features/F05-esteira-de-entrega.md) · [Layout F01](../../../specs/features/F01-topdown-atendimento-mapas.md) · [Decisão DEC-74](../../../specs/decisions.md#dec-74--parede-integrada-ao-passa-pratos).

## Capturas atuais

Renders reais do Godot em 1152×720, com fixtures controladas para mostrar os quatro locais e as escalas de interface. Não representam uma campanha vencida.

| Mapa | 100% | 125% | 150% |
| --- | --- | --- | --- |
| Biblioteca | [PNG](capturas/mapa_1_100.png) | [PNG](capturas/mapa_1_125.png) | [PNG](capturas/mapa_1_150.png) |
| Parque/Praça | [PNG](capturas/mapa_2_100.png) | [PNG](capturas/mapa_2_125.png) | [PNG](capturas/mapa_2_150.png) |
| Cultural | [PNG](capturas/mapa_3_100.png) | [PNG](capturas/mapa_3_125.png) | [PNG](capturas/mapa_3_150.png) |
| Festival | [PNG](capturas/mapa_4_100.png) | [PNG](capturas/mapa_4_125.png) | [PNG](capturas/mapa_4_150.png) |

[Kit sobre o tampo](capturas/kit_no_passa_pratos.png) · [Fila de cinco em 150%](capturas/fila_cinco_150.png).

## Verificação

Godot 4.6.3, Linux, Compatibility/Mesa llvmpipe:

- **173 verificações passaram**, sem falhas, na suíte existente de entrega/coleta: importação, consumo/recompensa únicos, concorrência, prazo, alcance, recusa, pausa, limpeza e foco/coleta. [Cópia do relatório desta execução](../../../tests/features/f05_paredes_resultado.json).
- Quatro mapas renderizados em 100/125/150%, mais kit entregue e fila cheia. Amostras de cada mapa, do kit e da fila foram inspecionadas.
- Importação sem erros de script; referências e links locais verificados. O ambiente restrito registra avisos do servidor de depuração por socket, sem impedir a importação, a suíte ou o render.
- O revestimento lateral/base usa os retângulos de colisão existentes. O balcão visual foi alinhado à altura dos módulos; o corpo de colisão não foi alterado. Dados, modelo da rodada, assets originais e posições de interação não mudaram.

Esta é uma alteração visual. Após esta primeira checagem de 173 verificações, a [auditoria final](../../auditorias/2026-11-15/README.md) reexecutou o ciclo de movimento de 122 verificações nas quatro fases, individual/coop, além das regressões e do render. Aceite visual humano, Windows, gamepads físicos e balanceamento sob todos os eventos continuam pendentes.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/features/f05_f06_test.gd
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/features/parede_visual.gd
```

A suíte grava seu relatório padrão em `f05_topdown_resultado.json`; nesta revisão, uma cópia com a mesma contagem foi preservada como `f05_paredes_resultado.json`. A captura requer sessão gráfica. Diretórios XDG isolados e saves próprios foram usados nesta execução.

## Estado e preservação

DEC-75 autoriza enviar esta revisão ao GitHub e marcar as features implementadas como concluídas. O PR #11 permanece aberto, sem merge no main nem publicação do ambiente. A feature existente continua sendo #15; não foi criada uma issue duplicada.

As [capturas anteriores à parede integrada](../F05-topdown/README.md) continuam intactas. Cópia local dos arquivos anteriores em `/workspace/backups/pre-parede-passa-pratos-2026-11-15/`, com manifesto da base. O commit anterior também preserva os arquivos originais no histórico.
