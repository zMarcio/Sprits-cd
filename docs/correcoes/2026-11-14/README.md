# Correções A01–A08 — 14/11/2026

**Registro histórico da implementação antes do merge.** O [PR #9](https://github.com/zMarcio/Sprits-cd/pull/9) já foi integrado ao main e as issues #1–#8 estão concluídas. Estado confirmado em 15/11/2026; [revalidação final](../../auditorias/2026-11-15/README.md). Os resultados e instruções abaixo retratam aquela etapa.

Issues reais: [#1](https://github.com/zMarcio/Sprits-cd/issues/1) a [#8](https://github.com/zMarcio/Sprits-cd/issues/8). Implementação autorizada pelo usuário nesta etapa. Branch: `fix/1-spec-07-lote-a01-a08`.

**Código corrigido na branch; revisão/aceite humano pendentes. Sem merge automático ou encerramento antecipado das issues. A09 não foi incluído.**

## O que mudou

| Achado/issue | Correção | Evidência técnica |
| --- | --- | --- |
| A01 / #1 | Validação estrita de registros e IDs do save; recuperação do backup; conclusão não lança erro por campo ausente e não anuncia gravação bem-sucedida em caso de erro | `tests/correcoes/a01_test.gd`, 13 verificações; [captura do save recuperado](capturas/save_recuperado.png) |
| A02 / #2 | Validação transacional de bindings/dispositivos ao remapear, reaplicar ou iniciar fase; configuração conflitante não entra em gameplay nem substitui a última válida | `tests/correcoes/a02_test.gd`; casos simulados de troca de dispositivo e conflito |
| A03 / #3 | Rolagem das opções acompanha o foco | `tests/correcoes/a03_test.gd`, 144 controles focados verificados em 100/125/150%, ida e volta; [render 150%](capturas/opcoes_foco_150.png) |
| A04 / #4 | Pedido, tempo, ansiedade e acolhimento em linhas distintas, com rótulos ajustados ao espaço e comando de acolhimento correspondente aos controles ativos | Capturas em [100%](capturas/hud_100.png), [125%](capturas/hud_125.png), [150%](capturas/hud_150.png) |
| A05 / #5 | Cartões reposicionados ao lado das colunas de NPCs | `tests/correcoes/a05_test.gd`, 750 combinações de frame/posição avaliadas contra os três cartões; render com cinco alunos |
| A06 / #6 | Prontidão de entrega separada do início da espera; sucessor precisa chegar à frente; paciência não reinicia | `tests/correcoes/a06_test.gd`, entrega concorrente não atende remotamente nem consome o segundo kit |
| A07 / #7 | Dicas da mesa variam entre depósito, seleção/retirada, componente incompatível e kit carregado | `tests/correcoes/a07_test.gd`, acoplamento entre dicas e operações reais; capturas do HUD |
| A08 / #8 | Mesa e conteúdo separados do board e ordenados no mesmo mundo dos personagens, preservando colisões | [Atrás](capturas/mesa_atras.png), [frente](capturas/mesa_frente.png); comparação de pixels no render |

## Validação executada

- Godot 4.6.3/Linux, Compatibility/Mesa llvmpipe.
- As **102 verificações das quatro suítes anteriores passaram**.
- As seis suítes headless novas em `tests/correcoes/` passaram; [resultados estruturados](resultados.json).
- `tests/correcoes/visual_test.gd` executado com render real. Capturas nas três escalas, foco após Tab e comparação atrás/frente da mesa.
- A comparação de pixels da oclusão tolera diferença de até 24/255 por canal, pois o PNG original usa transparência parcial. A inspeção visual confirma os pés ocultos atrás e visíveis à frente; não é uma mudança na arte original.
- Roteiro adicional concluiu as quatro fases no Tranquilo com movimento físico/entradas simuladas e sem injetar pontos: [resultado](campanha-tranquilo.json). O controlador do teste trata arredondamento de célula junto a obstáculos; não altera o movimento do jogo.
- O cenário de save recuperado usa dados artificiais e conclusão controlada para exercitar persistência; a captura não representa uma campanha vencida manualmente.

## Reproduzir

```sh
godot --headless --path . --script res://tests/correcoes/a01_test.gd
godot --headless --path . --script res://tests/correcoes/a02_test.gd
godot --headless --path . --script res://tests/correcoes/a03_test.gd
godot --headless --path . --script res://tests/correcoes/a05_test.gd
godot --headless --path . --script res://tests/correcoes/a06_test.gd
godot --headless --path . --script res://tests/correcoes/a07_test.gd
```

Com sessão gráfica:

```sh
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/correcoes/visual_test.gd
```

As suítes existentes permanecem documentadas em [CONTRIBUTING.md](../../../CONTRIBUTING.md). Executar com diretórios XDG de teste isolados em ambiente restrito. Não usar saves pessoais nos cenários de corrupção.

## Testar a branch

Com cópia local sem alterações não relacionadas:

```sh
git fetch origin
git switch --track origin/fix/1-spec-07-lote-a01-a08
```

Se a branch já existir localmente, use `git switch fix/1-spec-07-lote-a01-a08`. Importe `project.godot` no Godot 4.6.3 e pressione F5. O main permanece na versão anterior até o merge do PR.

## Limitações

Windows, gamepads físicos, avaliação humana completa e todas as variações de cada cenário de aceite continuam pendentes. Testes simulados e capturas não equivalem a esse aceite. Não alterar balanceamento, conteúdo dos kits ou limites da campanha para solucionar este lote.
