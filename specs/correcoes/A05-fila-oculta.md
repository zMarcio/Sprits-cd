# A05 — Fila visível sem oclusão pelo cartão de pedido

Status: **concluída e integrada ao main pelo PR #9** (`06f2105`). Issue encerrada como `completed`, confirmado em 15/11/2026. Verificação técnica registrada; isso não certifica Windows, gamepads físicos ou aceite humano completo.

Issue GitHub: [#5](https://github.com/zMarcio/Sprits-cd/issues/5) — encerrada como concluída pelo PR #9.

## Rastreabilidade

- Achado: A05 da auditoria da revisão `5aa8fe92ae55b1b241f394a092ea7f54d9b332d8`.
- Spec principal: [SPEC-08 — Interface, acessibilidade e áudio](../08-interface-acessibilidade-audio.md), requisitos UI-01/UI-02/UI-07.
- Specs relacionadas: [SPEC-09 — Arte e camadas](../09-narrativa-conteudo-e-arte.md), NAR-10; [SPEC-04 — Alunos e filas](../04-alunos-fila-e-paciencia.md).
- Decisões vigentes: DEC-35/38 (três filas e limite por fila), DEC-53 (HUD) e DEC-55 (escalas), registradas em [decisions.md](../decisions.md).
- Prioridade sugerida: média — P2.

## Problema reproduzido

Em Godot 4.6.3/Linux, Compatibility/Mesa llvmpipe, 1152×720, uma fila com cinco alunos coloca o quinto em y160. Seu sprite ocupa aproximadamente y104,5–160,3, enquanto o cartão opaco de pedido ocupa y100–187 na mesma coluna. O cartão esconde integralmente esse aluno e parte do quarto. Barras desenhadas sobre o HUD aparecem na área dos componentes do pedido.

### Reprodução

1. Abrir Cultural ou Festival em uma cópia de teste.
2. Acumular cinco alunos em uma fila, mantendo o teto global do mapa.
3. Inspecionar o fim da fila e o cartão do pedido em 100%, 125% e 150%.

**Esperado:** a apresentação permite reconhecer os alunos e seus estados sem que o HUD esconda completamente um integrante ou confunda indicadores com o pedido.

**Observado:** o quinto aluno desaparece atrás do cartão, apesar da contagem de fila indicar cinco. A reprodução gráfica usou uma fila válida construída como fixture de inspeção.

## Requisitos da correção

| ID | Contrato |
| --- | --- |
| A05-REQ-01 | Com cinco alunos numa fila, o cartão de pedido não encobre integralmente nenhum integrante; os jogadores conseguem distinguir a presença e posição dos cinco na apresentação. |
| A05-REQ-02 | Indicadores de paciência e urgência permanecem associados ao aluno correto, sem serem desenhados sobre os componentes ou textos do cartão. |
| A05-REQ-03 | Preservar a leitura do pedido da frente e da contagem da fila nas escalas 100%, 125% e 150%, inclusive com as três filas ocupadas dentro do teto global. |
| A05-REQ-04 | Preservar três pontos, capacidade de cinco por fila, teto global por fase, FIFO, reservas e início/continuidade da paciência. Se o layout exigir reposicionar destinos visuais, manter geometria, rota e apresentação coerentes. |

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| A05-AC-01 | Cinco alunos na fila de cada ponto, avaliando um ponto por vez dentro do teto global | Todos permanecem reconhecíveis; cartão não oculta integralmente o quinto nem mistura suas barras com o pedido. |
| A05-AC-02 | Cultural/Festival com distribuição válida entre três filas; alternar as três escalas | Pedido, contagem e estados continuam legíveis sem sobreposição destrutiva. |
| A05-AC-03 | Primeiro aluno sai e os demais avançam | Indicadores seguem os respectivos alunos; a apresentação acompanha os novos destinos sem mudar FIFO ou reiniciar paciência. |
| A05-AC-04 | Aluno do fundo torna-se o mais urgente, com efeitos reduzidos/paleta alternativa | A indicação de urgência continua identificável e não é confundida com o pedido da frente. |

## Escopo e validação

A correção trata do layout/ordenação visual. Não inclui aumentar limites, mudar política de spawn, redistribuir alunos por menor fila ou exibir novos pedidos por regra não aprovada. A solução visual será detalhada na implementação. Validar render real e integração com avanço da fila. Consulte o registro de verificação abaixo; não declarar aceite humano automaticamente.

## Evidências da auditoria

- [Fila com cinco em 100%](../../docs/auditorias/2026-11-13/capturas/fila_cinco_e_ansioso_100.png).
- [Fila com cinco em 150%](../../docs/auditorias/2026-11-13/capturas/fila_cinco_e_ansioso_150.png).
- Código investigado: `scripts/jogo/tabuleiro.gd`, `_draw_order()` e `draw_hud()`; `scripts/jogo/jogo.gd`, `queue_position()`.

## Implementação e evidência pós-correção

Implementação autorizada pelo usuário em 14/11/2026. Verificações executadas, capturas e limitações: [relatório do lote A01–A08](../../docs/correcoes/2026-11-14/README.md). A reprodução histórica acima permanece para rastreabilidade; não representa o estado atual da branch. A09 não foi incluído.
