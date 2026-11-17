# 09 — Narrativa, conteúdo e arte jogável

Status: incremento integrado implementado para testes; aceite humano pendente. Consulte [cobertura, parâmetros de teste e limitações](IMPLEMENTACAO_INTEGRADA.md). As decisões posteriores prevalecem sobre os contratos históricos abaixo.

## Objetivo e limites

Como calouro, quero passar da insegurança a uma relação de pertencimento por meio das ações de ajuda. A campanha apresenta Educação, Saúde e Cultura sem transformar dificuldade em humilhação. Escopo: coerência narrativa, dados das quatro fases, instruções do Chanceler, fichas reais revisadas e produção de arte útil ao gameplay. Não inclui nova biografia fixa do protagonista, combate ao rival, uma campanha seguinte automática ou tratar cenas conceituais como jogo implementado.

Fontes: GDD-P008–P018, P069–P097, P138–P168; documento narrativo completo, em particular§7 das diretrizes finais.

**Adaptação aprovada — DEC-18/22/24:** tutoriais e encenação de receitas devem ensinar transporte de um item por jogador, depósitos na mesa, autocraft ao completar a receita e seleção do item que será recolhido na interface da mesa. A mesa comporta uma receita completa; no cooperativo são duas mesas físicas utilizáveis por ambos os jogadores. As descrições originais de três espaços/pilha são mantidas nos extratos como histórico, mas não devem ser reproduzidas como regra atual. Detalhes não respondidos de montagem/interface continuam em DEC-25.

## Requisitos

| ID | Contrato verificável |
| --- | --- |
| NAR-01 | Prólogo/menu mantêm o fluxo SB01→SB02 no individual ou SB01→SB05→SB02 no cooperativo. Preparar a dupla não acrescenta uma fase. Missão e mapa são confirmados antes da rodada. |
| NAR-02 | Arco do calouro aparece em ações e falas: insegurança inicial, aprendizagem, orientação aos colegas e pertencimento. Preservar a aparência escolhida; não atribuir nome/curso/gênero fixos não aprovados. |
| NAR-03 | Ventos doAracati e tradição do festival são elementos de ficção do jogo; não apresentá-los como fatos históricos ou como chefe humano de combate. Vento acalma localmente após concluir áreas; calmaria geral é desfecho do Festival. |
| NAR-04 | Diálogos iniciais/resultados/desfechos ficam fora do cronômetro. Reações de rodada não cobrem informação essencial nem pausam a simulação. Tutoriais ensinam sem forçar um erro artificial. |
| NAR-05 | Desbloqueios, agradecimentos de entrega, comemorações de área e final são condicionados aos resultados reais. Se a entrega não ocorreu, não mostrar narrativa afirmando que foi concluída. |
| NAR-06 | Rival interfere de forma cômica sem combate. Aproximação durante fase não desativa sua IA. Adesão final SB50 só ocorre após vitória no Festival, sem criar mecânica de companheiro ou bônus retroativo. |
| NAR-07 | Fichas descrevem elementos reais — cordel, xilogravura, renda de bilro, forró e acervo pertinente — com fonte revisada. Associação receita/ficha é explícita; não inventar obra do acervo, receita ou informação histórica. |
| NAR-08 | Saúde é acolhimento/bem-estar, sem representarComboEnergia ou KitAntiestresse como cura/efeito médico instantâneo. Ansiedade tem tom leve respeitoso, sem ridicularização. |
| NAR-09 | Arte segue direção 2D top-down/chibi, campus tropical e acentos azul/verde/laranja. NPCs são identificáveis por curso com recursos visuais legíveis, sem depender apenas de cor. |
| NAR-10 | Fases exigem geometria interativa própria: grid/colisões, bancadas de fornecimento, mesas de trabalho com componentes/resultado visíveis, balcão, itens e ícones. PNGs atuais são fundos estáticos e não substituem esses elementos. Kits são montados na mesa e transportados como um único item conforme DEC-18/22; o mapa cooperativo prevê duas mesas físicas compartilhadas conforme DEC-24, sem vincular cada mesa exclusivamente a um jogador. Separar camadas quando oclusão atrás de objetos for necessária. |
| NAR-11 | Sprites atuais de frente/costas podem servir ao protótipo. Necessidade de vistas laterais/interações deve virar tarefa de arte revisada, não ser dada como existente. Registrar fontes/licenças de cada recurso integrado. |
| NAR-12 | Álbum/opções/retry/saída respeitam SB54–57; sair de rodada informa perda apenas da rodada não concluída, preservando conquistas salvas. Final oferece mapa, repetição e álbum sem criar conteúdo de sequência automaticamente. |

## Cobertura narrativa por fluxo

| Sequências | Conteúdo / vínculo | Condição e limite |
| --- | --- | --- |
| SB01–06 | Menu, chegada, rajada, missão, preparação cooperativa, mapa | Conversa não libera progresso; preparação não conta como fase. |
| SB07–10 | Fase 1 — Biblioteca: Medicina, Direito e primeiro resultado | Retorno de Direito entra no fim da FIFO. |
| SB11–14 | Fase 2 — Biblioteca: urgência e correção | Seta não troca ordem; encenação original de três espaços/desfazer deve ser adaptada a DEC-18/24. Componentes podem ser selecionados para retirada na interface da mesa; tratamento de incompatibilidades continua em DEC-25. Erro tutorial não é obrigatório. |
| SB15–18 | Fase 3 — Biblioteca: aviso e rajada |2 s de aviso; SB18 somente após condição real da área. |
| SB19–22 | Fase 4 — Saúde: receitas de bem-estar | Sem alegação médica; avanço depende do resultado. |
| SB23–26 | Fase 5 — Saúde: encaminhamento | Exceção elegível da 06, sem fase extra. |
| SB27–30 | Fase 6 — Saúde: circulação e vento | Efeitos reduzidos mantêm informação; sucesso libera caminho cultural. |
| SB31–34 | Fase 7 — Cultural: Varal de Cordel e primeira ficha | Primeira entrega válida libera uma vez; aviso não interrompe rodada. |
| SB35–38 | Fase 8 — Cultural: Forró e montagem | “Trio” é nome do combo; a encenação original de etapas deve ser adaptada a DEC-27: componentes em qualquer ordem e montagem direta. |
| SB39–42 | Fase 9 — Cultural: rival | Estreia aqui é proposta narrativa de distribuição; fase só celebra resultado real. |
| SB43–49 | Fase 10 — Festival: três eixos, vento, rival e resultado | Saúde é condicional; último pedido só conta validado no tempo; não exigir 3 estrelas por padrão. |
| SB50–53 | Adesão do rival, festival, pertencimento e epílogo | Somente após conclusão; salvar e oferecer continuidade sem campanha nova automática. |
| SB54–57 | Álbum, opções, retry e saída | Fluxos opcionais preservam retorno, pausa e conquistas salvas. |

## Entregáveis de conteúdo propostos

Decisões posteriores do usuário (DEC-23/24): incluir materiais generalistas para alunos padrão que farão o ENADE. A receita **Bolsa reutilizável + Bloco de anotações + Guia de preparação para o ENADE = Kit de preparação para o ENADE** foi aprovada; o guia não permanece como proposta de Guia do Festival para esse pedido. O [catálogo](catalogo-itens.md) registra a receita e os componentes atuais. Essa extensão vem da revisão atual, não dos DOCX originais. A arte não usa logotipos oficiais nem afirma aprovação institucional do material; os textos do guia precisam ser produzidos/revisados como conteúdo, sem inventar regras ou aprovação oficial do exame.

- Catálogo de componentes, kits prontos, receitas e fichas com IDs estáveis, textos/ícones e referências culturais revisadas; componentes depositados e resultado da montagem devem ser visualmente distinguíveis na mesa.
- Quatro DadosFase preenchidos e mapas navegáveis; parâmetros de dificuldade em revisão, não extraídos de falas.
- Banco de diálogos com IDSB, ponto de entrada, condição de exibição, variante individual/cooperativa e chave de confirmação/retorno.
- Inventário de arte/áudio/fontes com origem, licença e usos permitidos; animações promocionais não contam como assets interativos prontos.

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| NAR-A01 | Novo Jogo individual versus dupla | Caminhos de preparação correspondem a SB01/05/02; ambos iniciam a mesma campanha de quatro fases. |
| NAR-A02 | Falha na condição final de uma área | Mostrar resultado/retry, não a celebração de área nem recompensa não conquistada. |
| NAR-A03 | Pedido vence sem entrega válida | Nenhuma fala forçada afirma atendimento concluído. |
| NAR-A04 | Campo de Saúde não habilitado ou sem elegível no Festival | Seguir rodada sem forçar uma demonstração de SB47. |
| NAR-A05 | Vitória no Festival | Exibir SB50–53 na ordem e preservar aparência escolhida; rival participa apenas no desfecho. |
| NAR-A06 | Primeira entrega cultural e consulta ao álbum | Conteúdo/fonte correspondem à ficha cadastrada; segunda entrega não cria duplicata. |
| NAR-A07 | Fase construída usando fundo existente | Colisões, fornecimento de componentes, mesas de trabalho, balcão e caminho de NPC existem separados da imagem e podem ser inspecionados no editor. Tutorial ensina depositar componentes, recolher o kit montado e entregar ao aluno, com um item transportado por vez. |
| NAR-A08 | Pedido aprovado de preparação para o ENADE | O balão/catálogo identifica Bolsa reutilizável, Bloco de anotações e Guia de preparação para o ENADE; o resultado é o Kit de preparação para o ENADE, sem texto antigo de Boas-vindas ou Guia do Festival como nome atual dessa receita. A montagem segue a mesa com capacidade para os três componentes dessa receita, sem ampliar o transporte do jogador. |

Verificação: revisão de conteúdo com rastreabilidade, teste de ramos de sucesso/falha/cooperação e sessão de gameplay com HUD/diálogos reais. DEC-06/13/15 e licenças/conteúdo pendente devem ser resolvidos antes da conclusão dos respectivos dados.

## DEC-58 — Arco narrativo das quatro fases

O usuário aprovou: introdução com calouro inseguro, missão dada pelo Chanceler e ventos espalhando materiais; Biblioteca como aprendizagem de montagem e ajuda; Parque/Praça como ganho de confiança em pedidos ligados a estudo e bem-estar; Espaço Cultural como contato com manifestações cearenses e passagem a orientar colegas; Festival reunindo o aprendizado, com adesão do rival à celebração após vitória e pertencimento do calouro.

Introdução e encerramento ficam fora do cronômetro e podem ser pulados; diálogos possuem variantes que reconhecem a dupla no cooperativo. Pular não impede receber instruções essenciais nem concede progresso de gameplay. A sequência acima tem prólogo mais quatro fases, não cinco fases.

A tabela histórica de cobertura dos SB07–49 por dez fases preserva a origem dos documentos, mas não é a distribuição jogável vigente: redistribuir os blocos da Biblioteca na fase 1, Parque/Praça na fase 2, Cultural na fase 3 e Festival na fase 4, sem criar rodadas adicionais. Não reintroduzir etapas de montagem ou estrelas abolidas.

## DEC-59 — Ficha cultural e pin são o mesmo colecionável

O usuário esclareceu que a ficha cultural é o próprio item de medalha/pin/botton de conclusão, não uma segunda categoria de recompensa. Representar o mesmo colecionável vazio antes de conquistar e preenchido após passar a fase; sua entrada no álbum apresenta ilustração, texto cultural e fonte. Manter vínculo à conclusão real da fase e progresso separado por modo. Esta decisão substitui a proposta de fichas independentes/opcionais por receita; não exigir coletar uma ficha adicional para liberar a campanha.

Há quatro fases e cinco temas culturais propostos (cordel, xilogravura, renda de bilro, forró e papel cultural da Unifor). Quantidade e associação final de temas a pins ainda precisam ser confirmadas; não criar automaticamente um quinto pin nem mudar a condição de desbloqueio para primeira entrega cultural.

## DEC-60 — Quatro pins com cinco temas culturais

O usuário aprovou quatro pins/fichas, um por fase, contemplando os cinco temas por meio da união de cordel e xilogravura em uma única ficha. Os quatro conteúdos são: cordel e xilogravura; renda de bilro; forró; papel cultural da Unifor. Cada pin possui estados vazio/preenchido e conteúdo de álbum com ilustração, texto curto e fonte. Conquistar somente ao concluir a fase correspondente.

A associação exata entre cada tema e cada mapa ainda não foi aprovada. Proposta para revisão: Biblioteca — cordel e xilogravura; Parque/Praça — forró; Espaço Cultural — renda de bilro; Festival — papel cultural da Unifor. O tema da ficha não restringe perfis, pedidos ou receitas da fase.

## DEC-61 — Associação dos pins às fases aprovada

| Fase | Conteúdo do pin/ficha cultural |
| --- | --- |
| Biblioteca Central | Cordel e xilogravura |
| Parque Esportivo/Praça | Forró |
| Espaço Cultural | Renda de bilro |
| Festival | Papel cultural da Unifor |

O usuário aprovou essa distribuição. Cada pin é conquistado ao concluir sua fase, com estado vazio antes e preenchido depois; no álbum apresenta ilustração, texto e fonte. A associação cultural não restringe as receitas da fase. Progresso permanece separado por modo conforme DEC-51. Esta decisão resolve a associação pendente em DEC-60.

## DEC-62 — Direção de arte aprovada

O usuário aprovou estilo 2D com visão de cima e personagens chibi, seguindo os assets existentes; campus tropical com azul, verde e laranja como cores principais; animações de parado, caminhada e interação, com indicação própria de ansiedade; objetos interativos separados do fundo, incluindo componentes, mesas, balcões e decoração que encobre personagens; pins vazios/preenchidos legíveis em tamanho pequeno.

Esses itens são requisitos de produção, não declaração de que todas as animações e camadas já existam. Preservar fontes e registrar origem/licenças. O movimento em oito direções não exige oito conjuntos completos de sprites por esta decisão; a cobertura direcional das animações será detalhada na produção.

## DEC-63 — Textos, diálogos e tutorial aprovados

O usuário aprovou português brasileiro, falas curtas e tom universitário acolhedor. O Chanceler orienta antes de cada fase, sem interromper a partida. O rival provoca de forma leve e cômica. A ansiedade é tratada com respeito e kits de bem-estar não são apresentados como cura. Os textos culturais dos pins utilizam fontes verificáveis. O tutorial ensina na prática, sem obrigar o jogador a cometer erros.

Essas diretrizes orientam a produção e revisão dos textos; não significam que o banco completo de diálogos, os textos dos pins ou sua verificação de fontes já estejam concluídos. Permanecem válidas as variantes individual/cooperativa e as condições reais de sucesso/falha aprovadas anteriormente.

## DEC-69 — Evolução temática e bancadas

A [F03](features/F03-fundos-e-ambientacao.md) exibe o fundo original do lugar durante a partida, com cenário/móveis relacionados na planta jogável. Os sprites originais do elenco permanecem. Background é camada visual; não extrair colisões implícitas dos objetos pintados. A [F02](features/F02-mesas-de-materiais.md) reutiliza a bancada original de fornecimento, separando móveis e componentes.
