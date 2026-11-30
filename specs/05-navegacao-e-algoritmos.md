# 05 — Grid espacial, A* próprio e cache

Status: incremento integrado implementado para testes; aceite humano pendente. Consulte [cobertura, parâmetros de teste e limitações](IMPLEMENTACAO_INTEGRADA.md). As decisões posteriores prevalecem sobre os contratos históricos abaixo.

## Objetivo e escopo

Como estudante ou rival, preciso alcançar os destinos respeitando a geometria da fase. Como equipe, precisamos demonstrar A* implementado em GDScript, usando AStarGrid2D apenas como referência de validação. Escopo: grafo espacial, custos, busca, rota, cache e invalidação. Não inclui substituir o algoritmo obrigatório por navegação automática, teletransporte ou converter o PNG de fundo em colisão por suposição.

Fontes: GDD-P049–P050, P067, P124, P129; SB07, SB16, SB27–28, SB39–40 e SB43–48. A política de bloqueios/diagonais permanece em DEC-07.

## Decisão atual do usuário — DEC-34

DEC-35: cada mapa terá três pontos de entrega de kits, cada um com sua própria fila FIFO. São três filas independentes, distintas das duas mesas de montagem do cooperativo. O jogador pode atender a cabeça de qualquer uma dessas filas, respeitando a ordem dentro dela. A contagem de pontos não é um limite de três NPCs. DEC-36 confirma que os limites aprovados de 4/5/6/6 alunos são totais do mapa, contando alunos entrando e esperando nas três filas, não limites por fila.

Os alunos surgem fora da visão do jogador, em spawns previamente definidos no mapa, escolhidos aleatoriamente. Caminham em direção ao fim da fila do spot destinado, e o jogador acompanha parte desse trajeto quando entram no enquadramento. O usuário prevê caminhos e deslocamentos sincronizados para evitar bloqueios no funcionamento normal.

O usuário pediu explicação sobre a função do rival; suas ações do GDD permanecem para revisão da spec6, não foram aprovadas por esta resposta. DEC-36 aprova movimento dos NPCs em oito direções. O protagonista permanece dentro de uma área delimitada de trabalho (o “caixa”) e os NPCs circulam por fora, chegando aos pontos de entrega na interface entre as áreas; não compartilham o corredor de circulação. A forma e as dimensões dessa área serão definidas no mapa. A regra de cortar cantos sólidos ainda precisa ser explicitada.

## Requisitos

| ID | Contrato verificável |
| --- | --- |
| NAV-01 | Mapa navegável é representado por grid: células e suas vizinhas formam um grafo; diferenciar sólidos sem aresta transitável de terrenos transitáveis com custo maior. Não atribuir custo baixo a móveis sólidos para fazer uma rota existir. |
| NAV-02 | `AStar.gd` próprio calcula caminho entre origem e destino, com conjunto aberto/fechado, custos acumulados e predecessores. Heurística compatível com a política de vizinhança/custo garante o critério de menor custo escolhido. |
| NAV-03 | Alunos e rival pedem rota para balcão/bancada e a seguem sem atravessar sólidos. A geometria visual dos backgrounds não cria automaticamente grid nem CollisionShape. |
| NAV-04 | AStarGrid2D serve somente ao teste/oráculo, com a mesma vizinhança, custos e regra de diagonal. Comparar validade/custo da solução, não uma sequência arbitrária entre caminhos equivalentes. |
| NAV-05 | Recalcular rotas apenas quando destino muda ou o caminho/cache torna-se inválido por alteração pertinente. Cache é indexado pelo par origem–destino; proposta técnica: incluir versão do grid e política de custo para não reutilizar caminho obsoleto. |
| NAV-06 | Origem/destino inválido ou inalcançável retorna estado explícito; o agente não fica em loop de busca nem atravessa obstáculo. Espera/replanejamento segue DEC-08. |
| NAV-07 | Separar o grafo espacial do grafo de campanha BFS da 07 e da validação de receitas da 03; a exigência original de DAG permanece em reconciliação DEC-28. São domínios e validações diferentes. |
| NAV-08 | Selecionar aleatoriamente um spawn entre pontos definidos para o mapa. O NPC nasce fora do enquadramento visível; entra caminhando, mostrando ao jogador parte do trajeto, sem aparecer subitamente na fila. |
| NAV-09 | A rota do aluno parte do spawn escolhido e termina na posição do fim da fila do spot atribuído. Escolher o ponto a partir da proximidade ao spawn (DEC-37), sem trocar de fila durante o trajeto por haver outra menor. DEC-37: após sortear o spawn, atribuir o ponto de entrega mais próximo desse spawn; a rota termina no fim da fila desse ponto, desde que haja vaga; se estiver cheia, escolher a próxima mais próxima com vaga (DEC-38). O limite de 4/5/6/6 é global por mapa (DEC-36), sem multiplicação por três. |

## Contrato proposto

Entrada: origem, destino, grid validado e sua versão/política. Saída: encontrado/não encontrado/entrada inválida, sequência de células e custo total quando existente. Células de interação podem ser adjacentes ao objeto-alvo; a regra de escolha deve fazer parte da geometria aprovada, sem tentar colocar o NPC dentro de um móvel.

O uso de TileMapLayer é indicado pelo GDD. O movimento tem oito direções (DEC-36). Tamanho das células, regra de cortar cantos e custo de terrenos ainda precisam ser definidos como dados de mapa/decisões.

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| NAV-A01 | Grid livre e política 4/8 vizinhos aprovada; buscar origem→destino | Caminho começa/termina nos pontos corretos e cada passo corresponde a uma aresta permitida. |
| NAV-A02 | Parede com passagem; buscar rota | Passa pela abertura; nenhuma célula sólida aparece no caminho. |
| NAV-A03 | Dois caminhos, um curto de custo alto e um mais longo de custo menor | Seleciona o menor custo acumulado conforme o contrato, não apenas menos células. |
| NAV-A04 | Destino cercado ou fora do grid | Resultado explícito sem caminho; ator mantém comportamento de espera/replanejamento aprovado. |
| NAV-A05 | Vários grids pequenos; comparar com AStarGrid2D em política idêntica | Mesma alcançabilidade e custo ótimo dentro da tolerância; rotas equivalentes são aceitas. |
| NAV-A06 | Mesma consulta sem mudança de destino/grid | Cache é reutilizado; contador de buscas não aumenta em todo quadro. Alterar versão do grid invalida o resultado pertinente. |
| NAV-A07 | Dois sólidos diagonais formando canto | Comportamento coincide com a política aprovada; teste não aceita atravessar o canto se isso foi proibido. |

Verificação: fixtures de grafos pequenos com custos conhecidos, oráculo e integração de NPC seguindo rota. Profiling mede frequência e tempo de busca no cenário de carga definido em 10. DEC-07/08/14 devem ser resolvidas para aceite final.

## Funcionamento sincronizado e validação

O caminho normal deve ser planejado para não ficar bloqueado, conforme intenção do usuário. Isso exige mapa e posições válidos; não demonstra por si só que toda configuração é alcançável. A validação deve detectar spawn/destino inacessível antes de considerá-lo uma fase pronta. Não introduzir teletransporte, atravessar móveis, replanejamento visível ou punição como novas mecânicas sem decisão. A resposta a eventual bloqueio em runtime e a interação física com protagonistas ainda precisam ser refinadas após esclarecer os spots.

## Aceites adicionais

- NAV-A08: em cada spawn permitido, verificar NPC inicialmente fora do campo visível e entrada caminhando; uma parte do trajeto deve aparecer antes da fila.
- NAV-A09: com um spot atribuído e fila conhecida, a rota termina no fim dessa fila, não em outro ponto ou dentro de um móvel. Há três filas independentes conforme DEC-35; ponto escolhido pela menor ocupação com vaga e rota, empate sorteado (DEC-90, que substitui a proximidade ao spawn de DEC-37); o limite de alunos é global por mapa (DEC-36).

- NAV-A10: com alunos entrando e esperando em diferentes pontos, a soma respeita o limite global do nível, sem três cotas independentes.
- NAV-A11: protagonistas permanecem na área de trabalho e NPCs no trajeto externo; os pontos de entrega permitem interação entre essas áreas sem exigir que os atores cruzem seus limites.

## Atribuição de fila — DEC-37

O spawn é sorteado entre os pontos fixos válidos; o aluno é destinado à fila do ponto de entrega mais próximo desse spawn. A aleatoriedade vem do spawn escolhido, sem sorteio independente entre todas as filas. Depois de atribuído o ponto, o destino de caminhada é o fim de sua fila. Não redistribuir automaticamente pela menor fila. DEC-38 aprova medir proximidade pelo comprimento do caminho navegável e sortear entre pontos empatados. Cada fila tem cinco vagas, incluindo reservas de alunos em trajeto. Se a mais próxima estiver cheia, escolher a mais próxima entre as que ainda têm vaga.

## Capacidade por fila e seleção com vagas — DEC-38

Cada fila admite no máximo cinco alunos, somando os que esperam e os que já reservaram posição enquanto caminham. Na chegada, reservar atomicamente uma vaga no ponto alcançável mais próximo do spawn pelo comprimento do caminho navegável; sortear entre distâncias empatadas. Excluir filas cheias da seleção, sem priorizar a menor fila. Se nenhuma tiver vaga, não criar aluno nem acumular chegadas, seguindo a política de fila cheia da spec4. O teto global de 4/5/6/6 alunos por mapa permanece simultaneamente válido.

- NAV-A12: fila mais próxima com cinco vagas ocupadas ou reservadas; novo aluno é destinado à próxima fila alcançável mais próxima com vaga, respeitando também o limite global. Empates de distância são sorteados.
