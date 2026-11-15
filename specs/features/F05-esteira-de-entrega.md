# F05 — Passa-pratos de entrega visto de cima

Status: **implementada para teste humano**. Após pedir uma janela de cozinha (DEC-72), o usuário solicitou a visão de cima em 14/11/2026. DEC-73 substitui a apresentação frontal por um passa-pratos em planta superior. O nome do arquivo foi preservado para manter os links existentes.

[Feature #15](https://github.com/zMarcio/Sprits-cd/issues/15) · [Capturas e validação atuais](../../docs/features/F05-topdown/README.md).

## Resultado esperado

Três passa-pratos vistos de cima, um por fila: tampo de madeira e abertura entre segmentos curtos de parede, alinhados ao balcão superior da área de trabalho. O jogador vê o kit apoiado no tampo após a aceitação. Sem fachada frontal, portinhola elevada ou cavidade escura. Recibos ficam ao lado, sem cobrir a abertura.

Domínios: SPEC-02 (entrega), SPEC-04 (fila), SPEC-05 (geometria), SPEC-08 (feedback), SPEC-09 (arte). Preserva F01/F03/F04/F06 e os sprites antigos.

## Requisitos

| ID | Contrato |
| --- | --- |
| F05-REQ-01 | Apresentar o passa-pratos em planta superior ortogonal, com tampo horizontal e abertura entre segmentos de parede vistos por cima. Integrar a divisória do atendimento sem moldura frontal, portinhola elevada ou esteira. |
| F05-REQ-02 | Manter três destinos independentes, identificados 01/02/03, alinhados às cabeças das respectivas filas e aos alvos de interação. |
| F05-REQ-03 | O kit aparece parado sobre o peitoril somente após entrega aceita. Ingredientes/receitas ficam no recibo ao lado e não parecem materiais disponíveis na janela. |
| F05-REQ-04 | Aproximação destaca a janela selecionada e mostra a tecla real. Exibir espera, aluno a caminho, entrega aceita, recusa e acolhimento, sem depender apenas de cor. |
| F05-REQ-05 | Validar kit, alcance, prazo e prontidão do primeiro aluno. Preservar consumo único, FIFO, resolução de inputs, pontos/combo e penalidades vigentes. Não entregar automaticamente por aproximação. |
| F05-REQ-06 | Confirmação usa cópia do ID do kit/ponto, independente do NPC removido. Exibir o kit no peitoril por 0,4 s; não pontuar novamente ao encerrar o efeito. |
| F05-REQ-07 | Não introduzir transporte mecânico, buffer ou espera adicional. A validação ocorre na interação; o próximo aluno continua dependendo da sua chegada real ao ponto. |
| F05-REQ-08 | Permitir confirmação simultânea em janelas diferentes. Duas ações para o mesmo primeiro aluno não duplicam consumo, atendimento ou recompensa. |
| F05-REQ-09 | Usar geometria compartilhada entre desenho e foco. Passa-pratos em 112×64, recibo ao lado em 184×56 com separação; manter o corpo sólido do balcão e o alcance existentes. |
| F05-REQ-10 | Pausa congela os temporizadores de confirmação. Troca/reinício limpa os efeitos. Janela e kit são estáticos também com efeitos reduzidos. |
| F05-REQ-11 | Manter balões, rostos, paciência, ansiedade, acolhimento e pedidos legíveis nas escalas 100/125/150%. Recibos não sobrepõem as aberturas. |
| F05-REQ-12 | Preservar sprites originais, bancadas de coleta, mapas, materiais/receitas de F04, prazos, metas, saves, vento e rival. Arquivos e capturas da esteira e da janela frontal ficam como histórico. |

## Integração

`passa_pratos_topdown.png` e `passa_pratos_topdown.tres` em `assets/gameplay/entrega/`. O novo PNG gerado permanece íntegro; AtlasTexture seleciona sua região visível. A camada escura usada na janela frontal foi removida. Assets anteriores permanecem preservados.

`entrega_visual.gd` mantém o sinal `delivery_accepted` do modelo e os estados de confirmação/recusa. O kit tem posição fixa no peitoril, sem relógio de movimento contínuo. Confirmação dura 0,9 s; recusa, 0,65 s; marcador do kit, 0,4 s. São tempos cosméticos, sem alterar as regras da rodada.

## Cenários de aceite

| ID | Cenário | Resultado esperado |
| --- | --- | --- |
| F05-AC-01 | Renderizar quatro mapas em 100/125/150% | Três passa-pratos vistos de cima; tampo, abertura, recibo e alunos sem sobreposição indevida. |
| F05-AC-02 | Entregar kit correto ao primeiro aluno pronto | Um consumo, um atendimento, uma recompensa; kit aparece no peitoril correspondente. |
| F05-AC-03 | Tentar kit errado, mãos vazias ou aluno ainda a caminho | Sem confirmação de sucesso; inventário/penalidade seguem a regra vigente. |
| F05-AC-04 | Prazo individual ou rodada encerrados | Input não cria entrega ou marcador de sucesso. |
| F05-AC-05 | P1/P2 entregam para o mesmo primeiro aluno | Sem duplicação; sucessor ainda precisa chegar. |
| F05-AC-06 | P1/P2 entregam em janelas diferentes | Kits e confirmações independentes no ponto correto. |
| F05-AC-07 | Pausar e retomar a confirmação, depois trocar de fase | Pausa congela duração; retomada não repete pontos; nova fase sem efeito herdado. |
| F05-AC-08 | Efeitos reduzidos e paleta alternativa | Kit permanece fixo e confirmação continua compreensível. |
| F05-AC-09 | Coletar, montar e entregar nos quatro mapas, individual/coop | Alvos, colisão e fluxo completo preservados. |

## Evidências

[Relatório e fotos atuais](../../docs/features/F05-topdown/README.md). A suíte de entrega/coleta e os renders foram executados novamente para esta apresentação. O ciclo de movimento da revisão frontal permanece como evidência histórica, sem nova execução nesta mudança de arte. Capturas usam fixtures; aceite visual humano pendente. As versões anteriores permanecem em backup.
