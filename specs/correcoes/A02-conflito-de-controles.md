# A02 — Preservar isolamento de controles ao trocar dispositivos

Status: **concluída e integrada ao main pelo PR #9** (`06f2105`). Issue encerrada como `completed`, confirmado em 15/11/2026. Verificação técnica registrada; isso não certifica Windows, gamepads físicos ou aceite humano completo.

Issue GitHub: [#2](https://github.com/zMarcio/Sprits-cd/issues/2) — encerrada como concluída pelo PR #9.

## Rastreabilidade

- Achado: A02 da auditoria de 13/11/2026, revisão `5aa8fe92ae55b1b241f394a092ea7f54d9b332d8`.
- Spec principal: [SPEC-08 — Interface e controles](../08-interface-acessibilidade-audio.md).
- Requisitos/cenários existentes: UI-06, UI-A05, DEC-55.
- Relacionada: [SPEC-01](../01-jogador-e-cooperativo.md), JOG-03/JOG-04.
- Prioridade sugerida: P2 — uma entrada pode executar ações de dois jogadores.

## Contexto e reprodução

Ambiente observado: Godot 4.6.3/Linux, headless, eventos e dispositivos simulados. Não foi um teste com gamepads físicos.

1. Configurar cooperativo com P1 no teclado e P2 associado a um gamepad.
2. Remapear interação de P1 para Enter; a configuração é aceita.
3. Voltar à seleção e configurar os dois jogadores no teclado.
4. Iniciar a partida e pressionar Enter.

Esperado: detectar o conflito antes de tornar a associação efetiva e preservar os canais independentes.

Observado: a tecla personalizada de P1 permanece e a associação padrão de P2 reaparece. Um único evento Enter emite intenções dos dois jogadores, registrado como `[2,1]` na reprodução.

Código a investigar: `scripts/jogo/jogo.gd`, captura em `_input()`, aplicação em `_apply_bindings()` e seleção de dispositivos; `scripts/jogador/controles.gd`, `configure()`.

## Requisitos de correção

| ID | Contrato verificável |
| --- | --- |
| A02-REQ-01 | Validar a combinação de bindings e dispositivos resultante sempre que ela for criada, reaplicada, carregada ou alterada. Considerar conflitos latentes que surgem ao mudar um jogador de gamepad para teclado, não apenas eventos presentes no InputMap antes da alteração. |
| A02-REQ-02 | Uma configuração conflitante não pode entrar silenciosamente em gameplay. Informar jogador/ação afetados e permitir resolver o conflito, preservando a última configuração válida enquanto a nova não puder ser usada. |
| A02-REQ-03 | Um evento de interação do teclado compartilhado não pode acionar P1 e P2 quando deveria pertencer a um único canal. Preservar também isolamento de movimento e demais ações configuráveis. |
| A02-REQ-04 | Continuar permitindo teclado compartilhado com teclas distintas, teclado com gamepad e gamepads distintos. Não retirar suporte aprovado para contornar o defeito. |
| A02-REQ-05 | Remapeamentos válidos persistem e podem ser reaplicados após reinício. A resolução do conflito deve ser explícita; não sobrescrever silenciosamente a tecla personalizada ou padrão de outro jogador. Preservar confirmar/cancelar e a distinção de modificadores esquerdo/direito quando pertinente. |

## Cenários de aceite

| ID | Dado / quando | Resultado esperado |
| --- | --- | --- |
| A02-AC-01 | P1 teclado/Enter personalizado, P2 gamepad; mudar ambos para teclado | Conflito apontado antes do uso efetivo; Enter não emite ações dos dois jogadores. |
| A02-AC-02 | Configurar teclas distintas após o conflito | Partida inicia; cada entrada movimenta/interage somente pelo jogador correspondente. |
| A02-AC-03 | Salvar combinação que se torna conflitante ao trocar dispositivo e reiniciar | Reaplicação passa pela mesma validação; conflito não reaparece silenciosamente. |
| A02-AC-04 | Teclado compartilhado válido; trocar para teclado/gamepad e voltar | Mapeamentos válidos e canais independentes preservados. |
| A02-AC-05 | Associar dois gamepads distintos | Ações de cada dispositivo permanecem no próprio jogador; não surge conflito indevido entre eventos de dispositivos diferentes. |
| A02-AC-06 | Conflito de tecla durante seleção/opções | Aviso legível e ação de cancelar/voltar acessível; nenhuma preferência válida é perdida sem confirmação. |

## Evidências da auditoria

- [Resultado de eventos/dispositivos](../../docs/auditorias/2026-11-13/evidencias/A02-dispositivos.json).
- [Reprodução](../../docs/auditorias/2026-11-13/evidencias/A02-repro.gd.txt).
- [Log](../../docs/auditorias/2026-11-13/evidencias/A02-dispositivos.log).

## Escopo e validação pendente

O escopo cobre a coerência da configuração de entrada e seu feedback. Não muda ações de gameplay, prioridade de disputa de itens ou regra de seleção complementar de protagonistas. A09, sobre desconexão de dispositivo inativo, é outro achado e não está incluído nesta spec.

A regressão usa eventos/dispositivos simulados. Verificações com hardware físico e Windows permanecem pendentes; consulte o relatório de execução.

## Implementação e evidência pós-correção

Implementação autorizada pelo usuário em 14/11/2026. Verificações executadas, capturas e limitações: [relatório do lote A01–A08](../../docs/correcoes/2026-11-14/README.md). A reprodução histórica acima permanece para rastreabilidade; não representa o estado atual da branch. A09 não foi incluído.
