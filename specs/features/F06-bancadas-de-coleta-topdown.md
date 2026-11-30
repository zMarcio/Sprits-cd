# F06 — Melhor leitura 2D das bancadas de coleta

**Status atual — Done (implementação), DEC-75.** Código, assets e verificações disponíveis na branch do [PR #11](https://github.com/zMarcio/Sprits-cd/pull/11). [Auditoria final de 15/11/2026](../../docs/auditorias/2026-11-15/README.md). PR aberto para revisão; fechamento da issue não significa merge ou aceite humano completo.

Autorização/implementação inicial: **implementada para teste humano** em 14/11/2026, após a autorização “faça”. Novos assets, render e verificações disponíveis em validação e fotos (registro em `docs/features/F05-F06/`, removido; recuperável no commit `b38f7ed`). Aceite visual humano pendente.

## Pedido e problema observado

O usuário pediu melhorar a visualização 2D da mesa de onde se pegam os materiais, mantendo o cenário top-down.

Na versão `dc8875f`, `scripts/jogo/estoque_visual.gd` usa `fonte_materiais.png`, um móvel visto de frente e ligeiramente de cima, em um retângulo de 120×80. Os componentes de 32×32 ficam próximos no topo e o rótulo ESTOQUE aparece sobre a frente. A área aberta do armário ocupa grande parte do desenho, enquanto a superfície de coleta é estreita para até três componentes.

Domínios: SPEC-02 (coleta), SPEC-05 (planta/colisão), SPEC-08 (leitura/foco), SPEC-09 (arte). Evolui F02; mantém os escopos de F04. F05 trata da entrega, que deve continuar visualmente distinta. [Issue de feature #16](https://github.com/zMarcio/Sprits-cd/issues/16).

## Solução implementada

Usar uma **bancada de estoque vista de cima**, com tampo amplo e lugares visíveis para os componentes. Reduzir a frente vertical/gavetas, separar os lugares por bandejas ou divisórias sutis e destacar exatamente o material que será coletado. A câmera permanece 2D; os sprites antigos dos personagens continuam em uso.

Criar variante nova do móvel, preservando o PNG anterior como original. Esta proposta substitui a obrigação de usar exatamente o desenho frontal de F02-REQ-01 na campanha; conserva o fornecimento físico de materiais, a reposição automática e as mesas de montagem separadas.

**Dimensões em jogo:** base desenhada em 128×64, tampo útil de 112×48 e corpo sólido de 120×56. Lugares de 34×40 acomodam ícones de 32×32 com passo de 36, deixando quatro pixels entre componentes. O PNG RGBA original gerado foi preservado; um AtlasTexture delimita a região da arte, e a escala é aplicada no Godot. A posição e o corpo dos móveis foram ajustados em conjunto.

## Requisitos

| ID | Contrato |
| --- | --- |
| F06-REQ-01 | O tampo ocupa a maior parte da leitura do móvel, com contorno, profundidade discreta e orientação coerente com o chão visto de cima. A frente não deve dominar como um armário frontal. |
| F06-REQ-02 | Representar um, dois ou três componentes em lugares separados. Componentes são camadas independentes da bancada e ficam inteiros dentro do tampo; sem recorte, sobreposição entre ícones ou aparência de flutuar fora da superfície. |
| F06-REQ-03 | Separação e contraste permitem reconhecer cada componente na resolução lógica atual de 1152×720. Usar as imagens existentes do catálogo; não redesenhar ingredientes dentro da textura do móvel. |
| F06-REQ-04 | O lugar selecionado por proximidade recebe foco inequívoco, correspondente ao alvo real da interação. Não destacar toda a bancada como se qualquer componente fosse ser escolhido. Continuar utilizando o alcance e a resolução de inputs existentes. |
| F06-REQ-05 | O HUD informa nome do material selecionado e tecla real do respectivo jogador. Com mãos ocupadas, informar a necessidade de liberá-las, sem anunciar uma coleta imediatamente disponível. Truncamento não pode impedir identificar o componente; usar espaço/refluxo suficiente para nomes como Guia de Preparação para o ENADE. |
| F06-REQ-06 | Distinguir visualmente estoque, montagem e entrega: estoque com componentes separados; montagem com área de composição e resultado; entrega conforme F05 com janela/peitoril. Não introduzir nova função nas mesas de montagem. |
| F06-REQ-07 | Posição dos lugares, arte, alvo de interação e colisão do móvel derivam da mesma planta. A bancada inteira é sólida no seu corpo físico, sem impedir o alcance de algum lugar ou criar colisão em área aparentemente livre. |
| F06-REQ-08 | Manter 2/3/3/7 bancadas e 4/7/7/15 tipos de materiais nos mapas aprovados, salvo ajuste de disposição que preserve os mesmos componentes e a capacidade de até três por móvel. A bancada ENADE de três componentes permanece central. |
| F06-REQ-09 | Trocas por vento/rival atualizam o ícone de cada lugar, o nome no HUD e o material coletado a partir do mesmo estado atual. Não gravar a identidade do componente na textura ou em uma etiqueta fixa do móvel. |
| F06-REQ-10 | Preservar um item por jogador, mãos livres para coletar, fornecimento com reposição automática e recusas atuais. A revisão visual não introduz estoque finito, seleção remota, coleta automática ou novos kits. |
| F06-REQ-11 | Em coop, cada jogador vê seu foco e comando contextual, sem ocultar o do outro. Manter passagem entre bancadas, decoração, montagem e entrega; preservar bloqueio entre jogadores. |
| F06-REQ-12 | Textos, componentes e foco permanecem legíveis em 100/125/150%, com paleta alternativa. Rótulos não encobrem ingredientes, pés dos personagens ou HUD; não resolver falta de espaço com texto minúsculo. |
| F06-REQ-13 | Preservar os PNGs originais de mobiliário, personagens e fundos. Novos assets ficam em pasta própria e não substituem os sprites do elenco. Bordas/cores podem acompanhar o tema do mapa sem mudar o significado do foco. |

## Apresentação por estado

| Estado | Apresentação |
| --- | --- |
| Jogador distante | Componentes visíveis sobre os lugares, sem foco de coleta |
| Jogador próximo com mãos livres | Um lugar destacado, nome do material e comando de pegar |
| Jogador próximo com mãos ocupadas | Lugar identificado e aviso para liberar as mãos; item carregado preservado |
| Componente trocado pelo vento/veterano | Arte, nome e coleta mostram o novo conteúdo do lugar |
| Dois jogadores na mesma bancada | Identificação P1/P2 do foco e dos comandos; resultado segue a regra de interação existente |

## Assets e integração

- Base de bancada vazia produzida em PNG RGBA, com tampo visto de cima; lugares e moldura de foco são desenhados como camadas reutilizáveis.
- Nova variante em `assets/gameplay/mobiliario/topdown/`, preservando `mobiliario/fonte_materiais.png`. Origem e dimensões constam no README e manifesto dos assets.
- Reutilizar os componentes de `assets/gameplay/componentes/`. Não é necessário gerar um PNG diferente de bancada para cada receita ou mapa.
- `estoque_visual.gd`, geometria dos lugares em `campus_layout.gd` e contexto da coleta no HUD foram ajustados. Reutilizam `round_state.sources` e `source_groups`, sem duplicar listas de materiais.
- Comparação da bancada anterior com a nova, quatro mapas e Festival com fila cheia estão na galeria do incremento. Evidências históricas preservadas.

## Cenários de aceite

| ID | Cenário | Resultado esperado |
| --- | --- | --- |
| F06-AC-01 | Render de bancadas com um, dois e três componentes | Tampo dominante, lugares claros e todos os ícones inteiros e separados; variante de um lugar pode ser fixture. |
| F06-AC-02 | Alternar aproximação entre lugares vizinhos | Foco/HUD acompanham exatamente o componente que a interação recolhe. |
| F06-AC-03 | Tentar coleta com mãos ocupadas | Mensagem coerente; nenhum componente substitui o item transportado. |
| F06-AC-04 | Trocar materiais de dois lugares | Ícones, nomes e coleta correspondem ao novo estado, sem rótulo fixo incorreto. |
| F06-AC-05 | Visitar todos os lugares nos quatro mapas | Todos alcançáveis; sem atravessar o móvel ou ficar preso entre bancadas e decoração. |
| F06-AC-06 | Jogar em coop junto à bancada de três lugares | P1/P2 distinguíveis, foco e comandos legíveis, regras de mãos e movimento preservadas. |
| F06-AC-07 | Ativar escalas 100/125/150% e paleta alternativa | Ingredientes, seleção e nomes reconhecíveis, sem colisão visual com o HUD ou o elenco. |
| F06-AC-08 | Coletar, montar e entregar um kit em cada mapa | Fluxo completo preservado; materiais seguem F04 e entrega permanece separada do estoque. |

## Definição de conclusão

Produzir/importar a variante visual, ajustar planta e foco, executar os cenários afetados e regressões de escopo, inventário, colisão e coop, e apresentar renders para avaliação humana. As imagens atuais de F02–F04 não comprovam este novo tratamento visual.

## Evidências da implementação

Variante nova em `assets/gameplay/mobiliario/topdown/`; componentes e foco são camadas separadas. A coleta e o foco leem `round_state.sources`, e o HUD diferencia mãos livres/ocupadas. Capturas de um/dois/três lugares e quatro mapas, testes e comparação (registro em `docs/features/F05-F06/`, removido; recuperável no commit `b38f7ed`). Arte anterior preservada.
