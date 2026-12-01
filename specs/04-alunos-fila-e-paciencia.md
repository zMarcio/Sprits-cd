# 04 — Alunos, chegada aleatória, fila e paciência por fase

Status: incremento integrado implementado para testes; aceite humano pendente. Consulte [cobertura, parâmetros de teste e limitações](IMPLEMENTACAO_INTEGRADA.md). As decisões posteriores prevalecem sobre os contratos históricos abaixo.

## Objetivo e precedência

Alunos chegam em intervalos aleatórios configurados por fase e pedem apenas kits do próprio escopo. A dificuldade aumenta ampliando os perfis/pedidos possíveis, aproximando chegadas e reduzindo a tolerância de espera. Todos os perfis têm o mesmo tempo de paciência dentro de uma fase.

Fontes históricas: GDD-P025–031, P053–056, P064–065, P130–131 e storyboards dos atendimentos. As decisões posteriores DEC-30/31 prevalecem sobre diferenças de paciência por curso e o spawn exponencial sem limite do GDD. Extratos preservados. O perfil padrão/ENADE e sua receita foram aprovados em DEC-23/24/29.

## Configuração aprovada para os primeiros testes

| Fase de teste | Perfis disponíveis | Kits possíveis | Intervalo entre chegadas | Paciência individual | Limite de alunos entrando/esperando |
| --- | --- | --- | --- | --- | --- |
| 1 | Medicina e Direito | 2 | 5–10 s | 40 s | 4 |
| 2 | Anteriores + Padrão/ENADE | 3 | 2–7 s | 30 s | 5 |
| 3 | Anteriores + Educação Física | 5 | 2–5 s | 23 s | 6 |
| 4 | Anteriores + Artes/Design | 7 | 1,5–4 s | 18 s | 6 |

São quatro níveis iniciais de dificuldade, não uma aprovação de campanha com apenas quatro fases. Quantidade e distribuição por mapas serão conciliadas na spec 7. Não extrapolar os números para outras fases. Intervalos, perfis e pedidos são sorteados uniformemente conforme as regras abaixo.

| Perfil | Pedidos autorizados |
| --- | --- |
| Medicina | Kit de Medicina |
| Direito | Kit de Direito |
| Padrão/ENADE | Kit de Preparação para o ENADE |
| Educação Física | Combo Energia ou Kit Antiestresse |
| Artes/Design | Varal de Cordel ou Trio de Forró |

A aprovação desta lista restringe a sugestão original de Antiestresse para Medicina: no teste aprovado esse pedido pertence ao perfil de Educação Física. Cada pedido também precisa estar habilitado na fase e ter seus componentes disponíveis no mapa.

## Penalidades aprovadas

| Evento | Pontos | Combo | Cronômetro da rodada | Itens e kits |
| --- | --- | --- | --- | --- |
| Aluno desiste | −20 | Zera | −5 segundos | Permanecem na bancada/nas mãos, reutilizáveis para pedido compatível |
| Entrega errada | −10 | Zera | Sem desconto extra | Kit continua com o jogador |

Pontos e cronômetro têm piso zero. Cada ocorrência aplica a penalidade uma vez; segurar interação não gera tentativas extras por quadro. Cronômetro zerado encerra a rodada conforme spec 7. A duração inicial da rodada e metas não são definidas aqui. Paciência individual começa no primeiro spot de espera e não reinicia quando a fila anda.

## Requisitos

| ID | Contrato verificável |
| --- | --- |
| ALU-01 | Aluno reutilizável recebe PerfilAluno com identidade visual, escopo de pedidos e atributos de participação em Saúde. Perfis incluem Medicina, Direito, Artes/Design, Educação Física e padrão/ENADE. Curso não determina uma paciência diferente dentro da mesma fase. |
| ALU-02 | Há três pontos de entrega por mapa, cada um com uma fila FIFO independente (DEC-35). O atendimento segue a ordem da fila do ponto escolhido; urgência não muda essa ordem. Retorno do aluno de Direito é nova chegada ao fim da fila. Reserva e chegada ao spot precisam manter a ordem definida, sem ultrapassagem acidental por diferença de caminho. |
| ALU-03 | Todos os alunos da fase usam a mesma tolerância de espera. A contagem individual começa quando o NPC chega pela primeira vez ao spot de espera designado. Tempo de trajeto anterior não é descontado. Chegadas em instantes distintos geram prazos individuais distintos. |
| ALU-04 | Parâmetros de teste: tolerância de 40/30/23/18 segundos nas fases 1/2/3/4. Medicina pode manter expressão ansiosa, mas não receber menos segundos que outro perfil na mesma fase. |
| ALU-05 | Intervalos seguintes são sorteados uniformemente dentro dos limites da fase. Perfil é escolhido com chances iguais entre os habilitados; pedido com chances iguais entre os autorizados para esse perfil e fase. RNG/seed controláveis. Não usar Poisson exponencial sem limite no lugar desse contrato. |
| ALU-06 | Min-heap própria identifica o aluno com menor tempo restante e atualiza a cada 0,5 s de simulação ativa. Seta evidencia urgência sem reordenar FIFO. Alunos em trajeto que ainda não iniciaram espera não têm prazo expirando. |
| ALU-07 | Entrega, abandono ou encaminhamento retiram o aluno das estruturas uma vez. Um aluno removido não continua marcado como urgente. Abandono não conta como entrega válida. |
| ALU-08 | Pool limpa pedido, perfil, tempo, flag de início, rota, spot, indicadores e vínculos antigos antes de reutilizar o NPC. Não herdar paciência já consumida de outro atendimento. |
| ALU-09 | Pausa congela espera, spawn e atualização de urgência. Introdução e resultado não gastam paciência. A UI de retirada não cria pausa global por suposição: regra ainda pendente na spec 08. |
| ALU-10 | Modo Tranquilo conserva a diretriz de queda de paciência 50% mais lenta e a mesma história; a adaptação ao relógio por fase precisa manter uma definição consistente, conforme 07/08. |
| ALU-11 | Pedido sorteado pertence tanto ao escopo do perfil quanto às receitas habilitadas na fase. Aluno padrão só pede o Kit de Preparação para o ENADE do seu escopo. Não permitir pedido de curso aleatório fora da lista autorizada. Configuração sem interseção válida é erro de dados, não justificativa para inventar receita. |
| ALU-12 | Ao aumentar a dificuldade, a fase pode habilitar mais perfis e kits e diminuir intervalos e tolerância conforme seus dados. A quantidade de tipos disponíveis não é a quantidade fixa de NPCs que chegarão. |
| ALU-13 | Abandono aplica uma vez −20 pontos, −5 segundos do cronômetro da rodada e combo zero, com piso zero para pontos/tempo. Não conta como atendimento válido nem remove materiais já obtidos; eles podem ser aproveitados em outro pedido compatível. |
| ALU-14 | Movimentar a fila para outro spot não reinicia a paciência já iniciada. Preservar instante inicial/tempo ativo acumulado até o atendimento sair ou a rodada reiniciar. |
| ALU-15 | Primeiro aluno começa a entrar no início da rodada. Cada chegada reserva um spot e conta no limite, inclusive em trajeto. Fila cheia suspende novas chegadas; ao liberar lugar, iniciar um novo sorteio, sem acumular spawns atrasados. |
| ALU-16 | Entrega só é aceita se validada antes do prazo individual e antes do fechamento da rodada. No instante exato do prazo, o atendimento já expirou. |
| ALU-17 | Entrega errada aplica uma vez −10 pontos e combo zero; não desconta tempo extra nem consome o kit. Pedido continua aguardando. Piso de pontos zero. |

## Dados e integração propostos

- PerfilAluno: ID, curso opcional, pedidos autorizados e atributos de Saúde; sem multiplicador de paciência por curso.
- DadosFase: perfis habilitados, receitas permitidas, intervalo mínimo/máximo de chegada e tolerância comum de espera. Manter esses campos separados da duração do cronômetro de rodada.
- AlunoRuntime: chegada, pedido, spot, estado de trajeto/espera, primeiro instante de espera e tempo ativo consumido.
- Fila controla ordem; heap controla indicação de urgência. Spot é uma posição real de espera; a geometria e reservas pertencem à spec 05.

O prazo de espera é o contrato principal. Se a fórmula exponencial original for mantida apenas para apresentação, pode-se parametrizar o mesmo k por fase para todos os perfis; a curva visual não pode alterar os segundos de tolerância definidos. Não impor uma fórmula nova de apresentação sem revisão. A precedência de expiração no instante exato está aprovada em DEC-33.

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| ALU-A01 | Chegadas A/B/C; C marcado urgente | Atende A, depois B; o destaque não autoriza furar fila. |
| ALU-A02 | Direito atendido, B aguardando e Direito retorna | Retorno entra depois de B como nova chegada, sem recuperar posição antiga. |
| ALU-A03 | Dois perfis diferentes na fase 1, cada um inicia espera no próprio spot | Ambos recebem 40 segundos; trajetos e instantes distintos não mudam a duração individual. |
| ALU-A04 | Mesma espera ativa com taxas de quadros diferentes e pausa no meio | Tempo restante equivalente; pausa e trajeto anterior ao spot não consomem espera. |
| ALU-A05 | Sortear vários intervalos com seed conhecida nas fases 1 e 2 | Todos dentro de 5–10 s ou 2–7 s, respectivamente. Validar limites e repetibilidade sem presumir Poisson ou distribuição já aprovada. |
| ALU-A06 | Tempos restantes 3/1/2 s; remover o aluno de 1 s | Novo topo da heap é 2 s; não manter referência removida nem alterar FIFO. |
| ALU-A07 | Reutilizar NPC com outro perfil e novo atendimento | Sem prazo, item, spot ou recompensa herdados da instância anterior. |
| ALU-A08 | Comparar modo normal e Tranquilo com a política de redução de espera aprovada | Queda corresponde a 50% da taxa normal; todos os perfis continuam equivalentes dentro do modo/fase. |
| ALU-A09 | Gerar pedidos de aluno padrão/ENADE | Somente Kit ENADE; nenhuma receita de Medicina/Direito fora de seu escopo. |
| ALU-A10 | Avançar as quatro primeiras fases com os dados de teste | Tolerâncias 40, 30, 23 e 18 s; não aplicar essas reduções novamente a cada NPC. |
| ALU-A11 | NPC em trajeto antes de alcançar seu spot | Não perde paciência nesse trajeto. Ao ocupar o spot inicia uma única contagem; ao andar com a fila não recebe tolerância nova, conforme proposta ALU-14. |
| ALU-A12 | NPC expira; processar atualização durante vários quadros | Um abandono e uma ocorrência de penalidade, não uma por quadro; Aplicar −20 pontos, −5 s da rodada e combo zero uma vez, com piso zero. |

Verificação futura: relógio e RNG controlados, reserva/chegada a spots, escopo por perfil, limites de sorteio, prazo igual entre perfis, pool e atomicidade da saída. Não foram escritos nem executados testes de gameplay nesta revisão.

## Aprovação e próximos passos

DEC-33 aprova o documento de revisão [Spec 4](revisoes/spec-04-proposta-para-aprovacao.md), incluindo escopos, sorteios, limites, relógios e penalidades. Isso encerra a revisão de design da spec 4 com esses parâmetros para teste, sem afirmar implementação ou teste jogável. A próxima revisão é spec 5.

## Esclarecimento de capacidade — DEC-36

Os limites 4/5/6/6 são o total por mapa: somam alunos em trajeto e esperando nos três pontos de entrega. Não são limites por fila. DEC-37: sortear o spawn e atribuir o ponto de entrega mais próximo dele; seguir ao fim da fila desse ponto, sem balanceamento automático pela menor fila.

## Capacidade por fila — DEC-38

Cada um dos três pontos tem uma fila de até cinco alunos, contando espera e reservas de alunos em trajeto. O limite global de 4/5/6/6 alunos continua válido em paralelo: o teto de cinco por fila não autoriza quinze alunos no mapa. Selecionar o ponto com vaga mais próximo do spawn pela distância do caminho navegável; sortear empates. Se a fila mais próxima estiver cheia, usar a próxima mais próxima com vaga. A reserva deve impedir que chegadas simultâneas excedam cinco. Se nenhuma fila tiver vaga, aplicar a pausa de spawn já aprovada, sem acumular chegadas.

## Modificador de ansiedade — DEC-43

Alguns alunos padrão ENADE serão sorteados como ansiosos, com a probabilidade definida por fase no campo `anxiety` de `data/fases.json` (10%, 15%, 20% e 25%, valores de teste). Enquanto ansiosos, gastam paciência a 1,25×: 1,25 segundo de orçamento por segundo ativo de espera. Isso é exceção aprovada à taxa normal, sem mudar a base de paciência do nível. Começa somente no spot de espera; pausa congela e avanço na fila não reinicia o relógio. A ordenação de urgência deve usar o tempo efetivo até abandono, considerando a taxa. Não aplicar o multiplicador aos demais perfis sem decisão adicional.

## Chance de ansiedade aprovada — DEC-44

Nos quatro níveis de dificuldade, sortear ansiedade em cada novo aluno padrão ENADE com probabilidade de 10%/15%/20%/25%, respectivamente. Fazer um único sorteio por aluno e preservar o resultado durante seu atendimento. A condição deve ter identificação visual própria, distinguível do perfil, pedido e urgência. Aplicar taxa 1,25× somente aos selecionados, conforme DEC-43.

## DEC-50 — Distribuição reconciliada para quatro mapas

Esta distribuição substitui a introdução de perfis da tabela inicial de teste, mantendo os demais parâmetros de dificuldade já aprovados.

| Fase | Perfis permitidos | Kits disponíveis |
| --- | --- | --- |
| Biblioteca Central | Medicina, Direito, padrão ENADE | Medicina, Direito, preparação ENADE |
| Parque Esportivo/Praça | Anteriores + Educação Física | Anteriores + energia e antiestresse |
| Espaço Cultural | Anteriores + Artes/Design | Anteriores + cordel e forró (sete kits) |
| Festival | Todos os perfis | Todos os sete kits |

Cada perfil continua restrito ao próprio escopo aprovado. Preservar intervalos de chegada 5–10/2–7/2–5/1,5–4 s, paciência-base 40/30/23/18 s, teto global 4/5/6/6 e limite de cinco por fila. Ansiedade só em alunos padrão ENADE, com chances e taxa já aprovadas.

## DEC-57 — Composição de modo e ansiedade

No Modo Tranquilo, consumir paciência a 0,5×; se aluno padrão ENADE for ansioso, aplicar 1,25× sobre essa taxa, totalizando 0,625×. No modo normal, taxas continuam 1× e 1,25×. Respeitar início de espera no spot, pausa e ordenação por tempo real restante.

## DEC-69 — Evolução temática e bancadas

A distribuição temática da [F04](features/F04-escopo-de-alunos-e-materiais.md) substitui a ampliação cumulativa de DEC-50: Biblioteca Medicina/Direito; Parque Educação Física/ENADE; Cultural Artes/Design/ENADE; Festival todos. Apenas receitas habilitadas desses perfis são sorteadas. Limites 4/5/6/6, paciência 40/30/23/18, intervalos e multiplicadores permanecem iguais.

## Distribuição pela menor ocupação — DEC-90

Com o portal central único de DEC-87/88, a proximidade de DEC-37/38 mandava todos os alunos para a fila central. DEC-90 substitui esse critério: o aluno novo vai para a fila com vaga, rota e menor ocupação (espera + reservas), com empate sorteado pelo RNG da rodada e sem troca de fila depois. Detalhes, causa e evidências em [A10](correcoes/A10-distribuicao-filas.md).
