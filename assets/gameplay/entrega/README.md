# Passa-pratos visto de cima — F05 / DEC-73

A campanha usa `passa_pratos_topdown.png` e `passa_pratos_topdown.tres`.

`passa_pratos_topdown.png` é o asset atual: tampo horizontal de madeira e abertura entre segmentos de parede, vistos em planta superior. PNG RGBA gerado com imagegen e copiado sem edição de pixels. `passa_pratos_topdown.tres` delimita a região visível por AtlasTexture, usando alfa ≥64. [Origem e hash](manifesto-topdown.json).

Render em 112×64. Não há moldura frontal, portinhola elevada nem camada de fundo escuro. O kit aparece fixo sobre o tampo por 0,4 s após `delivery_accepted`; recibos ficam ao lado. Confirmação, interação e regras da rodada permanecem. Capturas no jogo (registro em `docs/features/F05-topdown/`, removido; recuperável no commit `b38f7ed`).

DEC-74 reutiliza regiões deste mesmo PNG no revestimento do balcão e do perímetro: azulejos `Rect2(120,246,380,96)` e madeira `Rect2(120,430,360,250)`, desenhados por `campus_parede.gd`. Não são arquivos PNG novos nem edições de pixels; a origem e o hash existentes continuam válidos. [Capturas locais da parede integrada](../../../docs/features/F05-paredes/README.md).

As versões anteriores (janela frontal de DEC-72 e esteira) foram removidas por não serem usadas; podem ser recuperadas no histórico do Git, no commit `4aacf30`.
