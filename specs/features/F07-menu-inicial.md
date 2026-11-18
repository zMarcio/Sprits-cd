# F07 — Menu inicial do festival

Responsável pela evolução de UI/UX e textos: Huan. Branch: `trabalho-finan`.
Relaciona-se à SPEC-08 (UI-04/UI-07) e SPEC-09 (NAR-01/NAR-09/NAR-11).

## Pedido e direção vigente

Em 17/11/2026 o usuário solicitou um menu profissional e animado. Depois enviou uma referência
de capa em pixel art e pediu a mesma composição e funcionalidades com animação e qualidade.
Esta revisão substitui o painel azul da primeira proposta por uma capa de campus em tela cheia,
logo contornado no alto à esquerda, lista compacta de botões claros e seleção amarela.
A biblioteca, o complexo esportivo, o espaço cultural e o monumento central compõem a ilustração.

## Funcionalidades

- **Novo jogo / Jogar e continuar:** abre a preparação individual; não apaga conquistas.
  Se existe algum registro em qualquer modo, o botão diz “Jogar / Continuar”. Não há retomada
  de rodada parcial, e o modo escolhido continua determinando o progresso exibido no mapa.
- **Cooperativo local:** abre a mesma preparação com a dupla já ativada.
- **Álbum cultural / Opções:** usam as telas existentes e a pilha de retorno.
- **Sair:** encerra o aplicativo a partir do menu.
- **Como jogar:** mantém a explicação de coleta/montagem/entrega e acesso à sala de demonstração.
- Avisos de save e tentativa de salvar permanecem acessíveis quando necessários.

Logo, pictogramas e botões são controles nativos, separados do PNG de fundo. O protagonista
original escolhido na sessão aparece de costas no primeiro plano com seu ciclo de caminhada.
O logo oscila suavemente; aves e partículas se movem em camadas. Efeitos reduzidos param todas
as animações decorativas e mantêm a capa estática. O movimento não simula progresso de gameplay.

O layout se ajusta proporcionalmente à janela. A lista permite rolagem acompanhando o foco
nas escalas de texto 100/125/150%. Mouse, teclado e navegação padrão de gamepad usam os
controles nativos; o foco usa amarelo e borda clara. Os ícones mantêm a distinção entre ações.

## Arte e implementação

- `assets/ui/menu/campus_pixel_v2.png`: ilustração gerada com ImageGen integrado, 1672×941,
  baseada na referência do usuário. Prompt e procedência no arquivo `PROMPT.md` da mesma pasta.
  Nenhum fundo ou sprite original foi sobrescrito.
- `scripts/ui/menu_principal.gd`: layout, estilo, ajuda e sinais.
- `scripts/ui/menu_campus.gd`: fundo, personagem e atmosfera animada.
- `scripts/ui/menu_emblema.gd`: logo e pictogramas nativos. Usa fonte do sistema (Impact,
  com alternativas Arial Black/DejaVu Sans); nenhuma fonte comercial foi redistribuída.
  A aparência tipográfica pode variar em sistemas sem essas fontes.
- `scripts/jogo/jogo.gd`: encaminha ações à campanha e pré-seleciona solo/dupla.

## Verificação em 17/11/2026

Godot 4.7.1 Standard, Windows, Compatibility, Intel UHD Graphics.
É a versão disponível na máquina, diferente da referência 4.6.3 documentada no projeto.

- Passou: carregamento e renderização sem erro de script.
- Passou: foco inicial e abertura da preparação solo/coop com estado correto em 100/125/150%.
- Passou: abrir álbum/opções e retornar ao menu nas três escalas.
- Passou: efeitos reduzidos sem processamento da capa nem animação de entrada.
- Passou: capturas reais em 100% e 150% renderizadas e inspecionadas.
- Não executado: gamepad físico, Godot 4.6.3 e teste humano de gameplay.

Script temporário externo ao projeto; verificação sem gravar save ou configurações.
Áudio desativado apenas no processo de captura para isolar a interface.
Aceite visual humano pendente. Sem commit, push ou PR.

## Próxima frente

Melhorar os caminhos/apresentação das fases com inspiração em mapas de progressão como Mario.
Essa frente foi indicada pelo usuário e ainda não foi implementada neste incremento do menu.

## Revisão do logo — DEC-78

Em 17/11/2026 o usuário recusou a qualidade tipográfica do título e pediu letras detalhadas em pixel art conforme o segundo recorte enviado. O título composto com fonte Impact foi substituído por `assets/ui/menu/logo_pixel_v3.png`, arte transparente criada com ImageGen integrado. A peça contém lettering ilustrado, contorno em degraus, volume amarelo/laranja, faixa do subtítulo, palmeira e detalhes tropicais. Prompt de geração e correção da letra I em `assets/ui/menu/PROMPT_LOGO.md`. O logo preserva proporção via TextureRect e filtro nearest, com movimento suave e estado estático em efeitos reduzidos. Pictogramas continuam nativos; a fonte de sistema permanece nos botões, e não no título. Revisão do menu renderizado em 1152×720 e navegação solo/coop/álbum/opções nas escalas 100/125/150% passaram no Godot 4.7.1/Windows. Sem alteração de save, commit ou push; aceite visual humano pendente.

## Passeio cinematográfico da capa — DEC-79

O usuário pediu que o fundo se movesse com calma pelos ambientes, com transições suaves, sombras e profundidade. O menu agora alterna cinco enquadramentos da arte 2D: geral, Biblioteca, Esportes, Cultural e Monumento. Cada trecho dura 14 s: 3 s de repouso e 11 s de transição; o ciclo completo dura 70 s. Aproximações variam de 1,02× a 1,34×. Smootherstep de quinta ordem zera velocidade e aceleração nos extremos. A interpolação dos retângulos já limitados mantém continuidade e cobertura da tela, sem cortes ao atingir a borda da arte.

A profundidade é uma composição 2D: primeiro plano com paralaxe, sombra de contato em camadas, partículas em duas velocidades, aves ligadas ao enquadramento distante e shader leve de vinheta/luz filtrada. O protagonista desaparece gradualmente nos close-ups e reaparece no plano geral. A filtragem linear do fundo permite deslocamentos subpixel suaves; logo e protagonista mantêm filtro nearest. A luz usa o tempo controlado do passeio, sem depender de TIME, para pausar corretamente.

O botão Pausar passeio congela câmera, atmosfera e protagonista; Retomar passeio continua do mesmo ponto. Reduzir efeitos fixa o plano geral, remove animações decorativas e desabilita o passeio. Botões e logo pertencem à camada de interface independente da câmera. O passeio não navega pelas cenas jogáveis nem altera progresso.

Verificação: Godot 4.7.1/Windows/Compatibility. Passaram 4.200 amostras matemáticas de cobertura/continuidade do ciclo, fechamento sem corte, velocidade máxima de deslocamento de 79,74 px/s, pausa e retomada pelo sinal do botão, e estado estático em efeitos reduzidos. Capturas reais dos cinco planos foram renderizadas; quatro planos foram inspecionados antes do refinamento do protagonista. Navegação solo/coop/álbum/opções em 100/125/150% foi repetida. Scripts de verificação são temporários e externos ao repositório; não gravam save. Não medidos FPS em hardware mínimo; Godot 4.6.3 e gamepad físico não executados. Aceite visual e sensação de movimento pelo usuário pendentes. Sem commit ou push.
