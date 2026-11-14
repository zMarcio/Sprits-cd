# 03 — Receitas diretas, combinações e filtro de componentes

Status: incremento integrado implementado para testes; aceite humano pendente. Consulte [cobertura, parâmetros de teste e limitações](IMPLEMENTACAO_INTEGRADA.md). As decisões posteriores prevalecem sobre os contratos históricos abaixo.

## Objetivo e limites

Como jogador, quero reunir os componentes de um pedido em qualquer ordem e obter o kit diretamente. Não existem produtos intermediários, etapas de preparação ou um kit usado para construir outro. A bancada genérica consulta o catálogo e aceita apenas depósitos que mantenham uma receita possível.

Fontes históricas: GDD-P009–012, P028, P057–060; SB08–09, SB20–21, SB32, SB36–37 e SB44. As decisões posteriores DEC-18/22/24/26/27 prevalecem sobre o inventário de três itens e as receitas por etapas do GDD. Os extratos originais permanecem intactos. A exigência acadêmica de DAG/Kahn precisa de reconciliação em DEC-28; não criar etapas ocultas para alegar cumprimento.

## Requisitos

| ID | Contrato verificável |
| --- | --- |
| REC-01 | Cada receita direta possui ID, multiconjunto de componentes e ID do kit resultante. Todos os componentes são itens básicos; nenhum kit/intermediário é ingrediente. A receita pode conter dois ou três componentes no catálogo atual; não confundir quantidade de componentes com etapas. |
| REC-02 | A consulta usa chave canônica dos identificadores ordenados e unidos por `\|`, preservando multiplicidade. Exemplo: `agua\|maca`. A consulta ao Dictionary tem custo médio O(1) após construir a chave; ordenar a chave não é O(1). Os ingredientes ficam na mesa, não simultaneamente nas mãos do jogador. |
| REC-03 | A ordem de depósito não altera o resultado. Livro + Estetoscópio e Estetoscópio + Livro formam o mesmo kit. Um componente excedente ou repetido além da receita não é aceito. |
| REC-04 | Após o primeiro componente, o conjunto de receitas candidatas é filtrado pelo conteúdo da mesa. Um novo depósito só é aceito se os componentes acumulados ainda couberem em pelo menos uma receita válida. Não escolher arbitrariamente a primeira receita cadastrada quando houver várias candidatas. |
| REC-05 | Referência a item inexistente, componente/resultante inválido ou duas receitas com a mesma chave e resultados distintos impedem o catálogo de ser tratado como válido. Retornar erro contextual antes da rodada. |
| REC-06 | Balão e UI exibem componentes necessários e presentes, sem instruir etapas intermediárias ou ordem de depósito. Se a mesa mantiver várias receitas candidatas, a apresentação não transforma uma delas em escolha definitiva por suposição. |
| REC-07 | Ao completar exatamente uma receita válida, autocraft consome os componentes necessários uma vez e deixa um kit pronto na mesa. Não há ação extra, espera de preparo ou transformação intermediária. O kit deve ser retirado e transportado para entrega. |
| REC-08 | Primeira entrega válida de receita cultural com ficha associada libera a ficha uma vez; consultar, montar ou falhar em entregar não libera a coleção. |
| REC-09 | Componente incompatível é recusado sem sair das mãos do jogador, sem substituir itens da bancada e sem gerar kit inválido. Retirada seletiva pela UI permite mudar o conteúdo da mesa e recalcular as receitas candidatas. |

## Catálogo inicial aprovado

Catálogo baseado nos 15 componentes e sete visuais de kits já disponíveis. O usuário confirmou as sete receitas como catálogo inicial em DEC-29, sem exigir arte nova. As seis primeiras se originam dos exemplos do GDD; a receita ENADE foi aprovada antes em DEC-24.

| Componentes | Resultado | Situação |
| --- | --- | --- |
| Livro de Biologia + Estetoscópio | Kit de Medicina | Aprovado em DEC-29; exemplo do GDD |
| Vade Mecum + Caneta | Kit de Direito | Aprovado em DEC-29; exemplo do GDD |
| Maçã + Água | Combo Energia | Aprovado em DEC-29; exemplo do GDD |
| Chá de Camomila + Cartilha de Saúde Mental | Kit Antiestresse | Aprovado em DEC-29; exemplo do GDD |
| Xilogravura + Cordel | Varal de Cordel | Aprovado em DEC-29; exemplo do GDD |
| Sanfona + Zabumba | Trio de Forró | Aprovado em DEC-29; nome do combo |
| Bolsa reutilizável + Bloco de anotações + Guia de Preparação para o ENADE | Kit de Preparação para o ENADE | Aprovado em DEC-24 |

Os componentes generalistas não são curingas. O kit ENADE contém três componentes, mas só uma montagem direta. Não criar automaticamente receitas adicionais a partir de combinações entre os componentes disponíveis. Consulte o [catálogo](catalogo-itens.md).

## Exemplo do filtro na bancada

- Primeiro depósito Livro de Biologia: a candidata é a receita de Medicina; aceitar Estetoscópio, recusar Caneta.
- Primeiro depósito Bolsa reutilizável: aceitar Bloco de anotações ou Guia ENADE em qualquer ordem. Após o segundo componente válido, ainda falta o terceiro; não recusar o segundo só porque ele ainda não completa o kit sozinho.
- Ao retirar um componente pela UI, recalcular as candidatas a partir dos itens que permaneceram. Mesa vazia volta ao estado inicial, apta a começar outra receita.

## Estação e contrato de dados propostos

DEC-26 estabelece uma estação reutilizável para qualquer receita. Bancada, ingredientes e resultado usam sprites separados. `Receita`: id, componentes/multiconjunto, idResultado e fichaCulturalOpcional. O balcão valida a identidade do kit pronto; não monta a receita a partir de componentes soltos.

Proposta técnica do filtro: para o conteúdo T da mesa, manter as receitas cujo multiconjunto contém T. Um depósito x é admissível quando existe candidata que contenha T + x. Correspondência exata gera o kit. A mesma regra é usada em ambas as mesas do cooperativo, com as garantias de atomicidade da 02.

O catálogo aprovado não possui receitas em que uma combinação pronta seja subconjunto estrito de outra. Caso futuras receitas introduzam esse conflito, revisar a validação/seleção antes de incluí-las: o autocraft imediato de uma combinação menor não pode tornar a receita maior impossível em certa ordem. Não escolher uma prioridade silenciosamente.

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| REC-A01 | Depositar Maçã + Água e repetir em ordem inversa | O mesmo Combo Energia é produzido diretamente uma vez em cada montagem. |
| REC-A02 | Catálogo com mesma chave de ingredientes e resultados diferentes | Validação acusa ambiguidade antes de iniciar, identificando as receitas. |
| REC-A03 | Livro de Biologia na mesa; tentar depositar Caneta e depois Estetoscópio | Caneta é recusada e permanece com o jogador; livro permanece na mesa. Após liberar as mãos pela regra apropriada e trazer Estetoscópio, a receita válida forma Kit de Medicina. |
| REC-A04 | Bolsa na mesa; depositar Bloco e Guia, depois repetir nas outras ordens | Segundo componente compatível é aceito mesmo sem completar; o terceiro produz um único Kit ENADE. Todas as ordens válidas dão o mesmo resultado. |
| REC-A05 | Receita aponta para componente ou resultado inexistente | Erro contextual antes da rodada; não criar pedido quebrado. |
| REC-A06 | Completar receita, sem pressionar tecla extra de montagem | Componentes são consumidos uma vez e aparece um único kit pronto, sem espera/intermediário. Retirar exige mãos livres e não duplica o resultado. |
| REC-A07 | Entregar duas vezes a mesma receita cultural associada a ficha | Dois atendimentos válidos; ficha e aviso de novidade liberados apenas na primeira entrega. |
| REC-A08 | Receita de teste A+B e outra A+C, sem kit intermediário; depositar A | B e C continuam alternativas válidas. Escolher uma delas forma o resultado correspondente; a primeira receita da lista não bloqueia a outra. Não incorporar essa fixture ao lore. |
| REC-A09 | Retirar pela UI o único componente de uma mesa parcial | Mesa vazia fica apta a iniciar qualquer receita permitida; candidatas antigas não ficam travadas. |

Verificação futura: chaves com multiplicidade, compatibilidade por multiconjunto, permutações de ingredientes, referências inválidas, autocraft atômico e integração fonte → mesa → kit → balcão. Não foram implementados código ou testes nesta revisão documental.

## DEC-69 — Evolução temática e bancadas

A [F04](features/F04-escopo-de-alunos-e-materiais.md) exige whitelist explícita de receitas por fase além dos perfis. Depósito/candidatas, fontes, sorteio de pedidos e receitas da pausa compartilham esse escopo; uma receita do mesmo perfil pode ficar desabilitada. O catálogo global mantém as sete receitas.
