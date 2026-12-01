# Decisões de design: aprovadas, abertas e propostas técnicas

As decisões aprovadas pelo usuário prevalecem sobre os rascunhos e documentos originais. As demais linhas são perguntas ou propostas ainda não aprovadas; não tratar uma recomendação como resposta da equipe. SDD já foi confirmado e não permanece pendente. Os DOCX e seus extratos são preservados como fontes históricas.

| ID | Pergunta / conflito | Encaminhamento proposto | Bloqueia |
| --- | --- | --- | --- |
| DEC-01 | Local da combinação e relação entre equivalência de ingredientes e ordem das etapas. | **Parcialmente resolvida por DEC-18:** montagem em mesa de trabalho; o jogador não combina dentro do inventário. Hash identifica os componentes da mesa. DEC-22/24/27 aprovaram autocraft, receita completa e ausência de etapas intermediárias; DAG/Kahn está em reconciliação DEC-28 e os resíduos de interação seguem DEC-25. | Spec02/03, detalhes do primeiro ciclo de receita. |
| DEC-02 | Consequências da entrega errada. | **Resolvida em parte por DEC-24:** perde combo e pontos, sem concluir o pedido. DEC-33 resolveu valor/destino: −10 pontos, combo zero, kit mantido e piso zero. Preservar FIFO e não inventar número de pontos. | Balanceamento e tratamento final do erro. |
| DEC-03 | Se dois jogadores disputam o mesmo recurso, quem vence? Como acessam a mesma mesa? | **Transporte unitário definido em DEC-18; prioridade da disputa aprovada em DEC-21:** primeiro acionamento entre jogadores dentro do alcance de interação. Proximidade define elegibilidade, não preferência pelo mais próximo. Empate exato além da precisão do registro ainda precisa de fallback determinístico; não foi aprovada prioridade fixa de P1. Acesso compartilhado às duas mesas foi aprovado em DEC-24. | Refinamento de concorrência e cooperação; regra principal de disputa resolvida. |
| DEC-04 | Em t=limite de tempo ou paciência, entrega e expiração chegam juntas: qual precedência? | DEC-33 aprovou: entrega validada somente antes do prazo e fechamento; no instante exato do prazo individual já expirou. | Teste de fronteira e resultado. |
| DEC-05 | Ao atingir a meta de pontos, a rodada termina imediatamente ou segue até o cronômetro? Como termina no Modo Tranquilo sem limite? | Definir gatilho de encerramento por modo; não deixar a fase tranquila sem caminho de conclusão. | Spec07 e acessibilidade. |
| DEC-06 | Quais limiares de estrelas/desbloqueio e parâmetros λ, k, tempo, receitas, ventos e rival por fase? | Recursos DadosFase validados; não derivar valores a partir de falas. Nunca exigir 3 estrelas por padrão no Festival. | Balanceamento de cada fase. |
| DEC-07 | O que é obstáculo sólido versus célula transitável de custo maior? Grid usa 4 ou 8 vizinhos? Diagonais cortam cantos? | Diferenciar bloqueio de custo ponderado e usar a mesma política no A* próprio/oráculo. Fixar geometria antes de produzir mapas finais. | Spec05. |
| DEC-08 | Caminho inacessível, destino ocupado e invalidade do cache após mudança de mapa: como o NPC espera/replaneja? | Estado explícito de espera/replanejamento e invalidação por versão do grid. Não teletransportar nem atravessar sólidos como fallback. | IA integrada. |
| DEC-09 | Raio/condição do aluno de Educação Física, definição do vermelho, destino visual e pontos reduzidos no encaminhamento? | Perfil/regra de fase declarativos. Encaminhar não equivale a abandono e não altera arbitrariamente os demais alunos. | Spec06. |
| DEC-10 | Vento troca somente o item fornecido ou move a bancada física? Como interage com uma coleta simultânea? | Interpretar as fontes como troca dos materiais/itens entre bancadas, mantendo sinalização atualizada; revisar alcance, duração e atomicidade. | Evento de vento. |
| DEC-11 | Empurrão do rival: duração, cooldown, caminho posterior e quais fases o habilitam? | Duração/cooldown por dado; SB39–42 é proposta de estreia na fase 9, não restrição definitiva de código. | Rival/conteúdo. |
| DEC-12 | Como preservar melhor resultado, combinar saves antigos, lidar com arquivo corrompido e salvar opções? | Save versionado em user:// via ConfigFile; preservar conquistas em retry e nunca afirmar avanço sem gravação bem-sucedida. Política de recuperação deve ser revisada. | Persistência final. |
| DEC-13 | Associação das receitas culturais às fichas e obras do acervo. | DEC-27 eliminou etapas intermediárias; receitas permanecem diretas. Fichas precisam de fontes reais e associação explícita, sem inventar obras. Trio de Forró usa Sanfona + Zabumba e não cria três NPCs. | Conteúdo e revisão das fichas. |
| DEC-14 | Versão Godot, hardware de laboratório, carga de referência e métricas de 60 FPS? | Fixar versão e máquina reais antes de usar performance como aceite.640×360 é o alvo do jogo, não a resolução dos PNGs de fundo. | Spec10. |
| DEC-15 | Quais aparências são jogáveis e como manter a escolha? | **Resolvida na spec 1 por DEC-21:** menino e menina; P1 escolhe e P2 usa a aparência restante, sem repetição no cooperativo. Preservar aparência nas fases, save e diálogos. A galeria de 16 personagens não é o seletor de protagonistas. Nome/curso/biografia não foram fixados por essa escolha. | Seleção de aparência definida; implementação e integração ao save pendentes. |
| DEC-16 | Como funcionam abas de opções, remapeamento conflitante e gamepads dos dois jogadores? | **Base aprovada em DEC-21:** P1 no WASD, P2 nas setas e suporte a gamepads. Associação detalhada de dispositivos, telas de opções e conflitos de remapeamento continuam para a spec 08; manter canais isolados e confirmar/cancelar acessíveis. | Refinamento de acessibilidade/cooperação; controles-base resolvidos. |
| DEC-17 | Fontes afirmam que conversa de missão/prólogo prepara o jogador; o gameplay é interrompido por falas breves? | Diretriz narrativa já resolve: diálogos iniciais fora do cronômetro; reações durante a rodada não pausam nem cobrem HUD. | Resolvido pela narrativa; implementar essa política. |
| DEC-18 | Quantos itens o jogador carrega e onde monta o kit? | **Aprovada pelo usuário:** um item por jogador; componentes depositados um por vez na mesa de trabalho; combinação gera um kit novo na mesa; jogador retira e entrega ao aluno NPC. Substitui pilha de três itens. | Regra central resolvida; implementação não iniciada. |
| DEC-19 | Capacidade, retirada e cooperação nas mesas. | **Resolvida nos pontos centrais por DEC-22/24:** autocraft; mesa comporta receita completa; retirada seletiva por UI ao aproximar; duas mesas no cooperativo, acessíveis aos dois jogadores. Resíduos em DEC-25. | Implementação futura e refinamentos pontuais. |
| DEC-20 | Como cumprir a exigência acadêmica de pilha após o inventário deixar de empilhar três itens? | **Resolvida em DEC-91** (pilha de telas). Registro original: O transporte unitário aprovado prevalece para gameplay. Revisar a aplicação demonstrável de pilha com a equipe; não inventar um histórico de desfazer nem mudar a capacidade da mesa para forçar esse requisito. | Aceite acadêmico da estrutura pilha, não a decisão de transporte unitário. |
| DEC-21 | Quais escolhas fecham o design da spec 1? | **Aprovadas pelo usuário:** WASD para P1, setas para P2 e suporte a gamepads; jogadores bloqueiam um ao outro; menino/menina sem repetição no cooperativo, P2 usa a aparência restante após P1; primeiro acionamento entre jogadores ao alcance ganha disputa de item/kit. | Spec 1 revisada e fechada nestes pontos; implementação não iniciada. |
| DEC-22 | A montagem precisa de ação adicional? | **Aprovado:** ao reunir na mesa os componentes corretos da receita, ocorre autocraft e aparece um kit pronto para retirar. Não exigir outro acionamento. Capacidade das mesas será definida a partir do catálogo, não automaticamente fixada em dois. | Gatilho resolvido; catálogo e demais detalhes seguem DEC-19. |
| DEC-23 | Para quem servem os três novos componentes generalistas? | **Aprovado:** alunos padrão em preparação para o ENADE. DEC-24 posteriormente confirmou Guia de Preparação para o ENADE e a receita Bolsa + Bloco + Guia. | Destinação e receita resolvidas por DEC-24. |
| DEC-24 | Receita ENADE, capacidade, retirada, duas mesas e entrega errada. | **Aprovado:** Bolsa + Bloco + Guia de Preparação para o ENADE formam o kit; cada mesa comporta a receita toda; ao aproximar, UI exibe itens da bancada para selecionar e retirar; cooperativo tem duas mesas utilizáveis pelos dois; entrega errada perde combo e pontos. | Políticas centrais registradas; não implica código implementado. |
| DEC-25 | Refinamentos residuais da spec 2. | Penalidades e destino do kit resolvidos em DEC-33; depósito incompatível resolvido em DEC-27. Restam descarte/reversão de kit e controles/layout/pausa do painel para revisão posterior. | Detalhes de interação e spec 08. |
| DEC-26 | A estação de montagem deve representar um kit específico? | **Aprovado:** estação generalista, reutilizável para vários kits. Arte base vazia e neutra; componentes e resultado aparecem em sprites separados conforme a receita. Três variações de bancada são cosméticas, sem capacidades ou receitas exclusivas. | Revisão dos assets de montagem e integração visual futura. |
| DEC-27 | Regras das receitas e depósitos na spec 3. | **Aprovadas:** ordem livre, formação direta sem intermediários e recusa de componentes incompatíveis após o primeiro depósito. Catálogo inicial de sete receitas posteriormente aprovado em DEC-29. | Regras e catálogo inicial definidos; implementação pendente. |
| DEC-28 | Como conciliar a exigência original de DAG/Kahn com a montagem direta aprovada? | **Aberto:** revisar aplicação acadêmica sem inventar etapas jogáveis ou intermediários. Não tratar a exigência como cumprida nem removida automaticamente. | Aceite acadêmico; não reabre o gameplay direto aprovado. |
| DEC-29 | Quais receitas compõem o catálogo inicial? | **Aprovadas pelo usuário:** Medicina, Direito, Combo Energia, Antiestresse, Varal de Cordel, Trio de Forró e Preparação para o ENADE, com as combinações da spec 03. | Revisão de design da spec 3 concluída; código e validação futura pendentes, DAG/Kahn em DEC-28. |
| DEC-30 | Chegadas, escopo e paciência na spec 4. | **Definidos pelo usuário:** dificuldade por fase; fase 1 com perfis X/Y e chegadas de 5–10 s; fase 2 X/Y/W de 2–7 s; pedidos só do escopo do perfil; mesma paciência por fase iniciada no spot. | Perfis reais e demais fases a preencher. |
| DEC-31 | Valores de teste e consequências do abandono. | **Teste solicitado:** paciência 40/30/23/18 s nas quatro primeiras fases, interpretação de reduções sucessivas 10/7/5. Abandono perde tempo, pontos e combo. DEC-33 aprovou abandono com −5 s do cronômetro da rodada, −20 pontos e combo zero. | Esclarecer relógio/penalidades e validar balanceamento. |
| DEC-32 | Que sorteio respeita os limites de chegada? | Usuário definiu intervalos limitados; sorteio uniforme aprovado em DEC-33. Revisar o Poisson exponencial do GDD antes de implementá-lo, pois não possui esses limites por si só. | Distribuição e reconciliação da descrição matemática original. |
| DEC-33 | Aprovação do restante da spec 4 e passagem à 5. | **Aprovado integralmente:** documento revisoes/spec-04-proposta-para-aprovacao.md, pools cumulativos, intervalos uniformes, fila 4/5/6/6, prazos 40/30/23/18 s, abandono −20 pontos/−5 s/combo zero, erro −10 pontos/combo zero/kit mantido, pisos zero e expiração no prazo exato. | Design da spec 4 aprovado; parâmetros ainda sujeitos a teste jogável. |
| DEC-34 | Spawns, três spots e rota dos alunos. | **Parcialmente definido:** nascer fora da câmera em spawn pré-definido sorteado e caminhar ao fim da fila do spot destinado; parte do trajeto visível. DEC-35 confirmou três pontos de entrega, cada um com fila própria; distribuição e capacidade por fila continuam pendentes. Rival ainda precisa ser explicado/revisado na spec6. | Concluir organização dos spots antes de fechar spec5. |

As decisões podem ser registradas como pequenos ADRs com contexto, escolha, consequência e requisitos afetados. O primeiro planejamento pode resolver DEC-01,02,04,05 e os dados mínimos da fase 1; as demais não impedem revisar o núcleo individual.

## DEC-18 — Transporte unitario e montagem na mesa (aprovada)

**Fonte:** decisão explícita do usuário nesta conversa de revisão das specs. O usuário definiu inventário com capacidade um e uma sequência semelhante à montagem de pratos de Overcooked, aplicada à criação de kits para alunos.

**Escolha:** cada jogador busca e transporta um componente por vez. Deposita o primeiro componente na mesa, busca o próximo e deposita na mesma mesa. A montagem cria um novo item/kit, que precisa ser retirado da mesa para entrega ao aluno solicitante. O kit ocupa o único espaço de transporte.

**Consequências:** atualizar specs 01/02/03/08/09/10, roadmap e rastreabilidade; os componentes depositados persistem no estado da mesa. Nem o inventário nem o balcão são estações de combinação. A capacidade da mesa é uma regra independente da capacidade de transporte.

**Não decidido nesta escolha:** acionamento ou duração da montagem, capacidade da mesa, descarte de kit, remoção de componentes depositados, combinações inválidas, uso compartilhado da mesa e desempates simultâneos. A decisão posterior DEC-21 resolveu a prioridade de disputa de item/kit; acesso à mesa e empate exato continuam em DEC-03/19. Balanceamento e entrega errada continuam em DEC-02/06.

**Conflito preservado:** as fontes históricas GDD e SB13/SB37 descrevem três espaços e LIFO. A nova escolha do usuário substitui essa mecânica; a aplicação acadêmica de pilha continua aberta em DEC-20. Não alterar as transcrições para fazer parecer que a regra nova já estava nos originais.

**Escopo desta revisão:** somente documentação. Nenhuma implementação ou envio ao GitHub autorizado por esta decisão.

## DEC-21 — Fechamento de design da spec 1 (aprovada)

**Fonte:** confirmações explícitas do usuário na conversa de revisão, imediatamente antes de solicitar a passagem à spec 2. Não atribuir uma data arbitrária às falas.

**Escolhas aprovadas:**

- Manter P1 no WASD e P2 nas setas, com suporte a gamepads.
- Um jogador bloqueia o outro; não atravessam seus corpos.
- Oferecer menino e menina como protagonistas. No cooperativo, P1 escolhe e P2 usa a aparência que sobrar; não repetir aparência. Preservar a seleção nas fases, no save e nas falas.
- Na disputa de um mesmo item/kit, considerar apenas jogadores dentro do alcance de interação e atender primeiro quem acionou primeiro entre eles. A interpretação de proximidade como alcance foi apresentada ao usuário antes de ele seguir para a próxima spec; não substituir isso por uma prioridade não aprovada do jogador mais próximo.

**Estado:** o usuário encerrou a discussão de design da spec 1 e pediu passagem direta à spec 2. Isso não significa implementação ou aceite executado; os cenários da spec 1 continuam como verificações futuras.

**Detalhes técnicos preservados para refinamento:** precisão temporal e fallback determinístico em empate exato; associação de dispositivos e remapeamento na spec 08; geometria do grid na spec 05. Nenhuma regra de empate favorecendo P1 foi escolhida. Posteriormente, DEC-22/24 aprovaram autocraft, capacidade da receita e duas mesas compartilhadas; detalhes residuais seguem DEC-25/spec 2.

**Limites:** somente documentação; nenhum código, teste de gameplay, commit ou envio ao GitHub foi autorizado por este fechamento.

## DEC-22 — Autocraft na mesa (aprovada)

O usuário definiu: ao juntar os itens corretos na mesa, eles são combinados automaticamente e viram um kit. Essa decisão resolve o acionamento: não há botão extra de montagem. O kit continua na mesa e precisa ser retirado com o único espaço do jogador livre. Não se definiu barra de processamento, tempo numérico ou minijogo de montagem. Capacidade e catálogo continuam em revisão; as seis combinações exemplificadas no GDD usam dois componentes, enquanto receitas avançadas por etapas não possuem catálogo concreto.

## DEC-23 — Componentes dos alunos padrão e ENADE (aprovada em parte)

O usuário solicitou três componentes generalistas e aceitou sua destinação aos alunos padrão: Bolsa reutilizável, Bloco de anotações e Guia do Festival. Depois especificou que esses alunos estarão se preparando para o ENADE e autorizou a produção dos assets faltantes.

Naquele momento a receita Bolsa + Bloco + Guia era proposta; a aprovação posterior em DEC-24 confirmou o Kit de Preparação para o ENADE e a adaptação do guia. O título Kit de Boas-vindas não é o resultado atual. Não usar logotipo oficial ou apresentar material como aprovado por órgão público.

Esta autorização cria arte e atualiza especificações; não autoriza implementação do gameplay nem envio ao GitHub. Os documentos originais permanecem preservados.

## DEC-24 — Receita ENADE e regras da bancada (aprovadas)

O usuário respondeu aos cinco pontos da revisão da spec 2:

1. Confirmou Bolsa reutilizável + Bloco de anotações + Guia de Preparação para o ENADE como receita do Kit de Preparação para o ENADE. O guia passa a esse contexto; a arte anterior é preservada como revisão.
2. A mesa comporta todos os componentes da receita. Interpretação operacional registrada: uma receita completa por montagem, não estoque ilimitado ou várias receitas simultâneas. O catálogo atual exige ao menos três componentes para o kit ENADE; a capacidade deve acompanhar receitas aprovadas futuras.
3. Ao chegar à bancada, aparece uma interface de inventário com os itens nela contidos. O jogador seleciona o item para retirar, respeitando alcance e seu único espaço de transporte. A seleção não é descarte nem destruição do componente.
4. Os dois jogadores podem contribuir na mesma mesa. No cooperativo existem duas mesas físicas, sem exclusividade de P1/P2. A prioridade de disputa já definida em DEC-21 continua válida.
5. Entrega errada perde combo e pontos, sem concluir o pedido. O número de pontos e o destino do kit errado não foram definidos nessa resposta.

Também foi solicitada a um agente produção de pelo menos três assets para a estação de montagem. Os estados visuais não criam tempo de processamento: vazio, com componente parcial e com kit pronto podem ser usados sem contrariar o autocraft.

## DEC-25 — Refinamentos ainda abertos da spec 2

- Valor de pontos perdido por tentativa inválida e política se o saldo não for suficiente.
- Se um kit errado continua com o jogador ou é consumido; descarte e eventual reversão de um kit pronto.
- Depósito incompatível posteriormente resolvido em DEC-27: recusar sem consumir. A retirada seletiva de itens da mesa já foi aprovada.
- Layout e navegação da UI da bancada com dois jogadores; comportamento do relógio ao exibir o painel. Nenhuma tecla extra, pausa global ou interface compartilhada obrigatória foi aprovada.

Não há gameplay implementado por esta revisão. DOCX e extratos históricos continuam intactos; nenhum envio ao GitHub autorizado.

## DEC-26 — Montagem generalista (aprovada)

O usuário esclareceu que existem vários itens/kits construíveis, portanto a estação precisa ser generalista. O catálogo determina o que será combinado e qual resultado aparece; o desenho da mesa não deve incluir permanentemente um kit ENADE ou ingredientes de uma receita específica.

A produção de arte foi ajustada para três variações neutras de bancada, todas com superfície vazia. Componentes e kits já possuem PNGs individuais e devem ser sobrepostos em nós separados. As variações são visuais, não níveis de capacidade, velocidade, curso ou novas regras. Os três estados ilustrativos anteriores permanecem como revisão de arte, não como estações exclusivas a implementar.

## DEC-27 — Receitas diretas e filtro de componentes (aprovada)

Na revisão da spec 3, o usuário solicitou recomendação de kits com os assets disponíveis, respondeu que a ordem não importa, eliminou etapas intermediárias e determinou que, após o primeiro item, a mesa aceite somente componentes que contribuam para finalizar um kit válido.

A combinação é direta e automática ao completar a receita, sem preparo ou resultado intermediário. O filtro deve considerar todas as receitas compatíveis com o conteúdo acumulado. No kit ENADE de três ingredientes, um segundo componente compatível é aceito mesmo que ainda falte o terceiro. Componente recusado permanece com o jogador.

As sete combinações foram inicialmente recomendadas e depois ratificadas pelo usuário em DEC-29. Não criar novos kits ou reinterpretar qualquer mistura como receita válida. Receitas posteriores com ingredientes compartilhados precisam manter as alternativas válidas; a ordem de cadastro não escolhe o kit.

## DEC-28 — Exigência de DAG/Kahn a reconciliar

O GDD original pede DAG de receitas, ordenação de Kahn e receitas por etapas. DEC-27 elimina as etapas/intermediários de gameplay. O documento original continua preservado, mas não se deve implementar preparo oculto ou exigir ações extras apenas para manter a descrição anterior. A aplicação acadêmica dos algoritmos precisa de revisão explícita; não declarar esse requisito concluído nem removido. As demais estruturas, incluindo hash, continuam nas specs pertinentes.

## DEC-29 — Catálogo inicial aprovado e passagem à spec 4

O usuário confirmou: “Ok, podemos seguir com esses kits; Sim, dale”. As sete receitas apresentadas na spec 3 e no catálogo ficam aprovadas como conjunto inicial. Mantêm-se ordem livre, montagem direta automática e filtro de ingredientes compatíveis, sem etapas intermediárias.

Essa aprovação encerra a revisão de design da spec 3 nesses pontos e permite seguir à spec 4. Não significa implementação, testes executados, remoção de exigência acadêmica ou envio ao GitHub. A reconciliação de DAG/Kahn continua em DEC-28; as pendências de penalidade/destino do kit errado da spec 2 continuam em DEC-25.

## DEC-30 — Chegadas, escopo e espera por fase

O usuário pediu chegada aleatória e aumento da dificuldade por fase. Exemplificou fase 1 com dois tipos X/Y e seus kits, intervalos de5–10s; fase 2 acrescenta W e seus kits, intervalos de2–7s. X/Y/W ainda precisam ser mapeados para perfis concretos. Cada perfil pede exclusivamente receitas do seu escopo, incluindo alunos padrão apenas no escopo ENADE.

A tolerância é igual para todos os perfis da fase e começa quando o NPC chega ao spot certo. Interpretação operacional registrada na spec 4: spot individual de espera, sem gasto no trajeto anterior. Não dar menos segundos a Medicina com base na regra antiga. Não confundir chegada aleatória, duração da espera e duração da rodada.

## DEC-31 — Teste de paciência e abandono

O usuário sugeriu testar40s e diminuir10,7e5nas próximas fases. Interpretação registrada: fase1=40s, fase2=30s, fase3=23s, fase4=18s. Esses valores são de teste e se referem à paciência do NPC segundo o contexto da discussão; não fecham o balanceamento nem definem a duração da rodada. Outras fases não recebem redução extrapolada.

O abandono deve causar perda de tempo, pontos e combo. Ainda falta esclarecer se perder tempo significa desconto direto no cronômetro da rodada ou apenas o tempo de preparação gasto; também faltam quantidades das penalidades. Não inventar uma subtração de segundos ou pontos. Outras pendências: limites de alunos/spots, chegada inicial e interação com fila cheia; perfis e receitas habilitados por fase; fronteira entrega/expiração em DEC-04.

## DEC-32 — Sorteio limitado versus Poisson original

Os limites de5–10s/2–7s substituem a proposta anterior de intervalos exponenciais sem limite. Não chamar um sorteio uniforme, truncado ou limitado de processo de Poisson sem revisão técnica. A distribuição uniforme dentro dos limites é uma recomendação de implementação, ainda não uma escolha explícita do usuário. Preservar GDD como fonte histórica e registrar a conciliação necessária se sua fórmula for exigida na avaliação.

## DEC-33 — Spec 4 aprovada e passagem à spec 5

O usuário respondeu “Pode seguir assim, vamos para 5” à proposta completa. O documento [Spec 4 — proposta aprovada](revisoes/spec-04-proposta-para-aprovacao.md) passa a ser decisão de design.

Inclui perfis/pedidos cumulativos nos quatro primeiros níveis de teste, sorteios uniformes e iguais dentro de cada conjunto, primeiro aluno no início da rodada, reserva de spot e limite de fila (4/5/6/6), sem spawns acumulados; paciência igual por fase (40/30/23/18s) iniciada no primeiro spot, sem reset ao avançar fila; entrega apenas antes do prazo, com expiração no instante exato.

Abandono desconta20pontos e5s da rodada e zera combo. Entrega errada desconta10pontos e zera combo, sem desconto de tempo ou consumo do kit. Pontos/tempo não ficam negativos; materiais e kits são reaproveitáveis após abandono. Cada evento cobra uma vez. Isso resolve as pendências de penalidade e preservação do kit da spec2, sem resolver descarte/reversão ou controles/layout de UI ainda não discutidos.

Não altera o total da campanha nem define sua distribuição por mapas, duração de rodada, metas ou estrelas; isso fica na spec7. Não implementa código, executa gameplay ou autoriza envio ao GitHub.

## DEC-34 — Caminhada de chegada e organização de spots (parcial)

O usuário definiu três spots em cada mapa; aluno nasce fora da visão, em um entre vários spawns fixos escolhidos aleatoriamente, e caminha ao fim da fila do spot destinado. Parte da caminhada será visível. Prevê sincronização para não haver bloqueios no fluxo normal.

Atualização DEC-35: são três locais de entrega com filas separadas. Não substituir ou multiplicar as capacidades já aprovadas na spec4 nem concluir a distribuição entre spots sem nova decisão. O comportamento do rival não foi compreendido/aprovado nesta resposta e será esclarecido na spec6.

Não se confirmou movimento diagonal dos NPCs nem como protagonistas colidem com eles. A validação de rotas continua necessária, sem introduzir uma mecânica de bloqueio deliberado. Não houve implementação ou envio ao GitHub.

## DEC-35 — Três pontos de entrega com filas independentes

O usuário confirmou três pontos de entrega de kits em cada mapa. Cada ponto tem uma única fila própria: três filas independentes no total. O jogador atende a cabeça da fila do ponto escolhido, sem uma ordem FIFO global entre pontos. Esses pontos não se confundem com as duas mesas de montagem do cooperativo.

A definição não autoriza multiplicar o limite de NPCs nem a frequência global de chegadas. Manter provisoriamente os limites totais aprovados de 4/5/6/6 alunos entrando ou esperando. Confirmar se permanecerão totais do mapa ou passarão a valer por fila; definir depois como cada aluno escolhe seu ponto de destino.

## DEC-36 — Capacidade global, oito direções e áreas separadas

O usuário confirmou que o limite de alunos é total do mapa, somando chegada e espera nos três pontos (4/5/6/6 conforme nível). Aprovou movimento dos NPCs nas oito direções. Definiu que o protagonista fica dentro de uma área delimitada de trabalho (“caixa”), enquanto os NPCs circulam por fora; os pontos de entrega conectam o atendimento entre essas áreas. Geometria e dimensões serão detalhadas nos mapas.

A escolha do ponto de entrega por NPC ainda não foi aprovada: o usuário pediu uma explicação. Não assumir sorteio, menor fila ou ponto mais próximo como decisão. Regra de diagonais em cantos sólidos continua pendente.

## DEC-37 — Fila mais próxima do spawn sorteado

O usuário definiu variação de destino vinculada ao nascimento: sortear um spawn fixo válido e encaminhar o NPC à fila do ponto de entrega mais próximo desse spawn. Não sortear livremente uma fila distante nem priorizar a menor fila. O aluno caminha até o fim da fila atribuída. Métrica de proximidade e desempate ainda não especificados; proposta técnica é distância navegável e sorteio entre empates.

## DEC-38 — Distância navegável, desempate e cinco vagas por fila

O usuário aprovou proximidade pelo comprimento do caminho navegável e sorteio em empate. Acrescentou limite de cinco pessoas por fila e redirecionamento para outra quando cheia. Aplicar a regra de proximidade às filas com vaga: escolher a mais próxima disponível. Contar alunos em trajeto com vaga reservada, conforme política de reservas já aprovada, para impedir sobrelotação. Manter também o limite global por mapa de DEC-36; não interpretar cinco por fila como autorização para quinze NPCs.

## DEC-39 — Vento com direção variável e animação

Aprovada a proposta de trocar somente componentes entre pontos de coleta, sem alterar itens das mesas de montagem nem kits prontos. O usuário manteve empurrão no jogador, numa direção e depois em outra após um intervalo, acompanhado por animação de vento. Preservar colisões e limites da área de trabalho. Direções concretas, força, tempos, frequência e aviso por mudança ainda pendentes na spec6.

## DEC-40 — Valores iniciais do vento aprovados

Aprovada a proposta de teste: rajada de 6 s, mudança para outra direção sorteada após 3 s, aviso visual 2 s antes de cada mudança, empurrão leve que permite resistir e intervalo de 20–30 s entre rajadas. O aviso inicial também mantém os 2 s previstos no GDD. Força numérica depende de calibração; valores são iniciais de teste. Frequência das trocas de componentes dentro da rajada ainda não definida.

## DEC-41 — Comportamento central do rival aprovado

Aprovado rival circulando por fora da área do protagonista, trocando a localização de componentes somente nos pontos de coleta, preservando montagem e kits prontos. O jogador pode afastá-lo temporariamente por interação pelo balcão. Substitui contato físico previsto no GDD. Parâmetros e fases de atuação ainda pendentes na spec6.

## DEC-42 — Progressão do rival aprovada

Aprovada configuração de teste em quatro faixas de dificuldade: intervalos 20–30/15–25/12–20/10–15 s e afastamento 12/10/8/6 s. Um rival, troca de dois componentes por ação, intervalos uniformes, sem acúmulo de interferências, retorno após afastamento seguido de novo intervalo completo, conforme proposta na spec6. Não define quantidade de mapas da campanha.

## DEC-43 — Ansiedade em alunos padrão ENADE

O usuário definiu sorteio de alguns alunos e ansiedade para alunos padrão que farão a prova, acelerando exaustão em 1,25×. Registrar consumo de paciência a 1,25× para os ENADE selecionados, sem encurtar o orçamento duas vezes. Proporção do sorteio ainda pendente. Não estender o multiplicador a outros perfis nem concluir encaminhamento de Saúde sem nova definição.

## DEC-44 — Probabilidade e apresentação da ansiedade

Aprovadas chances de 10%/15%/20%/25% nos quatro níveis de dificuldade para alunos padrão ENADE. O usuário exigiu apresentação diferente para demonstrar ansiedade. Ícone e animação de inquietação são proposta visual para atender ao requisito; arte exata ainda não definida. Manter estado sorteado uma vez por aluno e preservar legibilidade de pedido e urgência. Não foram produzidos assets ou código nesta revisão.

## DEC-45 — Campanha de quatro fases aprovada

Aprovada a redução das dez fases originais para quatro: Biblioteca Central (introdução), Parque Esportivo/Praça (mais receitas), Espaço Cultural (receitas culturais e interferências mais frequentes) e Festival (todos os perfis e kits, incluindo ENADE). A dificuldade acompanha os quatro níveis já definidos. Reconciliar a distribuição anterior de perfis da spec4 com o conteúdo cultural na fase três; redistribuir os storyboards sem inventar novas fases. Demais regras da spec7 ainda pendentes.

## DEC-46 — Vitória por meta e pin de conclusão

Aprovadas fases com tempo e meta de pontos. Atingir a meta garante aprovação da tentativa, mas a rodada continua até o tempo acabar. Ao término, aprovação libera a próxima fase; abaixo da meta sem tê-la atingido, repetir. O usuário substituiu estrelas por medalha/botton/pin com dois estados: vazio e preenchido ao passar. Não criar três graduações. Valores de tempo/meta e arte ainda pendentes.

## DEC-47 — Balanceamento inicial de rodada aprovado

Biblioteca: 180 s/500 pontos; Parque-Praça: 180 s/700; Espaço Cultural: 180 s/900; Festival: 240 s/1200. Base de entrega correta: 100 pontos antes dos bônus de combo e paciência. Aprovado como configuração inicial de teste, sem fixar gorjeta ou detalhes restantes do combo.

## DEC-48 — Combo limitado a 15%

Aprovado combo de +1 ponto percentual a cada acerto para a próxima entrega, limitado a +15%. Substitui coeficiente 0,1 do GDD e proposta de teto 50%. Aprovados bônus proporcional de paciência até 20 pontos e arredondamento da pontuação por entrega ao inteiro mais próximo. Erro/abandono zeram combo conforme regras existentes.

## DEC-49 — Política de salvamento aprovada

Salvar automaticamente ao concluir fase; guardar pins, fases liberadas e melhor pontuação. Repetição não apaga conquistas nem reduz recordes. Ao sair durante rodada, reiniciar essa fase desde o começo ao voltar; não persistir estado parcial. Recuperação de save inválido e erro de escrita ainda pendentes.

## DEC-50 — Elenco e receitas das quatro fases

Aprovada distribuição cumulativa: Biblioteca com Medicina/Direito/padrão ENADE (três kits); Parque-Praça acrescenta Educação Física (cinco kits); Cultural acrescenta Artes/Design (sete kits); Festival reúne todos. Manter restrição de pedidos por perfil e os demais parâmetros aprovados. Substitui somente a distribuição inicial de perfis/receitas da spec4.

## DEC-51 — Modo Tranquilo aprovado

Manter Modo Tranquilo sem limite de tempo, com término ao alcançar a meta de pontos. Progresso, pins e recordes separados do modo normal; aplicar salvamento por modo. Sem cronômetro de rodada para descontar no abandono, mantendo penalidades de pontos/combo e paciência dos alunos.

## DEC-52 — Backup e repetição de gravação aprovados

Manter backup do último save válido; recuperar e avisar quando o principal estiver corrompido. Em erro de escrita, preservar progresso da sessão e oferecer nova tentativa de salvar, sem declarar persistência bem-sucedida. Caso de ambos os arquivos inválidos ainda pendente.

## DEC-53 — HUD aprovado

Aprovada organização proposta na spec8: tempo/“Sem limite” à esquerda, pontos/meta ao centro, combo percentual à direita; item junto de cada jogador; pedido, paciência e ansiedade nos alunos; conteúdo/kit nas mesas e seleção por aproximação. Pins no mapa e resultado.

## DEC-54 — Controles da interface das mesas aprovados

Interface abre/fecha por proximidade, sem pausar. Toque curto em interação avança seleção; segurar confirma retirada. Mostrar mesa/jogador; retirada exige mãos livres. Mãos ocupadas permitem depositar componente compatível. Limiar da pressão ainda será calibrado; evitar duas ações na mesma entrada.

## DEC-55 — Acessibilidade e opções aprovadas

Aprovadas escalas 100/125/150%, ícones além de cores, paleta alternativa para daltonismo, efeitos reduzidos sem perda de avisos e remapeamento com aviso de conflito. Salvar configurações automaticamente e compartilhá-las entre os modos, mantendo progresso separado.

## DEC-56 — Direção de áudio aprovada

Aprovados volumes de música/efeitos/falas separados; trilha instrumental de forró/baião adaptada à ocupação das filas; sons distintos por ação/evento; equivalentes visuais dos avisos; legendas em falas; música reduzida e sons da partida interrompidos na pausa. Preferências salvas automaticamente. Produção e parâmetros de mixagem ainda não executados.

## DEC-57 — Paciência reduzida no Tranquilo aprovada

Aprovado consumo de paciência 50% mais lento no Modo Tranquilo, preservando multiplicador de ansiedade sobre a taxa reduzida. Taxas finais: normal 1×, normal ansioso 1,25×, tranquilo 0,5×, tranquilo ansioso 0,625×. Mantidos encerramento por meta e progresso separado por modo.

## DEC-58 — Arco narrativo aprovado

Aprovado prólogo e arco Biblioteca (aprender), Parque/Praça (confiança), Cultural (orientar colegas), Festival (pertencimento e reconciliação do rival após vitória). Introdução e encerramento sem cronômetro, puláveis, com variantes para dupla no cooperativo. Estrutura acompanha quatro fases, não as dez originais.

## DEC-59 — Unificação de pin e ficha cultural

O usuário definiu que a ficha é o próprio pin/medalha/botton. Não manter duas categorias de colecionáveis. Preservar estados vazio/preenchido e aquisição por conclusão da fase; o álbum pode apresentar o conteúdo cultural desse mesmo item. Associação dos cinco temas propostos aos quatro pins de fase ainda em definição. Substitui desbloqueios antigos de ficha por receita quando conflitantes.

## DEC-60 — Quatro pins culturais aprovados

Aprovada recomendação de quatro pins, um por fase, unindo cordel e xilogravura na mesma ficha. Outros temas: renda de bilro, forró e papel cultural da Unifor. Associação de cada tema a cada fase ainda precisa de confirmação.

## DEC-61 — Distribuição dos pins aprovada

Biblioteca: cordel e xilogravura; Parque/Praça: forró; Espaço Cultural: renda de bilro; Festival: papel cultural da Unifor. Um pin por fase, adquirido por conclusão, sem mudar os pedidos disponíveis. Resolve associação pendente em DEC-60.

## DEC-62 — Direção de arte aprovada

Aprovados 2D de cima/chibi, campus tropical, azul/verde/laranja, animações de parado/caminhada/interação e indicação de ansiedade; objetos interativos e camadas de oclusão separados do fundo; pins vazios/preenchidos legíveis pequenos. Requisitos de produção, sem afirmar assets adicionais já criados.

## DEC-63 — Diretrizes de texto aprovadas

Português brasileiro, falas curtas, tom universitário acolhedor; Chanceler orienta antes das fases; rival leve e cômico; ansiedade respeitosa, sem promessa de cura pelos kits; pins com fontes verificáveis; tutorial prático sem erro obrigatório. Conteúdo final ainda será produzido e revisado.

## DEC-64 — Implementação e aceite spec por spec

O usuário autorizou começar a codificar pela Spec 1 e determinou validar o jogo a cada spec. Só avançar após seu OK; sem aprovação, corrigir o incremento atual. Não implica autorização de commit/push.

## DEC-65 — Implementação integrada autorizada

O usuário pediu “Implemente todas as specs, daí eu testo”. Substitui DEC-64 quanto a aguardar aprovação entre specs: implementar o conjunto para teste humano posterior. Não autoriza commit/push. Cobertura, escolhas técnicas provisórias e limites de verificação estão em `IMPLEMENTACAO_INTEGRADA.md`. Não confundir implementar um protótipo integrado com concluir aceite, arte final ou validação em Windows.

## DEC-66 — Registro do lote A01 a A08

Após revisar a auditoria, o usuário autorizou criar as specs de correção e issues dos achados A01 a A08. Não autoriza implementar correções nesta etapa. A09 fica fora deste lote. Consulte `correcoes/README.md` para requisitos, aceites futuros, evidências e estado real das issues. A API do GitHub está bloqueada por rede (CONNECT 403), por isso não há números de issues atribuídos até a abertura efetiva.

## DEC-67 — Implementar A01–A08 e criar issues

O usuário autorizou “coloque as issues no github e comece a fazer”. Issues #1 a #8 criadas e implementação realizada em branch de correção, com verificação técnica e revisão humana pendente. Substitui a pendência de autorização de implementação de DEC-66. A09 continua excluído. Ver `correcoes/README.md`.

## DEC-68 — F01: planta superior, atendimento visível e mapas temáticos

O usuário autorizou criar a spec e issue de feature e implementar os três pontos: enquadramento top-down, presença/legibilidade dos alunos nas filas e elementos próprios de cada mapa dentro da área do jogador. Rastreabilidade: [F01](features/F01-topdown-atendimento-mapas.md), [issue #10](https://github.com/zMarcio/Sprits-cd/issues/10), SPEC-01/05/08/09. Base: PR #9 integrado ao main. Preservar regras e balanceamento. A09 permanece fora deste trabalho.

Durante a implementação o usuário disse “gostei desse novo layout, mas gostaria que usássemos os sprites antigos que já criamos”. Manter a planta aprovada e os sprites originais de frente/costas na campanha, com tamanho, animações e balões ajustados ao enquadramento. Essa decisão substitui a proposta inicial de novos avatares em planta. Não altera os PNGs originais nem introduz poses inexistentes. A composição final segue para teste humano no PR; não publicar automaticamente no main.

## DEC-69 — Mesas de estoque, fundos e escopos temáticos (F02–F04)

O usuário solicitou três evoluções: materiais sobre mesas como em Overcooked, fundo do lugar com elementos correspondentes dentro do cenário e restrição de alunos/itens por mapa. [F02](features/F02-mesas-de-materiais.md) / [#12](https://github.com/zMarcio/Sprits-cd/issues/12), [F03](features/F03-fundos-e-ambientacao.md) / [#13](https://github.com/zMarcio/Sprits-cd/issues/13), [F04](features/F04-escopo-de-alunos-e-materiais.md) / [#14](https://github.com/zMarcio/Sprits-cd/issues/14). Incremento sobre F01, preservando os sprites originais.

O usuário confirmou “Divisão temática, com todos no Festival”: Biblioteca = Medicina/Direito (2 receitas, 4 materiais); Parque/Praça = Educação Física/Padrão ENADE (3 receitas, 7 materiais); Cultural = Artes/Design/Padrão ENADE (3 receitas, 7 materiais); Festival = todos (7 receitas, 15 materiais). Substitui a distribuição cumulativa de DEC-50. IDs da campanha, metas, prazos, limites, ansiedade e regras de save não mudam.

As receitas são listas explícitas por fase; pedidos, componentes, montagem e pausa usam o mesmo escopo. Componentes ficam sobre bancadas de estoque, com reposição automática como nas fontes existentes; a restrição é de variedade, sem introduzir estoque finito. Os fundos originais compõem a moldura/panorama do lugar, enquanto a planta e as colisões continuam independentes. Mesas de estoque, montagem e entrega são papéis distintos. Implementação e capturas seguem para teste humano, sem merge automático no main.

## DEC-70 — Especificar esteira de entrega e leitura 2D do estoque

Em 14/11/2026 o usuário solicitou novas specs para substituir a linha na entrega por uma esteira inspirada em Overcooked e melhorar a visualização 2D das mesas de coleta. Foram criadas [F05](features/F05-esteira-de-entrega.md) / [#15](https://github.com/zMarcio/Sprits-cd/issues/15) e [F06](features/F06-bancadas-de-coleta-topdown.md) / [#16](https://github.com/zMarcio/Sprits-cd/issues/16). Este registro confirma o pedido de especificação; não declara implementação nem aceite de novos assets.

F05 propõe um balcão com três módulos de esteira e feedback cosmético após a entrega válida, mantendo FIFO, prontidão, prazo e consumo único. O usuário não definiu transporte com atraso de gameplay ou buffer; essas regras não foram introduzidas. F06 propõe uma variante nova de bancada vista de cima, preservando a arte anterior e os sprites antigos do elenco. A escala final, os assets e o tempo visual do transporte são propostas para revisão. A distribuição temática de DEC-69 e as regras existentes permanecem vigentes.

## DEC-71 — Implementar F05/F06 e mostrar imagens

Após esclarecer que F05/F06 estavam apenas especificadas, o usuário autorizou “faça”. Implementadas as esteiras e a variante de bancada vista de cima, com novos PNGs e preservação dos sprites originais. A entrega aceita inicia um efeito cosmético de 0,4 s, sem buffer, atraso na validação, consumo ou pontuação adicionais. Pausa congela os efeitos; redução de efeitos mantém estado estático e confirmação.

O tampo de coleta usa base em 128×64, área útil 112×48 e corpo 120×56, com ícones 32×32 separados por quatro pixels. Foco e coleta usam o mesmo lugar; mãos ocupadas recebem instrução própria. Balcão e bancadas usam geometria compartilhada; os rótulos dos jogadores foram ajustados. Escopos, metas, prazos e saves permanecem. Evidências (registro em `docs/features/F05-F06/`, removido; recuperável no commit `b38f7ed`). Aceite visual humano pendente, sem merge automático no main.

## DEC-72 — Entrega em janela de cozinha

O usuário pediu “Para a entrega faça como uma janela de cozinha”. A F05 passa a usar três passa-pratos com moldura, abertura e peitoril, substituindo a esteira aprovada na etapa anterior. Removidos roletes, setas e movimento mecânico da apresentação. O kit aparece fixo no peitoril após a entrega aceita; confirmação e consumo/pontuação únicos permanecem. Bancadas de coleta, sprites antigos, escopos, alcance, colisão e regras da rodada preservados.

Novo PNG e capturas em F05 — janela (registro em `docs/features/F05-janela/`, removido; recuperável no commit `b38f7ed`). A versão com esteira é histórica, preservada na branch de backup anterior à janela. Implementação para avaliação visual humana, sem merge automático no main.

## DEC-73 — Passa-pratos visto de cima

Em 14/11/2026 o usuário pediu “Não gostei, pode ser a visão de cima dela”. A F05 mantém a entrega por passa-pratos, agora em planta superior: tampo horizontal de madeira e abertura entre segmentos curtos de parede. A arte frontal, portinhola elevada e camada escura deixam de compor o cenário atual. O kit continua parado sobre o tampo por 0,4 s após a entrega aceita.

Esta revisão altera apresentação e posição cosmética do marcador do kit. Geometria, colisão, três pontos, recibos, modelo de entrega, receitas, NPCs, bancadas de coleta e sprites originais permanecem. Novo PNG preserva o arquivo gerado integralmente; AtlasTexture faz o recorte virtual. Capturas atuais e verificação (registro em `docs/features/F05-topdown/`, removido; recuperável no commit `b38f7ed`). A janela frontal permanece em `backup/pre-entrega-topdown-2026-11-14`, commit `9f8d82d6bd2c0b4684e6d64e4c5246594b9ad405`. A revisão segue para avaliação humana no PR #11, sem merge automático.

## DEC-74 — Parede integrada ao passa-pratos

Em 15/11/2026 o usuário pediu “Faça o layout da parede combinar com esse asset” e, após reconectar o ambiente, “continue o que estávamos fazendo e atualize as specs”. Implementar o revestimento em planta superior com azulejos claros, acabamento azul, tampo de madeira contínuo e arremates nos cantos. Regiões do PNG existente são reutilizadas no desenho, sem alterar os pixels originais.

O balcão visual passa a 1056×64 em (48,294), alinhado aos três módulos. Os trechos de parede param nas aberturas; colisões, alcance, NPCs, filas, receitas, regras e sprites permanecem. As laterais e a base recebem o mesmo acabamento, mantendo pisos e decoração de cada local. Rastreabilidade: F05-REQ-13/14, F05-AC-10, F01-REQ-11 e F01-AC-08.

[Capturas e verificação locais](../docs/features/F05-paredes/README.md): 173 verificações passaram e quatro mapas foram renderizados nas três escalas. A instrução vigente é manter este trabalho no rascunho: sem push, alteração de issue/PR, merge ou publicação do ambiente. Base anterior `b5f2c4d`; arquivos envolvidos copiados para backup local e capturas anteriores preservadas. Aceite visual humano pendente.

## DEC-75 — Sincronizar GitHub, concluir issues implementadas e verificar quatro fases

Em 15/11/2026 o usuário autorizou “atualize as specs do github, o que tiver em done, mas com status open, coloque para done, faça uma última verificação de todas as fases e me reporte em caso de bug”. A autorização supera a restrição de envio ao GitHub de DEC-74: publicar código/documentação e evidências que tornam as specs revisáveis na branch do PR #11, atualizar as issues correspondentes e encerrar como `completed` as implementações concluídas. Não implica merge no main, publicação do ambiente ou aceite humano do produto.

A01–A08 já estavam encerradas e integradas pelo PR #9; a documentação local foi sincronizada com esse estado confirmado. F01–F06 têm código/assets implementados e evidências técnicas; #10 e #12–#16 são concluídas por implementação, com PR #11 aberto para revisão. Requisitos, fontes originais e limitações de plataforma permanecem explícitos.

[Verificação final](../docs/auditorias/2026-11-15/README.md): 3.484 verificações contadas, duas suítes adicionais aprovadas sem contagem estruturada e 26 capturas renderizadas/inspecionadas nas quatro fases. Nenhum bug novo confirmado nos cenários executados. Relatar um defeito antes de corrigir; não criar spec/issue de bug nem implementar correção sem aprovação do usuário. Balanceamento sob todos os eventos, aceite humano completo, Windows e gamepads físicos permanecem pendentes.

## DEC-76 — Menu inicial e frente de UI/UX de Huan

Em 17/11/2026 o usuário pediu um menu profissional e animado e identificou como sua parte melhorar UI/UX, textos e caminhos das fases com inspiração em Mario. O incremento [F07](features/F07-menu-inicial.md) implementa o menu usando cenário e personagens originais, foco visível, ajuda e efeitos reduzidos. Mantém o fluxo de preparação da campanha. Melhorias dos caminhos das fases são a próxima frente e não foram implementadas neste incremento. Trabalho local no branch `trabalho-finan`, sem publicação; aceite visual humano pendente.

## DEC-77 — Capa em pixel art conforme referência de Huan

Em 17/11/2026 o usuário enviou uma referência de menu e pediu as mesmas funcionalidades com capa animada e qualidade. A revisão de [F07](features/F07-menu-inicial.md) substitui o painel lateral da primeira proposta por campus em pixel art em tela cheia, logo contornado e botões Novo jogo/Continuar, Cooperativo local, Álbum cultural, Opções e Sair. Ajuda, progresso, avisos de save e efeitos reduzidos continuam acessíveis. A capa usa nova arte gerada com ImageGen; sprites originais são preservados. Animações em camadas são decorativas. Solo/coop abrem a preparação existente, sem apagar conquistas ou retomar rodada parcial. Trabalho local no branch `trabalho-finan`, para aceite humano, sem publicação.

## DEC-78 — Lettering ilustrado do título

Em 17/11/2026 o usuário pediu que o nome se aproximasse do logo pixel art de referência, com detalhes e fontes melhores. Substituir o título tipográfico por um emblema transparente ilustrado, com contornos escalonados, volume e detalhes tropicais. Implementação local em F07; a animação do logo e o fluxo funcional do menu permanecem. Procedência e prompt em `assets/ui/menu/PROMPT_LOGO.md`. Aceite visual humano pendente, sem publicação.

## DEC-79 — Passeio suave e profundidade no fundo do menu

Em 17/11/2026 o usuário pediu movimento lento pelos ambientes, análise das transições, suavidade, sombras e profundidade. Implementar passeio de câmera em ciclo sobre a arte da capa, com aproximações graduais, paralaxe e atmosfera leve, mantendo ações de menu estáveis. Adicionar pausa/retomada do passeio e respeitar efeitos reduzidos. A profundidade é visual em camadas 2D; não implica alterar geometrias ou navegação das fases jogáveis. Implementação e verificações locais descritas em F07; aceite humano pendente, sem publicação.

## DEC-80 — Preparação visual da jornada

Em 17/11/2026 o usuário enviou a tela Preparar o festival e pediu melhorias de fundo, animações, efeitos, textos e escolhas seguindo a ideia do jogo. A [F08](features/F08-preparacao-festival.md) aplica a identidade da capa à preparação: campus animado com enquadramento contínuo, modos explicados e exclusivos, prévia dos protagonistas, habilitação de P2 na dupla, seletores de controles e confirmação destacada. Escolhas não confirmadas são preservadas ao voltar das opções; conflitos continuam bloqueando a confirmação. Efeitos reduzidos mantêm apresentação estática. Esc respeita seletores abertos. Sem novas regras de gameplay, alteração das fases ou novos personagens. 56 verificações de UI passaram em Godot 4.7.1/Windows, com persistência simulada nos testes e hardware de gamepad não verificado. Implementação local no branch `trabalho-finan`, para aceite humano, sem publicação.

## DEC-81 — Rota do campus e identidade do festival

Em 18/11/2026 Huan pediu um mapa de progressão e uma identidade visual própria nas escolhas e no HUD. A [F09](features/F09-rota-campus.md) apresenta o percurso original Biblioteca → Parque → Espaço Cultural → Festival. A campanha conserva a verificação de conclusão anterior e o progresso separado por modo. O resultado leva à próxima parada no mapa, com caminhada e pulso de chegada. Ingressos, fichas do balcão, pins e crachás dão continuidade visual à preparação e à partida. Implementação local para avaliação.

## DEC-82 — Movimento, gestos e sons dos personagens

Em 18/11/2026 Huan pediu refinamento de caminhada, interações, animações, efeitos e áudio. A [F10](features/F10-personagens.md) usa a distância real para passos e poses, confirma gestos e efeitos pelo resultado das ações, anima o aluno atendido e acrescenta sons originais por ação e área. Preserva o elenco, as regras de atendimento e o controle de efeitos reduzidos. Validação local no Godot 4.7.1.

## DEC-83 — Cartões, avisos e cor no atendimento

Em 18/11/2026 Huan enviou uma referência da Biblioteca e pediu adaptação da interface às fases do campus. A [F11](features/F11-hud-atendimento.md) une a identificação do ponto, ocupação, kit, ingredientes e ação no cartão junto ao passa-pratos. Acrescenta paletas e bandeirolas por área, cartões dos alunos, avisos simultâneos e acabamento de luz e sombra. Esta revisão substitui a dimensão histórica de 184 × 56 do recibo da F05 por 234 × 59. A abertura do passa-pratos, as colisões e a validação da campanha conservam as medidas e regras anteriores. Quatro fases renderizadas e regressões de entrega, coleta e sobreposição aprovadas localmente.

## DEC-84 — Recado breve antes de cada fase

Em 18/11/2026, Huan pediu uma abertura menor e com menos leitura. O recado do Chanceler fica junto ao rodapé, traz uma instrução curta específica da fase e exibe a meta e o tempo ou o ritmo livre. O guia Como jogar começa recolhido e mostra os controles configurados dos jogadores ativos. Esc recolhe o guia antes de retornar ao mapa. O cronômetro começa com a confirmação de Começar. A revisão respeita efeitos reduzidos.

No Godot 4.7.1 para Windows, as quatro fases foram verificadas em 100%, 125% e 150%. O painel fechado mede 178–238 px de altura no canvas de 720 px. Foram conferidos o foco, as teclas remapeadas, abrir e recolher o guia, voltar ao mapa e começar sem consumir tempo durante a leitura.

## DEC-85 — Tela cheia adaptável à resolução do monitor

Em 18/11/2026, Huan pediu mais resolução e a remoção das faixas laterais em tela cheia. O projeto amplia a área lógica conforme a proporção do monitor e renderiza com canvas_items na resolução da janela. A capa e a preparação usam a arte que cobre o quadro. A rota, as placas e as fichas do mapa acompanham o enquadramento. Os fundos e a moldura das fases preenchem a tela, com tabuleiro e HUD centralizados no mesmo sistema de coordenadas.

No Godot 4.7.1 em Windows, a saída capturada em tela cheia mediu 1920 × 1080, com área lógica de 1280 × 720. Foram verificadas as bordas da capa, do mapa e da Biblioteca, a posição das placas, a entrada da fase e o alinhamento do HUD e da pausa. O mapa também foi verificado em janelas de 1280 × 800 e 1680 × 720.

## DEC-86 — Botões e letras do festival em toda a campanha

Em 18/11/2026, Huan pediu que o acabamento dos botões do mapa chegasse às outras telas. Capa, ajuda, inscrição, mapa, recados, pausa, confirmação, receitas, resultados, álbum e opções compartilham bilhetes com pictogramas, contornos de foco e tratamento de ações principais e bloqueadas. Seletores e controles de volume usam a mesma paleta. Os cartões de entrega incorporam cantos cortados e símbolos de ação. Pausa e confirmação ocupam painéis menores para mostrar melhor o cenário.

Barlow, Barlow SemiBold e Barlow Condensed Bold acompanham o projeto sob SIL Open Font License 1.1. Os arquivos e a licença estão em `assets/ui/fontes/`. A família vem do [projeto Barlow](https://github.com/jpt/barlow).

No Godot 4.7.1 para Windows, o roteiro gráfico em 1920 × 1080 passou em 235 verificações, incluindo 156 ocorrências de bilhetes e as quatro fases nas escalas 100%, 125% e 150%. As suítes de opções, campanha e atendimento passaram em 206 verificações. Os ensaios usaram progresso temporário e teclado simulado. A avaliação humana e o gamepad físico ficam pendentes.

## DEC-87 — Entrada, saída, paciência e coleta na branch Eugenio

Em 18/11/2026, Eugenio pediu para incorporar à sua branch o trabalho mais recente de `trabalho-finan`, junto aos ajustes de movimentação e tempo já solicitados, e diminuir o alcance para pegar componentes. Os alunos entram pela porta central e, após atendimento ou abandono, caminham pelo corredor superior e pela lateral direita até a porta de saída visível. Na caminhada horizontal, o sprite usa a animação frontal espelhada conforme a direção; o pool restaura a orientação ao reutilizar o aluno.

O tempo individual de paciência é 60 s em todas as fases. Quando faltam 30 s ou menos no relógio da rodada Normal, a paciência restante de cada aluno é limitada a 30 s, e os novos alunos chegam com 30 s. A barra, o acolhimento e o bônus de entrega usam o limite individual vigente. O Modo Tranquilo conserva 60 s de base e sua taxa de consumo reduzida, pois não tem cronômetro de rodada. A coleta de componentes exige distância inferior a 60 px; mesas e janelas mantêm o alcance de 76 px. Esta decisão substitui os valores de teste de paciência de DEC-31 e ALU-04 na campanha atual. Os testes de modelo e cena passaram no Godot 4.7.2 para Windows; a avaliação visual humana permanece pendente.

## DEC-88 — Portais temáticos e transição dos alunos

Em 30/11/2026, o usuário forneceu um ZIP do main atualizado e pediu investigação de travamento e uma entrada/saída visível que combine com cada fase. O portal central e o portal lateral conservam os mesmos pontos de atendimento, mas usam cores e símbolos próprios: livros na Biblioteca, folhas no Parque, azulejos no Espaço Cultural e bandeirolas no Festival. O aluno surge no vão central, aparece gradualmente até o corredor e segue para a fila por navegação. Depois de atendimento ou abandono, percorre o corredor superior e a lateral livre de móveis, cruza o vão da parede direita e desaparece gradualmente dentro do portal. A abertura padrão do projeto passa a ser em janela; tela cheia continua disponível nas opções.

Na versão do ZIP, a inicialização e 31 verificações da cena passaram no Godot 4.7.2 para Windows. Uma medição headless de 779 quadros não reproduziu o travamento. O teste de desempenho foi corrigido para usar a quantidade atual de pontos de entrada. Ainda não há evidência suficiente para atribuir uma causa específica ao travamento percebido no uso interativo; a renderização e o hardware do usuário não foram medidos por esses testes.

## DEC-89 — Identidade Unifor no mapa e custo de desenho da fase

Em 30/11/2026, o usuário pediu que a Biblioteca Central se aproximasse da fachada real apresentada e que a escultura em V da praça fosse substituída por uma arte com a marca da Unifor. O mapa agora usa `assets/ui/menu/campus_mapa_unifor.png`, com fachada branca, letreiro e símbolo na Biblioteca e monumento com a marca no Festival. A imagem foi gerada a partir da arte anterior e das referências fornecidas pelo usuário; sua procedência está em `assets/ui/menu/PROMPT_MAPA_UNIFOR.md`.

Na investigação do travamento ao entrar no gameplay, a cena passou em 31 verificações headless, mas a execução gráfica do teste de desempenho não concluiu inicialmente. O tabuleiro redesenhava piso, móveis e paredes a cada quadro de física. Seu redesenho foi limitado a 10 Hz, com atualização imediata em transições e avisos; o HUD e os personagens continuam atualizados a cada quadro. Depois do ajuste, o teste gráfico concluiu 779 quadros em 12,1 s na Intel Iris Xe, com média de 12,2 ms e p95 de 20,8 ms por quadro. O teste não prova que todo travamento interativo foi eliminado; é necessária validação do percurso no computador do usuário.

## DEC-90 — Distribuição dos alunos entre as três filas

Em 30/11/2026, o usuário informou que os alunos iam somente para a fila central e pediu a correção a partir da [spec A10](correcoes/A10-distribuicao-filas.md). Com o portal central único de DEC-87/88, o critério de DEC-37/38 (fila mais próxima do spawn) sempre escolhia a fila central. Enquanto houver um único ponto de entrada, o aluno novo vai para a fila com vaga, rota navegável e menor ocupação, contando alunos esperando e reservas em trajeto. Empates são sorteados com o RNG da rodada. A fila atribuída não muda depois. Esta decisão substitui o critério de proximidade de DEC-37/38. Continuam valendo FIFO por ponto, cinco por fila, teto global 4/5/6/6, paciência iniciada no spot, entrada e saída pelos portais. A correção passou nas suítes headless no Godot 4.7.2/Linux, e a captura renderizada da Biblioteca mostra os três pontos ocupados. Aceite humano pendente.

## DEC-91 — Documentação alinhada à implementação atual para a entrega

Em 30/11/2026, o usuário pediu para ajustar a documentação ao que o jogo tem hoje, para a entrega acadêmica. As questões deixadas abertas em DEC-20, DEC-28 e DEC-32 passam a ser registradas pelo que está implementado, sem reintroduzir mecânicas do GDD:

- **Pilha (DEC-20):** a estrutura LIFO é demonstrada pela pilha de telas em `scripts/jogo/jogo.gd` (`screen_stack`), que devolve o jogador à tela de origem. O inventário continua com um item por jogador (DEC-18).
- **DAG e Kahn (DEC-28):** o algoritmo de Kahn (`dependency_order()` em `scripts/jogo/catalogo.gd`) roda sobre o grafo real componente → kit dentro de `validate()`, ao carregar `data/catalogo.json`. Se houver ciclo, o catálogo é rejeitado e o jogo mostra a tela de configuração inválida. Até esta decisão, o Kahn era chamado apenas pelo teste `modelos_test.gd`. Não há receitas em etapas no jogo.
- **Chegada dos alunos (DEC-32):** o intervalo entre chegadas é sorteado de forma uniforme dentro dos limites de cada fase. A documentação não chama esse sorteio de processo de Poisson.
- **Quatro fases (DEC-45)** e **paciência de 60 s (DEC-87)** continuam como estão.

As fontes originais em `specs/sources/` e `docs-inicio/` permanecem inalteradas. A seção "Diferenças em relação ao GDD" do README resume essas escolhas para a avaliação.

## DEC-92 — Corredor de mão dupla com saída à direita

Em 30/11/2026, o usuário pediu que os alunos seguissem a rota tracejada, que saíssem pelo mesmo corredor em que entram, que a rota mostrasse só o tracejado (sem setas) e que houvesse uma porta de saída à direita. O corredor superior passa a ter duas faixas em todas as fases: os alunos entram pelo portal central na faixa de baixo (tracejado dourado), descem pela faixa de acesso da fila e passam por trás dela até a vaga. Ao sair, voltam por trás da fila, sobem pelo acesso e seguem pela faixa de cima (tracejado azul-claro) até a porta "SAÍDA", no fim do corredor à direita. A porta lateral e a passarela da direita de DEC-87/88 foram retiradas. Quando a fila anda, o aluno segue reto pela linha da fila. Desenho e caminhada usam as mesmas funções de `scripts/jogo/campus_layout.gd` (`entry_path`/`exit_path`). FIFO, vagas, paciência, distribuição de DEC-90 e pontos não mudam. Em execução real nas quatro fases, nenhum aluno se afastou do traçado (desvio máximo de 0 px). Aceite visual humano pendente.

## DEC-93 — Equilíbrio das fases 3 e 4 para um jogador e tela cheia

Em 30/11/2026, o usuário pediu para equilibrar as fases 3 e 4 e para o jogo abrir sempre em tela cheia. A simulação do modelo real (`rodada.gd`) mostrou que, no Normal solo, um jogador de nível médio passava em 3% das rodadas do Espaço Cultural e em 0% do Festival, enquanto o cooperativo já era vencível. As duas fases ganham em `data/fases.json` um bloco `"solo"`, aplicado por `Round.tuned()` somente quando há um jogador: paciência de 90 s e metas de 675 (Cultural) e 900 (Festival). Com isso, o jogador médio simulado passa em 100% e 70%, e o experiente em 100% nas duas. O cooperativo, as fases 1 e 2 e o limite de 30 s no fim da rodada (DEC-87) não mudam. Mapa, recado do Chanceler, HUD e resultado mostram a meta ajustada. A janela usa `window/size/mode=3` (tela cheia) em `project.godot`. Teste humano pendente.

