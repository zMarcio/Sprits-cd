# Especificações — implementação integrada

[Lote A01–A08: specs de correção, relatos e estado das issues](correcoes/README.md). Correções integradas ao main pelo PR #9; issues #1–#8 concluídas.

A pedido do usuário, as specs foram implementadas em conjunto para validação posterior, substituindo a espera por OK entre incrementos. Abra o projeto no Godot 4.7 e pressione F5.

Consulte [a cobertura atual e as limitações](IMPLEMENTACAO_INTEGRADA.md). A implementação não equivale a aprovação humana ou certificação de todas as plataformas. As decisões revisadas em [decisions.md](decisions.md) prevalecem sobre os trechos históricos do GDD.


**Caminhos da Unifor: O Desafio do Conhecimento** é organizado por SDD (Spec-Driven Development), conforme confirmação do usuário. As dez specs têm implementação integrada para teste. As features F01–F06 foram integradas ao main pelo [PR #11](https://github.com/zMarcio/Sprits-cd/pull/11); as features F07–F11 vieram em seguida. [Auditoria final de 15/11/2026](../docs/auditorias/2026-11-15/README.md).

O jogo de gerenciamento casual 2D top-down no Godot 4 permite atender estudantes e recuperar o Festival da Saúde e Cultura. A cena inicial é `scenes/jogo/campanha.tscn`; a sala da Spec 1 e a galeria original foram preservadas. DEC-65 substituiu a espera de DEC-64 entre incrementos; DEC-75 autoriza sincronizar o GitHub e concluir as issues implementadas.

**Decisão de design aprovada — DEC-18:** cada jogador carrega um item por vez e deposita componentes em mesas de trabalho para montar kits; recolhe o kit pronto e o entrega ao aluno. Isso substitui a regra original de três itens no inventário. Consulte [decisões](decisions.md): as escolhas posteriores DEC-22/24 detalham a operação das mesas, os pontos ainda não respondidos seguem DEC-25 e a aplicação acadêmica da pilha deve ser reconciliada em DEC-20. Os extratos dos documentos originais não foram alterados.

**Decisões aprovadas na revisão da spec 2 — DEC-24:** Kit de preparação para o ENADE = Bolsa reutilizável + Bloco de anotações + Guia de preparação para o ENADE; mesa com capacidade para uma receita completa; interface de conteúdo com seleção do item a retirar; duas mesas físicas compartilhadas no cooperativo; entrega errada perde pontos e combo. Isso não aprova quantidade de penalidade, consumo do kit, regra exata do combo, novos comandos nem pausa da interface. Os detalhes restantes seguem DEC-25; não são lacunas a preencher silenciosamente durante implementação.

## Começar por aqui

1. Consulte [fontes e estado real](00-fontes-e-estado.md).
2. Revise as [decisões abertas](decisions.md), especialmente as que bloqueiam o primeiro incremento.
3. Para cada incremento, transforme os cenários de aceite em verificação de comportamento antes de implementar. Registre os resultados de uma build executada; não marque uma spec como pronta pela existência de arquivos.
4. Mantenha a [rastreabilidade](traceability.md) ao alterar requisitos ou incorporar novas decisões.

## Specs por domínio

| Spec | Domínio | Prioridade de desenvolvimento |
| --- | --- | --- |
| [01](01-jogador-e-cooperativo.md) | Movimento, entrada, cooperação local e colisão | P0: movimento; P2: cooperação completa |
| [02](02-inventario-e-atendimento.md) | Transporte de um item, fornecimento, mesas de montagem e entrega | P0 |
| [03](03-receitas-e-validacao.md) | Receitas diretas, hash e filtro de componentes | P0: catálogo e autocraft; Kahn valida o catálogo (DEC-91) |
| [04](04-alunos-fila-e-paciencia.md) | FIFO, paciência, chegadas sorteadas por fase e min-heap | P0: fila/paciência; P1: algoritmos e perfis |
| [05](05-navegacao-e-algoritmos.md) | Grid, A* próprio e cache de rotas | P1 |
| [06](06-eventos-e-saude.md) | Ventos, rival e encaminhamento de Saúde | P2 |
| [07](07-fases-campanha-e-save.md) | Rodada, pontos, quatro fases, BFS e persistência | P0: rodada; P2/P3: campanha e save |
| [08](08-interface-acessibilidade-audio.md) | HUD, opções, acessibilidade e áudio | P0: HUD mínimo; P3: conjunto completo |
| [09](09-narrativa-conteudo-e-arte.md) | Fluxos SB01–SB57, conteúdo, fichas e arte | P2/P3 |
| [10](10-validacao-e-entrega.md) | Validação integrada, desempenho e builds | Transversal; fechamento P4 |

P0–P4 são prioridades propostas para organizar o trabalho, não valores definidos pelo GDD. Não há datas de entrega atribuídas nesta organização.

## Convenções SDD

- **Fonte confirmada:** requisito transcrito do GDD ou do documento narrativo, citado por parágrafo/ID SB.
- **Decisão aprovada pelo usuário:** regra posterior registrada em `decisions.md`, com precedência sobre a regra original que substitui, como DEC-18. Não equivale a código implementado.
- **Observado:** comportamento identificado no código atual; não implica campanha implementada.
- **Proposta técnica:** contrato recomendado para tornar um requisito implementável e verificável. Precisa de revisão quando altera uma política de jogo não decidida.
- **Decisão aberta:** ambiguidade que não deve ser preenchida com um número ou regra inventados.
- **Status inicial das specs:** `Rascunho para revisão`. A aprovação de implementação pode ser feita por incremento, sem esperar a campanha inteira.

Os critérios de aceite descrevem contratos verificáveis. As execuções atuais estão na [cobertura integrada](IMPLEMENTACAO_INTEGRADA.md) e na [auditoria final](../docs/auditorias/2026-11-15/README.md); trechos sobre ausência de implementação pertencem à organização inicial preservada. Cada requisito possui prefixo de domínio para rastrear tarefas, testes e builds.

## Componentes e arte de gameplay

O [catálogo](catalogo-itens.md) distingue os exemplos do GDD da receita ENADE aprovada posteriormente pelo usuário. O [pacote de assets](../assets/gameplay/README.md) contém os PNGs individuais e uma galeria de conferência. A importação da arte no Godot não significa implementação de inventário, autocraft, mesas interativas ou atendimento; nome/conteúdo atual do guia seguem DEC-24 e devem ser conferidos na revisão de arte.

## Fontes preservadas

- [GDD: extrato com IDs GDD-P001–P168](sources/gdd-extract.md).
- [Documento narrativo: extrato com IDs NAR-P001–P451 e SB01–SB57](sources/narrativa-extract.md).

Os extratos tornam as evidências acessíveis no repositório sem depender dos caminhos locais dos anexos. Os hashes dos DOCX constam nos próprios extratos. O PDF de storyboards não foi lido nesta tarefa.

## Histórico inicial da revisão com o usuário

- Spec 1: escolhas de design aprovadas em DEC-21.
- Spec 2: fluxo central e penalidades/destino do kit aprovados (DEC-24/27/33); detalhes residuais de interface permanecem em DEC-25.
- Spec 3: regras e sete receitas iniciais aprovadas em DEC-27/29; uso de DAG/Kahn definido em DEC-91.
- Spec 4: design e parâmetros iniciais aprovados em DEC-33; balanceamento ainda deve ser verificado em gameplay. Próxima revisão: spec 5.

Esses estados registram aprovação de design, não implementação ou aceite executado.

## Estado vigente — DEC-65

A implementação foi inicialmente feita spec por spec, com aprovação do usuário entre elas (DEC-64). A DEC-65 substituiu esse fluxo pela implementação integrada. A campanha integrada foi implementada para testes, com 102 verificações automatizadas aprovadas na primeira entrega; a contagem atual está no [README](../README.md#como-verificar). O usuário avaliará o conjunto. Windows, gamepads físicos, revisão editorial e aceite acadêmico de pilha/DAG continuam pendentes, conforme `IMPLEMENTACAO_INTEGRADA.md`.

## Features posteriores

- [F01 — Visão top-down, atendimento e mapas temáticos](features/F01-topdown-atendimento-mapas.md): issue #10; layout aprovado, sprites originais mantidos conforme DEC-68. [Validação e capturas](../docs/features/F01/README.md).

- [F02 — Mesas de materiais](features/F02-mesas-de-materiais.md): issue #12; bancadas físicas e componentes sobre o tampo.
- [F03 — Fundos e ambientação](features/F03-fundos-e-ambientacao.md): issue #13; background original e elementos do local.
- [F04 — Escopo por mapa](features/F04-escopo-de-alunos-e-materiais.md): issue #14; distribuição temática aprovada em DEC-69. [Validação do conjunto](../docs/features/F02-F04/README.md).

## Entrega e coleta — F05/F06 implementadas para teste

- [F05 — Passa-pratos visto de cima](features/F05-esteira-de-entrega.md): issue #15; tampo superior, abertura e confirmação do kit; DEC-74 integra a parede ao asset, com azulejos claros, azul e madeira.
- [F06 — Bancadas de coleta vistas de cima](features/F06-bancadas-de-coleta-topdown.md): issue #16; tampo amplo, lugares separados e foco fiel ao material coletado.

As duas features foram implementadas após a autorização “faça”. [Capturas e verificação atuais](../docs/features/F05-paredes/README.md). DEC-75 autoriza publicar o incremento e encerrar as issues concluídas; o PR #11 foi integrado ao main; a avaliação visual humana permanece separada dessa conclusão técnica.

## Interface e personagens — F07 a F11

- [F07 — Menu inicial do festival](features/F07-menu-inicial.md): capa animada do campus com o logo ilustrado.
- [F08 — Preparar a jornada](features/F08-preparacao-festival.md): escolha de modo, dupla e controles. [Capturas](../docs/features/F08/).
- [F09 — Rota do campus](features/F09-rota-campus.md): mapa com as quatro paradas liberadas em sequência e identidade visual do festival.
- [F10 — Movimento e reações dos personagens](features/F10-personagens.md): passos, gestos de interação e sons por área.
- [F11 — Interface de atendimento](features/F11-hud-atendimento.md): cartões dos passa-pratos, filas e avisos nas fases.

## Correções posteriores

- [A10 — Distribuição dos alunos entre as três filas](correcoes/A10-distribuicao-filas.md): issue #18, regra DEC-90.
