# F03 — Fundo do lugar e elementos correspondentes

**Status atual — Done (implementação), DEC-75.** Código, assets e verificações disponíveis na branch do [PR #11](https://github.com/zMarcio/Sprits-cd/pull/11). [Auditoria final de 15/11/2026](../../docs/auditorias/2026-11-15/README.md). PR aberto para revisão; fechamento da issue não significa merge ou aceite humano completo.

Autorização/implementação inicial: solicitada e implementação autorizada em 14/11/2026. Base: F01/PR #11.

Implementada para teste humano. [Validação e fotos](../../docs/features/F02-F04/README.md).

## Objetivo

Mostrar o background original do local da fase e repetir seus elementos na área do jogador, mantendo a planta top-down aprovada e os sprites originais. Não voltar a tratar uma foto de fundo como toda a geometria do jogo.

Domínios: SPEC-05/08/09. [Issue de feature #13](https://github.com/zMarcio/Sprits-cd/issues/13).

## Requisitos

- F03-REQ-01: carregar `background` da fase durante a partida. Manter trechos reconhecíveis do lugar visíveis ao redor da planta e acima das filas; não trocar apenas o nome ou a cor de um fundo genérico.
- F03-REQ-02: piso, móveis e decoração interna correspondem ao fundo: Biblioteca com livros/leitura/plantas; Parque com quadra, hidratação e barraquinha; Cultural com cordel, instrumentos e renda/exposição; Festival/Praça com árvore, bancos, flores, bandeirolas e barraquinha.
- F03-REQ-03: manter o chão caminhável e os interativos em camadas separadas, com colisões explícitas para decoração sólida. Elementos pintados no background não geram interações ou obstáculos invisíveis.
- F03-REQ-04: manter três filas inteiras, balões, pedidos, paciência, HUD e jogadores legíveis em 100/125/150%. Rótulos ganham contraste próprio sobre a imagem.
- F03-REQ-05: preservar os quatro PNGs originais e o backup anterior a F01. Sem substituir os sprites do elenco ou mudar o enquadramento aprovado.

## Aceites

- F03-AC-01: capturas dos quatro mapas mostram backgrounds diferentes e elementos correspondentes dentro da planta.
- F03-AC-02: nenhum móvel decorativo novo bloqueia a coleta/montagem/entrega; verificar rotas e colisões.
- F03-AC-03: render de fila cheia nas três escalas, sem rostos cobertos por cartões ou textos ilegíveis sobre o fundo.
