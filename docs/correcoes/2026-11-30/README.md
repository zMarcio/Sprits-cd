# Correção A10 — 30/11/2026

Spec: [A10 — Distribuição dos alunos entre as três filas](../../../specs/correcoes/A10-distribuicao-filas.md). Decisão: DEC-90. Commit direto no `main`, issue [#18](https://github.com/zMarcio/Sprits-cd/issues/18).

## Alteração

`scripts/jogo/jogo.gd`: `_queue_for_spawn(spawn)` foi substituída por `_choose_queue()`. A fila é escolhida pela menor ocupação entre as filas com vaga e com rota de `ENTRANCE_CLEAR` até a próxima vaga livre. Empates são sorteados com `round_state.rng`.

## Verificação (Godot 4.7.2 flathub, Linux)

| Suíte | Modo | Resultado |
| --- | --- | --- |
| `tests/features/f01_test.gd` | headless | Passou, 1101 verificações. Inclui AC-01 a AC-04 nas quatro fases e rota do portal a todas as vagas. |
| `tests/integracao/cena_test.gd` | headless | Passou, 31 |
| `tests/integracao/modelos_test.gd` | headless | Passou, 50 |
| `tests/features/f02_movimento_test.gd` | headless | Passou, 122 |
| `tests/features/f05_f06_test.gd` | headless | Passou, 173 |
| `tests/correcoes/a05_test.gd`, `a06_test.gd` | headless | Passaram |
| `tests/correcoes/a10_visual.gd` | renderizado | Passou. Biblioteca real, seed 10, sem atendimento. Após 1839 quadros, ocupação {2, 1, 1}. |

![Biblioteca com as três filas ocupadas](capturas/a10_biblioteca_tres_filas.png)

## Limites

Não foram executados: Godot 4.6.3, Windows, gamepad físico e aceite humano em partida interativa. A captura foi feita com o tempo simulado do teste, sem um jogador humano.
