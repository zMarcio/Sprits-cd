# F11 — Interface de atendimento nas fases

Em 18/11/2026, Huan enviou uma referência de Biblioteca e pediu o mesmo modelo de interface nas fases, com atenção à cor e aos efeitos. Esta entrega complementa a F05 e se relaciona com UI-01, UI-02, UI-03, UI-05 e UI-07.

## Apresentação

- Cada passa-pratos tem um cartão ao lado da abertura com número, ocupação da fila, ícone e nome do kit, ingredientes e estado do atendimento.
- A ação mostra a tecla do jogador perto da janela quando pode entregar o kit correto ou acolher. O crachá desse jogador dá orientação sobre pedido, chegada, mãos vazias ou item diferente. Fila vazia, pedido a caminho, entrega aceita e recusa têm rótulos próprios.
- Os alunos têm cartão de papel com ícone, barra e tempo de espera. O primeiro da fila recebe o selo 1º. A cor vem acompanhada de símbolo na urgência e de indicação de ansiedade.
- O alerta do veterano conserva seu próprio tempo. A previsão, direção e mudança do vento continuam visíveis mesmo que apareça uma mensagem de interação. Avisos simultâneos ficam lado a lado.
- Biblioteca usa azul e ciano. Parque usa verde e jade. Espaço Cultural usa ameixa e coral. Festival usa azul escuro e dourado. Bandeirolas temáticas, áreas de espera em tom de papel, piso iluminado e sombras compõem a moldura. Pulso de foco e deslocamento curto do aviso ficam estáticos quando efeitos reduzidos estão ativos.
- Os cartões de 234 × 59 usam as janelas e as posições da planta existente. Alcance, tempo de espera, prioridade, receitas, pontuação, colisões e progresso são calculados pelos sistemas da campanha.

## Verificação local

Godot 4.7.1 Standard em Windows, Compatibility. Quatro fases renderizadas em 1152 × 720 com fila e pedidos controlados. Festival renderizado também com cinco alunos na fila, escala de 150%, paleta alternativa e efeitos reduzidos. Conferidos os avisos simultâneos, armazenamento independente do aviso do veterano, foco de entrega e ausência de sobreposição entre cartões consecutivos.

173 verificações da suíte de entrega e coleta passaram. A regressão A05 confirmou 750 combinações de poses e posições de fila livres dos cartões. As capturas são montadas para inspeção visual. Não representam uma campanha jogada até o fim. A implementação está no branch local `trabalho-finan`.
