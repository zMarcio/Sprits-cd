# Auditoria de 13/11/2026 — lote A01 a A08

Revisão avaliada: `5aa8fe92ae55b1b241f394a092ea7f54d9b332d8`. Godot 4.6.3/Linux, Compatibility/Mesa llvmpipe, 1152×720, escalas de interface 100/125/150%.

O usuário aprovou **registrar as specs de correção e abrir as issues de A01 a A08**. A implementação permanece para uma etapa posterior. **A09 não faz parte deste lote.** Os IDs A01–A08 são locais da auditoria, não números de issues.

Consulte [o índice das specs de correção](../../../specs/correcoes/README.md). Capturas e logs desta pasta são evidências de reprodução, não de correção concluída.

## Atualização de 14/11/2026

A implementação foi autorizada posteriormente pelo usuário. Issues #1–#8 criadas; veja [a execução das correções](../../correcoes/2026-11-14/README.md). O texto da avaliação abaixo permanece histórico.

## Resultado da avaliação

- As quatro suítes existentes passaram, totalizando 102 verificações. Os novos casos abaixo não eram cobertos por elas.
- Roteiro adicional com movimento físico e entradas simuladas concluiu as quatro fases no Tranquilo, sem injeção de pontos para vencer.
- No Normal, o roteiro passou por Biblioteca/Parque e falhou no Cultural. Isso é observação de balanceamento, não prova de impossibilidade de vitória.
- Save incompleto, eventos de dispositivo, filas e estados críticos de HUD foram exercitados com dados controlados. Gamepads físicos e Windows não foram testados.
- Não houve alteração do código do jogo durante a auditoria ou neste registro de specs.

## Evidências deste lote

| ID | Evidência principal |
| --- | --- |
| A01 | [Save inconsistente](evidencias/A01-save.json), [erro de gravação](evidencias/A01-save.log), [mensagem de sucesso com pin vazio](capturas/vitoria_save_falso.png) |
| A02 | [Conflito após mudar dispositivo](evidencias/A02-dispositivos.log) |
| A03 | [Foco em 150%](evidencias/A03-foco-150.log), [foco em 100%](evidencias/A03-foco-100.log), [captura](capturas/opcoes_150_foco_invisivel.png) |
| A04 | [Medições](evidencias/A04-A05-medidas.log), [sobreposição em 150%](capturas/fila_cinco_e_ansioso_150.png) |
| A05 | [Fila de cinco em 100%](capturas/fila_cinco_e_ansioso_100.png), [medição](evidencias/A04-A05-medidas.log) |
| A06 | [Atendimento antes do avanço](evidencias/A06-atendimento.log) |
| A07 | [Dicas com mão ocupada](capturas/mesa_mao_ocupada_dica_incorreta.png) |
| A08 | [Personagem atrás da mesa](capturas/mesa_personagem_atras.png) |

Alguns logs originais contêm também diagnósticos sobre A09 e distribuição de spawns. Eles servem de contexto da avaliação e **não autorizam nem solicitam issues adicionais** neste lote.
