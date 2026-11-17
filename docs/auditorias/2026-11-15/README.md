# Verificação final das quatro fases — 15/11/2026

**Nenhum bug novo foi confirmado nos cenários executados.** Passaram 3.484 verificações contadas e duas suítes adicionais sem contagem estruturada; 26 capturas foram renderizadas e inspecionadas. Ambiente: Godot 4.6.3, Linux, Compatibility/Mesa llvmpipe para render; execução headless para as suítes funcionais.

Base `b5f2c4d5748fc4b3d911951f47aafdff054cb343`, incluindo a revisão da parede DEC-74. Durante esta auditoria não houve correção de gameplay: apenas documentação, sincronização de estado e evidências. As quatro fases verificadas foram Biblioteca Central, Parque Esportivo/Praça, Espaço Cultural e Festival.

## Resultados

| Área | Resultado | Evidência |
| --- | --- | --- |
| Ciclo físico de coleta → montagem → retirada → entrega, quatro fases individual/coop | 122 verificações passaram | [Gameplay](gameplay/README.md) |
| Escopos por fase: alunos, receitas e componentes | 2.195 passaram | [Escopos](gameplay/escopos_4_fases.json) |
| Entrega, concorrência, prazo, pausa, coleta e foco | 173 passaram | [Entrega/coleta](gameplay/entrega_coleta.json) |
| Modelos e cena integrada: receitas, eventos, conclusão, pins, desbloqueio e save | 47 + 25 passaram | [Modelos](gameplay/modelos.json) · [Cena](gameplay/cena_integrada.json) |
| Opções, save, foco, filas e dicas | 8 + 13 + 144 + 750 + 7 passaram | [Regressões](regressoes/README.md) |
| Conflitos de controles e prontidão do sucessor | Duas suítes passaram, sem número de verificações emitido | [Resumo de regressões](regressoes/resumo.json) |
| Visual/UI: quatro fases em 100/125/150%, fila cheia, entrega, sete telas em 150% e fim de rolagem | 26 capturas renderizadas e inspecionadas | [Interface](interface/README.md) |

Nenhum erro de script, parse, compilação ou assertion foi encontrado nessas execuções. O aviso de V-Sync do Mesa não impediu o render. Os scripts usam diretórios XDG/saves isolados; relatórios e capturas históricos foram preservados.

## Estado das entregas

DEC-75 autoriza publicar as specs e a implementação correspondente no GitHub e encerrar features já implementadas. A01–A08 estão integradas no main pelo PR #9 e suas issues #1–#8 já estavam concluídas. As features F01–F06 correspondem às issues #10 e #12–#16; a conclusão é de implementação na branch do [PR #11](https://github.com/zMarcio/Sprits-cd/pull/11), que permanece aberto para teste/revisão humana. Fechar essas issues não integra o PR ao main.

Confirmado por nova leitura da API após a atualização: **#10, #12, #13, #14, #15 e #16 estão `closed/completed`**; #1–#8 continuam concluídas. O PR #11 está aberto e não integrado. [Registro estruturado das features](../../../specs/features/issues.json); [registro das correções](../../../specs/correcoes/issues.json). Specs, parede e evidências publicadas no commit `6b6841f` da branch do PR.

Não foram criadas specs ou issues de bugs novos, pois não houve defeito novo confirmado. A09 continua fora do lote autorizado.

## Limites práticos

O ciclo físico usa um NPC sem ansiedade e suspende novos eventos/chegadas; a cena integrada verifica vento/rival separadamente. Algumas conclusões de fase usam pontuação controlada. As capturas usam fixtures para tornar os estados visíveis. Isso não equivale a vencer uma campanha manualmente sob todos os eventos ou certificar balanceamento.

Windows, gamepads físicos, hardware mínimo, aceite humano completo e revisão editorial/licenças não foram certificados. Os parâmetros provisórios e as exigências acadêmicas de pilha/DAG continuam nas [limitações integradas](../../../specs/IMPLEMENTACAO_INTEGRADA.md).

## Repetir a verificação

Com Godot 4.6.3 e projeto importado, os comandos e detalhes estão nos três relatórios acima. Exemplos:

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/features/f02_movimento_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f02_f04_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f05_f06_test.gd
godot --path . --audio-driver Dummy --fixed-fps 60 --script res://docs/auditorias/2026-11-15/interface/captura.gd
```

O último comando exige sessão gráfica; os demais não comprovam render. Preserve saves pessoais e configure diretórios XDG de teste graváveis.
