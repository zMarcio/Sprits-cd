# 02 — Transporte de um item, mesas de trabalho e atendimento

Status: incremento integrado implementado para testes; aceite humano pendente. Consulte [cobertura, parâmetros de teste e limitações](IMPLEMENTACAO_INTEGRADA.md). As decisões posteriores prevalecem sobre os contratos históricos abaixo.

## Objetivo e escopo

Como jogador, quero buscar um componente por vez, colocá-lo numa mesa de trabalho, voltar para buscar o próximo e montar o kit pedido pelo aluno. Depois de pronto, retiro o kit da mesa e o entrego no balcão. Cada kit conta como um item transportado.

O escopo inclui fonte de materiais, proximidade, transporte unitário, depósito na mesa, persistência dos componentes, montagem, retirada e entrega. Não inclui montagem dentro do inventário, combinação automática no balcão nem espaços ocultos para carregar componentes adicionais.

Fontes históricas: GDD-P008–P012, P023–P024, P053–P062, P109–P114; SB07–09, SB13, SB20–21, SB32, SB36–37, SB44, SB48. A decisão posterior do usuário [DEC-18](decisions.md#dec-18--transporte-unitario-e-montagem-na-mesa-aprovada) prevalece sobre a pilha de três itens desses documentos. Originais e extratos permanecem inalterados. O requisito acadêmico de pilha precisa ser conciliado separadamente em DEC-20.

## Fluxo confirmado

1. O aluno solicita um kit, por exemplo Livro de Biologia + Estetoscópio.
2. O jogador pega o Livro de Biologia na fonte de materiais: seu único espaço fica ocupado.
3. Deposita o livro na mesa de trabalho: o espaço de transporte fica livre e o livro permanece na mesa.
4. Busca o Estetoscópio e o deposita nessa mesa, em uma segunda viagem.
5. A montagem combina os componentes e produz um novo item, o Kit de Medicina, na mesa.
6. Com o espaço livre, o jogador pega o kit e leva ao balcão para atender o aluno da fila.

O exemplo de Medicina usa dois componentes. DEC-24 aprova também a receita ENADE com três e determina que cada mesa comporte todos os componentes da receita em montagem; o catálogo atual exige pelo menos três. Isso não significa estoque ilimitado nem várias receitas simultâneas. DEC-22 aprova autocraft ao completar os componentes corretos, sem outro acionamento; não foi acrescentada espera de processamento. A referência a Overcooked descreve coleta e montagem em estações; não aprova cozimento, fogo, queima ou lavagem.

## Requisitos

| ID | Contrato verificável |
| --- | --- |
| INV-01 | Cada jogador transporta no máximo um item: componente ou kit pronto. Estado do transporte é vazio ou ocupado por um item identificado. Kit não amplia capacidade. |
| INV-02 | Uma fonte de materiais fornece o item configurado quando o jogador está em alcance, com espaço livre e confirma a interação. Sair do alcance invalida a intenção. |
| INV-03 | Com as mãos ocupadas, tentar coletar outro componente ou retirar um kit é recusado sem substituir, perder ou duplicar o item já carregado. A interface informa que é preciso liberar o espaço. |
| INV-04 | Ao se aproximar da bancada, o jogador vê uma UI de inventário com os itens efetivamente nela depositados. Seleciona um item para retirar, desde que continue ao alcance e tenha o único espaço de transporte livre. Retirar um componente não o destrói nem retira todos os outros. Descarte de kit pronto e reversão de um kit aos ingredientes continuam pendentes em DEC-25. |
| INV-05 | O balcão recebe o kit produzido pela receita e valida o pedido do primeiro aluno atendível da fila FIFO do ponto de entrega escolhido. Ingredientes soltos não são combinados no balcão. Um ícone de urgência não autoriza atender fora da ordem. |
| INV-06 | Entrega válida é uma operação única: validar o kit e o pedido, consumir o item entregue, concluir pedido, retirar aluno e emitir pontuação/recompensa uma vez. |
| INV-07 | Entrega errada retorna feedback, não conclui o pedido, zera combo e desconta 10 pontos uma vez por tentativa, com piso zero. O kit permanece com o jogador e não há desconto extra de tempo, conforme DEC-33. |
| INV-08 | Ao completar os componentes corretos na mesa, a receita realiza autocraft conforme DEC-22/03, sem ação extra de montagem. Componentes necessários são consumidos uma vez e geram um novo item na mesa, sem ocupar automaticamente o inventário do jogador. O jogador precisa retirá-lo. |
| INV-09 | Durante vento/rival, a fonte mostra o item efetivamente disponível. Atomicidade entre troca e coleta segue DEC-10. Efeitos sobre componentes ou kits já depositados nas mesas não estão aprovados; não estender o evento a esses objetos por suposição. |
| INV-10 | Após fechamento da rodada, coleta, depósito, montagem, retirada ou entrega não alteram o resultado encerrado. Fronteira entre última entrega e término segue DEC-04. |
| INV-11 | Depositar transfere o item carregado para o estado da mesa e libera o espaço do jogador. O componente continua lá quando o jogador se afasta; não é um segundo inventário oculto carregado com ele. |
| INV-12 | Retirar um kit pronto transfere um único resultado da mesa ao jogador com espaço livre. A mesa deixa de disponibilizar esse mesmo resultado; duas retiradas não podem duplicá-lo. |
| INV-13 | A capacidade da mesa comporta a receita completa; para o catálogo atual, ao menos três componentes. O gatilho automático segue DEC-22. Componentes depositados podem ser retirados seletivamente pela UI; depósitos incompatíveis são recusados conforme DEC-27, mantendo o item com o jogador. Demais detalhes residuais seguem DEC-25. Operações concorrentes preservam não duplicação e prioridade de DEC-03/21. |
| INV-14 | O painel da bancada reflete o conteúdo atual, inclusive quando o outro jogador o altera. Uma seleção obsoleta de item já retirado não duplica nem substitui outro item. A UI não aumenta a capacidade de transporte. |
| INV-15 | No modo cooperativo existem duas mesas de montagem. Ambas podem ser usadas pelos dois jogadores: um pode depositar um componente, o outro completar a mesma receita e retirar o kit. Não são mesas exclusivas de P1/P2. |

## Contratos de dados propostos

- `Item`: identificador estável, rótulo, ícone, categoria e, para resultado, referência da receita/etapa que o criou.
- `FonteMateriais`: item fornecido e área de interação. Fornecimento e mesa de montagem têm responsabilidades distintas.
- `InventarioJogador`: zero ou um item. Operações de pegar/liberar/entregar são atômicas.
- `MesaTrabalho`: estação genérica para todas as receitas, com componentes depositados, consulta ao catálogo e resultado quando houver. A mesa não possui receita ou kit fixo no desenho: bancada, componentes e resultado usam sprites separados (DEC-26). Estados vazia/com componentes/com resultado são dados de gameplay, não PNGs com um kit específico embutido. Estado temporizado de processamento só deve ser acrescentado se for aprovado.
- `ResultadoInteracao`: operação, jogador, alvo, sucesso/recusa e motivo para o HUD. O consumo parcial não deve ficar exposto durante falha ou concorrência.

As nomenclaturas são propostas técnicas. A UI de retirada aparece ao aproximar-se da bancada, conforme DEC-24; teclas de navegação/confirmação, layout cooperativo e política de pausa do painel não foram definidos nesta escolha e seguem DEC-25/spec 08.

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| INV-A01 | Jogador vazio; pegar A e tentar pegar B | Carrega somente A; B não substitui nem cria um segundo espaço. |
| INV-A02 | Jogador carrega A; depositar numa mesa e se afastar | Jogador fica livre; A continua nessa mesa. Buscar B não remove A. |
| INV-A03 | Pedido de Medicina; depositar Livro e depois Estetoscópio em viagens separadas, sem acionar outra tecla de montagem, retirar e entregar | Ao completar a receita, autocraft gera um Kit de Medicina na mesa uma única vez; ele é retirado e entregue separadamente. Componentes não são entregues soltos. Um aluno é concluído e pontua uma vez. |
| INV-A04 | Pedido de Direito e combo ativo; tentar entregar kit incompatível com penalidade configurada D e pontos suficientes | Pedido não é concluído; combo é interrompido e desconta D uma vez por tentativa. Não monta receita no balcão. D=10 aprovado em DEC-33; piso de pontos zero, combo zerado e kit mantido com o jogador. |
| INV-A05 | Primeiro aluno A e aluno B urgente na mesma fila; jogador carrega somente o kit de B | Não concluir B fora da FIFO; Saúde continua uma exceção específica da 06. |
| INV-A06 | Dois jogadores tentam retirar o mesmo kit pronto ou entregar ao mesmo pedido no mesmo tick | No máximo uma transferência/conclusão/recompensa; a outra intenção vê o estado atualizado. Desempate segue DEC-03. |
| INV-A07 | Kit pronto na mesa; jogador já carrega um componente e tenta retirá-lo | Kit permanece na mesa e componente permanece com o jogador, sem substituição ou duplicação. |
| INV-A08 | Rodada encerrada; chega intenção atrasada de montar, retirar ou entregar | Nenhuma alteração de resultado, ficha ou progresso; nenhum kit duplicado. |
| INV-A09 | Receita ENADE com três componentes válidos | Os três são depositados individualmente, em qualquer ordem; somente ao completar ocorre a montagem direta do kit, sem criar item intermediário ou exigir uma ação adicional. |
| INV-A10 | Depositar Bolsa reutilizável, Bloco de anotações e Guia de Preparação para o ENADE na mesma mesa, em três viagens | Todos os componentes cabem; ao completar os três, autocraft gera um Kit de Preparação para o ENADE. Retirada e entrega seguem o fluxo normal. |
| INV-A11 | Mesa com componentes A e B; jogador vazio se aproxima e seleciona B na UI | Painel mostra A/B; somente B passa ao jogador e A permanece na mesa. Com mãos ocupadas ou fora do alcance, a retirada é recusada sem perda. |
| INV-A12 | Cooperativo com dois jogadores | Existem duas mesas. Em cada uma, P1 e P2 conseguem contribuir para a mesma montagem e retirar o resultado, respeitando alcance, espaço livre e disputa de DEC-21. |

Verificação futura: invariantes vazio/ocupado e transferências atômicas; integração fonte → transporte → mesa → kit → transporte → balcão → fila → pontos; coerência visual das fontes após vento. DEC-01/02/03/04/10/19 afetam o aceite dos detalhes restantes. Nenhum teste ou código de gameplay foi criado nesta revisão documental.

## Interface das mesas — DEC-54

Aprovado: abrir ao se aproximar, fechar ao se afastar, sem pausar. Com mãos livres, toque em interação seleciona o próximo item; segurar confirma retirada. Identificar jogador/mesa; revalidar conteúdo e alcance. Com mãos ocupadas, apenas depósito de componente compatível, sem retirada simultânea. Limiar de pressão prolongada será calibrado.

## DEC-69 — Evolução temática e bancadas

A [F02](features/F02-mesas-de-materiais.md) apresenta os componentes sobre bancadas de estoque físicas. A coleta continua com mãos livres, um componente por interação e reposição automática. Montagem e retirada seletiva continuam em mesas próprias; os três pontos atendem as filas.
