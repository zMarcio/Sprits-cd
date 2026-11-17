# Regressões complementares — 15/11/2026

Sete suítes executadas em Godot 4.6.3/Linux, com renderer headless e diretórios XDG isolados por processo em `/workspace/scratch/auditoria-final-regressoes/`. Base do checkout: `b5f2c4d`, com a revisão local DEC-74 da parede incluída no working tree.

| Suíte | Resultado observado | Evidência |
| --- | --- | --- |
| Opções/integração | Passou; 8 verificações de remapeamento, conflito, Esc, escala, pausa, troca de materiais e confirmação de saída | [Log](opcoes.log), [JSON](opcoes_resultado.json) |
| A01 / SPEC-07 | Passou; 13 verificações de save inválido, backup, recorde, pin e falha de gravação | [Log](a01.log) |
| A02 / SPEC-08 | Passou; conflito de controles recusado transacionalmente, configurações válidas preservadas | [Log](a02.log) |
| A03 / SPEC-08 | Passou; 144 controles focados visíveis, 100/125/150%, avanço e retorno | [Log](a03.log) |
| A05 / SPEC-08 | Passou; 750 combinações de frame/posição sem sobreposição com cartões de pedido | [Log](a05.log) |
| A06 / SPEC-02 | Passou; sucessor espera chegada à frente, preserva paciência e kit carregado | [Log](a06.log) |
| A07 / SPEC-08 | Passou; 7 verificações de dicas e ações de depósito/retirada | [Log](a07.log) |

[Resumo estruturado das sete execuções](resumo.json). Todas encerraram com código zero e sem erros de script, assertions ou falhas nos logs. Nenhum bug foi reproduzido neste conjunto. Não foi preciso adaptar fixtures nem alterar código do jogo.

O relatório histórico `tests/integracao/opcoes_resultado.json` foi restaurado byte a byte após a execução; a cópia desta auditoria está nesta pasta. Saves pessoais não foram usados. Nenhum commit, push ou alteração de issue foi feito por esta checagem.

## Limites

Headless verifica comportamento e geometria de UI, não a aparência renderizada. A04 e A08 dependem da verificação visual complementar desta auditoria. Gamepads foram simulados/configurados pelo código; hardware físico e Windows não foram testados. Resultados automatizados não equivalem ao aceite humano.

## Reproduzir

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/integracao/opcoes_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/correcoes/a01_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/correcoes/a02_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/correcoes/a03_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/correcoes/a05_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/correcoes/a06_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/correcoes/a07_test.gd
```

Configure diretórios XDG de teste antes da execução e preserve qualquer relatório histórico que deseje manter.
