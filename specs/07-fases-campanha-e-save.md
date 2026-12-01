# 07 — Rodada, pontos, quatro fases, BFS e persistência

Status: incremento integrado implementado para testes; aceite humano pendente. Consulte [cobertura, parâmetros de teste e limitações](IMPLEMENTACAO_INTEGRADA.md). As decisões posteriores prevalecem sobre os contratos históricos abaixo.

## Objetivo e escopo

Como jogador, quero conhecer a meta, encerrar uma rodada com resultado verdadeiro e avançar quando os requisitos forem cumpridos. Quero repetir sem perder conquistas anteriores. Escopo: DadosFase, estados da rodada, pontuação, estrelas, grafo BFS, recompensas e save. Não inclui transformar 57 storyboards em 57 fases ou exigir 3 estrelas para toda conclusão.

Fontes: GDD-P035–P047, P051–P052, P066, P082–P089, P119; SB04–07, SB10–18, SB22–30, SB34–42, SB49–57.

Decisão posterior DEC-24 aprova perda de combo e pontos na entrega errada. A fórmula de entrega correta continua definida pelo GDD; valor da penalidade, forma exata de perda de combo e eventual piso da pontuação não foram escolhidos. Esses detalhes seguem DEC-25, sem inventar constantes de balanceamento.

## Requisitos

| ID | Contrato verificável |
| --- | --- |
| CAM-01 | Cada fase é uma tela com DadosFase: identificador, mapa, intervalos mínimo/máximo de chegada, tolerância de espera comum, receitas permitidas, duração/meta da rodada, frequência de vento, rival ativo e limiares de estrelas/desbloqueio. Criar nova fase não exige duplicar o controlador de rodada. |
| CAM-02 | Introdução/dica do Chanceler, tutorial inicial, resultado e desfecho ocorrem fora do cronômetro. A rodada só simula após confirmação; pausa interrompe todas as fontes de tempo de gameplay. |
| CAM-03 | Cada entrega válida calcula `100×(1+min(combo,15)×0,01)+20×P(t)/P0`, arredondado ao inteiro mais próximo (DEC-48). O combo representa acertos consecutivos anteriores: calcular a entrega com o combo atual e depois incrementá-lo; o bônus é limitado a 15%. A primeira entrega tem bônus de combo zero; a segunda, 1%. P(t)/P0 é a fração de orçamento de paciência restante, limitada a [0,1], inclusive para alunos ansiosos. Entrega errada ou abandono zera o combo. Não pontuar por fala ou por visual de entrega não validada. |
| CAM-04 | DEC-46: no modo normal, a rodada termina quando o cronômetro chega a zero, inclusive por penalidade de abandono; atingir a meta antes disso não encerra a rodada. Fecha entrada de eventos e produz resultado com pontos, aprovação, pin, combo máximo e alunos perdidos/encaminhados quando aplicável. Corrida entre último pedido e término segue DEC-04. |
| CAM-05 | DEC-45: existem quatro fases sequenciais: 1 Biblioteca Central, 2 Parque Esportivo/Praça, 3 Espaço Cultural, 4 Festival. A dificuldade cresce segundo os quatro níveis aprovados. O Festival reúne todos os perfis e kits, incluindo ENADE. A distribuição final de receitas por fase deve conciliar esta composição com a tabela inicial de perfis da spec4; não presumir essa reconciliação concluída. |
| CAM-06 | Grafo de campanha representa adjacências; BFS calcula áreas alcançáveis a partir do progresso e das condições de desbloqueio. Alcançabilidade no grafo não dispensa conferir limiares; assistir a uma cena não libera nó. |
| CAM-07 | DEC-46 substitui estrelas por um pin de conclusão por fase, com dois estados visuais: vazio (não concluída) e preenchido (concluída). Não há três níveis de medalha ou estrelas. No modo normal, atingir a meta de pontos garante aprovação da tentativa; a rodada segue até o cronômetro zerar, quando registra resultado, preenche o pin e libera a próxima fase. A aprovação atingida não é revogada por penalidades posteriores na mesma tentativa. DEC-51: Modo Tranquilo não tem limite de tempo e encerra ao atingir a meta, com pins, desbloqueios e recordes separados do modo normal. |
| CAM-08 | Conclusão de área pode liberar a camisa de curso prevista. Primeira entrega cultural válida libera ficha associada sem duplicação. Cada conquista depende de evento de gameplay confirmado. |
| CAM-09 | Persistir progresso em ` user://`com ConfigFile: conclusões/resultados, desbloqueios, fichas/cosméticos, aparência e estado necessário para voltar ao mapa. DEC-49: salvar automaticamente ao concluir cada fase; preservar pins, fases liberadas e a maior pontuação por fase. Separação das opções e recuperação de erro seguem DEC-12. |
| CAM-10 | Retry reinicia a rodada correspondente, não a campanha; preserva conquistas salvas. Retorno ao mapa usa progresso real. Sair de rodada ativa exige confirmação e informa que a rodada não concluída não vira uma vitória salva. |
| CAM-11 | Save inválido/erro de gravação gera retorno tratável; não anunciar conquista persistida se a escrita falhou. Versionamento/recuperação e compatibilidade precisam ser aprovados em DEC-12. |
| CAM-12 | Entrega errada aplica uma vez −10 pontos, combo zero, sem consumo do kit e sem desconto extra de tempo. Abandono aplica −20 pontos, −5 s de rodada e combo zero, preservando materiais/kits. Pontos e tempo têm piso zero. Aprovação DEC-33; não aplicar repetidamente por quadro. |

## Dados e estados propostos

Estados de rodada: preparação/introdução → ativa ↔ pausada → encerrada → resultado → mapa/retry/desfecho. O estado encerrado é uma barreira: eventos atrasados não mudam o resultado. Essa modelagem é proposta de integração para concretizar as diretrizes narrativas.

Campos mínimos de resultado: fase, modo, pontos, comboMáximo, alunosAtendidos, alunosPerdidos, alunosEncaminhados, estrelas e condiçãoDeConclusão. Os valores de balanceamento permanecem pendentes. Aluno encaminhado não é abandono.

## Fases e ligação narrativa

| Fase | Área | Papel na campanha |
| --- | --- | --- |
| 1 | Biblioteca Central | Introdução à montagem e entrega |
| 2 | Parque Esportivo/Praça | Mais receitas e dificuldade crescente |
| 3 | Espaço Cultural | Receitas culturais e interferências mais frequentes |
| 4 | Festival | Todos os perfis e kits, incluindo alunos padrão ENADE |

DEC-45 substitui a divisão original de dez fases do GDD. Os 57 storyboards continuam fontes narrativas; sua redistribuição por estas quatro fases ainda precisa ser detalhada, sem tratá-los como fases adicionais.

SB01–06 preparam menu/prólogo/campanha; SB50–53 são desfecho condicionado; SB54–57 são álbum/opções/retry/saída.

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| CAM-A01 | Dica inicial aberta; aguardar tempo real e confirmar | Antes da confirmação, nenhum ponto/paciência/spawn/cronômetro avança. Após confirmar, rodada ativa inicia uma vez. |
| CAM-A02 | Base 100, combo atual 2 e P/P0=0,5 | Entrega gera 112 pontos (102 de base com combo + 10 de paciência); combo passa a 3 após o acerto. |
| CAM-A03 | Pontuação abaixo do requisito de avanço; exibir resultado | Não liberar próxima fase nem exibir celebração; oferecer SB56. No sucesso, abrir apenas nós cujas condições foram cumpridas. |
| CAM-A04 | Grafo Biblioteca→Parque→Cultural→Festival; progresso atende só Biblioteca | BFS/condições permitem o próximo nó cabível; nós posteriores continuam bloqueados conforme requisitos. |
| CAM-A05 | Conquista salva; falhar e repetir a fase seguinte | Conquista anterior permanece, rodada atual reinicia sem fila/inventário/pontuação residual. |
| CAM-A06 | Salvar e iniciar outra sessão | Recuperar conclusões, fichas e aparência; mapa retoma contexto salvo sem inventar conclusão. |
| CAM-A07 | Modo Tranquilo ativo | Sem término por cronômetro e sem 3 estrelas; conclusão continua alcançável pelo gatilho aprovado. |
| CAM-A08 | Arquivo corrompido ou escrita negada | Política de recuperação/mensagem aprovada; não travar em loop nem declarar gravação bem-sucedida. |
| CAM-A09 | Rodada ativa, pontos e combo acumulados; confirmar uma entrega errada | Registrar uma tentativa inválida e aplicar uma única perda de pontos e combo segundo os parâmetros/políticas que forem definidos em DEC-25. O resultado não inclui aluno atendido ou recompensa de acerto; a verificação não escolhe valor, piso ou consumo do kit por suposição. |

Verificação: domínio com relógio/eventos conhecidos, matrizes de grafo/progresso, teste de salvar/carregar em diretório de usuário isolado, percurso manual das quatro fases após conteúdo pronto. DEC-04/05/06/12 e os detalhes de penalidade em DEC-25 são decisões centrais.

## Atualização da spec 4 — DEC-30/31

Chegada e tolerância do NPC são dados separados do cronômetro da rodada. Teste inicial de paciência:40/30/23/18s nas fases1–4, começando no spot de espera. Perfis da mesma fase têm tolerância igual. Os valores não fecham os tempos das fases nem extrapolam para fases seguintes.

Abandono gera perda de pontos, combo e tempo conforme a intenção do usuário. DEC-33 fixou −5s do cronômetro da rodada, −20pontos e combo zero por abandono, com piso zero. Não cobrar repetidamente por quadro.

## DEC-45 — Campanha reduzida para quatro fases

O usuário aprovou a proposta de Biblioteca Central → Parque Esportivo/Praça → Espaço Cultural → Festival, com os papéis da tabela acima. Os quatro níveis de dificuldade passam a acompanhar essas quatro fases. O elenco e as receitas por fase exigem reconciliação explícita: a tabela inicial da spec4 só introduzia Artes/Design no nível quatro, enquanto agora a fase três é cultural. Não alterar silenciosamente as aprovações anteriores; revisar a distribuição durante esta spec. Condição de vitória, duração, metas, estrelas e política de save continuam em definição.

## DEC-46 — Meta, encerramento e pin binário

O usuário aprovou tempo e meta de pontos por fase; alcançar a meta garante aprovação, mas a rodada continua até o fim do tempo. Atingimento é memorizado nesta tentativa, preservando aprovação mesmo se houver perda posterior de pontos. Se a meta não for alcançada, oferecer nova tentativa. Ao encerrar com aprovação, liberar a próxima fase. Tempos e metas numéricos ainda precisam de definição.

O usuário substituiu as três estrelas por um item visual de conclusão semelhante a medalha/botton/pin, vazio antes de passar e preenchido depois. Usar um pin por fase, binário, sem classificação bronze/prata/ouro ou fragmentos. A arte exata ainda será detalhada; nenhum asset foi criado nesta decisão. Campos históricos de estrelas e referências anteriores nesta spec ficam substituídos por aprovação/pin, inclusive resultado, save e telas. Repetir ou falhar depois não apaga um pin já conquistado.

## DEC-47 — Tempos, metas e base de pontuação para teste

O usuário aprovou a seguinte configuração inicial, sujeita a testes de balanceamento:

| Fase | Duração | Meta de pontos |
| --- | --- | --- |
| Biblioteca Central | 180 s | 500 |
| Parque Esportivo/Praça | 180 s | 700 |
| Espaço Cultural | 180 s | 900 |
| Festival | 240 s | 1200 |

Entrega correta tem base de 100 pontos, antes de bônus de combo e paciência. Esta aprovação não define o valor da gorjeta, arredondamento, teto de combo nem sua atualização; esses detalhes continuam pendentes. Aplicar as penalidades já aprovadas em DEC-33. Meta atingida garante aprovação conforme DEC-46, mas a rodada continua até o cronômetro zerar.

## DEC-48 — Combo de 1% até 15% e bônus de paciência

O usuário alterou a proposta: combo cresce em um ponto percentual por entrega correta, até o máximo de 15%, substituindo a proposta de 10% até 50% e a fórmula original do GDD. Aplicar bônus com os acertos anteriores e incrementar após a entrega, conforme proposta de bônus na próxima entrega. Base 100; primeiras entregas têm base com combo de 100, 101, 102… até 115 pontos. A sequência pode continuar, mas não aumenta o bônus além de 15%.

Aprovado bônus de paciência de até 20 pontos, proporcional ao orçamento restante, e arredondamento do resultado de cada entrega ao inteiro mais próximo. Proposta técnica para empates de arredondamento: metade para cima; ainda não especificada pelo usuário. Entrega errada e abandono zeram combo conforme DEC-33, sem outras alterações nas penalidades.

## DEC-49 — Salvamento automático e repetição

O usuário aprovou salvar automaticamente ao concluir cada fase, guardando pins, fases liberadas e melhor pontuação. Repetições nunca apagam conquistas anteriores nem substituem um recorde por resultado inferior. Não salvar o estado intermediário da rodada: sair durante uma rodada faz essa fase recomeçar do início quando retomada, sem recuperar fila, inventário ou cronômetro parcial. Preservar progresso já concluído. O estado de conclusão/pin e o recorde são independentes: uma pontuação final menor não revoga aprovação atingida durante a rodada. Tratamento de save corrompido e erro de escrita ainda precisa de definição.

## DEC-50 — Perfis e kits por fase aprovados

Biblioteca: Medicina, Direito e padrão ENADE com seus três kits. Parque/Praça: mesmos perfis mais Educação Física, acrescentando energia e antiestresse (cinco kits). Espaço Cultural: anteriores mais Artes/Design, acrescentando cordel e forró (sete kits). Festival: todos os perfis e sete kits. Cada perfil pede somente seu próprio escopo. Esta decisão reconcilia a tabela inicial da spec4 com a campanha reduzida de DEC-45, sem alterar tempos, limites, ansiedade ou pontuação aprovados.

## DEC-51 — Modo Tranquilo mantido

O usuário aprovou manter o Modo Tranquilo: sem limite de tempo de rodada e encerramento assim que atingir a meta de pontos da fase. Progresso separado por modo, incluindo pins, fases liberadas e melhores pontuações; uma conclusão tranquila não libera automaticamente progresso no modo normal. Aplicar salvamento automático e preservação de conquistas dentro de cada modo.

A ausência de cronômetro elimina o desconto de cinco segundos de rodada por abandono neste modo; manter perda de pontos e combo. A decisão não remove a paciência dos NPCs, nem altera receitas ou o escopo dos pedidos. Eventuais ajustes adicionais de dificuldade exigem decisão própria.

## DEC-52 — Recuperação e falhas de salvamento

O usuário aprovou manter uma cópia de segurança do último save válido. Se o principal estiver corrompido, validar e recuperar a cópia, informando o jogador. Uma gravação falha não deve sobrescrever a última cópia válida. Se houver falha ao gravar, preservar o progresso em memória durante a sessão e oferecer “Tentar salvar novamente”; não anunciar persistência antes do sucesso. Não prometer preservar progresso não gravado depois de fechar o jogo. Política para principal e backup ambos inválidos ainda requer definição; não apagar arquivos automaticamente.

## DEC-59 — Ficha cultural e pin são o mesmo colecionável

O usuário esclareceu que a ficha cultural é o próprio item de medalha/pin/botton de conclusão, não uma segunda categoria de recompensa. Representar o mesmo colecionável vazio antes de conquistar e preenchido após passar a fase; sua entrada no álbum apresenta ilustração, texto cultural e fonte. Manter vínculo à conclusão real da fase e progresso separado por modo. Esta decisão substitui a proposta de fichas independentes/opcionais por receita; não exigir coletar uma ficha adicional para liberar a campanha.

Há quatro fases e cinco temas culturais propostos (cordel, xilogravura, renda de bilro, forró e papel cultural da Unifor). Quantidade e associação final de temas a pins ainda precisam ser confirmadas; não criar automaticamente um quinto pin nem mudar a condição de desbloqueio para primeira entrega cultural.

## DEC-60 — Quantidade de pins

Quatro pins culturais aprovados, um por fase. Cordel e xilogravura compartilham uma ficha, permitindo representar cinco temas em quatro itens. A associação implementada em `data/fases.json` é: Biblioteca → Cordel e xilogravura, Parque/Praça → Forró, Espaço Cultural → Renda de bilro, Festival → Universidade e cultura. Não adicionar um quinto item.

## DEC-61 — Associação dos pins às fases aprovada

| Fase | Conteúdo do pin/ficha cultural |
| --- | --- |
| Biblioteca Central | Cordel e xilogravura |
| Parque Esportivo/Praça | Forró |
| Espaço Cultural | Renda de bilro |
| Festival | Papel cultural da Unifor |

O usuário aprovou essa distribuição. Cada pin é conquistado ao concluir sua fase, com estado vazio antes e preenchido depois; no álbum apresenta ilustração, texto e fonte. A associação cultural não restringe as receitas da fase. Progresso permanece separado por modo conforme DEC-51. Esta decisão resolve a associação pendente em DEC-60.

## DEC-69 — Evolução temática e bancadas

A [F04](features/F04-escopo-de-alunos-e-materiais.md) substitui DEC-50 quanto aos perfis/receitas: especialização temática nos três primeiros mapas, com todos no Festival. Componentes resultam dessas receitas, sem materiais alheios. Sequência, IDs, metas, duração, pins e save não mudam.
