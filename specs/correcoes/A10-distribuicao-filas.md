# A10 — Distribuição dos alunos entre as três filas

Status: **corrigida no `main`** por commit direto, conforme DEC-90 (menor ocupação), sem PR. Issue GitHub: [#18](https://github.com/zMarcio/Sprits-cd/issues/18) — encerrada como concluída. Aceite humano pendente. [Evidências da correção](../../docs/correcoes/2026-11-30/README.md).

## Rastreabilidade

- Spec principal: [SPEC-04 — Alunos, fila e paciência](../04-alunos-fila-e-paciencia.md), ALU-02, ALU-15, DEC-36/37/38.
- Specs relacionadas: [SPEC-05 — Navegação](../05-navegacao-e-algoritmos.md), NAV-A09; [SPEC-07 — Fases](../07-fases-campanha-e-save.md), limites 4/5/6/6 em `data/fases.json`.
- Decisões em conflito: DEC-37/38 (ponto mais próximo do spawn sorteado) e DEC-87/88 (entrada única pelo portal central).
- Prioridade sugerida: alta (P1), pois inutiliza dois dos três pontos de entrega em toda a campanha.

## Problema

**Resumo:** a escolha da fila é feita uma vez, quando o aluno nasce, pela menor distância navegável entre o ponto de nascimento e a **cabeça** de cada fila. Desde 18/11/2026 existe um único ponto de nascimento, o portal central. A distância dele até a fila central é sempre a menor, e a ocupação das filas não entra no cálculo. Por isso, a fila central recebe todos os alunos até ter cinco. Nenhuma fase acumula alunos suficientes para que a fila 0 seja usada.

### Cadeia de execução

| Passo | Local | O que acontece |
| --- | --- | --- |
| 1 | `scripts/jogo/jogo.gd:784` | A cada quadro de física com a rodada ativa, `_spawn_student()` é chamado. |
| 2 | `scripts/jogo/jogo.gd:516` → `rodada.gd:118-119` | `can_spawn()` libera a chegada se o intervalo sorteado venceu e `students.size() < phase.cap`. |
| 3 | `scripts/jogo/jogo.gd:518` | `SPAWNS[rng.randi_range(0, SPAWNS.size()-1)]` sorteia o ponto de nascimento. Como `SPAWNS` tem um elemento, o resultado é sempre `ENTRANCE`. |
| 4 | `scripts/jogo/jogo.gd:519` → `496-513` | `_queue_for_spawn(spawn)` escolhe a fila. **Aqui está o defeito.** |
| 5 | `scripts/jogo/rodada.gd:121-140` | `spawn(queue)` reserva a vaga com `queues[queue].append(id)` no mesmo instante. O aluno a caminho já conta como ocupante. |
| 6 | `scripts/jogo/jogo.gd:540-556` | `_sync_students()` leva o aluno de `ENTRANCE_CLEAR` até `queue_position(fila, índice)`. A fila nunca é recalculada depois disso. |

### Origem do valor fixo

`scripts/jogo/campus_layout.gd`:

```gdscript
const SPOTS := [Vector2(144,350),Vector2(496,350),Vector2(848,350)]   # linha 5
const ENTRANCE := Vector2(576,144)                                     # linha 6
const SPAWNS := [ENTRANCE]                                             # linha 10

static func queue_position(queue, index):                              # linhas 18-19
	return Vector2(SPOTS[queue].x + index*QUEUE_STEP, 276)
```

O portal está em x = 576 e a cabeça da fila central em x = 496. A diferença é de 80 px, contra 432 px até a fila 0 e 272 px até a fila 2. Como a lista de nascimentos é uma constante de um só elemento, o sorteio do passo 3 não produz variação.

### Defeito em `_queue_for_spawn()` (`scripts/jogo/jogo.gd:496-513`)

```gdscript
for i in 3:
	if round_state.queues[i].size() >= 5:            # 499: só exclui fila cheia
		continue
	var path := navigation.path(spawn, queue_position(i, 0))   # 501: índice 0 = cabeça da fila
	...
	var length: float = navigation.length_of(path)
	if length < shortest - 0.01:                     # 505: vence o menor caminho
		shortest = length
		candidates = [i]
	elif absf(length - shortest) < 0.01:             # 508: sorteio só em empate exato
		candidates.append(i)
```

Três características, combinadas, impedem a distribuição:

1. **O critério é só distância (linhas 501-507).** A ocupação serve apenas para eliminar filas com cinco (linha 499). Uma fila com 4 alunos vence uma fila vazia se estiver mais perto do portal.
2. **A distância é medida até a cabeça da fila (`index = 0`, linha 501),** não até a próxima vaga livre. O comprimento não cresce com a fila, então a central continua vencendo enquanto tiver vaga.
3. **O desempate (linha 508) nunca ocorre,** porque as três distâncias são bem diferentes. O sorteio de `round_state.rng` na linha 513 sempre recebe um único candidato.

A função seguia DEC-37/38 ao pé da letra. Essa regra supunha vários pontos de nascimento espalhados pelo mapa, e a variação vinha do sorteio do nascimento.

### Medição (Godot 4.7.2, headless, sem atender)

Uma sonda temporária, removida depois do uso, chamou `start_phase`, `begin_round`, `_queue_for_spawn(Layout.ENTRANCE)` e `round_state.spawn()` até o teto de cada fase:

| Fase | Teto (`data/fases.json`) | Caminho A* portal → cabeça (fila 0 / 1 / 2) | Filas sorteadas, em ordem | Ocupação final {0,1,2} |
| --- | --- | --- | --- | --- |
| Biblioteca | 4 | 489,0 / **165,1** / 329,0 px | 1, 1, 1, 1 | {0, 4, 0} |
| Parque | 5 | 489,0 / **165,1** / 329,0 px | 1, 1, 1, 1, 1 | {0, 5, 0} |
| Cultural | 6 | 489,0 / **165,1** / 329,0 px | 1, 1, 1, 1, 1, 2 | {0, 5, 1} |
| Festival | 6 | 489,0 / **165,1** / 329,0 px | 1, 1, 1, 1, 1, 2 | {0, 5, 1} |

Na Biblioteca e no Parque, o teto global chega antes de a fila central ficar cheia, então só a fila central é usada. No Cultural e no Festival, apenas o sexto aluno vai para a fila 2. **A fila 0 nunca recebe aluno em nenhuma fase.** Durante a partida, cada atendimento ou abandono libera uma vaga na central, e a chegada seguinte volta para ela. As laterais ficam vazias ou quase vazias o tempo todo.

### Quando o defeito entrou

`git log -S` em `campus_layout.gd`:

| Commit | Data | `SPAWNS` |
| --- | --- | --- |
| `3d99b00` | 13/11 | quatro pontos nas laterais: `(-64,160)`, `(-64,224)`, `(1216,160)`, `(1216,224)` |
| `9efbe2d` | 14/11 | quatro pontos: esquerda, direita, topo central e topo esquerdo |
| `bfa1f37` | 18/11 (DEC-87) | **um ponto: `[Vector2(576,96)]`**, entrada pela porta central. Introduz a regressão. |
| `fd69dea` | 30/11 (DEC-88) | `[ENTRANCE]`, que continua sendo um único ponto central |

Com quatro nascimentos, a regra "mais próximo do nascimento" já distribuía os alunos. Quando a entrada passou a ser só a porta central, ninguém revisou DEC-37/38 nem `_queue_for_spawn()`.

### Por que os testes não detectaram

- `tests/features/f01_test.gd:60` testa `_queue_for_spawn(Vector2(576,-64)) == 1` ("spawn central escolhe fila central"). O teste trata o comportamento defeituoso como correto. Além disso, a coordenada `(576,-64)` é antiga e não é o `ENTRANCE` atual `(576,144)`.
- `tests/features/f01_test.gd:113-118` só verifica o redirecionamento depois de a central ter cinco alunos. Esse cenário não ocorre na Biblioteca nem no Parque.
- Nenhuma suíte verifica a ocupação das três filas numa sequência real de chegadas. As suítes visuais (`f05_f06_visual.gd`, `janela_visual.gd`, `f02_f04_visual.gd`) criam alunos direto em `state.spawn(q, ...)`, com a fila escolhida pelo próprio teste. As capturas mostravam três filas ocupadas, mas isso não acontece no jogo.

### Reprodução

1. Godot 4.6.3 ou 4.7.2, Compatibility, `scenes/jogo/campanha.tscn`.
2. Iniciar a Biblioteca em qualquer modo e deixar os alunos chegarem, sem atender.
3. **Esperado:** alunos nos três pontos de entrega. **Observado:** os quatro alunos seguem para a fila central, e os balcões das laterais ficam sem pedido.

A medição acima foi feita em headless. A reprodução renderizada ainda não foi gravada.

## Regra aprovada (DEC-90)

Substitui o critério de proximidade de DEC-37/38 enquanto houver um único ponto de entrada. Os demais contratos continuam:

1. **Menor ocupação:** o aluno novo vai para a fila com vaga e menos alunos. Contam os que já esperam e os que estão a caminho com reserva.
2. **Empate:** sortear com `round_state.rng`, que tem seed controlável (ALU-05), entre as filas empatadas.
3. **Vaga e rota:** ignorar filas com cinco alunos ou sem caminho navegável até o fim da fila. Se nenhuma servir, as chegadas ficam suspensas como hoje.
4. **Inalterado:** FIFO por ponto, sem troca de fila depois da atribuição; teto global 4/5/6/6; cinco por fila; paciência iniciada no spot; heap de urgência; penalidades; entrada pelo portal central e saída pelo portal lateral.

Com essa regra, os três primeiros alunos ficam um em cada fila, em ordem sorteada. Depois, a fila que esvaziar recebe o próximo aluno.

Alternativa possível: sorteio uniforme entre as filas com vaga. Ela produz mais variação, mas pode deixar uma fila vazia por vários sorteios. A recomendação é usar menor ocupação.

## Requisitos

| ID | Contrato |
| --- | --- |
| A10-REQ-01 | A escolha da fila não depende da proximidade do portal. Ela usa a menor ocupação entre as filas com vaga e com rota. |
| A10-REQ-02 | A ocupação conta alunos esperando e reservas de alunos a caminho. Chegadas no mesmo quadro não excedem cinco por fila nem o teto global. |
| A10-REQ-03 | Empates são resolvidos pelo RNG da rodada. Com a mesma seed, a sequência de filas se repete. |
| A10-REQ-04 | A fila atribuída não muda até atendimento, abandono ou acolhimento. Nenhum aluno é redistribuído quando outra fila esvazia. |
| A10-REQ-05 | O aluno entra pelo portal central (`ENTRANCE_CLEAR`) e segue por navegação até o fim da fila atribuída, inclusive nas laterais. Ele não atravessa móveis nem para em outro ponto (NAV-A09). |
| A10-REQ-06 | Quando nenhuma fila tem vaga ou rota, as chegadas ficam suspensas sem acumular spawns, como em ALU-15. |

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| A10-AC-01 | Biblioteca (teto 4), filas vazias, quatro chegadas | Ocupação final {2,1,1} em alguma ordem. As três filas recebem alunos. |
| A10-AC-02 | Filas com {2,0,1} | O próximo aluno vai para a fila 1. |
| A10-AC-03 | Filas com {1,1,1}, mesma seed repetida duas vezes | O mesmo índice é sorteado nas duas execuções. Com seeds variadas, os três índices aparecem. |
| A10-AC-04 | Fila 0 com 5 e filas 1 e 2 com 0, em teste de unidade sem teto global | A fila 0 nunca é escolhida. |
| A10-AC-05 | Aluno a caminho da fila 2, ainda fora do spot | Ele conta na ocupação da fila 2 e não perde paciência no trajeto. |
| A10-AC-06 | Primeiro da fila 0 atendido enquanto a fila 2 tem 2 alunos | Ninguém troca de fila. Só a próxima chegada considera a nova ocupação. |
| A10-AC-07 | Quatro fases, solo e coop, rota do portal até o fim de cada fila | O caminho existe e termina em `queue_position(q, índice)`. |
| A10-AC-08 | Partida real de 60 s na Biblioteca, com captura | Alunos visíveis nos três pontos de entrega. Essa evidência é render, não aceite humano. |

## Plano de implementação

1. `scripts/jogo/jogo.gd:496-513`: renomear `_queue_for_spawn(spawn)` para `_choose_queue()` e trocar o critério das linhas 501-509:
   ```gdscript
   for i in 3:
   	var size: int = round_state.queues[i].size()
   	if size >= 5 or navigation.path(Layout.ENTRANCE_CLEAR, queue_position(i, size)).is_empty():
   		continue
   	if size < fewest: fewest = size; candidates = [i]
   	elif size == fewest: candidates.append(i)
   return -1 if candidates.is_empty() else candidates[round_state.rng.randi_range(0, candidates.size()-1)]
   ```
   A rota é testada até a vaga livre (`size`), não mais até a cabeça. Em `_spawn_student()` (linhas 518-519), o sorteio de `SPAWNS` continua só para a posição inicial do ator.
2. `tests/features/f01_test.gd`: substituir a linha 60 por AC-01/02/03/04, usando `Layout.ENTRANCE` em vez de `(576,-64)`. Ajustar o caso das linhas 113-118 para a nova regra. Acrescentar uma verificação equivalente à tabela de medição, que exija ocupação nas três filas em cada fase.
3. Regressões: `tests/integracao/cena_test.gd`, `tests/integracao/modelos_test.gd`, `tests/features/f02_movimento_test.gd` e as suítes de entrega F05/F06, pois a fila 0 deixa de ficar vazia por padrão. Executar com `godot --headless --path . --fixed-fps 60 --script res://tests/...`.
4. Documentação: registrar DEC-90 em `decisions.md`. Na SPEC-04, acrescentar uma nota após DEC-38. Em NAV-A09 da SPEC-05, trocar DEC-37 por DEC-90. Atualizar a linha da SPEC 4 em `IMPLEMENTACAO_INTEGRADA.md` e os registros de `specs/correcoes/README.md` e `issues.json`.
5. Evidências: uma captura renderizada da Biblioteca com as três filas ocupadas, salva em `docs/correcoes/<data>/`.

## Fora do escopo

Não estão incluídos novos portais, mudanças nos tetos 4/5/6/6 ou no limite de cinco por fila, redistribuição dinâmica e alterações de paciência, pontos ou HUD. O cartão de pedido das laterais já foi tratado em A05. Se aparecer sobreposição com as três filas ocupadas, ela deve ser registrada como achado separado.
