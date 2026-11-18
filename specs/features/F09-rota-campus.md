# F09 — Rota do campus e identidade do festival

Em 18/11/2026, Huan pediu uma interface com identidade própria e um mapa em que cada fase abre depois da conclusão da anterior. Esta entrega atualiza a preparação (F08), o mapa, o HUD e a apresentação de diálogos, resultado, pausa, álbum e opções. Relação com CAM-07 e UI-01, UI-04, UI-06 e UI-07.

## Rota do campus

Biblioteca, Parque, Espaço Cultural e Festival são paradas numa ilustração original. As curvas desenhadas no mapa também orientam a caminhada do protagonista. As trilhas mostram trechos abertos e fechados. Cada parada tem estado por texto, prévia do cenário, meta, tempo ou ritmo livre, recorde quando disponível e pin cultural.

- A primeira parada fica disponível desde o início. A campanha usa `store.unlocked(mode)` para conferir o acesso no mapa e na entrada da fase.
- A tentativa sem aprovação conserva o bloqueio da próxima parada. A conclusão libera a próxima no mesmo modo. Normal e Tranquilo têm histórico próprio.
- A ação de avanço no resultado retorna ao mapa. O protagonista parte da parada recém concluída, percorre o trajeto até o destino selecionado e mostra um pulso na chegada. Uma fase concluída admite repetição.
- Setas ou direcional mudam a parada focada. O rodapé oferece entrada, álbum, opções e retorno à preparação. Paradas fechadas podem ser consultadas. A entrada fica desabilitada nesses pontos.
- Reduzir efeitos leva o protagonista diretamente ao destino, sem caminhada ou pulso. A ficha da fase permite rolagem com texto ampliado.

## Identidade da interface

O papel creme, os cantos cortados, o picote, o ouro e o azul dialogam com o logo e os pins. A preparação usa um ingresso de inscrição e uma ficha de crachás com prévia individual ou da dupla. Os painéis da campanha usam o mesmo desenho de ingresso. O HUD incorpora um bilhete de tempo, a régua da meta, um pin temático de localização, fichas do balcão e crachás dos jogadores com retrato e espaço para o item na mão. Avisos de vento e do veterano usam uma área própria junto ao feedback de atendimento.

Arte original de ImageGen. Prompt em `assets/ui/menu/PROMPT_MAPA.md`. Rota em `scripts/ui/campus_rota.gd`, seleção em `scripts/ui/mapa_festival.gd` e desenho do HUD em `scripts/ui/hud_festival.gd`.

## Verificação

Godot 4.7.1 Standard em Windows, com renderer Compatibility. Verificação gráfica da preparação, mapa, avanço após conclusão simulada e HUD em partida. Foram exercitados mapa inicial, recusa da entrada bloqueada, derrota, caminhada, entrada no Parque, navegação direcional até a ação, progresso separado por modo e efeitos reduzidos. Preparação passou em 41 verificações em 100%, 125% e 150%, com persistência simulada. Gamepad físico e uma campanha inteira jogada até ao final ficam para avaliação no ambiente do usuário.

## Botões em forma de placas e ingressos

Em 18/11/2026, Huan pediu botões mais personalizados no mapa. Cada parada passou a usar uma placa esmaltada com número, pictograma do local, contorno de seleção e um selo de cadeado ou conclusão quando aplicável. Preparação, Álbum, Opções, Salvar novamente e a ação principal usam bilhetes com picote, profundidade e pictogramas. O ingresso principal assume o símbolo do destino selecionado. As placas mantêm o nome e o estado na descrição de acessibilidade. A fase bloqueada permite consultar seus dados, com o ingresso desabilitado.

Verificação local em Godot 4.7.1 no Windows. Foram conferidos seleção inicial, foco direcional até o rodapé, consulta de parada fechada, bloqueio pela campanha, selos de conclusão, repetição, entrada de fase e retorno do Álbum. As capturas em 100% e 150% incluem o rodapé com Salvar novamente visível. O progresso foi simulado em memória.
