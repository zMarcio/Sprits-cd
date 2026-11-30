# Bancadas de montagem

**Estes PNGs não são usados pela campanha atual.** No jogo, a mesa de montagem é desenhada por código em `scripts/jogo/mesa_visual.gd`, com os ícones dos componentes sobrepostos. Os arquivos desta pasta ficam como registro das etapas anteriores da arte.

## Bancadas genéricas

- `bancada_montagem_01.png`: tampo alaranjado e estrutura azul.
- `bancada_montagem_02.png`: tampo claro, cantoneiras e estrutura azul.
- `bancada_montagem_03.png`: tampo de madeira clara, travessa azul e pernas de madeira.

As três são PNGs RGBA de 192×128, vazias, com cantos transparentes e a base alinhada. As diferenças são apenas cosméticas: nenhuma define capacidade, receita ou curso. Para usá-las, coloque a bancada num `Sprite2D` com filtro Nearest e sobreponha os componentes e kits como sprites separados. O tampo ocupa aproximadamente x 20–172 e y 20–74 da imagem; com `centered=false`, a base fica em y 126.

## Estados ilustrativos da primeira versão

- `bancada_vazia.png`: estação sem componentes.
- `bancada_componentes.png`: estação com um bloco de anotações, exemplificando uma receita incompleta.
- `bancada_kit_pronto.png`: estação com um kit pronto para retirar.

Os dois últimos têm objetos desenhados no tampo e por isso foram substituídos pelas variantes genéricas.

## Origem

As folhas originais geradas estão em `fontes/`, incluindo `fontes/bancadas_genericas_atlas.png`. Os recortes e a proveniência estão em `proveniencia.json` e `proveniencia_genericas.json`.
