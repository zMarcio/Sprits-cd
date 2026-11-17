# F01 — Visão top-down, atendimento legível e cenários temáticos

**Status atual — Done (implementação), DEC-75.** Código, assets e verificações disponíveis na branch do [PR #11](https://github.com/zMarcio/Sprits-cd/pull/11). [Auditoria final de 15/11/2026](../../docs/auditorias/2026-11-15/README.md). PR aberto para revisão; fechamento da issue não significa merge ou aceite humano completo.

Autorização/implementação inicial: implementação autorizada em 14/11/2026. [Feature #10](https://github.com/zMarcio/Sprits-cd/issues/10). O usuário aprovou o novo layout durante a implementação e pediu manter os sprites originais. A composição final com esses sprites ainda aguarda teste humano.

## Referências e intenção

1. Dave the Diver: referência de leitura do atendimento e presença dos clientes, não de câmera lateral ou mecânicas de restaurante.
2. Segunda referência enviada (cozinha vista de cima): circulação, estações, móveis e atores coerentes com uma visão elevada/top-down.
3. Cada local da Unifor deve ser reconhecível **dentro da área em que o jogador anda**, por objetos e chão próprios, além do nome da fase.

A representação continua 2D em Godot 4.6.3. Câmera ortográfica fixa enquadra a planta inteira no individual/cooperativo. Piso, superfícies, estações e circulação usam uma planta vista de cima. Por decisão expressa posterior do usuário, os atores usam os sprites originais de frente/costas e suas animações existentes; não redesenhá-los como avatares de planta. A câmera enquadra o cenário top-down, enquanto o estilo frontal dos personagens é preservado. Não prometer poses laterais que não existem nos assets.

## Rastreabilidade

Domínios: SPEC-05 (geometria/rotas), SPEC-08 (HUD/legibilidade), SPEC-09 (direção de arte/mapas), SPEC-01 (atores/câmera no coop). Base: PR #9 com as correções A01–A08 integrado ao main. A09 permanece fora deste escopo.

## Requisitos

| ID | Contrato |
| --- | --- |
| F01-REQ-01 | Câmera fixa superior, sem horizonte ou fundo frontal no campo jogável; piso e móveis compartilham uma planta coerente; sprites originais ancorados pelos pés. Ambos os jogadores permanecem enquadrados. Menus/HUD não seguem o mundo. |
| F01-REQ-02 | Usar em gameplay os sprites originais de `personagens/`, com parado/caminhada frente e costas, escala uniforme e pés ancorados. Manter protagonistas complementares, perfis e variações já criadas. Não substituir por personagens novos nem fabricar vistas laterais. |
| F01-REQ-03 | Cada ponto mantém fila FIFO de até cinco, em posições espaçadas que não sobrepõem personagens nem balões. Todos os alunos ativos visíveis exibem pedido, paciência quando iniciada e ansiedade/urgência quando pertinente. Balões ficam acima dos sprites sem cobrir rostos; NPCs fora do viewport não ganham cartões flutuantes dentro da tela. A cabeça tem destaque inequívoco. |
| F01-REQ-04 | Pedido da cabeça mostra os componentes necessários junto ao respectivo balcão; indica prontidão/chegada sem conflitar com ansiedade. Exibir pedidos dos demais não muda a ordem de atendimento. |
| F01-REQ-05 | Fontes, montagem, entrega e circulação são visualmente distintas. O jogador permanece na área interna; NPCs circulam por fora. Interativos e decoração sólida possuem geometria consistente. |
| F01-REQ-06 | Biblioteca tem estantes, leitura e piso de interior; Parque tem marcações de quadra, bancos e hidratação; Cultural tem cordel, exposição/arte e instrumentos; Festival tem elementos de praça, vegetação e bandeirolas. Os elementos pertencem ao mapa jogável, sem encobrir áreas essenciais. |
| F01-REQ-07 | Disposição de spawns inclui acesso que permita ao ponto central ser o mais próximo; preservar sorteio de spawn e escolha da fila mais próxima com vaga. |
| F01-REQ-08 | HUD e informação de atendimento permanecem legíveis em 100/125/150%, sem ocultar alunos ou áreas de interação. |
| F01-REQ-09 | Layout e geometria são dados reutilizados pelo desenho, colisão e navegação. Validar alcance das fontes/mesas/balcões e rotas de entrada/saída. |
| F01-REQ-10 | Preservar sete receitas, um item por jogador, duas mesas compartilhadas no coop, três pontos, limites globais, prazos, metas, save e modos aprovados. Mudança é apresentação/layout, sem balanceamento novo. |
| F01-REQ-11 | Conforme F05/DEC-74, o perímetro e o balcão compartilham azulejos claros, acabamento azul e madeira do passa-pratos visto de cima. O revestimento acompanha a geometria existente e preserva os pisos e objetos que identificam cada mapa. |

## Aceites

- F01-AC-01: render dos quatro mapas no mesmo enquadramento; distinguir cada local pelos elementos dentro da área jogável, com visão superior.
- F01-AC-02: fila de cinco e uma outra fila ativa no Festival; avatares e pedidos integralmente visíveis, com ansiedade e urgência identificáveis nas três escalas.
- F01-AC-03: completar coleta → depósito → autocraft → retirada → entrega usando movimento/collision reais no novo layout, individual e coop.
- F01-AC-04: spawn central selecionável e alcançável; demais spawns e saídas válidos; fila cheia redireciona conforme a regra atual.
- F01-AC-05: dois jogadores simultâneos visíveis, bloqueando um ao outro e os móveis, sem interação fora do alcance.
- F01-AC-06: mais de um perfil/pedido presente; cada balão acompanha seu aluno e a cabeça mantém ordem/prontidão correta ao avançar.
- F01-AC-07: regressões de receitas, pontuação, ansiedade, save e controles continuam passando; testes históricos de coordenadas fixas devem refletir o novo layout sem eliminar sua verificação de comportamento.
- F01-AC-08: nos quatro mapas, verificar continuidade do revestimento nos cantos e junto aos três passa-pratos, preservação da circulação e leitura dos pedidos. [Evidências locais de DEC-74](../../docs/features/F05-paredes/README.md).

## Entrega

Branch própria, issue de feature, capturas de gameplay renderizado e PR para revisão visual. Manter o PR aberto para teste da composição final com sprites originais. O aceite do layout já foi expresso pelo usuário; não presumir aceite do jogo completo a partir dele ou dos testes automáticos.
