# 10 — Validação integrada, desempenho e entrega

Status: incremento integrado implementado para testes; aceite humano pendente. Consulte [cobertura, parâmetros de teste e limitações](IMPLEMENTACAO_INTEGRADA.md). As decisões posteriores prevalecem sobre os contratos históricos abaixo.

## Objetivo e escopo

Como equipe, queremos demonstrar que a build cumpre o incremento especificado e roda nos alvos planejados. Escopo: evidência de cenários, regressão de estado, algoritmos obrigatórios, desempenho, licenças e builds. Não inclui anunciar campanha pronta porque há sprites, um teste de galeria passa ou um vídeo conceitual foi renderizado.

Fontes: GDD-P124–P155, P162–P168; diretrizes narrativas§7. Metas de hardware são intenções do GDD, não resultados já medidos.

## Requisitos

| ID | Contrato verificável |
| --- | --- |
| VAL-01 | Cada incremento tem cenário end-to-end executado numa build do jogo e ligação com IDs de requisitos. Registrar passou/falhou/não executado, ambiente, versão e artefato/commit correspondente. |
| VAL-02 | FIFO, min-heap, hash, DAG/Kahn, A* próprio e BFS são verificadas como comportamentos/contratos e como presença da implementação exigida. AStarGrid2D não substitui A* próprio. DAG/Kahn é exigência original em reconciliação DEC-28 após retirada de intermediários pelo usuário; não inventar etapas para seus testes. O requisito acadêmico original de pilha permanece pendente de aplicação revisada em DEC-20: um espaço de transporte não demonstra, por si só, uso significativo de LIFO. Não marcar essa exigência como cumprida ou removida sem decisão explícita. |
| VAL-03 | Relógio e RNG controláveis permitem repetir expiração, spawn, vento, empate de eventos e resultados. Fixar critérios estatísticos antes de usar amostras aleatórias como gate. |
| VAL-04 | Verificar êxito/falha, retry, pausa, saída, save/reabertura, cooperação e Modo Tranquilo. Nenhuma celebração, avanço ou recompensa ocorre sem condição válida. |
| VAL-05 | Alvo técnico: Compatibility/OpenGL 3.3, jogo interno 640×360 com escala inteira, Windows 11/Linux 64 bits; mínimo declarado 4 GB de RAM/GPU OpenGL 3.3. Versão Godot e máquina real de teste devem ser fixadas em DEC-14. |
| VAL-06 | Meta60 FPS é medida em carga de referência definida: quantidade de alunos ativos, grade, rotas, ventos e duração da sessão. Sem esse contexto, não afirmar desempenho constante. Registrar tempos de quadro, CPU/GPU, memória e configuração de efeitos. |
| VAL-07 | Confirmar que rotas não são recalculadas a cada quadro sem motivo; heap atualiza a cada 0,5 s; pool limpa/reutiliza alunos e partículas têm limite/desativação. Medir com Profiler/Monitores, não só afirmar por leitura do código. |
| VAL-08 | Build exportada para Windows 11 e Linux deve ser iniciada e exercitada em cada alvo; exportar arquivo não demonstra que executa. Registrar limitações se um alvo não puder ser testado. |
| VAL-09 | Assets/fontes/trilhas usados têm origem/licença compatíveis; orçamento de ferramentas gratuitas não autoriza uso de recursos sem licença identificada. |

## Matriz mínima de testes por entrega

| Conjunto | Evidência a produzir | Quando |
| --- | --- | --- |
| Núcleo | Movimento, alcance, mãos vazias/ocupadas, recusa de segundo item, depósitos sucessivos na mesa, montagem de kit conforme regra aprovada, retirada única, entrega correta/errada, FIFO e resultado | I1 |
| Algoritmos | Custos/rotas versus oráculo; invariantes de heap; limites dos intervalos aleatórios (distribuição/Poisson em revisão DEC-32); prazo igual por fase e início no spot; DAG/Kahn após resolução de DEC-28; hash com multiplicidade e filtro de componentes; BFScom bloqueios; demonstração de pilha após resolução de DEC-20 | I2 |
| Eventos | Aviso 2 s, colisão sob vento, coleta simultânea, rival afastado sem desfazer troca, elegibilidade de Saúde e registro separado de abandono | I3 |
| Persistência e história | Desbloqueio sem/ com condição, final com falha/sucesso, retry preservando conquista, gravação/reabertura/erro, aparência e pluralização | I4 |
| Interface e acesso | Teclado/gamepad P1/P2, remapeamento, paleta/símbolos, texto 100/125/150%, pausa/opções e tranquilo sem cronômetro | I4 |
| Performance/export | Sessão de carga e relatórios por alvo; inicialização/rodada/save/reabertura nas builds Windows/Linux | I5 |

Fixtures numéricas das specs são dados de teste; não substituem balanceamento revisado das quatro fases da campanha atual (DEC-50/69). A referência original a dez fases é histórica. A demonstração manual não substitui invariantes algorítmicos, e testes unitários não substituem uma fase jogada.

A atualização DEC-18 deve ser verificada no ciclo completo: transportar A → depositar A → transportar B → depositar B → obter kit na mesa → recolher kit → entregar ao aluno. Nenhum componente pode aparecer simultaneamente nas mãos e na mesa, nem um kit ser recolhido/entregue duas vezes. DEC-22/24 aprovaram autocraft, capacidade para receita completa e duas mesas compartilhadas no cooperativo. O teste deve observar esses contratos; depósito incompatível e detalhes residuais seguem DEC-25.

## Definição proposta de pronto para uma spec

1. Requisitos do incremento e decisões pertinentes estão explícitos e revisados.
2. Cenários de aceite relevantes têm resultado executado e evidência; falhas e casos não executados aparecem separados.
3. Contratos de dados inválidos geram mensagens tratáveis e não entram silenciosamente na rodada.
4. Integração não altera o que outra spec assume sem atualização/documentação.
5. A build correspondente pode ser reproduzida com a versão/ferramentas registradas.
6. Rastreabilidade e estado de implementação foram atualizados antes da revisão demerge.

## Estado desta entrega documental

Foram criadas specs e transcrições rastreáveis. Não foi implementado nenhum requisito novo, produzido teste de gameplay novo, executada campanha de 10 fases ou exportada build. A galeria e os testes anteriores permanecem como baseline, sem inflar sua cobertura.

## DEC-64 — Validação humana incremental obrigatória

O usuário definiu implementar e validar uma spec por vez. Após cada incremento, apresentar uma versão jogável para sua validação. Somente seu OK autoriza passar à próxima spec; se não aprovar, corrigir e ajustar o mesmo incremento. Testes automatizados não substituem esse aceite. O usuário autorizou iniciar a implementação pela Spec 1.

Estado histórico de DEC-64: a Spec 1 estava implementada em cena de validação, com 21 verificações automatizadas aprovadas e capturas do render real; a Spec 2 ainda não havia sido iniciada. DEC-65 substituiu essa espera pela implementação integrada. O estado vigente está em [IMPLEMENTACAO_INTEGRADA.md](IMPLEMENTACAO_INTEGRADA.md) e na [verificação final de 15/11/2026](../docs/auditorias/2026-11-15/README.md). As seções de entrega documental e DEC-64 permanecem como histórico, não como bloqueio atual.
