# A04 — Avisos de ansiedade e acolhimento legíveis

Status: **concluída e integrada ao main pelo PR #9** (`06f2105`). Issue encerrada como `completed`, confirmado em 15/11/2026. Verificação técnica registrada; isso não certifica Windows, gamepads físicos ou aceite humano completo.

Issue GitHub: [#4](https://github.com/zMarcio/Sprits-cd/issues/4) — encerrada como concluída pelo PR #9.

## Rastreabilidade

- Achado: A04 da auditoria da revisão `5aa8fe92ae55b1b241f394a092ea7f54d9b332d8`.
- Spec principal: [SPEC-08 — Interface, acessibilidade e áudio](../08-interface-acessibilidade-audio.md), requisitos UI-02/UI-07.
- Spec relacionada: [SPEC-06 — Eventos e Saúde](../06-eventos-e-saude.md).
- Decisões vigentes: DEC-44 (identificação da ansiedade), DEC-53 (organização do HUD) e DEC-55 (escalas e acessibilidade), registradas em [decisions.md](../decisions.md).
- Prioridade sugerida: média — P2.

## Problema reproduzido

Em Godot 4.6.3/Linux, renderer Compatibility/Mesa llvmpipe, resolução 1152×720, o cartão do primeiro aluno pode exibir simultaneamente ansiedade e elegibilidade ao acolhimento. Os textos “Ansioso” e “+ Acolher: Espaço / Ctrl dir.” são desenhados na mesma linha. A sobreposição medida com a fonte real foi de aproximadamente 15/41/53 px nas escalas 100%/125%/150%; em 150%, o aviso também ultrapassa o cartão em cerca de 17 px.

### Reprodução

1. Em uma cópia de teste, abrir Parque/Praça, Cultural ou Festival.
2. Ter um aluno padrão ENADE ansioso na frente de uma fila.
3. Deixar sua paciência chegar à condição crítica elegível ao acolhimento, usando os parâmetros vigentes da fase/modo.
4. Inspecionar o cartão com escala 100%, 125% e 150%.

**Esperado:** pedido, tempo, ansiedade e ação de acolher continuam distinguíveis e contidos no espaço de apresentação.

**Observado:** os avisos se sobrepõem; a leitura da ação é prejudicada. O estado foi reproduzido por fixtures de inspeção, sem afirmar que os parâmetros provisórios de Saúde já são balanceamento definitivo.

## Requisitos da correção

| ID | Contrato |
| --- | --- |
| A04-REQ-01 | Apresentar ansiedade e acolhimento simultâneos sem sobreposição de seus textos, ícones ou do tempo de espera. |
| A04-REQ-02 | Nas escalas 100%, 125% e 150%, manter conteúdo essencial legível e dentro de sua área de apresentação, sem cobrir o pedido ou seus componentes. |
| A04-REQ-03 | Preservar a distinção entre ansiedade e urgência; não resolver a colisão escondendo uma condição ativa nem dependendo apenas de cor. |
| A04-REQ-04 | A apresentação acompanha a elegibilidade real, sem alterar comandos, paciência, multiplicador de ansiedade, pontuação ou regras de acolhimento. |

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| A04-AC-01 | Aluno ENADE ansioso e elegível ao acolhimento; alternar 100%/125%/150% | Ansiedade, ação, tempo e pedido são legíveis, sem interseção visual ou corte. |
| A04-AC-02 | Aluno ansioso sem elegibilidade; depois entrar e sair de uma condição aplicável | Mostrar apenas os estados realmente ativos, sem texto residual. |
| A04-AC-03 | Aluno crítico sem ansiedade | Aviso de acolhimento permanece legível sem apresentar ansiedade inexistente. |
| A04-AC-04 | Repetir com efeitos reduzidos e paleta alternativa, Normal e Tranquilo | Identificações essenciais continuam distinguíveis e a lógica da rodada é preservada. |

## Escopo e validação

Corrigir somente composição/atualização dos avisos. A estratégia de layout será definida na implementação; esta spec não exige uma nova tecla, novo limiar ou alteração de regras. A futura validação deve incluir render real nas três escalas, além da conferência dos estados. Nenhum cenário pós-correção foi executado, pois não houve implementação.

## Evidências da auditoria

- [Captura em 100%](../../docs/auditorias/2026-11-13/capturas/fila_cinco_e_ansioso_100.png).
- [Captura em 150%](../../docs/auditorias/2026-11-13/capturas/fila_cinco_e_ansioso_150.png).
- Código investigado: `scripts/jogo/tabuleiro.gd`, função `_draw_order()`.

## Implementação e evidência pós-correção

Implementação autorizada pelo usuário em 14/11/2026. Verificações executadas, capturas e limitações: [relatório do lote A01–A08](../../docs/correcoes/2026-11-14/README.md). A reprodução histórica acima permanece para rastreabilidade; não representa o estado atual da branch. A09 não foi incluído.
