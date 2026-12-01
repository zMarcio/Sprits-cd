# Testar a campanha integrada

Abra `project.godot` no Godot 4.7 (testado em 4.7.2) e pressione F5. Não precisa instalar dependências de programação.

## Primeiro atendimento

1. Escolha Normal ou Tranquilo, individual ou cooperativo. Escolha o protagonista e associe teclado/gamepads.
2. No mapa, abra Biblioteca. Leia a orientação do Chanceler e confirme começar.
3. Veja o pedido no cartão de um dos três pontos: o ícone maior é o kit e os menores são seus componentes.
4. Ande até uma fonte de componente na parte inferior da área de trabalho e pressione interação. P1: E; P2: Enter; gamepad: A.
5. Leve o componente à mesa e pressione interação para depositar. Busque os demais em viagens separadas. O kit aparece automaticamente quando a receita fica completa.
6. Com mãos livres, aproxime-se da mesa. Toques curtos alternam o item selecionado. Segure interação por 0,4 s para retirar o selecionado.
7. Leve o kit ao ponto correspondente, na parte superior da área de trabalho. Entregue ao primeiro aluno daquela fila.

No cooperativo, ambos usam as duas mesas e bloqueiam um ao outro. O protagonista fica dentro da área delimitada; alunos e veterano circulam fora. Cada mão carrega somente um item.

## O que avaliar

- Componentes incompatíveis são recusados e continuam nas mãos. Q/Shift direito/X descarta o item carregado, sem desfazer o kit.
- As três filas recebem alunos de spawns fora da tela. Cada fila admite cinco, inclusive reservas em trajeto; o limite total por mapa é 4/5/6/6.
- O relógio de paciência (60 s em todas as fases, conforme DEC-87) começa na posição de espera. ENADE ansioso tem ícone “!” e inquietação; sua taxa é 1,25×.
- Entrega errada: −10 pontos, combo zero, kit mantido. Abandono: −20 pontos, combo zero, −5 s no Normal.
- Vento: aviso de 2 s, rajada de 6 s com mudança após 3 s, partículas e empurrão. Componentes mudam nas fontes; mesas e mãos não são alteradas.
- Veterano: caminha por fora até as fontes para trocar componentes. Quando próximo do balcão inferior, interação o afasta temporariamente.
- Acolhimento (parâmetro de teste): do Parque em diante, Espaço/Ctrl direito/Y no ponto do primeiro aluno com até 20% de paciência concede 25 pontos sem abandono. Há aviso “Acolher” no cartão quando elegível.
- Combo sobe 1 ponto percentual por acerto para a próxima entrega, até 15%, mais até 20 pontos de paciência.
- No Normal, alcançar a meta garante aprovação, mas a rodada continua até terminar. No Tranquilo, alcançar a meta encerra imediatamente; paciência cai à metade da taxa normal.
- Pin vazio/preenchido corresponde à conclusão. Álbum mostra conteúdo cultural e fonte. Cada modo tem seu próprio progresso.
- Retry preserva pins/recordes. Sair durante a rodada exige confirmação e perde apenas a tentativa atual.
- Esc/Start pausa todos os relógios. Nas opções, teste escala 100/125/150%, paleta alternativa, efeitos reduzidos, volumes e remapeamento.

## Referência de fases

Os valores vêm de `data/fases.json`. A paciência inicial é de 60 s em todas as fases e cai para 30 s nos últimos 30 s da rodada Normal (DEC-87).

- **Biblioteca:** 180 s de rodada, meta de 500 pontos e até 4 alunos no mapa.
- **Parque/Praça:** 180 s, meta de 700 e até 5 alunos.
- **Espaço Cultural:** 180 s, meta de 900 (675 jogando sozinho, com paciência de 90 s) e até 6 alunos.
- **Festival:** 240 s, meta de 1.200 (900 jogando sozinho, com paciência de 90 s) e até 6 alunos.

O ajuste para um jogador nas fases 3 e 4 está em `data/fases.json`, no bloco `"solo"` (DEC-93).

## Salvar/carregar

O arquivo usa `user://campanha.cfg`, com `campanha.backup.cfg`. Não há salvamento no meio da rodada. Configurações são comuns aos modos; progresso é separado. O jogo avisa se falhar a gravação e oferece nova tentativa. Não fechar o jogo se houver progresso em memória ainda não gravado.

## Limites conhecidos

Arte, layout das estações e música são de protótipo. Diálogos são em texto, sem dublagem. Parâmetros provisórios de acolhimento, descarte e efeitos estão documentados em `specs/IMPLEMENTACAO_INTEGRADA.md` e `data/ajustes.json`. Gamepads físicos, Windows, hardware mínimo e aceitação acadêmica dos usos de pilha/DAG ainda precisam de avaliação.

A versão integrada está pronta para **seu teste**, sem supor aprovação automática pelo sucesso dos testes técnicos.
