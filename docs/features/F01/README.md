# F01 — Novo layout com sprites originais

[Issue de feature #10](https://github.com/zMarcio/Sprits-cd/issues/10) · [Spec](../../../specs/features/F01-topdown-atendimento-mapas.md) · DEC-68.

O usuário aprovou o layout e pediu os sprites antigos. A campanha mantém os PNGs e animações de `personagens/`, com as variações de Medicina, Direito, Educação Física, alunos padrão e Artes/Design. O cenário usa planta vista de cima; os personagens conservam sua arte original de frente/costas. Não foram desenhadas poses laterais.

## Resultado

- Camera2D fixa enquadra os dois jogadores, três pontos e filas horizontais de cinco lugares.
- Cada aluno visível tem balão com seu kit; paciência só aparece após a chegada. Destaque dourado identifica o primeiro; ansiedade e urgência usam sinais distintos.
- A receita da cabeça aparece no balcão. Os demais pedidos não alteram FIFO.
- Fontes e mesas têm superfícies em planta; o inventário da mesa fica no rodapé, separado da circulação.
- Biblioteca: livros/estantes, mesa de leitura e plantas. Parque: quadra pintada, banco, bolas e hidratação. Cultural: instrumentos, cordel e exposição. Festival: árvore, bancos, flores e bandeirolas.
- `campus_layout.gd` fornece posições/retângulos usados pelo desenho e pela física. Todos os spawns têm rotas; o acesso central permite escolher a fila central pela distância, e uma fila cheia redireciona para outra.
- Sete kits, item único, duas mesas no coop, limites, metas, prazos e save preservados. O rival continua circulando do lado externo, acima do rodapé.

## Capturas atuais

São renders reais do Godot com **fixtures controladas** para apresentar os locais, pedidos e estados. Não são provas de vitória nem de balanceamento. Os sprites são os originais. As imagens têm 1152×720, resolução lógica atual do jogo.

| Local | PNG |
| --- | --- |
| Biblioteca | [Mapa 1](capturas/mapa_1.png) |
| Parque/Praça | [Mapa 2](capturas/mapa_2.png) |
| Cultural | [Mapa 3](capturas/mapa_3.png) |
| Festival | [Mapa 4](capturas/mapa_4.png) |
| Cinco alunos em uma fila e outro na segunda, 100% | [Fila](capturas/fila_cinco_100.png) |
| Mesma situação, 125% | [Fila 125%](capturas/fila_cinco_125.png) |
| Mesma situação, 150% | [Fila 150%](capturas/fila_cinco_150.png) |

## Verificação executada

Godot **4.6.3**, Linux, Compatibility. Render em Xorg/Mesa llvmpipe, sem gamepads físicos.

| Verificação | Resultado |
| --- | --- |
| `tests/features/f01_test.gd` | 1.010 verificações passaram: rotas de fontes/mesas/balcões e NPCs nos quatro mapas em individual/coop; câmeras; balões; todos os frames de sprites; redirecionamento de fila cheia; bloqueios; ciclo de coleta → depósito → autocraft → retirada → entrega com movimento, colisões e teclas reais nos dois modos de jogadores. Sem teletransportar P1 durante o ciclo. |
| Quatro suítes de base (Spec 1, modelos, cena, opções) | 102 verificações passaram. O teste de cena usa posições controladas; não substitui o ciclo com movimento de F01. |
| Regressões A01, A02, A03, A05, A06 e A07 | Passaram; foco em três escalas, conflitos de controles, persistência, FIFO e dicas contextuais preservados. |
| `tests/features/f01_visual.gd` | Quatro mapas e fila de cinco renderizados; 100/125/150%. Inspeção das capturas. |
| `tests/correcoes/visual_test.gd` | Passou A04/A08 no novo layout: ansiedade/urgência, escalas, foco e ordenação atrás/à frente da mesa. Evidências novas em `capturas/compatibilidade/`; histórico anterior preservado. |
| Backup anterior a F01 | ZIP íntegro com 571 arquivos, 16 spritesheets e projeto Godot; branch de backup aponta para o commit-base anterior. |

A amostragem de oclusão de A08 foi movida para a superfície da nova mesa (a geometria antiga não existe mais). O teste continua verificando pixels do ator atrás/à frente do móvel; o teste F01 verifica colisão com a mesa durante movimento real.

Resultados estruturados: [F01](../../../tests/features/f01_resultado.json) e [regressão](../../../tests/integracao/). Não certifica Windows, desempenho de hardware mínimo, controles físicos ou balanceamento. O usuário aprovou a direção do layout; a composição final com os sprites originais segue para teste humano no PR.

## Reproduzir

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/features/f01_test.gd
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/features/f01_visual.gd
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/correcoes/visual_test.gd
```

Use ambiente gráfico nos dois últimos comandos e diretórios de dados de teste graváveis. As fixtures usam arquivos de save próprios. O conjunto de scripts continua documentado em [CONTRIBUTING.md](../../../CONTRIBUTING.md).

## Backup antes da mudança

A versão anterior ao novo layout está preservada integralmente no commit `06f2105e17f6171670941c8d0bd4560f8cf297cb`, após o merge das correções do PR #9 e antes de F01.

- [Branch de backup](https://github.com/zMarcio/Sprits-cd/tree/backup/pre-f01-2026-11-14).
- [Baixar ZIP dessa versão](https://github.com/zMarcio/Sprits-cd/archive/refs/heads/backup/pre-f01-2026-11-14.zip).
- Para comparar sem mexer na pasta atual: baixe o ZIP, extraia em outra pasta e importe seu `project.godot` no Godot 4.6.3.

Também foi gerado `/workspace/backups/Sprits-cd-antes-F01-2026-11-14.zip` (74.050.839 bytes), com manifesto e integridade verificada. SHA-256 desse **arquivo local**: `f63deda4fe91209575fad0f3313c27103a75db753cea7c41d7568e492eccc1b3`. O ZIP gerado pelo GitHub pode ter um hash diferente pelo empacotamento; a referência de conteúdo comum é o commit acima. O backup não inclui saves pessoais ou caches.
