# Plano de incrementos guiado por especificações

A ordem abaixo é a proposta histórica por incrementos. **DEC-65 tem precedência:** a implementação integrada foi autorizada para teste humano posterior. Consulte `IMPLEMENTACAO_INTEGRADA.md` para a cobertura executada e os limites atuais. O GDD registra seis sprints de duas semanas (GDD-P137–P155), mas esta organização não cria datas, atribui pessoas nem afirma que esse cronograma foi iniciado. Uma tarefa só fica concluída após verificação na build.

| Incremento | Resultado jogável / demonstrável | Specs e dependências | Porta de aceite |
| --- | --- | --- | --- |
| I0 — Base observada | Galeria existente preservada; sala de desenvolvimento preparada para o calouro |01 e estado atual | Distinguir galeria de fase; registrar versão Godot e geometria. Reusar arte sem alterar originais. |
| I1 — Primeiro atendimento | Biblioteca com um pedido, transporte de um item, depósitos sucessivos na mesa com capacidade para uma receita completa, autocraft, seleção de retirada e entrega |01 →03 catálogo simples →02 →04 FIFO/paciência →07 rodada →08 HUD mínimo | Executar ciclo de DEC-18/22/24; mãos ocupadas não recebem segundo item; sem duplicação entre mesa/transporte/entrega; feedback de perda de pontos/combo na entrega errada; expiração e resultado baseados no evento real. Resolver detalhes pertinentes de DEC-25, fronteira DEC-04 e término DEC-05 antes do aceite. |
| I2 — Sistemas exigidos | Fase 1 com alunos navegando e requisitos algorítmicos observáveis |05 A* →04 chegada limitada/min-heap/perfis (Poisson em revisão DEC-32); 03 receitas diretas/filtro; pilha em DEC-20 e DAG/Kahn em DEC-28 | Testar rotas com oráculo, fila versus urgência, fórmulas em relógio controlado e validade do catálogo. A demonstração de DAG/Kahn depende da decisão DEC-28, sem etapas intermediárias de gameplay. Sem substituir algoritmo próprio por recurso Godot; comprovar a pilha no uso que vier a ser aprovado. |
| I3 — Três áreas | Nove fases por dados, saúde, ventos, rival e introduções do Chanceler |06 depende 02/04/05; 07 dados; 09 conteúdo | Aviso 2 s, encaminhamento elegível, rival não combate, nenhum desbloqueio por apenas assistir à cena. Valores de cada fase revisados. |
| I4 — Campanha e opções | Festival, mapa BFS, save, álbum, resultados, cooperação e acessibilidade completos |07 →08 →09; 01 coop apoiado nos contratos atômicos de 02/04 | Percurso de 10 fases; salvar/reabrir; retry preserva conquistas; entrada de P2 isolada; duas mesas físicas utilizáveis por ambos sem retirada duplicada; Modo Tranquilo tem término definido. |
| I5 — Validação e entrega | Build Windows 11/Linux e apresentação com escopo real |10 e todas as specs anteriores | Testes de integração, artefatos executados, perfil de carga e desempenho medidos. Sem chamar conteúdo não implementado de pronto. |

## Backlog de preparação por incremento

- I1: respeitar transporte unitário DEC-18, autocraft DEC-22 e fechamento parcial DEC-24: capacidade da mesa suficiente para uma receita completa, seleção do item a retirar e receita ENADE aprovada. Definir em DEC-25 detalhes da interface, eventual processamento/incompatibilidades e penalidade de erro (valor, regra do combo, consumo do kit); criar componentes/kits e escolher mapa com geometria jogável e mesas interativas; escrever cenários de depósito/montagem/retirada/entrega; implementar uma rodada vertical completa.
- I2: definir política de grid; validar estruturas de dados isoladamente; integrar rotas e perfis; reproduzir falhas com sementes conhecidas; demonstrar que min-heap não reordena FIFO.
- I3: preencher DadosFase das três áreas; implementar eventos; revisar instruções do Chanceler; produzir os itens/ícones faltantes e colisões separadas dos backgrounds.
- I4: preencher dados do Festival; implementar grafo e persistência; revisar conteúdo cultural e acessibilidade; testar dois jogadores e retomada de menu/pausa.
- I5: reunir resultados de cenários, métricas de profiler, licenças de assets e builds verificadas em ambos os sistemas.

## Fluxo SDD por tarefa

1. Selecionar requisito e cenário de aceite desta pasta.
2. Resolver as decisões que afetam aquele cenário; registrar proposta versus decisão aprovada.
3. Descrever contrato de dados/interface e casos de falha.
4. Preparar a verificação comportamental apropriada, sem criar testes que apenas espelhem a implementação.
5. Implementar o menor incremento que cumpre o cenário e integrá-lo a uma build executável.
6. Registrar o resultado (passou/falhou/não executado), atualizar rastreabilidade e revisar antes de juntar à main, conforme GDD-P154–P155.

Mudanças no GDD devem entrar pela spec antes do código. Não é necessário aguardar todas as decisões da campanha para começar o incrementoI1.
