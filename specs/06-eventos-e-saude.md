# 06 — Ventos, rival veterano e encaminhamento de Saúde

Status: incremento integrado implementado para testes; aceite humano pendente. Consulte [cobertura, parâmetros de teste e limitações](IMPLEMENTACAO_INTEGRADA.md). As decisões posteriores prevalecem sobre os contratos históricos abaixo.

## Objetivo e limites

Como jogador, quero reconhecer alterações no campus e reagir aos obstáculos sem perder a informação necessária para atender. Posso ajudar um colega em estado crítico pelo encaminhamento de Saúde, quando elegível. O escopo inclui vento, rival e essa exceção de saída da fila. Não inclui combate, dano físico, cura instantânea ou um companheiro jogável após o final.

Fontes: GDD-P029–P034, P075–P077, P104, P120, P133; SB15–16, SB23–29, SB39–41 e SB45–50.

## Requisitos

| ID | Contrato verificável |
| --- | --- |
| EVT-01 | Evento de vento usa intervalo/ativação configurados por fase e emite aviso visual de direção com antecedência de 2 segundos de simulação ativa. A rajada não chega sem o aviso correspondente. |
| EVT-02 | DEC-39: a rajada soma empurrão ao movimento do protagonista, respeitando colisões e os limites da área de trabalho. Empurra numa direção e muda para outra após um intervalo, com animação de vento coerente com a direção ativa. Troca apenas a localização dos componentes entre pontos de coleta; preserva componentes nas mesas de montagem, kits prontos e o item carregado. Atualiza a sinalização de cada ponto de coleta. DEC-40: rajada de 6 s, mudança após 3 s para outra direção sorteada, aviso visual 2 s antes de cada mudança e intervalo de 20–30 s entre rajadas. Empurrão leve permite resistir andando contra o vento; magnitude numérica será calibrada. |
| EVT-03 | Pausa congela contagem do aviso e da rajada. Efeitos reduzidos desligam/reduzem partículas e tremor, mas preservam aviso, direção e resultado das trocas. |
| EVT-04 | Rival só atua nas fases em que os dados o habilitam. DEC-41: circula por fora da área de trabalho e troca a localização de componentes nos pontos de coleta, sem alterar montagens, kits prontos ou item carregado. O jogador usa interação pelo balcão, estando ao alcance, para afastá-lo temporariamente; isso substitui a exigência de contato físico. Não restaurar automaticamente trocas anteriores. Frequência, duração do afastamento e cooldown ainda precisam de definição. |
| EVT-05 | Falas durante a fase não desativam o rival. A adesão à celebração ocorre apenas após a conclusão real do Festival. A narrativa sugere introdução jogável nafase 9, mas a distribuição final é configurável. |
| EVT-06 | Encaminhamento só é possível se a ação de Saúde estiver habilitada e o aluno atender às regras de elegibilidade/estado crítico. A presença/participação do perfil de Educação Física deve ser definida por DEC-09. |
| EVT-07 | Encaminhamento válido remove o aluno da fila e da urgência sem contabilizá-lo como abandono; concede pontuação reduzida conforme regra aprovada. Não força um novo pedido nem cria uma fase extra para o aluno. |
| EVT-08 | Sem aluno elegível ou ação habilitada, a fase continua normalmente. Não tornar um aluno crítico artificialmente para exibir a cena SB47. |
| EVT-09 | Trocas, coleta e entrega não duplicam itens nem recompensas quando eventos coincidem; políticas de atomicidade e ordem são registradas em DEC-03/04/10/11. |

## Estados e dados propostos

- Vento: inativo → aviso → rajada → espera. Dados: frequência, direção/regra de sorteio, duração, impulso e conjunto de bancadas elegíveis. Somente a antecedência 2 s é fixada pelo GDD.
- Rival: inativo → buscando bancada → interferindo → afastado/retomando rota; nomes são arquitetura proposta. O evento de afastamento não equivale a vitória do jogador sobre um inimigo.
- Saúde: consulta de elegibilidade → confirmação de encaminhamento → saída registrada. Resultado deve separar atendidos, abandonos e encaminhados para 07/08.

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| EVT-A01 | Vento agendado em relógio controlado | Aviso precede a rajada em 2 s; pausar durante o aviso não consome esse tempo. |
| EVT-A02 | Jogador junto a um sólido durante a rajada | Empurrão respeita colisão; trocas correspondem aos ícones atuais e ao inventário coletado depois. |
| EVT-A03 | Mesmo vento com efeitos completos/reduzidos | Mesmas alterações de gameplay e mesmo aviso essencial; apresentação decorativa reduzida no segundo caso. |
| EVT-A04 | Rival habilitado e caminho válido; interação do calouro pelo balcão, ao alcance, após uma troca | Rival é afastado; a troca anterior permanece até outra alteração válida; cooldown segue dados aprovados. |
| EVT-A05 | Rival desabilitado na fase | Não aparece/não interfere apesar de existir recurso de personagem carregável. |
| EVT-A06 | Aluno elegível crítico e Saúde habilitada; confirmar encaminhar | Retirado uma vez de FIFO/heap; encaminhamento aumenta, abandono não; pontuação reduzida validada por dado aprovado. |
| EVT-A07 | Aluno não crítico ou Saúde desabilitada; confirmar ação | Nenhuma remoção/pontuação; paciência continua de acordo com 04. |
| EVT-A08 | Festival encerrado com falha | Não executar a adesão final do rival nem celebrar vitória; oferecer retry conforme 07/09. |

Verificação: relógio/eventos controlados, cenários de colisão e concorrência; sessão manual para legibilidade sem partículas. DEC-09/10/11 precisam definir as políticas restantes antes da implementação correspondente.

## DEC-39 — Vento direcional e troca restrita à coleta

O usuário aprovou trocar a localização dos componentes apenas nos pontos de coleta, preservando mesas de montagem e kits prontos. Manteve o empurrão no protagonista: uma direção inicial muda para outra depois de um tempo; a animação acompanha a direção do vento. “X” e “Y” designam direções sucessivas, sem decisão de que sejam obrigatoriamente os eixos horizontal e vertical. O empurrão respeita sólidos e mantém o protagonista na área delimitada. O aviso de dois segundos continua previsto no documento.

Ainda definir força, duração da rajada, tempo até a mudança, regra de escolha das direções, frequência por fase e se cada mudança também recebe aviso. Não inventar valores como já aprovados.

## DEC-40 — Configuração inicial de teste do vento

O usuário aprovou rajadas de seis segundos, com uma direção inicial sorteada e mudança para outra direção sorteada após três segundos. Há aviso visual dois segundos antes do início e antes da mudança: aviso inicial fora da rajada; aviso da mudança em t=1 s para alteração em t=3 s; encerramento em t=6 s. A animação de fluxo representa a direção ativa, enquanto o aviso indica a próxima. O intervalo entre o fim de uma rajada e o início da próxima é de 20–30 s. O aviso de início ocorre nos últimos dois segundos desse intervalo, sem reduzir o aviso nem prolongar a rajada.

O empurrão é leve, dificultando deslocar-se contra o vento, mas permitindo resistir com o movimento do jogador; calibrar sua força numérica com a velocidade real do personagem. Esses valores são configuração inicial de teste, não balanceamento definitivo. Não foi definida uma distribuição estatística para o intervalo de 20–30 s. A troca de componentes de DEC-39 permanece; a frequência de trocas dentro de uma rajada ainda precisa de definição. Pausa congela todos os relógios.

## DEC-41 — Rival externo e afastamento por interação

O usuário aprovou a proposta: o rival circula externamente à área de trabalho, troca componentes entre pontos de coleta e preserva montagens e kits prontos. O protagonista o afasta temporariamente usando interação pelo balcão, sem precisar sair de sua área ou encostar no rival. A geometria dos pontos de coleta deve permitir essa atuação externa.

Ainda definir fases em que atua, frequência das interferências, duração do afastamento, alcance e cooldown da interação. Não tratar esses parâmetros como aprovados nem considerar a spec6 inteiramente fechada.

## Proposta de progressão do rival por dificuldade do mapa

Solicitada pelo usuário; valores e regras aprovados em DEC-42 como configuração inicial de teste, sem implementação. Os quatro níveis acompanham as faixas de dificuldade dos alunos, sem definir o total de mapas da campanha.

| Nível | Intervalo sorteado entre tentativas de interferência | Afastamento após interação |
| --- | --- | --- |
| 1 | 20–30 s | 12 s |
| 2 | 15–25 s | 10 s |
| 3 | 12–20 s | 8 s |
| 4 | 10–15 s | 6 s |

Proposta: um único rival ativo; cada ação concluída troca a posição de dois tipos diferentes de componentes entre pontos de coleta, sem afetar o conteúdo das mesas, kits ou item carregado. Sortear intervalos uniformemente. O primeiro intervalo começa no início da rodada. Ao terminar uma tentativa, sortear novo intervalo. Quando afastado, cancelar a tentativa pendente; ao voltar, iniciar novo intervalo completo, sem acumular ações. Deslocamento até o ponto leva tempo e a troca só ocorre quando ele chega, portanto o intervalo não garante trocas nessa frequência exata. Uma interação válida inicia o afastamento; interações repetidas durante esse estado não prorrogam o prazo. Exigir alcance de interação pelo balcão. Pausa congela os tempos.

Esta proposta não altera os valores aprovados do vento nem decide a mecânica de encaminhamento de Saúde.

## DEC-43 — Ansiedade sorteada em alunos padrão ENADE

O usuário definiu sorteio de alguns alunos com ansiedade e especificou para o perfil padrão que fará o ENADE consumo de exaustão acelerado em 1,25×. Aplicar como multiplicador da taxa de consumo do orçamento de paciência, não como desconto inicial ou penalidade de pontos. A base de paciência por nível continua comum aos perfis; ansiedade é uma exceção explícita à taxa normal.

Para um aluno padrão selecionado como ansioso, consumir 1,25 segundo de paciência por segundo ativo de espera. Bases 40/30/23/18 s equivalem a duração real de 32/24/18,4/14,4 s se a condição persistir durante toda a espera. Manter início do relógio na chegada à posição de espera, sem consumo durante a caminhada, sem reset ao avançar na fila e congelamento na pausa. A urgência deve comparar o tempo real restante até abandono, considerando o multiplicador.

A proporção do sorteio usa o campo `anxiety` de `data/fases.json` (10%, 15%, 20% e 25% por fase, valores de teste). Não estender automaticamente o multiplicador aos demais perfis. O encaminhamento de Saúde foi implementado como a ação "acolher", com os parâmetros provisórios de `data/ajustes.json`; ansiedade não autoriza encaminhamento automático.

## DEC-44 — Chances de ansiedade e identificação visual

O usuário aprovou chances de 10%/15%/20%/25% conforme os quatro níveis de dificuldade, aplicadas somente aos alunos padrão ENADE. Sortear uma vez por aluno no nascimento, sem novos sorteios por frame ou mudança de posição na fila. Manter a condição para o atendimento daquele aluno, com consumo 1,25× somente durante espera conforme DEC-43.

Também exigiu apresentação diferente que demonstre ansiedade. Proposta de apresentação: ícone de ansiedade acima do NPC acompanhado por animação de inquietação; manter identificação do perfil, pedido e urgência legíveis. Não depender somente de cor, nem confundir o ícone de condição com o aviso de paciência baixa. Com efeitos reduzidos, manter o ícone e reduzir movimentos decorativos. O estilo visual exato ainda será detalhado; não há novo asset ou implementação produzidos nesta decisão.
