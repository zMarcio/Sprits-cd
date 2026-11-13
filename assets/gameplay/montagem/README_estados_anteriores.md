# Estação de montagem — três estados visuais

Três PNGs transparentes de **192×128 pixels**, com o mesmo enquadramento e a mesma base da bancada:

- `bancada_vazia.png`: estação sem componentes.
- `bancada_componentes.png`: estação com um bloco de anotações, exemplificando uma receita incompleta.
- `bancada_kit_pronto.png`: estação com um kit de estudo pronto para retirar.

Os estados podem ser trocados num Sprite2D mantendo posição, origem e escala iguais. As três imagens foram recortadas com a mesma janela e redimensionamento; a base dos pés fica na mesma linha visual. Use Texture Filter **Nearest**. A área transparente superior varia porque o kit é mais alto que o tampo vazio.

Essas imagens são estados ilustrativos, sem lógica de construção ou temporizador. O estado com componente não é uma etapa de processamento: a receita ainda não está completa. Ao completar uma receita válida, o jogo fará autocraft conforme a spec aprovada. Para mostrar diferentes itens reais sem trocar toda a bancada, prefira usar a bancada vazia e sobrepor os PNGs dos componentes/kit em nós separados.

Um componente novo também foi produzido: `../componentes/guia_preparacao_enade.png` (**128×128**), um guia de estudo com checklist e lápis, sem texto ou logotipo oficial. O antigo `guia_festival.png` permanece intacto para compatibilidade.

As folhas originais geradas foram preservadas em `fontes/`. A proveniência e os recortes estão em `proveniencia.json`. PNGs conferidos como RGBA, conteúdo não vazio e cantos transparentes. Não há colisão, interação, UI de retirada, gameplay ou scripts embutidos nesses sprites.
