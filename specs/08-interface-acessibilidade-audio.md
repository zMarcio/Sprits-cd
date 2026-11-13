# 08 — Interface, opções, acessibilidade e áudio

Status: incremento integrado implementado para testes; aceite humano pendente. Consulte [cobertura, parâmetros de teste e limitações](IMPLEMENTACAO_INTEGRADA.md). As decisões posteriores prevalecem sobre os contratos históricos abaixo.

## Objetivo e limites

Como jogador, quero compreender pedido, tempo, espera e inventário sem perder a ação. Quero escolher controles, legibilidade, intensidade de efeitos e volumes. Escopo: HUD, balões, menus, pausa, opções, Modo Tranquilo e áudio adaptativo. Não inclui informações essenciais transmitidas apenas por cor, diagnósticos de saúde, novos modos de história ou uma plataforma móvel não prevista no GDD.

Fontes: GDD-P097–P122, P127, P133; SB07, SB12–13, SB15–17, SB21, SB28–29, SB33, SB37, SB43–49 e SB54–57.

DEC-18 é a regra atual de transporte e montagem, aprovada após os documentos originais: um item nas mãos de cada jogador, componentes reunidos na mesa e kit pronto recolhido para entrega. As referências a três espaços nos extratos são históricas e não regem o HUD atual.

DEC-24 aprova a interface de conteúdo da bancada/mesa com escolha do item a retirar, capacidade suficiente para uma receita completa e duas mesas físicas compartilhadas no cooperativo. A abertura ocorre por aproximação, conforme a decisão do usuário; comandos de seleção/confirmação, eventual pausa da simulação e outros detalhes não respondidos continuam em DEC-25. Não acrescentar tecla nova nem presumir pausa global por abrir a seleção de um jogador.

## Requisitos

| ID | Contrato verificável |
| --- | --- |
| UI-01 | HUD na resolução interna 640×360: DEC-53: cronômetro no topo esquerdo (ou “Sem limite” no Tranquilo), pontos atuais e meta no topo central, bônus de combo de 0% a 15% no topo direito; transporte representado por um único espaço por jogador, distinguindo mãos vazias, componente carregado e kit carregado. A mesa mostra seus componentes depositados e o resultado pronto de forma legível, separados do espaço do jogador. A capacidade comporta uma receita completa conforme DEC-24, não um estoque ilimitado. Escala final deve manter legibilidade e arte nítida. Eventuais estados de processamento continuam pendentes em DEC-25. |
| UI-02 | Balão mostra os componentes necessários e identifica os já depositados, sem ordem obrigatória nem etapas intermediárias, conforme DEC-27. Barra de paciência usa verde/amarelo/vermelho com símbolos/forma adicional no estado crítico. Urgência tem seta/símbolo e não altera FIFO. |
| UI-03 | Vento mostra direção e contagem de 2 s; efeito decorativo não cobre pedido, inventário ou aviso. Dica do Chanceler apresenta objetivo antes da rodada. Reações durante a fase são curtas e não suspendem o cronômetro. |
| UI-04 | Menu inicial, mapa, resultado, álbum e opções têm navegação por mouse, teclado e gamepad. Esc abre pausa; retorno das opções abertas pela pausa não retoma gameplay sem comando de retomada. |
| UI-05 | Eixos têm cor e ícone: livro/Educação, coração/Saúde, sanfona/Cultura. Modo daltônico oferece paleta alternativa para eixos e paciência, mantendo os símbolos. |
| UI-06 | Opções permitem remapear teclas e associar controles sem perder ações de confirmar/cancelar. Política de conflitos/dispositivos vem de DEC-16. Mudança que exige reiniciar a rodada avisa antes de aplicar. |
| UI-07 | Interface e texto têm escalas 100%,125%,150%; conteúdo essencial continua acessível sem corte nas telas de destino. Reduzir efeitos preserva sinalização e regras do vento. |
| UI-08 | DEC-51/57: Modo Tranquilo consome paciência a 50% da taxa normal, sem cronômetro de rodada; encerra ao atingir a meta. Mantém história e pins binários, com progresso separado por modo. Ansiedade multiplica a taxa reduzida por 1,25, resultando em 0,625 segundo de orçamento por segundo ativo de espera. |
| UI-09 | Volumes separados para música, efeitos e diálogos. Alterações respeitam pausa e estado de opções; política de persistência segue DEC-12. |
| UI-10 | Trilha usa identidade de forró/baião e cresce em ritmo/intensidade conforme a fila. Efeitos curtos distinguem coleta, acerto, erro, saída de aluno e rajada. Curvas de adaptação são configuráveis; nenhuma informação fica dependente só do som. |
| UI-11 | Álbum mostra fichas bloqueadas em silhueta e texto legível de liberadas; fechar retorna ao menu/mapa de origem. Resultado apresenta métricas reais e opções de continuar/repetir/mapa conforme 07. |
| UI-12 | Ao aproximar-se da mesa de trabalho, aparece a interface com os itens efetivamente presentes e seleção de qual retirar, conforme DEC-24. O item escolhido passa ao único espaço do jogador somente quando a retirada continua válida; não retirar automaticamente outro item nem duplicar o escolhido. No cooperativo, cada seleção identifica jogador e mesa, considera as duas mesas compartilhadas e é atualizada/revalidada quando o outro jogador altera o conteúdo. Comandos de navegação/confirmar e política de pausa seguem DEC-25; a abertura por aproximação já está aprovada. |
| UI-13 | Uma entrega errada informa a perda de pontos e combo aprovada em DEC-24. O HUD reflete o resultado calculado por 07 sem aplicar penalidade duplicada. DEC-33 aprovou −10 pontos, combo zero e kit preservado; mostrar esses resultados calculados sem aplicar penalidade duplicada. |

## Contratos propostos

HUD consome estado/eventos de gameplay, sem calcular pontuação/paciência em duplicidade. Eventos mínimos: item transportado mudou, conteúdo da mesa mudou, kit ficou pronto, pedido mudou, urgência mudou, vento avisado, entrega validada/inválida, pontos/combo mudaram, rodada encerrada e ficha desbloqueada. Áudio usa buses separados e mapeia esses eventos, evitando efeito repetido por quadro. Autocraft é automático por DEC-22; não mostrar comando extra de montagem. Temporização e detalhes de seleção ainda não respondidos seguem DEC-25.

Godot: CanvasLayer/Control e Theme compartilhado são orientações do GDD. A organização de cenas e nomes de sinais pode ser definida na implementação. Textos e ícones devem ser vinculados a IDs de conteúdo, não ser a fonte da lógica de receita.

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| UI-A01 | Jogador carrega A, deposita A na mesa, busca B, deposita B e depois seleciona e recolhe o kit pronto | O único espaço alterna entre A, vazio, B, vazio e kit; os componentes depositados aparecem na mesa e deixam de aparecer como carregados. Uma tentativa de pegar outro item com as mãos ocupadas não cria um segundo espaço. Autocraft segue DEC-22 e a retirada seletiva segue DEC-24. |
| UI-A02 | Pedido mais urgente pertence ao terceiro aluno | Terceiro recebe indicação; primeiro permanece alvo de entrega FIFO. |
| UI-A03 | Efeitos reduzidos e paleta daltônica ligados; começa vento | Aviso de direção/2 s permanece reconhecível sem depender de partículas ou cor. |
| UI-A04 | Abrir opções pela pausa; ajustar texto para 150%; fechar opções | HUD/menu permanecem navegáveis sem cortar conteúdo essencial; rodada continua pausada até retomar. |
| UI-A05 | Remapear interagir e mover P2 | Novas ações funcionam conforme associação; jogador P1 não recebe a entrada de P2. Conflito é tratado conforme decisão aprovada. |
| UI-A06 | Música em 0, efeitos/diálogos em níveis não nulos | Somente bus de música fica inaudível; indicadores visuais de acerto/erro/vento continuam disponíveis. |
| UI-A07 | Receita cultural inédita concluída durante cronômetro | Aviso de ficha não abre álbum nem interrompe rodada. Nova entrega não duplica aviso/desbloqueio. |
| UI-A08 | Modo Tranquilo; executar mesma sequência de espera do modo normal | Metade da taxa de queda (0,5×; 0,625× para ENADE ansioso), sem limite de tempo; atingir a meta encerra e concede o pin daquele modo, sem alterar o progresso normal. História e entradas continuam acessíveis. |
| UI-A09 | Mesa com itens disponíveis para retirada; jogador com as mãos livres acessa sua interface e seleciona um deles | A lista corresponde ao conteúdo atual; somente o item selecionado é transferido uma vez para aquele jogador. Se o outro jogador o retirar antes da confirmação, a interface é atualizada e a retirada obsoleta não cria item. Comandos concretos dependem de DEC-25. |
| UI-A10 | Dois jogadores usam as duas mesas físicas compartilhadas | Cada jogador vê qual mesa/conteúdo está selecionando e pode usar qualquer uma das duas, sem atribuição exclusiva por jogador. Mudanças de conteúdo invalidam seleções obsoletas; abrir uma interface não comprova nem autoriza pausa global antes de DEC-25. |
| UI-A11 | Entrega errada aplica a penalidade definida em 07 | Feedback visual identifica perda de pontos e combo e mostra os valores realmente calculados, sem uma segunda aplicação pelo HUD. A verificação não escolhe o número da perda nem a regra de consumo do kit. |

Verificação: integração orientada a eventos, teste de estados de pausa e revisão visual manual nas 3escalas/paletas, com teclado/gamepad. Acessibilidade não pode ser aprovada apenas por inspeção de arquivos de tema. Licenças de fontes/música/efeitos são registradas em 09/10.

## Atualização da espera — DEC-30/31

A barra representa a tolerância individual iniciada ao chegar ao spot designado; o trajeto anterior não a consome. Todos os perfis na mesma fase recebem o mesmo prazo. Diferenciar visualmente o tempo restante de espera do NPC e o cronômetro da rodada. Mostrar o desconto de5s na rodada e20pontos/combo zero por abandono aprovado em DEC-33, sem reduzir diretamente os prazos dos outros NPCs.

## Ansiedade dos alunos padrão ENADE — DEC-44

Requisito aprovado: alunos ansiosos têm apresentação visual distinta que comunique essa condição. Proposta visual para detalhamento: ícone acima do NPC e animação de inquietação; não depender somente de cor nem ocultar o pedido, perfil ou urgência. Efeitos reduzidos preservam a identificação essencial e reduzem o movimento decorativo. A ansiedade é uma condição separada da urgência por pouco tempo restante.

## Pin de conclusão — DEC-46

Substituir a classificação de uma a três estrelas por um pin por fase, com asset vazio para fase não concluída e asset preenchido para fase concluída. Sem três categorias de medalhas. Exibir nos resultados e na seleção de fases de acordo com a conclusão real salva. Estilo exato e produção dos assets ainda pendentes.

## DEC-53 — Organização da tela durante a partida

O usuário aprovou: topo esquerdo com cronômetro ou “Sem limite” no Tranquilo; topo central com pontos e meta; topo direito com bônus de combo de 0% a 15%; um espaço junto de cada jogador mostrando seu único item carregado; pedido e barra de paciência acima dos alunos, com indicação de ansiedade quando aplicável. Nas mesas aparecem os componentes presentes e o kit pronto; aproximação abre a interface de retirada. Pins de conclusão aparecem no mapa e no resultado, substituindo estrelas. Esta aprovação define organização funcional, sem produzir layouts ou assets.

## DEC-54 — Seleção e retirada na mesa

O usuário aprovou abertura automática por aproximação e fechamento ao sair do alcance. A interface não pausa a partida, inclusive no cooperativo. Com as mãos livres, toque curto no botão de interação avança a seleção e segurar o mesmo botão confirma a retirada do item selecionado. Mostrar jogador e mesa associados à seleção. Com as mãos ocupadas, permitir depositar componente compatível com a receita; exigir mãos livres para retirar.

Na implementação, distinguir toque e pressão prolongada para que a mesma entrada não avance e retire simultaneamente; o limiar de duração será calibrado. Revalidar alcance, mãos livres e existência do item no instante da retirada. Duas seleções concorrentes não duplicam itens; preservar regras de disputa já aprovadas. A aprovação define comportamento, não teclas físicas adicionais nem duração numérica da pressão.

## DEC-55 — Opções de acessibilidade aprovadas

O usuário aprovou escalas de texto/interface de 100%, 125% e 150%; ícones acompanhando cores para paciência, perfis e avisos; paleta alternativa para daltonismo; redução de partículas, tremor de câmera e animações decorativas preservando avisos essenciais; remapeamento de controles com aviso de conflito. Configurações são salvas automaticamente e compartilhadas entre modos normal e Tranquilo, separadas do progresso por modo.

Evitar corte de conteúdo nas escalas aprovadas. Remapeamento deve preservar navegação e confirmação/cancelamento acessíveis; aviso de conflito não define por si só se uma associação conflitante pode ser confirmada, detalhe ainda a refinar. A aprovação não implica que opções já estejam implementadas ou visualmente validadas.

## DEC-56 — Áudio aprovado

O usuário aprovou volumes separados para música, efeitos e falas; trilha instrumental inspirada em forró e baião, com intensidade crescente conforme ocupação das filas; sons distintos para coleta, kit pronto, entrega correta, erro, abandono, vento e rival. Toda informação sonora essencial possui correspondente visual. Falas têm legendas. Na pausa, reduzir música e interromper os sons da partida; preferências de áudio são salvas automaticamente conforme DEC-55.

Curvas de intensidade, volumes relativos, redução na pausa e seleção das faixas serão calibrados na produção. Não há aprovação de faixas específicas, licenças ou dublagem já produzida. Permanecem para detalhamento a política de conflitos de controles e o limiar de pressão prolongada na retirada; a taxa de paciência do Modo Tranquilo presente no GDD ainda requer conciliação com as decisões recentes, sem assumir aprovação por esta decisão de áudio.

## DEC-57 — Paciência no Modo Tranquilo

O usuário aprovou consumo de paciência 50% mais lento no Modo Tranquilo. Taxa normal de espera: 1; taxa tranquila: 0,5. Ansiedade aplica multiplicador 1,25 sobre a taxa do modo, resultando em 1,25 no normal e 0,625 no Tranquilo. Não aplicar redução duas vezes. Começar somente na posição de espera e congelar na pausa; urgência considera tempo efetivo até abandono. Manter término por meta e progresso separado de DEC-51.

## DEC-59 — Ficha cultural e pin são o mesmo colecionável

O usuário esclareceu que a ficha cultural é o próprio item de medalha/pin/botton de conclusão, não uma segunda categoria de recompensa. Representar o mesmo colecionável vazio antes de conquistar e preenchido após passar a fase; sua entrada no álbum apresenta ilustração, texto cultural e fonte. Manter vínculo à conclusão real da fase e progresso separado por modo. Esta decisão substitui a proposta de fichas independentes/opcionais por receita; não exigir coletar uma ficha adicional para liberar a campanha.

Há quatro fases e cinco temas culturais propostos (cordel, xilogravura, renda de bilro, forró e papel cultural da Unifor). Quantidade e associação final de temas a pins ainda precisam ser confirmadas; não criar automaticamente um quinto pin nem mudar a condição de desbloqueio para primeira entrega cultural.
