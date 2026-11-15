# Verificação final de gameplay — 15/11/2026

Base `b5f2c4d5748fc4b3d911951f47aafdff054cb343`, com a revisão local DEC-74 da parede. Godot 4.6.3/Linux, execução headless a 60 FPS fixos e diretórios XDG isolados por suíte. Nenhum código de gameplay foi alterado durante esta auditoria.

**Resultado: 2.562 verificações passaram, sem falhas.** Não foram encontrados erros de script, parse, compilação ou mensagens `FAIL` nos cinco logs. Os relatórios históricos gravados pelos testes foram preservados e restaurados após cada execução; os arquivos desta pasta são cópias desta rodada.

| Suíte | Verificações | Evidência |
| --- | ---: | --- |
| Movimento real nas quatro fases, individual/coop | 122 | [Relatório](movimento_4_fases.json) · [Log](movimento_4_fases.log) |
| Escopo de alunos, receitas e componentes por fase | 2.195 | [Relatório](escopos_4_fases.json) · [Log](escopos_4_fases.log) |
| Entrega, concorrência, confirmação, pausa e coleta | 173 | [Relatório](entrega_coleta.json) · [Log](entrega_coleta.log) |
| Receitas, inventário, ansiedade, campanha, navegação e save | 47 | [Relatório](modelos.json) · [Log](modelos.log) |
| Cena integrada, eventos e conclusão/save das quatro fases | 25 | [Relatório](cena_integrada.json) · [Log](cena_integrada.log) |

[Resumo completo com scripts, duração e resultados](resumo.json).

## Cobertura e limites

O ciclo de movimento percorreu coleta → depósito → montagem direta → retirada → entrega na Biblioteca, Parque/Praça, Espaço Cultural e Festival, individual e cooperativo. P1 caminhou durante o ciclo sem teletransporte; a fixture posiciona P2/NPC antes do teste e suspende eventos/chegadas seguintes. O aluno usado nesse ciclo não tem ansiedade.

A suíte de cena verificou entrada de alunos e início da paciência, pausa, vento com empurrão e mudança de direção, rival, pins/saves das quatro fases, desbloqueio, álbum e progresso separado do Tranquilo. As conclusões das fases usam pontuação controlada e não representam uma campanha vencida manualmente.

O teste de escopo cobre Biblioteca = Medicina/Direito; Parque/Praça = Educação Física/Padrão; Cultural = Artes/Design/Padrão; Festival = todos, incluindo pedidos sorteados e rejeição de componentes/perfis fora da fase. O modelo também verifica ansiedade, acolhimento, penalidades, limite de combo, receitas de três componentes e recuperação de save.

Nenhum bug foi identificado por estas execuções. Balanceamento humano sob todos os eventos, Windows, gamepads físicos e inspeção gráfica não são validados por estes testes headless; ver as evidências visuais separadas da auditoria.
