# F05/F06 — Esteiras e bancadas de coleta implementadas

**Registro histórico da versão com esteiras.** A entrega atual foi substituída por [janelas de cozinha, DEC-72](../F05-janela/README.md).

[Esteira / #15](https://github.com/zMarcio/Sprits-cd/issues/15) · [Bancadas / #16](https://github.com/zMarcio/Sprits-cd/issues/16) · [PR #11](https://github.com/zMarcio/Sprits-cd/pull/11). Implementação autorizada pelo usuário com “faça”, após a criação das specs. Aceite visual humano pendente.

## Resultado

- O balcão ganhou corpo visível e três módulos de esteira. Frisos/setas avançam do jogador para o aluno; cada ponto tem identificação, recibo e estados de espera, chegada, entrega/recusa e acolhimento.
- Receitas ficam em painéis próprios no mundo, separados da faixa. Jogadores não são cobertos por cartões do HUD ao se aproximar.
- `rodada.delivery_accepted` é emitido depois de consumir o kit, remover o aluno e pontuar. Esse sinal cria um efeito de 0,4 s usando cópia do ID do kit/ponto, sem depender do NPC removido. O fim da animação não concede recompensa nem adia a validação.
- Pausa congela frisos e kits; efeitos reduzidos mantêm direção e confirmação sem movimento contínuo. Trocar/reiniciar fase recria módulos limpos. Recusa concorrente não oculta a confirmação de uma entrega já aceita.
- Bancadas de coleta ganharam tampo superior, lugares separados e ícones inteiros de 32×32 com quatro pixels de intervalo. P1/P2 têm foco por material; HUD informa o nome atual e a tecla, ou avisa que as mãos estão ocupadas.
- A planta usa a nova espessura do balcão e o corpo das bancadas. Posicionamento inicial e rótulos dos jogadores foram ajustados. Colisão e locais dos componentes seguem a mesma geometria usada no desenho.
- Elenco, PNGs antigos, fundos, sete kits, escopos temáticos, capacidades, tempos, metas e save preservados.

## Imagens e vídeo

São **renders do Godot com fixtures de teste**, sem representar campanha vencida ou balanceamento humano. Mantêm os sprites originais. Resolução lógica: 1152×720.

| Mapa | 100% | 125% | 150% |
| --- | --- | --- | --- |
| Biblioteca | [PNG](capturas/mapa_1_100.png) | [PNG](capturas/mapa_1_125.png) | [PNG](capturas/mapa_1_150.png) |
| Parque/Praça | [PNG](capturas/mapa_2_100.png) | [PNG](capturas/mapa_2_125.png) | [PNG](capturas/mapa_2_150.png) |
| Cultural | [PNG](capturas/mapa_3_100.png) | [PNG](capturas/mapa_3_125.png) | [PNG](capturas/mapa_3_150.png) |
| Festival | [PNG](capturas/mapa_4_100.png) | [PNG](capturas/mapa_4_125.png) | [PNG](capturas/mapa_4_150.png) |

- [Kit em trânsito após entrega aceita](capturas/kit_na_esteira.png) · [Efeitos reduzidos/paleta alternativa](capturas/entrega_efeitos_reduzidos.png).
- [Bancadas de um e três lugares](capturas/bancadas_1_e_3_lugares.png): fixture que redistribui os mesmos quatro materiais da Biblioteca em 1+3 lugares, sem mudar os dados de produção.
- Fila cheia: [100%](capturas/fila_cinco_100.png), [125%](capturas/fila_cinco_125.png), [150%](capturas/fila_cinco_150.png). [Mãos ocupadas](capturas/coleta_maos_ocupadas_150.png).
- [Prévia em MP4](esteiras-em-movimento.mp4): três entregas aceitas pelo modelo e animação real, com kits preparados pela fixture. H.264 Constrained Baseline, yuv420p, 30 FPS, 120 frames/4 s, faststart, sem áudio, 232.744 bytes. Conferido com ffprobe e decodificado integralmente pelo FFmpeg.
- Comparação: [Parque antes](../F02-F04/capturas/mapa_2_100.png) e [Parque agora](capturas/mapa_2_100.png). As capturas anteriores foram preservadas.

## Verificação executada

Godot **4.6.3**, Linux, Compatibility. Render em Xorg/Mesa llvmpipe.

| Verificação | Resultado |
| --- | --- |
| `f05_f06_test.gd` | 170 verificações passaram: efeito só após aceitação, consumo/recompensa únicos, concorrência no mesmo ponto e entre pontos, kit errado, prazo/alcance, pausa, redução de efeitos, limpeza de fase, posições dentro do tampo, foco, mãos ocupadas e coleta após troca; inclui bancada de um lugar. |
| `f02_movimento_test.gd` | 122 verificações passaram nos quatro mapas em individual/coop: coleta → montagem → retirada → entrega com movimento/colisão/teclado reais; sem teletransporte de P1 durante o ciclo. Fixture usa NPC sem ansiedade e suspende vento/rival/chegadas seguintes. |
| F01 revalidado | 980 verificações passaram: alcance de todos os componentes/mesas/pontos, rotas dos NPCs, colisão, câmera e sprites originais. |
| F04 revalidado | 2.195 verificações passaram: escopos, sorteio, dados inválidos, transições e receitas da pausa. |
| Quatro suítes de base | 101 verificações passaram (21 jogador, 47 modelos, 25 cena, 8 opções). |
| A01/A02/A03/A05/A06/A07 | Passaram. A04/A08 visual também passou; foco, escalas e ordenação de sprites preservados. Novas evidências em `capturas/compatibilidade/`. |
| Render e preview | Quatro mapas em 100/125/150%, fila cheia, kit em trânsito, redução de efeitos, coleta ocupada e vídeo de três entregas inspecionados. |

O condutor de QA passou a usar grid de 8 px para os percursos **do jogador de teste**, com aproximação 52 px acima do lugar. O grid anterior de 16 arredondava alguns destinos válidos para dentro da nova bancada ou da decoração. Isso é ajuste da fixture à geometria; o A* dos NPCs no jogo continua com a configuração anterior. Relatórios históricos não foram substituídos.

Relatórios: [F05/F06](../../../tests/features/f05_f06_resultado.json), [movimento](../../../tests/features/f02_movimento_revalidacao_f06.json), [F01](../../../tests/features/f01_revalidacao_f06.json). Teste automatizado não equivale a aceite humano. Windows, gamepads físicos e balanceamento sob todos os eventos não foram validados.

## Reproduzir

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/features/f05_f06_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f02_movimento_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f01_test.gd
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/features/f05_f06_visual.gd
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/features/f05_preview.gd
```

Os dois últimos comandos exigem ambiente gráfico. O preview escreve frames temporários em `/workspace/scratch/f05-preview-frames/`; as fixtures usam saves próprios. Conversão para vídeo: FFmpeg com entrada a 30 FPS, H.264 baseline/yuv420p e faststart. Instruções gerais e bugs por spec: [CONTRIBUTING.md](../../../CONTRIBUTING.md).

## Assets e backup

Os dois novos PNGs foram gerados com imagegen e mantidos íntegros, usando regiões virtuais AtlasTexture para as margens. [Origem do tampo](../../../assets/gameplay/mobiliario/topdown/README.md), [origem da esteira/manifesto](../../../assets/gameplay/entrega/README.md). Componentes, personagens e backgrounds existentes foram reutilizados.

A versão anterior está preservada no commit `f1f9bbdbba41cf7b538e0b02f499d41ae5e2575a`, na branch `backup/pre-f05-f06-2026-11-14`: [baixar ZIP anterior](https://github.com/zMarcio/Sprits-cd/archive/refs/heads/backup/pre-f05-f06-2026-11-14.zip). As alterações seguem no PR #11 para teste, sem merge automático no main.
