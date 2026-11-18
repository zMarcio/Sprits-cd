# F10 — Movimento e reações dos personagens

Em 18/11/2026, Huan pediu mais personalidade nos personagens, com atenção à caminhada, às interações, às animações, aos efeitos e aos sons. A implementação usa a direção visual das ilustrações já presentes no campus e se relaciona com JOG-01, JOG-05, JOG-06, UI-10 e NAR-11.

## Na partida

- As poses de caminhada alternam pela distância realmente percorrida. Poeira e passo surgem no contato, sem som ao pressionar contra parede ou ao ser levado apenas pelo vento. Inclinação, respiração discreta e sombra dão peso ao movimento.
- Cada jogador tem um gesto visual para coleta, retirada, depósito, montagem, entrega, acolhimento, descarte, afastamento do veterano e recusa. A reação começa após a validação da ação. O ícone do item fica junto ao personagem e percorre um arco curto entre ele e a estação. O crachá do HUD também mostra a mão atual.
- Alunos recebem sombras e movimentos discretos de espera e caminhada. O aluno atendido ou acolhido reage antes de sair. Ansiedade continua sinalizada no pedido.
- O som dos passos muda por área e alterna duas amostras por pé, com pequenas diferenças de altura entre P1 e P2. Coleta, depósito, kit pronto, retirada, entrega, acolhimento, descarte e recusa têm sons originais, roteados pelo volume de efeitos. A trilha e os demais sons do campus continuam disponíveis.
- Pausa congela efeitos e estado visual. Reduzir efeitos deixa os avisos estáticos e mantém as informações necessárias para jogar. Os quadros originais de frente e costas são reaproveitados com movimento e deformação suaves. Não há novos desenhos laterais nesta entrega.

## Verificação

Godot 4.7.1 em Windows e Compatibility. Passaram 15 verificações gráficas e por estado, com deslocamento real, bloqueio contra parede, vento, carregamento de áudio, coleta e recusa, montagem, retirada, entrega, descarte, pausa, efeitos reduzidos e acolhimento por P2. Foram usados o driver Dummy e progresso em memória. Não houve avaliação de volume em caixas físicas nem campanha completa.

Arte original preservada nos recursos dos personagens. Áudio sintetizado por `audio/personagens/gerar.py`. Sem commit ou publicação.
