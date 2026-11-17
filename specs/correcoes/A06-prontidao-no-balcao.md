# A06 — Prontidão física do próximo aluno no balcão

Status: **concluída e integrada ao main pelo PR #9** (`06f2105`). Issue encerrada como `completed`, confirmado em 15/11/2026. Verificação técnica registrada; isso não certifica Windows, gamepads físicos ou aceite humano completo.

Issue GitHub: [#6](https://github.com/zMarcio/Sprits-cd/issues/6) — encerrada como concluída pelo PR #9.

## Rastreabilidade

- Achado: A06 da auditoria do commit `5aa8fe92ae55b1b241f394a092ea7f54d9b332d8`.
- Spec principal: [SPEC-02 — Inventário e atendimento](../02-inventario-e-atendimento.md), INV-05/INV-06.
- Relacionadas: [SPEC-04](../04-alunos-fila-e-paciencia.md), ALU-02; [SPEC-05](../05-navegacao-e-algoritmos.md), NAV-09.
- Decisões preservadas: três filas independentes, atendimento FIFO em cada ponto, paciência iniciada na posição de espera e sem reiniciar ao avançar.
- Prioridade sugerida: média — P2. Não é duplicação de kit nem inversão da FIFO; é divergência entre atendimento lógico e deslocamento físico.

## Reprodução confirmada

Godot 4.6.3/Linux, coop local, teclado/eventos simulados. Dois alunos já esperando na mesma fila pedem Kit de Medicina. P1/P2 têm um kit cada e interagem quase simultaneamente no ponto.

Observado: os dois são atendidos no mesmo passo; o segundo ator permanece em `(320,244)`, 28 px atrás da frente `(320,272)`. O estado `waiting` já verdadeiro é usado como prontidão para entregar.

Esperado: após a primeira entrega, o próximo aluno caminha até a posição de atendimento antes de receber seu kit. Seu relógio continua correndo durante esse avanço.

Evidência: [log da reprodução](../../docs/auditorias/2026-11-13/evidencias/A06-atendimento.log). Estado controlado reproduzido; não representa uma medição com gamepads físicos.

## Requisitos da correção planejada

| ID | Contrato |
| --- | --- |
| A06-REQ-01 | Diferenciar o início da espera, que controla a paciência, da prontidão na posição frontal, que autoriza entrega. |
| A06-REQ-02 | Validar que o aluno ainda é a cabeça da fila escolhida e alcançou sua posição de atendimento antes da transferência. A tolerância geométrica é parâmetro técnico a definir na implementação, coerente com a navegação. |
| A06-REQ-03 | Ao remover a cabeça, atualizar/inutilizar a prontidão anterior do sucessor antes de processar outra entrega concorrente. |
| A06-REQ-04 | Recusar a tentativa enquanto o aluno avança sem consumir kit, marcar atendimento, duplicar recompensa ou punir o jogador por essa indisponibilidade. |
| A06-REQ-05 | Preservar o orçamento de paciência e a taxa de consumo ao avançar; não reiniciar o prazo nem alterar os limites das filas. |
| A06-REQ-06 | A regra deve funcionar independentemente em cada um dos três pontos e para ambos os jogadores. |

## Cenários de aceite

| ID | Cenário | Resultado esperado |
| --- | --- | --- |
| A06-AC-01 | Dois pedidos iguais, dois kits e interações no mesmo passo; segundo NPC 28 px atrás | Apenas o primeiro é atendido naquele instante; o kit do outro jogador permanece carregado. |
| A06-AC-02 | Sucessor alcança a frente e recebe nova interação válida | Um atendimento e uma recompensa; kit consumido uma vez. |
| A06-AC-03 | Observar paciência antes/durante/depois do avanço | Contagem contínua, sem reinício por virar cabeça. |
| A06-AC-04 | Nova tentativa ocorre fora do alcance ou após expirar/encerrar rodada | Nenhuma transferência ou recompensa. |
| A06-AC-05 | Entregas em pontos diferentes, com ambas as cabeças prontas | Os pontos não se bloqueiam mutuamente. |

## Escopo e validação

Não acrescentar espera artificial de fabricação, turno global entre pontos ou regra de prioridade fixa de P1. Não interpretar este achado como autorização para atender fora da FIFO. Revisar `rodada.gd`/`jogo.gd` e o contrato de navegação ao implementar.

Validação futura: reprodução de concorrência com posição controlada, seguida de sessão gráfica para observar o avanço real; executar testes relevantes de inventário, filas e navegação. O caso de concorrência foi exercitado após a correção; consulte o relatório técnico. Aceite humano pendente.

## Implementação e evidência pós-correção

Implementação autorizada pelo usuário em 14/11/2026. Verificações executadas, capturas e limitações: [relatório do lote A01–A08](../../docs/correcoes/2026-11-14/README.md). A reprodução histórica acima permanece para rastreabilidade; não representa o estado atual da branch. A09 não foi incluído.
