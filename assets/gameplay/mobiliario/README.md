# Mobiliário independente

Três PNGs RGBA transparentes de 192×128 pixels, sem objetos sobre o tampo:

- `fonte_materiais.png`: bancada de fornecimento; o ícone do componente deve ser um nó separado.
- `mesa_montagem.png`: mesa de trabalho vazia, para receber os componentes e o kit durante o autocraft.
- `balcao_entrega.png`: balcão de atendimento azul.

Sprites estáticos, vistos de frente e ligeiramente de cima, sem perspectiva isométrica. Importe como Texture2D e use filtro Nearest. Não há colisões ou lógica embutida; as áreas de interação, sólidos, itens e resultados de montagem são configurados na fase.

Todos possuem a mesma tela192×128, com margens transparentes. Ajuste a escala conforme a resolução640×360 do jogo; não use o PNG de fundo para criar colisões automaticamente.
