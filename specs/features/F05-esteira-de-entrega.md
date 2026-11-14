# F05 — Esteira de entrega e leitura do despacho

Status: **implementada para teste humano** em 14/11/2026, após a autorização “faça”. Novos assets, render e verificações disponíveis em [validação e fotos](../../docs/features/F05-F06/README.md). Aceite visual humano pendente.

## Pedido e problema observado

O usuário pediu substituir a linha no meio da área de entrega por uma solução de esteira inspirada em Overcooked e melhorar o momento de despachar o kit.

Na versão `dc8875f`, `scripts/jogo/tabuleiro.gd` desenha balcões como retângulos rasos, uma linha de destaque e a parede superior contínua da planta. O texto de entrega e os ingredientes ocupam essa mesma faixa. A composição comunica uma divisória, mas oferece pouca leitura de máquina/estação e pouco retorno visual da passagem do kit.

Domínios: SPEC-02 (entrega), SPEC-04 (fila/prontidão), SPEC-05 (geometria), SPEC-08 (feedback/acessibilidade), SPEC-09 (arte). Relacionadas: F01, F03 e F06. [Issue de feature #15](https://github.com/zMarcio/Sprits-cd/issues/15).

## Solução implementada

Criar um **balcão de despacho com três módulos de esteira**, um para cada ponto de atendimento. Cada módulo tem boca de entrada voltada ao jogador, superfície com movimento em direção ao aluno, bordas/roletes e identificação 01/02/03. A divisória passa a ser um móvel com volume legível na planta, sem uma linha fina atravessando sua frente.

A referência é a clareza de uma estação de serviço em Overcooked. O visual permanece 2D, com câmera e sprites antigos preservados. A esteira não transporta kits entre filas nem empurra personagens.

A entrega é validada na interação, conforme a regra atual, e o transporte é um efeito visual posterior de 0,4 s. Não há buffer, despacho automático ou espera adicional. O consumo e a pontuação são feitos pelo modelo; o novo sinal de aceitação inicia o efeito. A composição final segue para avaliação humana.

## Requisitos

| ID | Contrato |
| --- | --- |
| F05-REQ-01 | Substituir a aparência de faixa/linha por um móvel de despacho: tampo, entrada, faixa móvel, roletes/bordas e saída reconhecíveis em vista superior. A área sólida deve estar representada pelo móvel visível. |
| F05-REQ-02 | Manter três destinos independentes, identificados 01/02/03 e alinhados aos pontos de interação e às cabeças das respectivas filas. O jogador consegue distinguir a fila atendida por cada módulo. |
| F05-REQ-03 | A superfície indica movimento do jogador para o atendimento. O kit só aparece sendo despachado após entrega aceita; ingredientes dos pedidos e ícones de receita ficam em painel próprio, sem parecerem objetos disponíveis sobre a esteira. |
| F05-REQ-04 | Aproximação destaca o módulo selecionado e informa a tecla real de interação. Exibir estados distintos: sem aluno, aluno a caminho, pronto para entregar, entrega aceita e tentativa recusada. Não depender apenas da cor. |
| F05-REQ-05 | Atender somente o primeiro aluno da fila, já posicionado e ainda no prazo. Preservar kit correto, alcance, prioridade de inputs, consumo único, pontos/combo e penalidades vigentes. Passar perto da esteira ou soltar item fora dela não conclui pedido automaticamente. |
| F05-REQ-06 | Uma entrega aceita gera uma única animação do kit entrando e seguindo ao aluno, mais confirmação visual. A animação usa uma cópia do ID do kit e do ponto aceito; não depende de um NPC removido ou reutilizado no pool. Não concede pontos novamente ao terminar. |
| F05-REQ-07 | O tempo visual de transporte não retém o inventário, não adia a validação do prazo e não libera atendimento fora de ordem. Próximo aluno continua sujeito à prontidão real de chegada já existente. Não introduzir fila de processamento, capacidade de buffer ou espera adicional nesta feature. |
| F05-REQ-08 | No coop, dois pontos diferentes podem mostrar entregas simultâneas. Duas ações para o mesmo primeiro aluno não duplicam atendimento, consumo ou recompensa; preservar a resolução de concorrência existente. |
| F05-REQ-09 | Render, colisão e alvo de interação usam a mesma planta. Ajustar a parede/faixa anterior junto do móvel, sem criar obstáculos invisíveis, sobrepor o aluno ou impedir aproximação pelo lado do jogador. |
| F05-REQ-10 | Congelar faixa/efeitos na pausa e limpar efeitos ao trocar/reiniciar fase. Com efeitos reduzidos, usar estado estático, seta e confirmação; o feedback da entrega permanece compreensível. |
| F05-REQ-11 | Manter balões, rostos, paciência, ansiedade, estado de acolhimento e pedidos legíveis em 100/125/150%. Receita, identificação do ponto e kit em trânsito não devem se encobrir. Preservar paleta alternativa e som de acerto/erro existente. |
| F05-REQ-12 | Preservar os sprites originais, quatro mapas, escopos de F04, tempos, metas, saves e regras de montagem. Vento e rival não mudam de comportamento por esta feature. |

## Estados visuais e ação

| Estado | Indicação | Interação |
| --- | --- | --- |
| Fila vazia | Módulo identificado, mensagem de espera | Não consome o kit |
| Primeiro ainda a caminho | Aviso de chegada pendente | Aguarda a prontidão real |
| Primeiro pronto | Pedido em painel e entrada destacada ao aproximar | Valida o kit transportado |
| Kit aceito | Kit percorre a faixa, confirmação de acerto | Entrega já registrada uma vez |
| Kit incorreto, mãos vazias ou fora do alcance | Feedback contextual existente, sem animação de sucesso | Preserva o estado conforme as regras vigentes |
| Aluno crítico elegível a acolhimento | Sinal específico e comando de acolher separado | Não representar acolhimento como entrega de kit |

## Assets e integração

- Módulo de esteira em PNG RGBA: base/roletes, faixa animável e foco visual em camadas separadas; kit continua sendo o ícone existente do catálogo.
- Faixa com animação curta em loop e direção inequívoca. O kit usa 0,4 s de percurso **cosmético**; não é uma nova regra de tempo do jogo.
- Novos arquivos em `assets/gameplay/entrega/`, com PNGs originais preservados e arte própria gerada, sem copiar sprites de Overcooked.
- A apresentação está ligada ao sinal de confirmação de `rodada.deliver`, à planta de `campus_layout.gd` e ao HUD. Sucesso não é inferido pela tentativa de input ou pelo conteúdo das mãos antes da validação.
- Capturas e documentação do incremento em `docs/features/F05-F06/`; as imagens de F01/F02–F04 permanecem históricas.

## Cenários de aceite

| ID | Cenário | Resultado esperado |
| --- | --- | --- |
| F05-AC-01 | Inspecionar os quatro mapas nas três escalas | Três módulos de despacho reconhecíveis; a faixa anterior não parece uma linha solta; alunos e pedidos visíveis. |
| F05-AC-02 | Entregar kit correto ao primeiro aluno pronto | Consome um kit, registra um atendimento e uma recompensa; mostra passagem pela esteira do ponto correto. |
| F05-AC-03 | Tentar kit errado ou aluno ainda em trajeto | Não mostra despacho aceito; inventário e penalidades seguem a regra atual. |
| F05-AC-04 | Pressionar no prazo exato ou após expiração | A animação não contorna a precedência do relógio; não atender um aluno expirado. |
| F05-AC-05 | P1/P2 interagem com o mesmo primeiro aluno | Sem duplicação; o próximo só pode ser atendido quando chegar ao ponto. |
| F05-AC-06 | P1/P2 entregam em pontos diferentes | Dois despachos independentes, com kits e confirmações no módulo correspondente. |
| F05-AC-07 | Pausar durante despacho, retomar e reiniciar fase | Pausa congela o efeito; retomada não repete recompensa; reinício não herda kit visual. |
| F05-AC-08 | Ativar efeitos reduzidos e paleta alternativa | Direção, prontidão e sucesso continuam identificáveis sem animação contínua ou cor isolada. |
| F05-AC-09 | Caminhar/interagir junto ao novo móvel | Colisão e alcance coerentes com o desenho; fontes, montagem e três entregas acessíveis em individual/coop. |

## Definição de conclusão

Implementar e renderizar os quatro mapas; executar os cenários afetados e regressões de entrega, FIFO, concorrência, pausa e colisão; apresentar capturas/trecho animado para avaliação humana. A existência desta spec não constitui aceite da arte nem resultado de teste do jogo.

## Evidências da implementação

Base PNG RGBA e AtlasTexture em `assets/gameplay/entrega/`; frisos/setas e kit em `entrega_visual.gd`. Sinal `delivery_accepted` emitido após a entrega válida, antes de concluir a rodada. Balcão com corpo visível e recibos no mundo. [Relatório, capturas e vídeo](../../docs/features/F05-F06/README.md). O render e os testes são evidência técnica, sem substituir o aceite visual do usuário.
