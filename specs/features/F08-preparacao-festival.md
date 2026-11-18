# F08 — Preparar a jornada

Responsável pela UI/UX e textos: Huan. Branch local: `trabalho-finan`.
Pedido em 17/11/2026: melhorar a tela após iniciar o jogo, com fundo, animações, efeitos,
textos e escolhas coerentes com a identidade de Caminhos da Unifor.

Rastreabilidade: SPEC-08 (UI-04, UI-06, UI-07, UI-08) e SPEC-01 (JOG-03, JOG-04, JOG-08).

## Direção visual e uso

O logo ilustrado e o campus da F07 continuam na preparação. O enquadramento do fundo é
transferido entre capa e preparação; a camada escura entra gradualmente, e os painéis
aparecem com fade curto. À esquerda ficam ritmo, cooperação e controles. À direita, os
protagonistas originais aparecem animados em uma plataforma com sombra, identificação
de P1/P2 e escolha de aparência. O rodapé mantém Voltar, Ajustar teclas e opções e o botão
principal Escolher fase sempre acessíveis.

Normal e Tranquilo são escolhas visuais exclusivas, com marca de seleção e descrição:
Normal tem tempo de rodada; Tranquilo não tem cronômetro e consome paciência 50% mais devagar.
O cooperativo habilita o controle de P2 e mostra a dupla com aparências complementares.
Não existem novos protagonistas, modos ou regras de jogo neste incremento.

## Requisitos

| ID | Comportamento |
| --- | --- |
| F08-01 | Solo e cooperativo abrem a preparação com a equipe correspondente. A escolha de modo é exclusiva e identificada por texto/marca, além da cor. |
| F08-02 | Alterar protagonista atualiza a prévia. P2 recebe a aparência complementar. Seu controle fica desabilitado no individual. |
| F08-03 | Os seletores listam teclado e gamepads conectados; compartilhar teclado com teclas distintas é válido, compartilhar um gamepad na dupla é recusado. |
| F08-04 | Escolher fase valida conflitos, aplica as escolhas, chama a persistência visual existente e abre o mapa no modo escolhido. Erros aparecem em um único aviso, com rolagem até ele. |
| F08-05 | Abrir opções e voltar conserva as escolhas ainda não confirmadas. Atualizar dispositivos também preserva as escolhas possíveis. Um dispositivo removido recai no teclado. |
| F08-06 | Mouse, teclado e navegação padrão de gamepad usam controles nativos. Esc fecha primeiro um seletor aberto; fora dele, volta ao menu. |
| F08-07 | Painéis com rolagem acompanhando o foco mantêm campos acessíveis em 100%, 125% e 150%. O rodapé com a ação principal permanece visível. |
| F08-08 | O fundo mantém o passeio da F07 e pode ser pausado. Efeitos reduzidos tornam fundo e prévia estáticos e removem fades decorativos. |
| F08-09 | Logo, arte, personagens e efeitos permanecem separados. A profundidade da capa é uma composição em camadas 2D. |

## Integração

- `scripts/ui/preparar_festival.gd`: composição, cabeçalho, painéis, rodapé, transição e seleção local.
- `scripts/ui/preparacao_escolhas.gd`: modo, cooperação, dispositivos e aviso de validação.
- `scripts/ui/preparacao_equipe.gd`: aparência, identidade e resumo da equipe.
- `scripts/ui/elenco_previa.gd`: prévia animada e plataforma com sombra.
- `scripts/ui/festival_estilo.gd`: cores e estilos comuns.
- `scripts/jogo/jogo.gd`: conserva responsabilidade por validação, sessão, persistência e mapa.
- `scripts/ui/menu_principal.gd`: recebe o tempo do fundo para continuidade e ignora resize após sair da árvore.

As referências `menu_mode`, `menu_coop`, `menu_appearance` e `menu_devices` continuam disponíveis
para a integração existente. O rascunho de escolhas é local à preparação; a sessão é confirmada
ao escolher a fase. A persistência da aparência continua usando o método existente da sessão.

## Verificação — 17/11/2026

Godot 4.7.1 Standard, Windows, Compatibility, Intel UHD Graphics; canvas lógico 1152×720.

**Passou: 56 verificações de interface**, em dois scripts temporários externos ao projeto:

- 41 verificações: foco inicial, solo/dupla, P2 desabilitado/habilitado, prévia complementar,
  Normal/Tranquilo, retorno de opções com escolhas preservadas, gamepad duplicado recusado,
  conflito de teclas recusado, teclado compartilhado válido, confirmação abrindo o mapa e
  estado estático em efeitos reduzidos. Repetidas nas três escalas de texto.
- 15 verificações adicionais: continuidade do enquadramento, Esc no popup e na preparação,
  reconstrução de dispositivos preservando escolhas, rolagem ao focar aparência e P2 nas
  três escalas, rodapé acessível e redimensionamento para 960×600 com stretch do Godot.
- Capturas reais de solo, dupla e texto em 150% renderizadas; solo/dupla inspecionados no
  acabamento final. Escala 150% inspecionada durante a implementação e validada por foco após os ajustes.

A confirmação foi exercitada com uma substituição da sessão apenas no processo de teste:
o método de salvar contou chamadas e retornou OK sem escrever preferências pessoais.
O fluxo real de persistência existente foi mantido; esta verificação não certifica escrita em disco.
Gamepads foram representados por IDs na validação; não houve teste de hardware físico.
Não executados: gameplay completo, Godot 4.6.3, desempenho em hardware mínimo e aceite humano.

[Prévia solo](../../docs/features/F08/preparacao-solo.png) ·
[Prévia cooperativa](../../docs/features/F08/preparacao-dupla.png)

Estado: implementação local para avaliação no Godot. Sem commit, push ou publicação.
