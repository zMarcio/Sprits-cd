# F02 — Mesas de materiais

**Status atual — Done (implementação), DEC-75.** Código, assets e verificações disponíveis na branch do [PR #11](https://github.com/zMarcio/Sprits-cd/pull/11). [Auditoria final de 15/11/2026](../../docs/auditorias/2026-11-15/README.md). PR aberto para revisão; fechamento da issue não significa merge ou aceite humano completo.

Autorização/implementação inicial: solicitada e implementação autorizada em 14/11/2026. Base: F01/PR #11; sprites originais preservados.

Implementada para teste humano. [Validação e fotos](../../docs/features/F02-F04/README.md).

## Objetivo

Apresentar os materiais sobre bancadas físicas, como as estações de ingredientes de Overcooked. Cada componente disponível tem um lugar no tampo. O jogador se aproxima, pega um componente e o leva à mesa de montagem. Não confundir fornecimento com montagem.

Domínios: SPEC-02/05/08/09. [Issue de feature #12](https://github.com/zMarcio/Sprits-cd/issues/12).

## Requisitos

- F02-REQ-01: usar a variante vista de cima de F06 (`assets/gameplay/mobiliario/topdown/bancada_base.tres`) como móvel independente, com os componentes desenhados separadamente sobre o tampo. Preservar `assets/gameplay/mobiliario/fonte_materiais.png` como asset histórico. Uma bancada comporta até três componentes; criar mais bancadas conforme as receitas da fase. A bancada com três componentes fica no centro para reduzir travessias.
- F02-REQ-02: cada lugar oferece um componente por interação, exige mãos livres e respeita alcance e ordem dos inputs. Estoque se repõe automaticamente como as fontes anteriores. O limite de F04 é de tipos permitidos, não de unidades de consumo.
- F02-REQ-03: distinguir as bancadas de estoque das mesas de montagem/retirada e dos pontos de entrega. Aproximação informa o nome do material e a tecla real do jogador.
- F02-REQ-04: retângulos dos móveis, posições dos componentes e pontos de interação vêm da mesma planta. Nenhum componente ou balcão fica inacessível; manter duas mesas de montagem no coop.
- F02-REQ-05: vento e rival podem trocar o conteúdo dos lugares existentes, mantendo os componentes permitidos. O ícone sobre o tampo e a interação sempre leem o mesmo lugar atual; não manter um rótulo de receita desatualizado no móvel.
- F02-REQ-06: preservar item único transportado, montagem direta, retirada seletiva e FIFO. As bancadas não adicionam intermediários ou um novo inventário ao jogador.

## Aceites

- F02-AC-01: render mostra móveis reconhecíveis com componentes sobre o tampo, separados das mesas de montagem.
- F02-AC-02: caminhar, coletar de dois lugares da mesma bancada, depositar e entregar um kit; testar individual/coop.
- F02-AC-03: tentar coletar com mãos ocupadas mantém o item atual; trocar dois lugares atualiza arte e material coletado.
- F02-AC-04: todas as bancadas e componentes dos quatro mapas são alcançáveis, com colisões consistentes.
