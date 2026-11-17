# Bancadas, fundos e escopos temáticos — F02/F03/F04

**Evidência histórica de F02–F04.** A variante frontal das bancadas descrita abaixo foi substituída pela [visão superior de F06](../../../specs/features/F06-bancadas-de-coleta-topdown.md). A [auditoria final](../../auditorias/2026-11-15/README.md) registra o estado atual.

Incremento sobre [F01/PR #11](https://github.com/zMarcio/Sprits-cd/pull/11), com os sprites originais. As três features foram solicitadas pelo usuário, e a distribuição foi confirmada com “Divisão temática, com todos no Festival”. DEC-69 prevalece sobre a antiga ampliação cumulativa de DEC-50.

| Feature | Spec | Issue |
| --- | --- | --- |
| Materiais sobre bancadas físicas | [F02](../../../specs/features/F02-mesas-de-materiais.md) | [#12](https://github.com/zMarcio/Sprits-cd/issues/12) |
| Fundo do lugar e ambientação correspondente | [F03](../../../specs/features/F03-fundos-e-ambientacao.md) | [#13](https://github.com/zMarcio/Sprits-cd/issues/13) |
| Alunos, receitas e materiais restritos por mapa | [F04](../../../specs/features/F04-escopo-de-alunos-e-materiais.md) | [#14](https://github.com/zMarcio/Sprits-cd/issues/14) |

## Como funciona

O jogador pega um componente sobre uma **bancada de estoque**, leva à **mesa de montagem**, completa a receita e entrega o kit no **ponto de atendimento**. São três funções diferentes. A bancada reutiliza `assets/gameplay/mobiliario/fonte_materiais.png`; os componentes são desenhados separadamente sobre o tampo, até três por móvel. A bancada de três componentes fica no centro, reduzindo travessias para o ENADE. A coleta continua com um item nas mãos e reposição automática. O limite solicitado é de tipos disponíveis, sem introduzir estoque finito.

Os lugares das bancadas leem `round_state.sources` tanto na arte quanto na interação: uma troca por vento/veterano atualiza o que se vê e o que se pega. Esses eventos só permutam componentes habilitados; não introduzem materiais de outros mapas.

| Mapa | Alunos | Kits | Tipos de materiais | Bancadas de estoque |
| --- | --- | --- | --- | --- |
| Biblioteca | Medicina / Direito | Medicina / Direito | 4 | 2 |
| Parque/Praça | Educação Física / ENADE | Energia / Antiestresse / ENADE | 7 | 3 |
| Cultural | Artes/Design / ENADE | Cordel / Forró / ENADE | 7 | 3 |
| Festival | Todos os cinco perfis | As sete receitas | 15 | 7 |

`data/fases.json` declara `profiles` e `recipes` (IDs das receitas). A rodada valida e resolve esse escopo antes de começar; dele derivam pedidos, componentes, bancadas, montagem e receitas da pausa. Lista vazia, ID desconhecido, duplicata ou perfil sem receita habilitada mostra erro contextual e impede início. Seleção da fase, fala inicial e HUD informam o elenco e a quantidade de tipos disponíveis.

O background original aparece na moldura e no panorama do lugar. A planta mantém chão e colisões independentes: estantes/leitura na Biblioteca; quadra, hidratação e barraquinha no Parque; cordel, instrumentos e renda no Cultural; árvore, flores, bancos e barraquinha no Festival. Câmera, filas e sprites de F01 foram preservados.

## Fotos atuais

Capturas renderizadas no Godot, **com fixtures controladas** para apresentar os elementos e pedidos. Os recordes de 1200 na seleção foram inseridos pela fixture para abrir as fases; não representam campanha vencida. Resolução lógica atual: 1152×720. Originais de F01 não foram sobrescritos.

| Local | Interface 100% | Interface 150% |
| --- | --- | --- |
| Biblioteca | [PNG](capturas/mapa_1_100.png) | [PNG](capturas/mapa_1_150.png) |
| Parque/Praça | [PNG](capturas/mapa_2_100.png) | [PNG](capturas/mapa_2_150.png) |
| Cultural | [PNG](capturas/mapa_3_100.png) | [PNG](capturas/mapa_3_150.png) |
| Festival | [PNG](capturas/mapa_4_100.png) | [PNG](capturas/mapa_4_150.png) |

Fila de cinco: [100%](capturas/fila_cinco_100.png), [125%](capturas/fila_cinco_125.png), [150%](capturas/fila_cinco_150.png). [Seleção com os escopos, em 150%](capturas/selecao_escopos_150.png).

## Validação executada

Godot **4.6.3**, Linux, renderer Compatibility; render Xorg/Mesa llvmpipe.

| Verificação | Resultado |
| --- | --- |
| `f02_f04_test.gd` | 2.195 verificações passaram: dados aprovados, 1.024 sorteios com seeds fixas, perfis/kits proibidos, união de componentes, grupos de estoque, configuração inválida, troca de fase e filtro das receitas da pausa. Também testa desabilitar uma das duas receitas de um mesmo perfil. |
| `f02_movimento_test.gd` | 122 verificações passaram: quatro mapas, individual e coop, modo Normal. Coleta nas bancadas → depósito → autocraft → retirada → entrega com teclado, caminhada e colisões reais; coleta após troca e recusa com mãos ocupadas. P1 não é teletransportado durante o ciclo. NPC de teste sem ansiedade; vento/veterano e chegadas seguintes suspensos pela fixture. Não equivale a teste de balanceamento sob todos os eventos. |
| Revalidação F01 | 980 verificações passaram: câmeras, alcance de todas as fontes/mesas/balcões, rotas dos NPCs, colisões e todos os frames originais. A quantidade diminuiu porque há menos tipos de materiais nos primeiros mapas; os contratos continuaram verificados. O relatório histórico de F01 foi preservado. |
| Quatro suítes de base | 101 verificações passaram: Spec 1 (21), modelos (47), cena (25), opções (8). O teste de cena tem uma verificação por componente do pedido sorteado; agora o primeiro pedido da Biblioteca tem dois componentes, por isso 25 em vez dos 26 anteriores. |
| Regressões A01/A02/A03/A05/A06/A07 | Passaram, incluindo foco em 100/125/150%, conflitos de controles, persistência e FIFO. Fixture de A07 passou a usar Livro de Biologia, permitido na Biblioteca, preservando o teste de incompatibilidade. |
| Render F02–F04 e A04/A08 | Passou: quatro mapas em 100/150%, fila cheia em 100/125/150%, seleção em 150%, ansiedade/urgência, foco e ordenação atrás/à frente da mesa. Evidências de regressão em `capturas/compatibilidade/`. |
| Preservação | PNGs de `personagens/` e `backgrounds/` intactos; comparação dos dados confirma que apenas perfis/receitas mudaram, com tempos/metas/capacidades e parâmetros antigos iguais. |

Relatórios: [escopos](../../../tests/features/f02_f04_resultado.json), [movimento](../../../tests/features/f02_movimento_resultado.json), [F01 revalidado](../../../tests/features/f01_revalidacao_f04.json). O aceite humano da composição final, balanceamento, Windows e gamepads físicos seguem pendentes.

## Abrir e reproduzir

A branch `feature/mesas-cenarios-escopos` contém o layout F01 e este incremento. Baixe seu [ZIP do projeto](https://github.com/zMarcio/Sprits-cd/archive/refs/heads/feature/mesas-cenarios-escopos.zip), extraia, importe `project.godot` no Godot 4.6.3 e pressione F5. A Biblioteca é a fase inicial; vitórias liberam as seguintes. Use o modo Tranquilo para explorar sem relógio de rodada, ou Normal para testar os limites reais.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/features/f02_f04_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f02_movimento_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f01_test.gd
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/features/f02_f04_visual.gd
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/correcoes/visual_test.gd
```

Os dois últimos comandos exigem ambiente gráfico. Diretórios de save são próprios de teste; não usar saves pessoais. As quatro suítes de base e o processo de bugs por spec continuam em [CONTRIBUTING.md](../../../CONTRIBUTING.md).

## Versões anteriores preservadas

- Antes de F02–F04, com F01: commit `9efbe2ded22d90eb8ede791d166ba9b1ab348f50`, preservado no histórico e no PR #11; [baixar ZIP dessa versão](https://github.com/zMarcio/Sprits-cd/archive/9efbe2ded22d90eb8ede791d166ba9b1ab348f50.zip).
- Antes do novo layout F01: [branch de backup](https://github.com/zMarcio/Sprits-cd/tree/backup/pre-f01-2026-11-14) e [ZIP](https://github.com/zMarcio/Sprits-cd/archive/refs/heads/backup/pre-f01-2026-11-14.zip). O arquivo local verificado e o manifesto de F01 permanecem disponíveis.

Este incremento não é enviado automaticamente ao main. As alterações são reunidas no PR #11, ainda aberto, junto de F01, para testar e revisar o conjunto antes do merge. A branch `feature/mesas-cenarios-escopos` também oferece a mesma versão para download. As três novas issues permanecem separadas, vinculadas ao PR. A09 permanece fora do escopo.
