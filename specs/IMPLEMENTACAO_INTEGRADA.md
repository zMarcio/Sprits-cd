# Implementação integrada para validação

A instrução posterior do usuário foi **“Implemente todas as specs, daí eu testo”**. Ela substitui o gate de aprovação entre specs de DEC-64. A implementação integrada está disponível para avaliação; não equivale a aceite humano, finalização artística ou certificação de todas as plataformas. A ausência de autorização de publicação pertencia àquela etapa histórica. DEC-75 autoriza atualizar o GitHub e concluir as issues implementadas, O PR #11 foi integrado ao main posteriormente.

## Abrir e jogar

Godot **4.7** (testado em 4.7.2), renderer Compatibility. Importe `project.godot` e pressione F5. Cena inicial: `scenes/jogo/campanha.tscn`.

Menu → Jogar → escolher modo, protagonistas e dispositivos → mapa → Biblioteca. Normal e Tranquilo têm pins, desbloqueios e recordes separados. A galeria e a sala da Spec 1 foram preservadas.

- P1: WASD / E interagir / Q descartar / Espaço acolher.
- P2: setas / Enter / Shift direito / Ctrl direito.
- Gamepad associado: analógico ou direcional / A / X / Y. Start pausa.
- Próximo à mesa e com mãos livres: toque troca seleção; segure 0,4 s para retirar o item selecionado. Não é um tempo de fabricação.
- Mãos ocupadas: interação deposita um componente compatível na mesa ou entrega no ponto correspondente. Só o primeiro aluno da respectiva fila é atendido.
- Esc pausa; receitas estão no menu de pausa. Ao fechar as opções, a partida continua pausada.

## Cobertura por spec

| Spec | Implementação disponível | Evidência / limite |
| --- | --- | --- |
| 1 | Individual/coop, aparências complementares, teclado/gamepads, colisões e intenções ordenadas | Regressão automatizada; gamepads físicos não testados |
| 2 | Um item, fontes, duas mesas no coop, seleção/retirada com revalidação e entrega atômica | Ciclo completo executado na cena |
| 3 | Sete receitas, chave canônica/hash, filtro por multiconjunto, autocraft direto | Testes de catálogo, ordem, incompatibilidade e concorrência |
| 4 | Três FIFO com distribuição pela menor ocupação (DEC-90), reservas, limite cinco/fila e 4/5/6/6 no mapa, spawns/perfis, paciência, heap e penalidades | Testes de relógio, ansiedade e escopo |
| 5 | Grid próprio, A* de oito vizinhos sem cortar cantos, menor caminho e cache versionado | Comparação de custo com AStarGrid2D, sem usá-lo no jogo |
| 6 | Vento com avisos, mudança direcional e partículas; rival externo afastável; ansiedade; acolhimento | Parâmetros de Saúde provisórios, descritos abaixo |
| 7 | Quatro fases, metas/tempo, combo 1–15%, pins, BFS, recordes, backup e recuperação | Estados de conclusão/save testados; balanceamento humano pendente |
| 8 | HUD, pausa, receitas, remapeamento com conflito recusado, escalas, paleta, efeitos reduzidos e buses de áudio | Telas renderizadas, inclusive texto em 150%; sem dublagem |
| 9 | Prólogo, orientações do Chanceler, variantes de dupla, final condicionado, álbum e oito PNGs de pins | Textos culturais com referências; revisão editorial aprofundada pendente |
| 10 | Suítes automatizadas, capturas, medição de quadros, pacote PCK e projeto reproduzível | Windows/hardware mínimo e aceite humano não validados |

## Configuração e decisões técnicas de teste

As regras aprovadas continuam em `decisions.md`. Foram necessários estes ajustes técnicos onde a revisão deixou lacunas; são configuráveis e não são apresentados como decisões previamente aprovadas:

A regra vigente de [DEC-87](decisions.md) usa 60 s de paciência inicial em todas as fases, reduz o limite a 30 s nos últimos 30 s da rodada Normal e restringe a coleta de componentes a 60 px. Os alunos entram pelo portal central e saem pela porta à direita, pelo corredor superior de mão dupla e sobre o tracejado desenhado ([DEC-92](decisions.md)). Os valores de paciência 40/30/23/18 s documentados para os primeiros testes foram substituídos nessa versão.

- `data/ajustes.json`: pressão longa de 0,4 s e empurrão do vento de 55 px/s, contra velocidade base 170 px/s.
- Vento troca dois componentes uma vez no início de cada rajada; mudar a direção não troca novamente os componentes. Interações do passo são resolvidas antes das trocas, sem operações parciais.
- Acolhimento: habilitado do Parque/Praça em diante, para o primeiro aluno da fila que já chegou e tem até 20% da paciência; concede 25 pontos, não conta abandono e não aumenta nem zera combo. Usa Espaço/Ctrl direito/Y. Critério e valor são **provisórios para sua avaliação**.
- Descarte Q/Shift direito/X libera a mão, inclusive de kit pronto, sem desmontar um kit em ingredientes. Sem penalidade extra. Essa regra residual pode ser revista.
- Configurações de teclado conflitantes são recusadas. Empate exato de interação usa ordem de recebimento de eventos, sem prioridade fixa de P1.
- Arredondamento de pontos ao inteiro mais próximo; empates positivos para cima.
- Se principal e backup estiverem inválidos, preservar arquivos e iniciar sessão temporária com aviso. Antes de gravar sobre um principal inválido, preservar uma cópia `.corrompido`.
- Um novo save usa a preferência visual própria da Spec 1 para manter o protagonista. Não há retomada de rodada parcial.

## Dados e arte

`data/catalogo.json`: 22 itens e sete receitas. `data/fases.json`: quatro fases e seus parâmetros aprovados. `data/pins.json`: conteúdo cultural e referências. `assets/ui/pins/`: quatro pins, cada um vazio/preenchido.

A [feature F01](features/F01-topdown-atendimento-mapas.md) reorganiza a campanha em planta superior, com Camera2D fixa, filas horizontais e balões individuais. Cada local possui piso e decoração próprios dentro da área de trabalho. A geometria de paredes, fontes, mesas e decoração sólida é compartilhada entre desenho e colisões. Os fundos originais permanecem no pacote e nos menus. Conforme DEC-68, a campanha usa os sprites originais, com frente/costas e caminhada, inclusive nos deslocamentos laterais; não há novas poses laterais. A animação de interação é uma transformação curta do sprite. O usuário aprovou o layout; o conjunto final segue para teste humano. [Evidências e limites](../docs/features/F01/README.md).

Música e efeitos são sintetizados originais (`audio/ORIGEM.md`). O canal de falas está pronto, mas os diálogos desta versão são em texto: **não há dublagem**. Nenhuma música comercial foi adicionada. As origens dos personagens e fundos permanecem nos READMEs do pacote original; revisão institucional e licenças finais continuam parte da entrega editorial.

## Incremento F02–F04

[DEC-69](decisions.md) especializa os alunos/receitas dos três primeiros mapas e reúne todos no Festival. `data/fases.json` declara perfis e receitas; o escopo resolvido alimenta sorteio, materiais, montagem e pausa. Biblioteca tem 4 tipos de materiais; Parque e Cultural, 7 cada; Festival, 15. O estoque se repõe como as fontes anteriores.

Materiais aparecem sobre bancadas usando o PNG original de fornecimento; as mesas de montagem continuam separadas. Cada local usa seu background original na moldura/panorama e piso/decoração relacionados na área jogável. [Specs e evidências](../docs/features/F02-F04/README.md). As listas cumulativas anteriores de DEC-50 foram substituídas; os demais parâmetros da campanha e os saves permanecem.

## Incremento F05/F06

Passa-pratos de cozinha vistos de cima mostram o kit no tampo após o sinal de entrega aceita. DEC-73 substitui a janela frontal por uma abertura em planta superior. DEC-74 integra o revestimento do balcão e do perímetro com azulejos claros, borda azul e madeira da mesma textura, preservando as colisões. A confirmação é cosmética e pausável; não muda FIFO, prazo, consumo ou pontos. Bancadas de coleta usam novos tampos vistos de cima, lugares separados e foco por material; o HUD orienta mãos ocupadas. Os sprites antigos permanecem. [Fotos e testes atuais](../docs/features/F05-paredes/README.md). O PR #11 foi integrado ao main; o aceite humano continua separado.

## Incremento F07–F11 — interface e personagens

Em 17 e 18/11/2026 foram integrados o menu inicial animado ([F07](features/F07-menu-inicial.md)), a preparação da dupla ([F08](features/F08-preparacao-festival.md)), a rota do campus com liberação sequencial das fases ([F09](features/F09-rota-campus.md)), os gestos, passos e sons dos personagens ([F10](features/F10-personagens.md)) e o novo HUD de atendimento ([F11](features/F11-hud-atendimento.md)). Em 30/11/2026 entraram a identidade visual da Unifor no mapa e a distribuição dos alunos entre as três filas ([A10](correcoes/A10-distribuicao-filas.md), DEC-90).

Em 30/11/2026, com Godot 4.7.2/Linux, passaram as suítes `spec_01` (21), `modelos` (50), `cena` (31), `opcoes` (8), `f01` (1.101), `f02_f04` (2.195), `f02_movimento` (122), `f05_f06` (173), as regressões A01–A07 e a verificação da galeria.

## Verificação final — 15/11/2026

[Relatório consolidado](../docs/auditorias/2026-11-15/README.md): 3.484 verificações automatizadas contadas, mais duas suítes aprovadas sem contagem estruturada, e 26 capturas renderizadas/inspecionadas. Quatro fases, movimento real individual/coop, escopos, entrega/coleta, eventos, campanha/save, opções e regressões passaram. Nenhum bug novo foi confirmado nos cenários executados. Fixtures controladas não certificam balanceamento sob todos os eventos; Windows, gamepads físicos e aceite humano completo permanecem pendentes.

## Algoritmos e pendências acadêmicas

- FIFO por ponto, min-heap de urgência, hash de receitas, A* e BFS têm uso real no código. O topo da min-heap é desenhado como seta de urgência sobre o cartão do aluno (ALU-06).
- Kahn valida o grafo real de dependências componente → kit, sem produtos intermediários de gameplay.
- A navegação de menus usa uma pilha LIFO para retornar à tela de origem.
- [DEC-91](decisions.md) registra esses usos de pilha e de DAG/Kahn, e o sorteio uniforme limitado das chegadas, como a implementação entregue. Não foi reintroduzido inventário de três itens ou montagem por etapas.

## Como reproduzir a verificação

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/spec_01_test.gd
godot --headless --path . --script res://tests/integracao/modelos_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/integracao/cena_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/integracao/opcoes_test.gd
```

Render e capturas (exigem sessão gráfica):

```sh
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/integracao/visual_test.gd
godot --path . --audio-driver Dummy --script res://tests/integracao/desempenho_test.gd
```

As capturas de inspeção usam fixtures e conclusões controladas para mostrar todas as telas; não são prova de balanceamento ou campanha vencida por uma pessoa. O teste de cena executa coleta → depósito → autocraft → retirada → entrega, e testa desbloqueio/encerramento das fases com pontuação controlada.

Resultados JSON em `tests/integracao/`; imagens em `tests/evidencias/`. A medição usa Linux/Mesa llvmpipe em 1152×720, seis alunos e eventos. Não certifica Windows nem os requisitos mínimos de hardware.

`export_presets.cfg` prepara Linux e Windows; o PCK pode ser exportado sem templates. Executável nativo de distribuição depende dos templates oficiais do Godot 4.7; Windows não foi executado neste ambiente. Em 30/11/2026 o PCK foi exportado com Godot 4.7.2/Linux e iniciou sem erros em modo headless.
