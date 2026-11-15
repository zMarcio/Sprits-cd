# A07 — Dicas contextuais da mesa de montagem

Status: **concluída e integrada ao main pelo PR #9** (`06f2105`). Issue encerrada como `completed`, confirmado em 15/11/2026. Verificação técnica registrada; isso não certifica Windows, gamepads físicos ou aceite humano completo.

Issue GitHub: [#7](https://github.com/zMarcio/Sprits-cd/issues/7) — encerrada como concluída pelo PR #9.

## Rastreabilidade

- Achado: A07 da auditoria da revisão `5aa8fe92ae55b1b241f394a092ea7f54d9b332d8`.
- Spec principal: [SPEC-08 — Interface, acessibilidade e áudio](../08-interface-acessibilidade-audio.md), UI-12 e DEC-54.
- Spec relacionada: [SPEC-02 — Inventário e atendimento](../02-inventario-e-atendimento.md), INV-01/INV-03/INV-04/INV-13/INV-14.
- Decisões vigentes: DEC-18 (um item), DEC-27 (compatibilidade) e DEC-54 (toque/pressão e depósito), registradas em [decisions.md](../decisions.md).
- Prioridade sugerida: baixa — P3.

## Problema reproduzido

O painel da mesa sempre mostra “Toque: próximo / Segure: retirar”. Quando o jogador já carrega um componente, um toque executa depósito e a retirada anunciada exige mãos livres. A dica descreve uma ação diferente daquela disponível no contexto.

### Reprodução

1. Em Godot 4.6.3, abrir uma fase individual ou cooperativa.
2. Pegar um componente e se aproximar de uma mesa.
3. Observar o item carregado e as dicas do painel; interagir com a mesa.
4. Repetir com mãos livres e com kit pronto nas mãos.

**Esperado:** as dicas distinguem depósito, seleção/retirada e indisponibilidade conforme mãos, conteúdo e compatibilidade.

**Observado:** a mensagem fixa promete seleção/retirada também com mão ocupada. O fluxo de entrada executa depósito nesse estado, conforme a regra aprovada.

## Requisitos da correção

| ID | Contrato |
| --- | --- |
| A07-REQ-01 | Com mãos livres e itens disponíveis, informar toque para selecionar e pressão prolongada para retirar o selecionado. |
| A07-REQ-02 | Com componente carregado, informar depósito quando admissível; não anunciar retirada como ação disponível antes de liberar a mão. |
| A07-REQ-03 | Para mesa vazia, componente incompatível, resultado já pronto ou kit carregado, comunicar o estado/impedimento relevante sem prometer uma ação que o sistema recusará. |
| A07-REQ-04 | Atualizar a dica ao mudar mão, conteúdo da mesa ou seleção de jogador/mesa, inclusive quando o parceiro altera uma mesa compartilhada. |
| A07-REQ-05 | Manter os comandos, alcance, transporte unitário, filtro de receitas, autocraft e garantias de não duplicação já aprovados; esta correção modifica orientação/feedback, não as regras. |

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| A07-AC-01 | Mãos livres e mesa com dois componentes; selecionar e retirar | Dica corresponde a toque/pressão; só o item selecionado é transferido. |
| A07-AC-02 | Componente compatível na mão, mesa apta; tocar interação | Dica informa depósito; mão é liberada e a dica passa ao novo contexto. |
| A07-AC-03 | Componente incompatível ou kit na mão; mesa em estados parcial/pronta | A orientação explica o impedimento sem sugerir retirada disponível; recusa preserva os itens conforme a regra atual. |
| A07-AC-04 | Mesa vazia e mãos livres | Dica informa mesa vazia/necessidade de depósito, sem prometer retirada de item inexistente. |
| A07-AC-05 | P1 observa a mesa enquanto P2 altera seu conteúdo; repetir em 100%/125%/150% | Cada jogador vê seu contexto atualizado e legível, sem seleção obsoleta induzir retirada de outro item. |

## Escopo e validação

A redação final pode ser ajustada durante implementação, respeitando ações existentes e controle associado. Não criar tecla, espera de fabricação ou nova etapa de receita. Validar texto em render real e conferir sua correspondência com a ação executada nos estados acima. Correção implementada e integrada no PR #9; resultados técnicos no relatório de execução. Aceite humano completo permanece separado da verificação automatizada.

## Evidências da auditoria

- [Painel com componente nas mãos](../../docs/auditorias/2026-11-13/capturas/mesa_mao_ocupada_dica_incorreta.png).
- Código investigado: `scripts/jogo/tabuleiro.gd`, `_draw_table_panel()`; `scripts/jogo/jogo.gd`, `_action_pressed()` e `_flush_requests()`.

## Implementação e evidência pós-correção

Implementação autorizada pelo usuário em 14/11/2026. Verificações executadas, capturas e limitações: [relatório do lote A01–A08](../../docs/correcoes/2026-11-14/README.md). A reprodução histórica acima permanece para rastreabilidade; não representa o estado atual da branch. A09 não foi incluído.
