# A03 — Manter o controle focado visível nas opções

Status: **concluída e integrada ao main pelo PR #9** (`06f2105`). Issue encerrada como `completed`, confirmado em 15/11/2026. Verificação técnica registrada; isso não certifica Windows, gamepads físicos ou aceite humano completo.

Issue GitHub: [#3](https://github.com/zMarcio/Sprits-cd/issues/3) — encerrada como concluída pelo PR #9.

## Rastreabilidade

- Achado: A03 da auditoria de 13/11/2026, revisão `5aa8fe92ae55b1b241f394a092ea7f54d9b332d8`.
- Spec principal: [SPEC-08 — Interface e acessibilidade](../08-interface-acessibilidade-audio.md).
- Requisitos existentes: UI-04 e UI-07.
- Prioridade sugerida: P2 — navegação por teclado passa a operar opções invisíveis.

## Contexto e reprodução

Ambiente observado: Godot 4.6.3/Linux, eventos reais de navegação sintetizados no motor e render Compatibility/Mesa llvmpipe, 1152×720. Testes de foco em 100% e 150%; gamepad físico não testado.

1. Abrir Opções e selecionar escala de 150%.
2. Navegar com Tab, sem usar a rolagem do mouse.
3. Continuar até os volumes inferiores e os botões de remapeamento.
4. Repetir em 100%.

Esperado: a rolagem acompanha o foco e mantém o controle ativo visível e identificável.

Observado: `scroll_vertical` permanece zero. Em 150%, após 5 Tabs o foco já está abaixo da área visível; após 10 Tabs, P1/interagir fica em y1136, fora do viewport com limite aproximado y655. Em 100%, P1/baixo fica fora após 9 Tabs. A pessoa pode continuar alterando controles sem enxergá-los.

Código a investigar: construção do `ScrollContainer` em `scripts/jogo/jogo.gd`, `_page()`; fluxo de foco em `_focus_first()` e opções. Na auditoria, `follow_focus=false`.

## Requisitos de correção

| ID | Contrato verificável |
| --- | --- |
| A03-REQ-01 | Quando o foco se move para um controle das opções por teclado ou navegação de gamepad, ajustar a rolagem para manter o controle focado visível dentro da área útil, incluindo sua indicação de foco. |
| A03-REQ-02 | O acesso deve funcionar ao avançar e retroceder entre primeiro e último controle, nas escalas aprovadas de 100%, 125% e 150%, sem depender do mouse. |
| A03-REQ-03 | Volumes, remapeamento e botão Voltar devem permanecer alcançáveis e legíveis; mudar escala ou reconstruir o painel não pode deixar foco efetivo em elemento removido ou oculto. |
| A03-REQ-04 | Preservar rolagem e interação por mouse, navegação de confirmar/cancelar e regras de pausa. Voltar das opções abertas na pausa continua na pausa, sem retomar gameplay automaticamente. |
| A03-REQ-05 | A indicação visual deve corresponder ao controle que receberá a entrada. Não corrigir o defeito ocultando o foco, bloqueando controles inferiores ou retirando escalas aprovadas. |

## Cenários de aceite

| ID | Dado / quando | Resultado esperado |
| --- | --- | --- |
| A03-AC-01 | Opções em 150%; navegar com Tab por todos os controles | Cada controle focado permanece visível; remapeamentos e Voltar são acessíveis sem mouse. |
| A03-AC-02 | Repetir em 100% e 125% e navegar em sentido inverso | Acompanhamento de foco funciona nas três escalas e nas duas direções. |
| A03-AC-03 | Navegar até controle inferior e usar navegação de gamepad | Foco e rolagem permanecem coerentes; distinguir resultado de evento simulado de teste físico. |
| A03-AC-04 | Mudar escala e voltar a percorrer o painel reconstruído | Nenhum foco obsoleto/invisível; fluxo segue por controles existentes. |
| A03-AC-05 | Abrir opções pela pausa, navegar e voltar | Rodada continua pausada e controles de gameplay não são executados pela navegação do menu. |
| A03-AC-06 | Rolar e selecionar opções pelo mouse após navegação por teclado | Ambas as formas de interação continuam funcionais, sem impedir seleção ou ocultar conteúdo essencial. |

## Evidências da auditoria

- [Captura com foco fora da tela](../../docs/auditorias/2026-11-13/capturas/opcoes_150_foco_invisivel.png).
- [Reprodução em 150%](../../docs/auditorias/2026-11-13/evidencias/A03-repro.gd.txt) e [log](../../docs/auditorias/2026-11-13/evidencias/A03-foco-150.log).
- [Log em 100%](../../docs/auditorias/2026-11-13/evidencias/A03-foco-100.log).

## Escopo e validação pendente

Corrigir visibilidade/navegação do painel. Não alterar comandos de gameplay, escala aprovada, layout dos cartões de fila ou regras de pausa; os demais problemas de UI possuem achados próprios.

Foco foi verificado automaticamente nas três escalas e inspecionado no render em 150%. Hardware de gamepad, Windows e aceite humano continuam pendentes.

## Implementação e evidência pós-correção

Implementação autorizada pelo usuário em 14/11/2026. Verificações executadas, capturas e limitações: [relatório do lote A01–A08](../../docs/correcoes/2026-11-14/README.md). A reprodução histórica acima permanece para rastreabilidade; não representa o estado atual da branch. A09 não foi incluído.
