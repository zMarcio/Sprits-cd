# Entrega por janela de cozinha — F05 / DEC-72

`janela_base.png` é o asset atual: janela passa-pratos com moldura clara, portinhola azul levantada e peitoril de madeira. PNG RGBA gerado com imagegen, copiado sem edição de pixels. `janela_base.tres` usa região virtual AtlasTexture definida pelo alfa ≥64. [Origem e hash](manifesto-janela.json).

Render em 112×64. A abertura tem fundo escuro em camada separada. O kit aparece fixo no peitoril por 0,4 s após `delivery_accepted`, sem transporte. Recibos ficam ao lado, sem sobrepor a janela; regras da rodada e estados de confirmação permanecem.

## Asset anterior preservado — esteira


`esteira_base.png` é um novo PNG RGBA gerado com imagegen: módulo visto de cima, estrutura azul, faixa escura e roletes nas duas extremidades. Não usa sprites de Overcooked. O PNG gerado (1402×1122) foi copiado sem edição de pixels; o original permanece em `/workspace/generated_images/`.

`esteira_base.tres` usa uma região virtual AtlasTexture delimitada pelo alfa ≥64. O [manifesto](manifesto-f05-f06.json) registra os dois assets novos de F05/F06, seus arquivos de origem, dimensões, regiões e hashes.

A base é desenhada em 84×64. Frisos/setas são uma camada animada em `scripts/jogo/entrega_visual.gd`, avançando em direção ao aluno; não há spritesheet ou nova pose de personagem. Cada módulo tem um relógio pausável, feedback e efeitos independentes.

Após o sinal `delivery_accepted` do modelo, o ícone existente do kit percorre a esteira em 0,4 s. Confirmação dura 0,9 s; recusa, 0,65 s. São tempos visuais, sem espera de gameplay, buffer ou recompensa adicional. Em efeitos reduzidos, a faixa fica estática e o kit usa posição fixa durante a confirmação. O modelo continua responsável por consumo, prazo, FIFO e pontos.
