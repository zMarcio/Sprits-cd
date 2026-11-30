# Matriz de rastreabilidade

> **Estado atual (30/11/2026):** esta matriz foi montada antes da implementação e liga cada requisito à sua fonte no GDD e na narrativa. A coluna "Estado observado" registra o estado **daquela época**. Hoje todas as dez specs têm implementação integrada e testes automatizados; a cobertura por spec está em [IMPLEMENTACAO_INTEGRADA.md](IMPLEMENTACAO_INTEGRADA.md).

Esta matriz liga as specs à intenção documentada e à verificação futura. **Todos os requisitos de gameplay além da base de movimento/galeria estão planejados, não atestados como implementados.** IDs GDD-P e NAR-P foram acrescentados aos extratos para facilitar a revisão; IDs SB são os do documento narrativo original.

**Precedência atual:** a decisão do usuário DEC-18 substitui os três espaços de transporte descritos no GDD e na narrativa por um item por jogador e montagem em mesas de trabalho; DEC-22 aprova autocraft. DEC-24 aprova a receita ENADE, capacidade para uma receita completa, seleção do item a retirar, duas mesas compartilhadas no cooperativo e perda de pontos/combo por entrega errada. Os extratos permanecem como evidência histórica. A regra atual deve ser lida nas specs e em [decisions.md](decisions.md), não inferida de uma passagem antiga. Detalhes ainda não respondidos seguem DEC-25; DEC-20 mantém em aberto a aplicação acadêmica de pilha.

## Fontes por domínio

| Requisitos | Fonte GDD | Narrativa consultada | Spec / aceite | Estado observado |
| --- | --- | --- | --- | --- |
| JOG-01–08 | [P005](sources/gdd-extract.md#gdd-p005), [P021–024](sources/gdd-extract.md#gdd-p021), [P067](sources/gdd-extract.md#gdd-p067), [P109–114](sources/gdd-extract.md#gdd-p109); escolhas posteriores DEC-18/21 | SB02, SB05, SB55; seleção complementar e bloqueio entre jogadores conforme revisão do usuário | [01](01-jogador-e-cooperativo.md), JOG-A01–09 | Movimento e animação de frente/costas na galeria. Design da spec 1 revisado; cooperação/interação da fase ainda não implementadas. |
| INV-01–15 | [P023–024](sources/gdd-extract.md#gdd-p023), [P053–062](sources/gdd-extract.md#gdd-p053); regras atuais DEC-18/22/24 | SB07–09, SB13, SB20–21, SB32, SB36–37, SB44, SB48; adaptar demonstrações de inventário à decisão posterior | [02](02-inventario-e-atendimento.md), INV-A01–12 | Planejado: um item por jogador; mesa comporta uma receita; autocraft, seleção de retirada e duas mesas compartilhadas no cooperativo. |
| REC-01–09 | [P009–012](sources/gdd-extract.md#gdd-p009), [P028](sources/gdd-extract.md#gdd-p028), [P057–060](sources/gdd-extract.md#gdd-p057); decisões posteriores DEC-18/22/24 | SB08–09, SB20–21, SB32, SB36–37, SB44; receita ENADE aprovada na revisão atual | [03](03-receitas-e-validacao.md), REC-A01–09; [catálogo](catalogo-itens.md) | Planejado: autocraft na mesa e receita Bolsa + Bloco + Guia de preparação para o ENADE aprovada; detalhes não respondidos em DEC-25. |
| ALU-01–17 | [P025–031](sources/gdd-extract.md#gdd-p025), [P053–056](sources/gdd-extract.md#gdd-p053), [P064–065](sources/gdd-extract.md#gdd-p064), [P130–131](sources/gdd-extract.md#gdd-p130) | SB08–12, SB19–29, SB43–48 | [04](04-alunos-fila-e-paciencia.md), ALU-A01–12 | NPCs existem como arte, sem sistemas de fila/spawn/paciência. |
| NAV-01–09 | [P049–050](sources/gdd-extract.md#gdd-p049), [P067](sources/gdd-extract.md#gdd-p067), [P129](sources/gdd-extract.md#gdd-p129) | SB07, SB16, SB27–28, SB39–40, SB43–48 | [05](05-navegacao-e-algoritmos.md), NAV-A01–09 | Planejado. |
| EVT-01–09 | [P029–034](sources/gdd-extract.md#gdd-p029), [P075–077](sources/gdd-extract.md#gdd-p075), [P104](sources/gdd-extract.md#gdd-p104), [P120](sources/gdd-extract.md#gdd-p120) | SB15–16, SB23–29, SB39–41, SB45–50 | [06](06-eventos-e-saude.md), EVT-A01–08 | Arte do rival existe; eventos/saúde não encontrados. |
| CAM-01–12 | [P035–047](sources/gdd-extract.md#gdd-p035), [P051–052](sources/gdd-extract.md#gdd-p051), [P066](sources/gdd-extract.md#gdd-p066), [P082–089](sources/gdd-extract.md#gdd-p082), [P119](sources/gdd-extract.md#gdd-p119); penalidade aprovada em DEC-24 | SB04–07, resultados de área, SB49–57 | [07](07-fases-campanha-e-save.md), CAM-A01–09 | Planejado: erro perde pontos e combo; quantidade, forma e consumo do kit continuam em DEC-25. |
| UI-01–13 | [P097–122](sources/gdd-extract.md#gdd-p097), [P127](sources/gdd-extract.md#gdd-p127), [P133](sources/gdd-extract.md#gdd-p133); revisão do usuário DEC-18/22/24 | SB07, SB12–17, SB21, SB28–29, SB33, SB37, SB43–49, SB54–57 | [08](08-interface-acessibilidade-audio.md), UI-A01–11 | Interface da galeria existe; conteúdo/seleção da mesa e feedback de penalidade planejados, comandos/pausa pendentes em DEC-25. |
| NAR-01–12 | [P008–018](sources/gdd-extract.md#gdd-p008), [P069–097](sources/gdd-extract.md#gdd-p069); conteúdo posterior DEC-23/24 | Documento inteiro, SB01–57 e diretrizes§7; extensão ENADE aprovada pelo usuário | [09](09-narrativa-conteudo-e-arte.md), NAR-A01–08 | Arte e material promocional existem; receita/nome do guia ENADE aprovados como conteúdo, sem campanha implementada. |
| VAL-01–09 | [P124–155](sources/gdd-extract.md#gdd-p124), [P162–168](sources/gdd-extract.md#gdd-p162) | Diretrizes de continuidade§7 | [10](10-validacao-e-entrega.md), matriz de conjuntos | Verificação anterior da galeria não atesta o restante do jogo. |

## Estruturas obrigatórias e evidência futura

| Estrutura exigida | Contrato na spec | Verificação que demonstra a exigência |
| --- | --- | --- |
| Pilha | Exigência original [GDD-P061](sources/gdd-extract.md#gdd-p061); aplicação atual pendente em DEC-20 | Inventário de um item aprovado em DEC-18 não demonstra LIFO significativo. Definir e revisar onde a estrutura será aplicada antes de elaborar sua evidência de aceite; não marcar como cumprida nem removida. |
| FIFO | ALU-02; INV-05 | Ordem de chegada/retorno de Direito preservada dentro da fila de cada um dos três pontos de entrega (DEC-35), mesmo com outro aluno urgente. |
| Min-heap própria | ALU-06 | Propriedade de heap, atualização 0,5 s, remoção e seta coerentes, sem reordenar FIFO. |
| Hash | REC-02,03 | Chave canônica com multiplicidade e consulta por Dictionary; medir/citar custo médio de consulta separado do custo de ordenar. |
| DAG e Kahn | Exigência original GDD-P059–060; aplicação atual pendente em DEC-28 | DEC-27 elimina etapas e intermediários jogáveis; revisar aplicação acadêmica sem inventar nova mecânica. Não marcar exigência cumprida ou removida. |
| A* próprio | NAV-01–06 | Caminhos válidos de menor custo, comparação com AStarGrid2D em política idêntica, evidência de código próprio. |
| BFS | CAM-06 | Alcance no grafo de áreas combinado com as condições de desbloqueio reais. |

## Ponto de entrada dos storyboards no extrato

| Sequências | Âncora inicial | Vínculo |
| --- | --- | --- |
| SB01–06 | [NAR-P043](sources/narrativa-extract.md#nar-p043) | Menu, prólogo, preparação e mapa |
| SB07–10 | [NAR-P085](sources/narrativa-extract.md#nar-p085) | Fase 1 |
| SB11–14 | [NAR-P113](sources/narrativa-extract.md#nar-p113) | Fase 2 |
| SB15–18 | [NAR-P141](sources/narrativa-extract.md#nar-p141) | Fase 3 |
| SB19–22 | [NAR-P169](sources/narrativa-extract.md#nar-p169) | Fase 4 |
| SB23–26 | [NAR-P197](sources/narrativa-extract.md#nar-p197) | Fase 5 |
| SB27–30 | [NAR-P225](sources/narrativa-extract.md#nar-p225) | Fase 6 |
| SB31–34 | [NAR-P253](sources/narrativa-extract.md#nar-p253) | Fase 7 |
| SB35–38 | [NAR-P281](sources/narrativa-extract.md#nar-p281) | Fase 8 |
| SB39–42 | [NAR-P309](sources/narrativa-extract.md#nar-p309) | Fase 9 |
| SB43–49 | [NAR-P337](sources/narrativa-extract.md#nar-p337) | Fase 10 |
| SB50–53 | [NAR-P386](sources/narrativa-extract.md#nar-p386) | Desfecho condicionado |
| SB54–57 | [NAR-P414](sources/narrativa-extract.md#nar-p414) | Álbum/opções/retry/saída |

## Manutenção

Uma futura tarefa registra IDs de requisitos e decisões afetados, cenários executados e build/commit observado. Mudanças de narrativa que afetem condições de vitória, relógio, fila ou recompensa também alteram a spec de sistema correspondente. Não mover um requisito para “implementado” só porque sua imagem ou diálogo existe.

## Evidência de implementação — Spec 1

JOG-01–08: implementação em `scripts/jogador/` e cena `scenes/validacao/spec_01.tscn`. `tests/spec_01_test.gd` executou 21 verificações com sucesso no Godot 4.6.3; `tests/spec_01_resultado.json` registra resultado e limitações. Capturas do render em `tests/evidencias/`. Retenção visual foi verificada entre salas e em preferência própria; integração de campanha/diálogos/save ainda não existe. Gamepads físicos não testados. Aceite humano pendente (DEC-64).

## Implementação integrada — DEC-65

- JOG: `scripts/jogador/`; regressão `tests/spec_01_test.gd`.
- INV/REC: `rodada.gd`, `catalogo.gd` e `data/catalogo.json`.
- ALU: `rodada.gd`, `min_heap.gd`, `aluno_visual.gd`.
- NAV: `astar.gd` e atribuição/rotas em `jogo.gd`.
- EVT: temporizadores de `jogo.gd`, ansiedade/acolhimento em `rodada.gd`.
- CAM: `progresso.gd`, `rodada.gd`, `data/fases.json`.
- UI/NAR: `jogo.gd`, `tabuleiro.gd`, `audio.gd`, `data/pins.json`, `assets/ui/pins/`.
- VAL: `tests/integracao/`, `tests/evidencias/` e `export_presets.cfg`.

Consulte `IMPLEMENTACAO_INTEGRADA.md` para limites, parâmetros provisórios e testes não executados. Aceite humano permanece pendente.
