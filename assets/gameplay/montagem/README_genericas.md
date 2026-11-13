# Bancadas genéricas de montagem

Três variantes cosméticas **vazias e reutilizáveis** para qualquer receita:

- `bancada_montagem_01.png`: tampo alaranjado e estrutura azul.
- `bancada_montagem_02.png`: tampo claro, cantoneiras e estrutura azul.
- `bancada_montagem_03.png`: tampo de madeira clara, travessa azul e pernas de madeira.

Todos são PNGs RGBA de **192×128**, com cantos transparentes, mesma área visual e base alinhada. As diferenças são apenas de aparência: nenhum modelo estabelece capacidade menor/maior, uma receita específica ou um curso.

Use uma bancada como `Sprite2D`, com filtro Nearest. Os componentes e kits devem ser sprites separados posicionados acima do tampo. Assim a mesma estação serve para Livro + Estetoscópio, Maçã + Água, materiais do ENADE ou qualquer outra receita aprovada, sem embutir objetos no desenho da mesa.

Não há itens, bolsas, livros, ferramentas, ícones ou textos sobre estas mesas. A arte não acrescenta temporizador, processamento, cozinha ou novas regras. Colisões, áreas de interação e comportamento da UI de inventário pertencem à implementação do jogo.

Os arquivos anteriores `bancada_vazia.png`, `bancada_componentes.png` e `bancada_kit_pronto.png` foram preservados como estudos ilustrativos da versão anterior; os dois últimos têm objetos fixos e não são as variantes genéricas ativas.

Original preservado em `fontes/bancadas_genericas_atlas.png`. Fonte e recortes estão em `proveniencia_genericas.json`. Nenhum arquivo anterior foi substituído. Os três modelos foram conferidos visualmente e quanto a dimensões, transparência e alinhamento.
