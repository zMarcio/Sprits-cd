# Arquitetura do jogo

Este documento descreve como o código de Caminhos da Unifor está organizado e como as partes se comunicam. As regras de jogo detalhadas estão nas [specs](../specs/README.md); aqui o foco é onde cada responsabilidade fica no código.

## Fluxo principal

A cena de entrada é `scenes/jogo/campanha.tscn`, que carrega `scripts/jogo/jogo.gd`. Esse script controla as telas da campanha e guarda uma pilha (`screen_stack`) para que o botão de voltar retorne à tela de origem.

```mermaid
flowchart LR
    Menu[Menu inicial] --> Prep[Preparar a jornada<br/>modo, dupla e controles]
    Prep --> Mapa[Rota do campus<br/>fases liberadas por BFS]
    Mapa --> Orient[Orientação do Chanceler]
    Orient --> Rodada[Rodada da fase]
    Rodada --> Resultado[Resultado<br/>pontos, pin e recorde]
    Resultado --> Mapa
    Rodada -. Esc/Start .-> Pausa[Pausa, receitas e opções]
    Pausa -.-> Rodada
    Menu --> Album[Álbum de pins]
    Menu --> Opcoes[Opções]
    Resultado --> Save[(user://campanha.cfg<br/>e backup)]
```

## Ciclo de atendimento dentro da rodada

```mermaid
flowchart LR
    Fonte[Bancada de coleta] -->|pega 1 componente| Mao[Mão do jogador]
    Mao -->|deposita se compatível| Mesa[Mesa de montagem]
    Mesa -->|receita completa: autocraft| Kit[Kit pronto]
    Kit -->|segurar 0,4 s| Mao2[Mão do jogador]
    Mao2 -->|entrega ao 1º da fila| Passa[Passa-pratos]
    Passa --> Pontos[Pontos e combo]
```

Cada jogador carrega um único item por vez. Uma entrega errada custa 10 pontos e zera o combo. Um aluno que desiste por falta de paciência custa 20 pontos.

## Módulos

Regras e modelo (sem desenho), em `scripts/jogo/`:

- `rodada.gd` é o modelo da rodada: filas FIFO, paciência, pontuação, combo, eventos de vento e rival, acolhimento e fim da rodada.
- `catalogo.gd` carrega `data/catalogo.json`, gera uma chave canônica (hash) para cada receita e valida o grafo componente → kit com o algoritmo de Kahn.
- `min_heap.gd` é uma heap binária própria, usada para encontrar o aluno mais urgente.
- `astar.gd` é um A* próprio de oito vizinhos que não corta cantos e guarda as rotas em cache.
- `progresso.gd` faz o save da campanha com backup, a recuperação de arquivo corrompido e o desbloqueio das fases por BFS, separado por modo (Normal e Tranquilo).

Cena da fase e apresentação, em `scripts/jogo/`:

- `jogo.gd` orquestra as telas, cria a fase, distribui os alunos entre as filas e liga o modelo à cena.
- `tabuleiro.gd` monta a cena jogável de cada fase.
- `campus_layout.gd` é a planta única usada para o desenho, as colisões, a câmera e os destinos dos alunos.
- `campus_decor.gd`, `campus_parede.gd`, `mesa_visual.gd`, `estoque_visual.gd`, `entrega_visual.gd`, `aluno_visual.gd` e `gesto_atendimento.gd` cuidam apenas do visual e não alteram regras.
- `audio.gd` controla música e efeitos, com volumes separados.

Jogadores, em `scripts/jogador/`:

- `calouro.gd` controla o movimento e emite intenções de ação, como interagir, descartar e acolher.
- `controles.gd` separa teclado e gamepads por jogador.
- `interacoes.gd` decide quem fica com o item quando os dois jogadores agem no mesmo instante.
- `sessao.gd` é o autoload `SessaoJogador`, que guarda as preferências visuais dos protagonistas.
- `validacao.gd` e `alvo_validacao.gd` formam a sala de validação da Spec 1, aberta pelo botão "Sala de demonstração" na ajuda do menu inicial.

Interface, em `scripts/ui/`: menu inicial, preparação, mapa do campus, HUD de atendimento, avisos, recados do Chanceler e estilo visual do festival.

## Dados

Os valores de balanceamento ficam em arquivos JSON, e não espalhados pelo código:

- `data/fases.json` define, para as quatro fases, o fundo, o intervalo de chegada, a paciência, a capacidade, a duração, a meta, os perfis de aluno, as receitas e o pin.
- `data/catalogo.json` lista 15 componentes e 7 kits com suas receitas.
- `data/pins.json` traz o conteúdo cultural de cada pin e suas referências.
- `data/ajustes.json` guarda parâmetros técnicos provisórios, como o tempo de segurar na mesa, a força do vento e a pontuação do acolhimento.

## Testes

Os testes são scripts GDScript executados com `--script`, sem bibliotecas externas. Cada suíte imprime `PASS`/`FAIL` por verificação e termina com um resumo em JSON. A lista completa e os comandos estão no [README](../README.md#como-verificar).
