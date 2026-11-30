# Passa-pratos visto de cima — F05 / DEC-73

A campanha usa apenas `passa_pratos_topdown.png` e `passa_pratos_topdown.tres`. A janela frontal e a esteira descritas abaixo são versões anteriores, mantidas como registro e não carregadas pelo jogo.

`passa_pratos_topdown.png` é o asset atual: tampo horizontal de madeira e abertura entre segmentos de parede, vistos em planta superior. PNG RGBA gerado com imagegen e copiado sem edição de pixels. `passa_pratos_topdown.tres` delimita a região visível por AtlasTexture, usando alfa ≥64. [Origem e hash](manifesto-topdown.json).

Render em 112×64. Não há moldura frontal, portinhola elevada nem camada de fundo escuro. O kit aparece fixo sobre o tampo por 0,4 s após `delivery_accepted`; recibos ficam ao lado. Confirmação, interação e regras da rodada permanecem. Capturas no jogo (registro em `docs/features/F05-topdown/`, removido; recuperável no commit `b38f7ed`).

DEC-74 reutiliza regiões deste mesmo PNG no revestimento do balcão e do perímetro: azulejos `Rect2(120,246,380,96)` e madeira `Rect2(120,430,360,250)`, desenhados por `campus_parede.gd`. Não são arquivos PNG novos nem edições de pixels; a origem e o hash existentes continuam válidos. [Capturas locais da parede integrada](../../../docs/features/F05-paredes/README.md).

## Asset anterior preservado — janela frontal

`janela_base.png` foi o asset de DEC-72: janela passa-pratos com moldura clara, portinhola azul levantada e peitoril de madeira. PNG RGBA gerado com imagegen, copiado sem edição de pixels. `janela_base.tres` usa região virtual AtlasTexture definida pelo alfa ≥64. [Origem e hash](manifesto-janela.json).

Na revisão frontal, o render usava 112×64 com fundo escuro em camada separada. O kit aparecia fixo no peitoril por 0,4 s. Essa composição está preservada no backup anterior a DEC-73.

## Asset anterior preservado — esteira


`esteira_base.png` é um novo PNG RGBA gerado com imagegen: módulo visto de cima, estrutura azul, faixa escura e roletes nas duas extremidades. Não usa sprites de Overcooked. O PNG gerado (1402×1122) foi copiado sem edição de pixels; o original permanece em `/workspace/generated_images/`.

`esteira_base.tres` usa uma região virtual AtlasTexture delimitada pelo alfa ≥64. O [manifesto](manifesto-f05-f06.json) registra os dois assets novos de F05/F06, seus arquivos de origem, dimensões, regiões e hashes.

A base é desenhada em 84×64. Frisos/setas são uma camada animada em `scripts/jogo/entrega_visual.gd`, avançando em direção ao aluno; não há spritesheet ou nova pose de personagem. Cada módulo tem um relógio pausável, feedback e efeitos independentes.

Após o sinal `delivery_accepted` do modelo, o ícone existente do kit percorre a esteira em 0,4 s. Confirmação dura 0,9 s; recusa, 0,65 s. São tempos visuais, sem espera de gameplay, buffer ou recompensa adicional. Em efeitos reduzidos, a faixa fica estática e o kit usa posição fixa durante a confirmação. O modelo continua responsável por consumo, prazo, FIFO e pontos.
