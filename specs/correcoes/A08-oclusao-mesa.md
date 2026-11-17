# A08 — Oclusão do personagem atrás da mesa

Status: **concluída e integrada ao main pelo PR #9** (`06f2105`). Issue encerrada como `completed`, confirmado em 15/11/2026. Verificação técnica registrada; isso não certifica Windows, gamepads físicos ou aceite humano completo.

Issue GitHub: [#8](https://github.com/zMarcio/Sprits-cd/issues/8) — encerrada como concluída pelo PR #9.

## Rastreabilidade

- Achado: A08 da auditoria da revisão `5aa8fe92ae55b1b241f394a092ea7f54d9b332d8`.
- Spec principal: [SPEC-09 — Narrativa, conteúdo e arte](../09-narrativa-conteudo-e-arte.md), NAR-10.
- Specs relacionadas: [SPEC-08 — Interface](../08-interface-acessibilidade-audio.md), UI-01/UI-12; [SPEC-01 — Jogador](../01-jogador-e-cooperativo.md), JOG-02.
- Decisões vigentes: DEC-24 (duas mesas compartilhadas no cooperativo), DEC-26 (objetos separados) e DEC-62 (direção de arte/camadas), registradas em [decisions.md](../decisions.md).
- Prioridade sugerida: baixa — P3.

## Problema reproduzido

Em Godot 4.6.3/Linux, Compatibility/Mesa llvmpipe, 1152×720, o personagem numa posição válida ao norte de uma mesa é desenhado sobre seu tampo. O board desenha as mesas abaixo de todo o mundo, fora da ordenação dos atores.

### Reprodução

1. Abrir a fase no cooperativo ou individual.
2. Caminhar pela lateral da mesa e parar imediatamente ao norte do sólido.
3. Observar a sobreposição de pés/pernas com o tampo.
4. Para repetir o estado inspecionado no cooperativo: mesa em `(440,462)`, jogador em `(440,426)`, fora da colisão e ao norte dela.

**Esperado:** a parte frontal pertinente da mesa oculta o trecho do personagem que está atrás, preservando a leitura de posição no espaço.

**Observado:** pés/pernas ficam sobre o tampo, aparentando personagem em cima da mesa. A captura usa uma posição controlada válida para inspeção visual; não foi necessário atravessar o sólido para obter essa relação espacial.

## Requisitos da correção

| ID | Contrato |
| --- | --- |
| A08-REQ-01 | Ordenar/separar as camadas de mesa e personagem de modo coerente: atrás, a mesa oculta os trechos pertinentes do ator; à frente, o ator fica à frente da mesa. |
| A08-REQ-02 | Durante deslocamento lateral e transição frente/costas, evitar saltos de ordem que façam o ator parecer atravessar ou subir no tampo. |
| A08-REQ-03 | Preservar colisões, área de trabalho, alcance e disponibilidade de interação; uma correção de desenho não autoriza passagem pelo móvel. |
| A08-REQ-04 | Manter componentes, kit pronto e indicadores essenciais legíveis, com associação correta à mesa/jogador, sem duplicar visualmente o mesmo item. |
| A08-REQ-05 | Aplicar comportamento consistente à mesa individual e às duas mesas compartilhadas do cooperativo, preservando os assets originais. |

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| A08-AC-01 | Jogador numa posição válida ao norte da mesa, incluindo o estado auditado | O tampo/camada frontal oculta os trechos pertinentes; pés não aparentam estar sobre a mesa. |
| A08-AC-02 | Caminhar pelas laterais para chegar à frente | A ordem visual acompanha a profundidade sem salto incorreto; colisão continua impedindo atravessar o sólido. |
| A08-AC-03 | Mesa com componentes e depois kit pronto; jogador atrás/à frente | Conteúdo permanece único, associado à mesa e legível sem alterar montagem ou retirada. |
| A08-AC-04 | Dois jogadores em lados distintos das duas mesas; repetir aparências e orientações disponíveis | Cada personagem recebe ordem visual coerente e as mesas continuam compartilhadas, com os mesmos controles e colisões. |

## Escopo e validação

A implementação pode usar ordenação por profundidade ou separar as camadas necessárias; esta spec não impõe uma arquitetura específica. Não produzir novas vistas do personagem ou alterar fundos/arte original como requisito desta correção. Validar o resultado em render real; teste headless de colisão sozinho não demonstra oclusão correta. O resultado técnico da implementação está registrado no relatório abaixo; aceite humano pendente.

## Evidências da auditoria

- [Personagem ao norte da mesa](../../docs/auditorias/2026-11-13/capturas/mesa_personagem_atras.png).
- Código investigado: `scripts/jogo/tabuleiro.gd`, `_draw()`; `scripts/jogo/jogo.gd`, criação e ordenação de `board`/`world`.

## Implementação e evidência pós-correção

Implementação autorizada pelo usuário em 14/11/2026. Verificações executadas, capturas e limitações: [relatório do lote A01–A08](../../docs/correcoes/2026-11-14/README.md). A reprodução histórica acima permanece para rastreabilidade; não representa o estado atual da branch. A09 não foi incluído.
