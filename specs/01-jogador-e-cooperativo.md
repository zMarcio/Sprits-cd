# 01 — Jogador, movimento e cooperação local

Status: incremento integrado implementado para testes; aceite humano pendente. Consulte [cobertura, parâmetros de teste e limitações](IMPLEMENTACAO_INTEGRADA.md). As decisões posteriores prevalecem sobre os contratos históricos abaixo.

## Objetivo e limites

Como calouro, quero percorrer uma sala em oito direções para ajudar colegas. Como dupla, queremos controlar dois calouros no mesmo campus e compartilhar a missão. O escopo inclui movimento, entradas independentes, colisão, aparência e encaminhamento das ações. Não inclui combate, multiplayer online nem um requisito novo de animação em oito direções.

Fontes: GDD-P005, P021–P024, P067, P109–P114; SB02, SB05. Arte atual oferece apenas frente/costas; locomoção diagonal não depende de criar sprites novos nesta etapa.

Decisão posterior do usuário: [DEC-18](decisions.md#dec-18--transporte-unitario-e-montagem-na-mesa-aprovada) substitui o inventário de três itens por transporte de um item por jogador e montagem nas mesas de trabalho. Os documentos originais continuam como referência histórica.

## Requisitos

| ID | Contrato verificável |
| --- | --- |
| JOG-01 | O calouro usa CharacterBody2D e move_and_slide; a entrada de movimento é normalizada/limitada para não ganhar velocidade na diagonal. Velocidade é um dado configurável, não uma constante de balanceamento imposta por esta spec. |
| JOG-02 | Movimento respeita os sólidos da fase. No cooperativo, os jogadores bloqueiam um ao outro e não podem atravessar seus corpos, conforme DEC-21. A rajada é uma contribuição ao vetor de movimento, nunca uma escrita de posição que atravesse sólidos ou o outro jogador. |
| JOG-03 | Modo individual cria um jogador controlável. Cooperativo local cria dois com canais de entrada independentes; selecionar 16 personagens da galeria não significa criar 16 jogadores. |
| JOG-04 | Controles-base aprovados: P1 usa WASD, P2 usa setas e ambos têm suporte a gamepads. As ações previstas no GDD permanecem P1: E interagir, Q descartar, Espaço encaminhar; P2: Enter interagir, Shift direito descartar, Ctrl direito encaminhar. Associação detalhada de dispositivos e remapeamento seguem DEC-16/spec 08, sem retirar o suporte aprovado. |
| JOG-05 | Ações discretas são emitidas uma vez por acionamento, respeitando contexto de fonte de materiais, mesa de trabalho, balcão ou Saúde. Segurar a tecla não duplica coleta, depósito, retirada de kit ou entrega por quadro. A montagem é automática conforme DEC-22, sem acionamento extra. |
| JOG-06 | No cooperativo, ambos compartilham o objetivo e o balcão. Cada jogador transporta no máximo um item, componente ou kit pronto, conforme DEC-18; os materiais depositados pertencem ao estado da mesa, não a espaços extras do jogador. Na disputa pelo mesmo item/kit, somente jogadores dentro do alcance de interação são elegíveis; vence quem acionou primeiro entre os elegíveis, conforme DEC-21. Proximidade é condição de alcance, não prioridade automática do mais próximo. Acesso às duas mesas compartilhadas segue DEC-24; empate exato além da precisão do registro requer fallback determinístico ainda não escolhido. Nenhuma operação duplica item ou recompensa. |
| JOG-07 | Pausa interrompe a simulação da rodada e os controles de gameplay, preservando navegação do menu. Diálogo inicial é confirmado antes da rodada, não durante cronômetro ativo. |
| JOG-08 | As aparências jogáveis aprovadas são o protagonista menino e a protagonista menina. No cooperativo não há repetição: P1 escolhe uma e P2 usa a restante. Preservar as escolhas em fases, diálogos e save. A galeria de 16 personagens não amplia essa seleção. Não acrescentar nome, curso ou biografia fixa não aprovados. |

## Contratos de integração propostos

- Cena reutilizável `Calouro `, com identidade de jogador e referência ao controlador de entrada. Recursos de arte de ` personagens/` podem ser reutilizados sem converter a galeria na campanha.
- Ações lógicas por jogador: mover, interagir, descartar, encaminhar. A nomenclatura exata de InputMap é uma decisão de implementação, desde que preserve isolamento e remapeamento.
- Saídas de interação: intenção com jogador, alvo, ação e ordem de acionamento; os sistemas 02/06 validam estado, alcance e atomicidade. A primeira intenção elegível vence a disputa pelo item. A precisão do registro e o fallback para empate exato são detalhes técnicos ainda a especificar; nenhuma prioridade fixa de P1 foi aprovada. A entrada não altera o inventário diretamente.
- Estados sugeridos: ativo, bloqueado por introdução, pausado e encerrado. São propostas de arquitetura, não novos modos de jogo.

## Cenários de aceite

| Caso | Dado / quando | Resultado esperado |
| --- | --- | --- |
| JOG-A01 | Mesma velocidade configurada e mesmo tempo; mover à direita e na diagonal em uma sala livre | Distância por segundo equivalente dentro de tolerância numérica definida pelo teste; nenhuma aceleração diagonal. |
| JOG-A02 | Sólido entre jogador e destino; mover contra ele, inclusive durante rajada | Não atravessa o obstáculo; posição permanece no espaço permitido. |
| JOG-A03 | Dois jogadores criados; P2 aperta uma seta e Enter | Somente P2 se move/interage; P1 mantém estado. Repetir com P1/gamepad após associação definida. |
| JOG-A04 | Jogador em alcance de uma bancada; segurar interagir por vários quadros | Apenas uma intenção por acionamento; novos itens exigem novos acionamentos segundo 02. |
| JOG-A05 | Rodada ativa e ambos em movimento; pausar e aguardar tempo real | Posições, cronômetro e paciência não avançam; fechar opções abertas da pausa não retoma antes do comando de retomada. |
| JOG-A06 | Escolha visual persistida; sair para mapa e abrir próxima fase | A mesma aparência é usada; em cooperação, falas de preparação contemplam a dupla. |
| JOG-A07 | Dois jogadores em lados opostos de um corredor; tentar atravessar o outro, inclusive sob rajada | Os corpos bloqueiam passagem; nenhum jogador atravessa o outro. |
| JOG-A08 | P1 seleciona menina, ou seleciona menino, no cooperativo | P2 recebe respectivamente menino ou menina. Não existe dupla com a mesma aparência; seleção se mantém nas fases, falas e save. |
| JOG-A09 | Ambos ao alcance do mesmo kit, com acionamentos em instantes distintos; repetir com o acionamento mais antigo fora do alcance | Na primeira execução vence quem acionou antes. Na segunda, a intenção fora do alcance é inelegível e vence a primeira intenção válida. O kit é transferido uma única vez. |

Verificação futura: cenas pequenas com controles simulados e relógio controlado para movimento/pausa; sessão manual com teclado e gamepads para isolamento, bloqueio entre jogadores e seleção complementar. O teste atual da galeria é evidência de base, não substitui esses cenários. As escolhas da spec 1 estão aprovadas em DEC-18/21; geometria do grid, remapeamento detalhado, acesso à mesa e fallback para empate exato são refinamentos dos contratos correspondentes, não funcionalidades já implementadas.

## Implementação para validação — incremento 01

Cena histórica do incremento 01: `scenes/validacao/spec_01.tscn`, preservada para validação. A cena inicial atual é `scenes/jogo/campanha.tscn`. Código reutilizável em `scripts/jogador/`: jogador CharacterBody2D, entradas independentes, sessão visual e roteador de intenções. A galeria original continua em `demo/galeria.tscn`.

Gamepads são associados explicitamente na seleção: cada jogador usa teclado ou um dispositivo; dois jogadores não podem compartilhar o mesmo gamepad. Teclado é compartilhável com mapeamentos distintos. Empate no mesmo microssegundo usa a ordem serial de recebimento de eventos, sem prioridade fixa de jogador. Preferência visual é gravada separadamente em `user://spec01_aparencia.cfg`; save de campanha e cenas futuras pertencem às specs seguintes.

O bloco único da sala é uma fixture para alcance, transporte unitário e disputa; não implementa bancadas, receitas, pedidos ou encaminhamento de Saúde. Q/Shift direito devolve o bloco somente ao alcance do alvo de teste. Ação de encaminhar apenas demonstra a intenção. A contribuição externa de velocidade existe para testar colisões; eventos de vento não foram implementados.

Evidência: `tests/spec_01_test.gd`, `tests/spec_01_resultado.json` e capturas em `tests/evidencias/`. Gamepads físicos, fases/diálogos reais e integração do save da campanha ainda não foram validados. Abertura de nova sala comprova retenção de aparência na sessão, não uma campanha pronta.
