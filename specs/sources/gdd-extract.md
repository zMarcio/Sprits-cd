# Extrato de fonte: GDD CAMINHOS DA UNIFOR.docx

Transcrição textual dos parágrafos não vazios do DOCX fornecido pelo usuário; não altera nem substitui o original.

SHA-256 do DOCX: `6722596d5e95a263a1ac8ea0f11deb6dbe30af6167456b9f39623dd496d87700`.

Total: 168 parágrafos. IDs locais são referências editoriais acrescentadas nesta organização.

<a id="gdd-p001"></a>
**GDD-P001**

Template de Game Design Document (GDD)

<a id="gdd-p002"></a>
**GDD-P002**

Título do Jogo: Caminhos da Unifor: O Desafio do Conhecimento

<a id="gdd-p003"></a>
**GDD-P003**

Integrantes:

<a id="gdd-p004"></a>
**GDD-P004**

1. Visão Geral

<a id="gdd-p005"></a>
**GDD-P005**

Gênero:  Gerenciamento casual / Tycoon com pressão de tempo (estilo Overcooked e Diner Dash), com modo cooperativo local para 2 jogadores.

<a id="gdd-p006"></a>
**GDD-P006**

Plataforma(s):  PC – Windows 11 (plataforma principal) e Linux, com exportação nativa pelo Godot 4.

<a id="gdd-p007"></a>
**GDD-P007**

Público-alvo:  Classificação livre, com foco em adolescentes e jovens adultos de 14 a 25 anos: estudantes do ensino médio que vão entrar na universidade e alunos da própria Unifor.

<a id="gdd-p008"></a>
**GDD-P008**

Resumo do Conceito: Na véspera do Festival da Saúde e Cultura, os Ventos do Aracati espalham os itens do evento pelo campus da Unifor. O Chanceler encarrega o calouro (jogador) de recuperá-los atendendo os alunos de cada área. Os alunos chegam com pedidos em balões, e o jogador coleta itens nas bancadas, combina na ordem certa e entrega antes que a paciência do aluno acabe. Cada área salva acalma os ventos e libera a próxima:

<a id="gdd-p009"></a>
**GDD-P009**

Biblioteca Central (Educação): alunos de Medicina e Direito pedem kits de estudo, como Livro de Biologia + Estetoscópio e Vade Mecum + Caneta.

<a id="gdd-p010"></a>
**GDD-P010**

Parque Esportivo / Praça de Convivência (Saúde): combos de bem-estar, como Maçã + Água = Combo Energia e Chá de Camomila + Cartilha de Saúde Mental = Kit Antiestresse. O aluno de Educação Física encaminha alunos estressados ao Parque.

<a id="gdd-p011"></a>
**GDD-P011**

Espaço Cultural Unifor (Cultura): alunos de Artes/Design pedem elementos da cultura cearense, como Xilogravura + Cordel = Varal de Cordel e Sanfona + Zabumba = Trio de Forró.

<a id="gdd-p012"></a>
**GDD-P012**

Festival (fase final): pedidos dos três eixos ao mesmo tempo, com o rival veterano tentando atrapalhar.

<a id="gdd-p013"></a>
**GDD-P013**

Visão Artística:

<a id="gdd-p014"></a>
**GDD-P014**

Pixel art 2D, visão top-down e personagens chibi expressivos.

<a id="gdd-p015"></a>
**GDD-P015**

Atmosfera ensolarada e tropical, com o verde dos jardins do campus e a luz forte de Fortaleza.

<a id="gdd-p016"></a>
**GDD-P016**

Cada área tem cor própria: azul na Biblioteca (Educação), verde no Parque (Saúde) e laranja no Espaço Cultural (Cultura).

<a id="gdd-p017"></a>
**GDD-P017**

Os Ventos do Aracati aparecem como folhas e papéis voando pela tela.

<a id="gdd-p018"></a>
**GDD-P018**

Tom leve, caótico e bem-humorado: o "desespero" dos alunos é cômico, nunca pesado.

<a id="gdd-p019"></a>
**GDD-P019**

2. Mecânicas de Jogo

<a id="gdd-p020"></a>
**GDD-P020**

Jogabilidade Central:

<a id="gdd-p021"></a>
**GDD-P021**

Calouro (jogador): anda em 8 direções pela sala, pega itens nas bancadas, combina e entrega no balcão.

<a id="gdd-p022"></a>
**GDD-P022**

Godot: CharacterBody2D; direção via Input.get_vector() multiplicada pela velocidade e aplicada com move_and_slide().

<a id="gdd-p023"></a>
**GDD-P023**

Bancadas e balcão: encostar numa bancada e apertar interação coloca o item no inventário (pilha de até 3 itens); o balcão compara o inventário com o pedido do aluno da vez.

<a id="gdd-p024"></a>
**GDD-P024**

Godot: Area2D com sinais body_entered/body_exited; cada bancada exporta o item que fornece.

<a id="gdd-p025"></a>
**GDD-P025**

Alunos NPCs: cena base única com barra de paciência. O curso do aluno define os pedidos possíveis e o ritmo de perda de paciência:

<a id="gdd-p026"></a>
**GDD-P026**

Medicina: ansioso, a paciência cai mais rápido. Pede kits de estudo e Kit Antiestresse.

<a id="gdd-p027"></a>
**GDD-P027**

Direito: pede o kit com Vade Mecum e, após ser atendido, pode voltar à fila por ter esquecido o material de novo.

<a id="gdd-p028"></a>
**GDD-P028**

Artes/Design: faz os pedidos culturais de 3 etapas.

<a id="gdd-p029"></a>
**GDD-P029**

Educação Física: quando um aluno próximo fica com estresse vermelho, habilita a ação de encaminhá-lo ao Parque Esportivo.

<a id="gdd-p030"></a>
**GDD-P030**

Godot: Aluno.tscn (CharacterBody2D + barra de paciência) e um Resource PerfilAluno (.tres) por curso, com pedidos e taxa k.

<a id="gdd-p031"></a>
**GDD-P031**

Ação especial de Saúde: aluno com estresse vermelho pode ser encaminhado ao Parque Esportivo; ele sai da fila sem penalidade, com pontuação reduzida.

<a id="gdd-p032"></a>
**GDD-P032**

Ventos do Aracati: em intervalos definidos pela fase, uma rajada empurra o jogador e troca itens de bancada de lugar. Um aviso visual aparece 2 s antes.

<a id="gdd-p033"></a>
**GDD-P033**

Godot: Timer do evento; o empurrão é um vetor somado à velocidade do jogador; aviso com GPUParticles2D.

<a id="gdd-p034"></a>
**GDD-P034**

Rival veterano: em fases específicas, percorre o mapa até as bancadas e troca os itens delas. O jogador o afasta encostando nele.

<a id="gdd-p035"></a>
**GDD-P035**

Chanceler: aparece em caixa de diálogo antes de cada fase, com o objetivo e uma dica.

<a id="gdd-p036"></a>
**GDD-P036**

Objetivos e Progressão:

<a id="gdd-p037"></a>
**GDD-P037**

Cada fase tem meta de pontos e tempo limite.

<a id="gdd-p038"></a>
**GDD-P038**

Ordem da campanha: Biblioteca Central (3 fases) → Parque Esportivo / Praça de Convivência (3 fases) → Espaço Cultural (3 fases) → Festival (fase final), totalizando 10 fases.

<a id="gdd-p039"></a>
**GDD-P039**

A dificuldade cresce com mais alunos por minuto, paciência caindo mais rápido, receitas de 3 ou mais etapas, ventos mais frequentes e a presença do rival.

<a id="gdd-p040"></a>
**GDD-P040**

Godot: os parâmetros de cada fase (λ, k, receitas, frequência dos ventos, rival ativo, limiares de estrelas) ficam em um Resource DadosFase (.tres). Criar uma fase nova é criar um .tres e um mapa.

<a id="gdd-p041"></a>
**GDD-P041**

O mapa do campus é uma tela de seleção em que cada área é um nó; a próxima área libera quando a anterior atinge o mínimo de estrelas.

<a id="gdd-p042"></a>
**GDD-P042**

Godot: progresso salvo em user:// com ConfigFile.

<a id="gdd-p043"></a>
**GDD-P043**

Sistema de Recompensas:

<a id="gdd-p044"></a>
**GDD-P044**

Nota de 1 a 3 estrelas por fase, conforme os limiares definidos em DadosFase.

<a id="gdd-p045"></a>
**GDD-P045**

Bônus de combo por entregas seguidas sem erro e gorjeta proporcional à paciência restante do aluno.

<a id="gdd-p046"></a>
**GDD-P046**

Fichas culturais: cada receita cultural entregue pela primeira vez libera uma ficha sobre um elemento real (cordel, xilogravura, renda de bilro, forró, obras do acervo da Unifor), reunidas em um álbum no menu.

<a id="gdd-p047"></a>
**GDD-P047**

Itens cosméticos: camisas de curso liberadas ao concluir cada área.

<a id="gdd-p048"></a>
**GDD-P048**

OBRIGATÓRIO:

<a id="gdd-p049"></a>
**GDD-P049**

Grafos + A*: o mapa da fase é um grid em que cada célula livre é um vértice e as vizinhas são arestas; obstáculos têm custo maior. NPCs e rival calculam a rota até o balcão e as bancadas com A*.

<a id="gdd-p050"></a>
**GDD-P050**

Godot: TileMapLayer para o grid; A* implementado em GDScript (AStar.gd); AStarGrid2D é usado apenas para validar os resultados.

<a id="gdd-p051"></a>
**GDD-P051**

Grafo de campanha: as áreas do campus formam um grafo de adjacência; BFS determina quais fases estão liberadas.

<a id="gdd-p052"></a>
**GDD-P052**

Godot: Dictionary de adjacência, ex.: {"biblioteca": ["parque"], "parque": ["cultural"], "cultural": ["festival"]}.

<a id="gdd-p053"></a>
**GDD-P053**

Fila (FIFO): ordem de chegada dos alunos ao balcão.

<a id="gdd-p054"></a>
**GDD-P054**

Godot: Array com push_back() e pop_front().

<a id="gdd-p055"></a>
**GDD-P055**

Fila de prioridade (min-heap): indica o pedido mais urgente, ordenado pelo tempo de paciência restante; o aluno do topo recebe uma seta de destaque. A heap é reconstruída a cada 0,5 s.

<a id="gdd-p056"></a>
**GDD-P056**

Godot: classe própria MinHeap.gd (o Godot não possui heap nativa).

<a id="gdd-p057"></a>
**GDD-P057**

Tabela hash: validação de receitas em O(1). A chave é o nome dos itens em ordem alfabética, unidos por "|".

<a id="gdd-p058"></a>
**GDD-P058**

Godot: Dictionary, ex.: {"agua|maca": Receita("Combo Energia")}.

<a id="gdd-p059"></a>
**GDD-P059**

DAG de receitas + ordenação topológica: receitas com etapas, em que um item intermediário é pré-requisito de outro, formam um grafo acíclico dirigido. O algoritmo de Kahn gera a ordem das etapas exibida no balão e detecta ciclos nos dados.

<a id="gdd-p060"></a>
**GDD-P060**

Godot: Resource Receita com lista de pré-requisitos, processada ao carregar a fase.

<a id="gdd-p061"></a>
**GDD-P061**

Pilha: inventário do jogador (o último item pego é o primeiro descartado) e botão "desfazer".

<a id="gdd-p062"></a>
**GDD-P062**

Godot: Array com push_back() e pop_back().

<a id="gdd-p063"></a>
**GDD-P063**

Matemática:

<a id="gdd-p064"></a>
**GDD-P064**

Paciência: P(t) = P₀ · e^(−kt), calculada em _process(delta); k = taxa do curso × multiplicador da fase. O aluno sai quando P < 10% de P₀, ou seja, em t = ln(10)/k.

<a id="gdd-p065"></a>
**GDD-P065**

Chegada de alunos (processo de Poisson): o intervalo entre chegadas segue distribuição exponencial, t = −ln(1 − U)/λ, com U = randf(); o valor define o wait_time do Timer de spawn.

<a id="gdd-p066"></a>
**GDD-P066**

Pontuação: pontos = base × (1 + combo × 0,1) + gorjeta × P(t)/P₀.

<a id="gdd-p067"></a>
**GDD-P067**

Movimento e colisão: vetores normalizados para direção; rajada do vento somada como vetor; colisão por AABB com RectangleShape2D e Rect2.intersects().

<a id="gdd-p068"></a>
**GDD-P068**

3. Mundo e Narrativa

<a id="gdd-p069"></a>
**GDD-P069**

Cenário: O campus da Unifor, em Fortaleza, nos dias atuais, durante a semana do Festival da Saúde e Cultura. As fases acontecem em locais reconhecíveis: Biblioteca Central, Parque Esportivo, Praça de Convivência, blocos de aula (como o Bloco H) e Espaço Cultural.

<a id="gdd-p070"></a>
**GDD-P070**

História e Personagens:

<a id="gdd-p071"></a>
**GDD-P071**

Enredo: o Chanceler entrega ao protagonista a missão de organizar o festival. Na véspera, ventos misteriosos espalham os itens e o conhecimento do evento pelas três áreas do campus. O protagonista precisa recuperá-los atendendo os alunos de cada área, e o festival só acontece se as três forem salvas.

<a id="gdd-p072"></a>
**GDD-P072**

Protagonista (calouro): começa perdido e inseguro no campus e, ao longo das fases, passa a conhecer os espaços e vira referência para os colegas (arco de adaptação à vida universitária).

<a id="gdd-p073"></a>
**GDD-P073**

O Chanceler: mentor que passa a missão e aparece entre as fases com dicas.

<a id="gdd-p074"></a>
**GDD-P074**

Alunos NPCs por curso: Medicina (ansioso com provas), Direito (sempre esquecendo o Vade Mecum), Artes/Design (organizando a parte cultural) e Educação Física (tenta levar todo mundo para o Parque Esportivo).

<a id="gdd-p075"></a>
**GDD-P075**

Rival veterano: organiza um evento concorrente e bagunça as bancadas. Funciona como obstáculo em algumas fases e, no fim, se junta ao festival.

<a id="gdd-p076"></a>
**GDD-P076**

Elementos de Lore:

<a id="gdd-p077"></a>
**GDD-P077**

Os Ventos do Aracati: a lenda diz que os fortes ventos de Fortaleza "carregam o conhecimento" de quem não cuida do corpo, da mente e da cultura. Os ventos que espalharam os itens são uma prova para o calouro, e o festival é o ritual que os acalma a cada ano.

<a id="gdd-p078"></a>
**GDD-P078**

Memória cultural: as fichas colecionáveis contam a história real de elementos da cultura cearense (cordel, xilogravura, renda de bilro, forró) e do papel cultural da Unifor.

<a id="gdd-p079"></a>
**GDD-P079**

Tradição do festival: o festival se repete ano após ano, e veteranos comentam como "salvaram" edições anteriores, o que abre espaço para novas fases ou continuações.

<a id="gdd-p080"></a>
**GDD-P080**

4. Níveis e Ambientes

<a id="gdd-p081"></a>
**GDD-P081**

Estrutura dos Níveis:

<a id="gdd-p082"></a>
**GDD-P082**

Campanha com 3 áreas (Educação, Saúde e Cultura), cada uma com 3 fases de dificuldade crescente, mais a fase final do Festival.

<a id="gdd-p083"></a>
**GDD-P083**

Cada fase é uma única tela do campus, com tempo limite e meta de pontos.

<a id="gdd-p084"></a>
**GDD-P084**

As estrelas conquistadas liberam o próximo nó no mapa do campus (grafo de fases).

<a id="gdd-p085"></a>
**GDD-P085**

Design dos Ambientes:

<a id="gdd-p086"></a>
**GDD-P086**

Biblioteca Central: estantes como bancadas de livros e kits de estudo; ambiente silencioso e organizado que vira caos com a fila.

<a id="gdd-p087"></a>
**GDD-P087**

Parque Esportivo / Praça de Convivência: área aberta com frutas, filtro de água e chás; destino dos alunos estressados encaminhados.

<a id="gdd-p088"></a>
**GDD-P088**

Espaço Cultural Unifor: bancadas com cordel, xilogravura, instrumentos de forró e peças do acervo.

<a id="gdd-p089"></a>
**GDD-P089**

Festival: mistura das três áreas em um mesmo mapa.

<a id="gdd-p090"></a>
**GDD-P090**

Desafios e Obstáculos:

<a id="gdd-p091"></a>
**GDD-P091**

Mais alunos por minuto e barras de paciência caindo mais rápido.

<a id="gdd-p092"></a>
**GDD-P092**

Receitas de 3 ou mais etapas, bancadas mais distantes e obstáculos no caminho.

<a id="gdd-p093"></a>
**GDD-P093**

Rajadas dos Ventos do Aracati e o rival veterano bagunçando as bancadas.

<a id="gdd-p094"></a>
**GDD-P094**

5. Arte e Áudio

<a id="gdd-p095"></a>
**GDD-P095**

Estilo Visual:  Pixel art 2D, visão top-down, paleta ensolarada e tropical (verdes do campus, céu azul e luz forte de Fortaleza), com cor de destaque por eixo: azul para Educação, verde para Saúde e laranja para Cultura.

<a id="gdd-p096"></a>
**GDD-P096**

Design de Personagens:  Personagens chibi expressivos. O calouro tem visual simples e customizável; o Chanceler tem ar de mentor; os alunos NPCs são identificáveis pelo curso (jaleco e estetoscópio em Medicina, Vade Mecum em Direito, roupa esportiva em Educação Física, avental sujo de tinta em Artes/Design).

<a id="gdd-p097"></a>
**GDD-P097**

Trilha Sonora e Efeitos Sonoros:  Trilha com base em forró e baião, que acelera conforme a fila cresce. Efeitos curtos e cômicos para pegar item, entrega certa, erro, aluno saindo irritado e rajada de vento.

<a id="gdd-p098"></a>
**GDD-P098**

6. Interface do Usuário (UI)

<a id="gdd-p099"></a>
**GDD-P099**

Layout e Design: Resolução base de 640×360 escalada para a tela, com HUD mínima para não cobrir a sala.

<a id="gdd-p100"></a>
**GDD-P100**

HUD da fase (topo): tempo restante à esquerda, pontos e multiplicador de combo no centro, meta de estrelas à direita.

<a id="gdd-p101"></a>
**GDD-P101**

Balões de pedido: acima de cada aluno, com os ícones dos itens na ordem das etapas; a etapa concluída fica marcada.

<a id="gdd-p102"></a>
**GDD-P102**

Barra de paciência: abaixo do balão, muda de verde para amarelo e vermelho; o aluno mais urgente (topo da min-heap) recebe uma seta piscando.

<a id="gdd-p103"></a>
**GDD-P103**

Inventário: 3 espaços no canto inferior esquerdo, mostrando a pilha (item do topo destacado).

<a id="gdd-p104"></a>
**GDD-P104**

Aviso dos Ventos do Aracati: ícone de vento com contagem de 2 s na borda de onde vem a rajada.

<a id="gdd-p105"></a>
**GDD-P105**

Diálogo do Chanceler: caixa na parte inferior com retrato do personagem, exibida antes de cada fase.

<a id="gdd-p106"></a>
**GDD-P106**

Telas fora da fase: menu inicial, mapa do campus (seleção de fases com estrelas por nó), álbum de fichas culturais, opções e tela de resultado (estrelas, pontos, combo máximo, alunos perdidos).

<a id="gdd-p107"></a>
**GDD-P107**

Godot: CanvasLayer com nós Control (HBoxContainer, TextureProgressBar, Label, TextureRect) e um Theme único para fontes e cores.

<a id="gdd-p108"></a>
**GDD-P108**

Funcionalidade:

<a id="gdd-p109"></a>
**GDD-P109**

Jogador 1 (teclado): WASD move, E pega item / entrega no balcão, Q descarta o item do topo da pilha, Espaço encaminha o aluno ao Parque Esportivo (ação de Saúde).

<a id="gdd-p110"></a>
**GDD-P110**

Jogador 2 (cooperativo): setas movem, Enter pega/entrega, Shift direito descarta, Ctrl direito encaminha ao Parque. Controle (gamepad) funciona para os dois jogadores.

<a id="gdd-p111"></a>
**GDD-P111**

Menus: navegação por mouse, teclado ou controle; Esc pausa a fase.

<a id="gdd-p112"></a>
**GDD-P112**

Mapa do campus: clicar em um nó liberado mostra as fases da área e as estrelas obtidas.

<a id="gdd-p113"></a>
**GDD-P113**

Álbum: fichas bloqueadas aparecem em silhueta; ao abrir uma ficha liberada, o texto sobre o elemento cultural é exibido.

<a id="gdd-p114"></a>
**GDD-P114**

Godot: ações cadastradas no InputMap (mover_cima, interagir, descartar, encaminhar, pausar), lidas com Input.is_action_just_pressed().

<a id="gdd-p115"></a>
**GDD-P115**

Acessibilidade:

<a id="gdd-p116"></a>
**GDD-P116**

Nenhuma informação depende só de cor: cada eixo tem ícone próprio (livro para Educação, coração para Saúde, sanfona para Cultura) e a barra de paciência muda de forma ao ficar crítica.

<a id="gdd-p117"></a>
**GDD-P117**

Modo daltônico com paleta alternativa para os eixos e para a barra de paciência.

<a id="gdd-p118"></a>
**GDD-P118**

Teclas remapeáveis na tela de opções.

<a id="gdd-p119"></a>
**GDD-P119**

Modo Tranquilo: paciência cai 50% mais devagar e a fase não tem limite de tempo (sem estrelas de 3).

<a id="gdd-p120"></a>
**GDD-P120**

Opção para reduzir efeitos visuais (partículas dos ventos e tremor de tela).

<a id="gdd-p121"></a>
**GDD-P121**

Escala da interface e do texto ajustável (100%, 125%, 150%).

<a id="gdd-p122"></a>
**GDD-P122**

Volumes separados de música, efeitos e diálogos.

<a id="gdd-p123"></a>
**GDD-P123**

7. Considerações Técnicas

<a id="gdd-p124"></a>
**GDD-P124**

Motor de Jogo:  Godot 4 com GDScript. Cenas principais: Main, Fase (TileMapLayer + bancadas + balcão), Calouro, Aluno, Rival e HUD. Dados de fases, receitas e perfis de alunos em Resources (.tres).

<a id="gdd-p125"></a>
**GDD-P125**

Otimização:

<a id="gdd-p126"></a>
**GDD-P126**

Renderizador Compatibility (OpenGL 3.3), para rodar em computadores de laboratório e placas de vídeo integradas.

<a id="gdd-p127"></a>
**GDD-P127**

Resolução interna de 640×360 com escala inteira (stretch mode viewport), mantendo o pixel art nítido e o custo de renderização baixo.

<a id="gdd-p128"></a>
**GDD-P128**

Meta de 60 FPS constantes em Windows 11 e Linux.

<a id="gdd-p129"></a>
**GDD-P129**

Rotas do A* calculadas apenas quando o destino muda e guardadas em cache por par origem–destino.

<a id="gdd-p130"></a>
**GDD-P130**

Min-heap reconstruída a cada 0,5 s, não a cada quadro.

<a id="gdd-p131"></a>
**GDD-P131**

Pool de objetos para os alunos: instâncias são reaproveitadas em vez de criadas e destruídas (queue_free) a cada chegada.

<a id="gdd-p132"></a>
**GDD-P132**

Sprites agrupados em atlas e Resources carregados com preload().

<a id="gdd-p133"></a>
**GDD-P133**

Número de partículas dos ventos limitado e desligável nas opções.

<a id="gdd-p134"></a>
**GDD-P134**

Desempenho acompanhado pelo Profiler e pelos Monitores do depurador do Godot a cada sprint.

<a id="gdd-p135"></a>
**GDD-P135**

Requisitos mínimos: Windows 11 ou Linux 64 bits, 4 GB de RAM, GPU com OpenGL 3.3.

<a id="gdd-p136"></a>
**GDD-P136**

8. Cronograma e Orçamento

<a id="gdd-p137"></a>
**GDD-P137**

Fases de Desenvolvimento:  Projeto dividido em 6 sprints de 2 semanas (12 semanas), cada uma com entrega jogável.

<a id="gdd-p138"></a>
**GDD-P138**

Sprint 1 – Pré-produção: GDD finalizado, repositório Git criado, guia de estilo do pixel art e protótipo do Calouro andando em uma sala.

<a id="gdd-p139"></a>
**GDD-P139**

Marco: protótipo de movimento.

<a id="gdd-p140"></a>
**GDD-P140**

Sprint 2 – Núcleo de gameplay: bancadas, inventário em pilha, balcão, validação de receitas por tabela hash, fila de alunos e barra de paciência exponencial.

<a id="gdd-p141"></a>
**GDD-P141**

Marco: primeira fase jogável da Biblioteca Central.

<a id="gdd-p142"></a>
**GDD-P142**

Sprint 3 – Algoritmos e IA: A* no grid, min-heap do pedido mais urgente, chegada de alunos por Poisson, DAG de receitas com ordenação topológica e perfis de aluno por curso.

<a id="gdd-p143"></a>
**GDD-P143**

Marco: fase completa com todas as estruturas de dados exigidas funcionando.

<a id="gdd-p144"></a>
**GDD-P144**

Sprint 4 – Conteúdo das áreas: 9 fases (Biblioteca, Parque/Praça e Espaço Cultural) via DadosFase, Ventos do Aracati, rival veterano e diálogos do Chanceler.

<a id="gdd-p145"></a>
**GDD-P145**

Marco: campanha jogável do início ao fim das três áreas.

<a id="gdd-p146"></a>
**GDD-P146**

Sprint 5 – Festival, UI e áudio: fase final do Festival, HUD, menus, mapa do campus, álbum de fichas, opções de acessibilidade, save em user://, trilha e efeitos sonoros.

<a id="gdd-p147"></a>
**GDD-P147**

Marco: versão beta completa.

<a id="gdd-p148"></a>
**GDD-P148**

Sprint 6 – Testes e entrega: testes de jogabilidade, correção de bugs, balanceamento de λ e k, otimização, builds para Windows 11 e Linux e preparação da apresentação.

<a id="gdd-p149"></a>
**GDD-P149**

Marco: versão final entregue.

<a id="gdd-p150"></a>
**GDD-P150**

(METODOLOGIA): Scrum adaptado ao grupo.

<a id="gdd-p151"></a>
**GDD-P151**

Sprints de 2 semanas, com planejamento no início e revisão (jogando a build) no final.

<a id="gdd-p152"></a>
**GDD-P152**

Reunião rápida semanal para alinhar andamento e bloqueios.

<a id="gdd-p153"></a>
**GDD-P153**

Backlog em quadro Kanban (A fazer, Fazendo, Em teste, Feito), com cada tarefa ligada a um item do GDD.

<a id="gdd-p154"></a>
**GDD-P154**

Código versionado no GitHub, com uma branch por funcionalidade e revisão antes de juntar na main.

<a id="gdd-p155"></a>
**GDD-P155**

Uma tarefa só vai para Feito depois de testada na build.

<a id="gdd-p156"></a>
**GDD-P156**

Equipe:  Papéis distribuídos entre os integrantes; uma mesma pessoa pode acumular papéis.

<a id="gdd-p157"></a>
**GDD-P157**

Game Designer / Scrum Master: mantém o GDD, define receitas e balanceamento das fases, conduz as reuniões e o backlog.

<a id="gdd-p158"></a>
**GDD-P158**

Programador de Gameplay: Calouro, bancadas, balcão, inventário, alunos, ventos, rival e fluxo das fases.

<a id="gdd-p159"></a>
**GDD-P159**

Programador de Sistemas: A*, min-heap, tabela hash, DAG com ordenação topológica, geração de alunos por Poisson, save e carregamento de dados.

<a id="gdd-p160"></a>
**GDD-P160**

Artista 2D: pixel art dos personagens, bancadas, itens, cenários das áreas e ícones da interface.

<a id="gdd-p161"></a>
**GDD-P161**

UI e Áudio: HUD, menus, álbum, opções de acessibilidade, trilha de forró/baião e efeitos sonoros.

<a id="gdd-p162"></a>
**GDD-P162**

QA / Testes: plano de testes, testes de cada build, registro de bugs e validação dos requisitos mínimos no Windows 11 e no Linux.

<a id="gdd-p163"></a>
**GDD-P163**

Orçamento: custo zero, usando apenas ferramentas gratuitas e recursos livres.

<a id="gdd-p164"></a>
**GDD-P164**

Motor: Godot 4 (licença MIT).

<a id="gdd-p165"></a>
**GDD-P165**

Arte: LibreSprite para pixel art.

<a id="gdd-p166"></a>
**GDD-P166**

Áudio: LMMS para a trilha e Audacity para edição; efeitos complementares de bancos com licença CC0.

<a id="gdd-p167"></a>
**GDD-P167**

Gestão e versionamento: GitHub e quadro Kanban gratuito.

<a id="gdd-p168"></a>
**GDD-P168**

Fontes: fontes pixel com licença livre (OFL).
