# Spec 4 — Proposta para aprovação do usuário

**Status: aprovada pelo usuário em DEC-33.** Preparada porque o usuário solicitou que o restante das regras fosse definido e apresentado antes de seguir. Não implementa código nem altera os registros anteriores de aprovação. Nenhum envio ao GitHub.

## Limite de escopo

A tabela abaixo concretiza quatro níveis iniciais de dificuldade para teste. Não aprova que a campanha tenha somente quatro fases, nem redefine Biblioteca/Parque/Cultural/Festival. A quantidade e a distribuição final das fases continuam na spec 7; antes de implementá-las, conciliar esses pools com os mapas e fontes de materiais disponíveis.

## Perfis e pedidos permitidos

| Perfil | Pedidos autorizados propostos |
| --- | --- |
| Medicina | Kit de Medicina |
| Direito | Kit de Direito |
| Padrão/ENADE | Kit de Preparação para o ENADE |
| Educação Física | Combo Energia ou Kit Antiestresse |
| Artes/Design | Varal de Cordel ou Trio de Forró |

Essa proposta torna o escopo explícito. O GDD também citava Antiestresse para Medicina: a proposta aqui restringe-o ao perfil de Saúde/Educação Física. A aprovação em DEC-33 confirmou essa restrição de escopo.

## Dificuldade inicial

| Nível/fase de teste | Perfis disponíveis | Kits possíveis | Intervalo entre chegadas | Paciência de cada NPC | Limite de NPCs na fila |
| --- | --- | --- | --- | --- | --- |
| 1 | Medicina e Direito | 2 | 5–10 s | 40 s | 4 |
| 2 | Anteriores + Padrão/ENADE | 3 | 2–7 s | 30 s | 5 |
| 3 | Anteriores + Educação Física | 5 | 2–5 s | 23 s | 6 |
| 4 | Anteriores + Artes/Design | 7 | 1,5–4 s | 18 s | 6 |

Perfis e receitas são cumulativos nesta proposta de dificuldade; os dados definitivos por mapa ainda precisam ser conciliados na spec 7. Os quatro tempos de paciência e os intervalos das duas primeiras fases vieram do usuário. Perfis concretos, limites de fila, intervalos 3/4 e distribuição a seguir foram recomendações ratificadas em DEC-33. Não extrapolar esta tabela para fases posteriores.

## Chegada, fila e espera

- Sorteio uniforme de intervalos dentro da faixa da fase, com seed controlável para teste.
- Sorteio com chances iguais entre os perfis habilitados; depois, chances iguais entre os pedidos autorizados daquele perfil e disponíveis na fase. Padrão/ENADE só pede seu kit.
- O primeiro aluno começa a entrar ao iniciar a rodada; a faixa aleatória regula as chegadas seguintes.
- Cada chegada reserva um spot, respeitando o limite total de alunos entrando/esperando. Fila cheia suspende novas chegadas; depois que um lugar fica livre, inicia novo sorteio, sem acumular spawns atrasados.
- Atendimento FIFO. A seta de urgência avisa, mas não muda a ordem.
- Paciência começa quando o NPC alcança seu primeiro spot de espera; não gasta tempo no trajeto anterior. Todos os perfis da fase recebem a mesma tolerância.
- Avançar na fila não reinicia paciência. Pausar congela chegada e espera.
- Ao esgotar a espera, o aluno sai; entrega e expiração no mesmo instante devem usar regra determinística ainda registrada em DEC-04. Proposta de fronteira: aceitar somente entrega validada antes do prazo; no prazo exato já expirou.

## Penalidades propostas

| Evento | Pontos | Combo | Tempo de rodada | Destino do kit/material |
| --- | --- | --- | --- | --- |
| Aluno desiste | −20 | Zera | −5 s do cronômetro de rodada | Materiais na mesa e kit nas mãos permanecem, podendo servir a outro pedido compatível |
| Entrega errada | −10 | Zera | Sem desconto extra | Kit continua nas mãos para corrigir a entrega |

As perdas de pontos/combo por erro e as perdas de tempo/pontos/combo por abandono foram solicitadas pelo usuário. Valores, piso, reset numérico do combo, interpretação de tempo e preservação do kit foram propostas ratificadas pelo usuário em DEC-33.

- Pontuação e cronômetro não ficam negativos: mínimo zero.
- Cada evento aplica a penalidade uma vez, nunca por quadro. Ação de entrega exige novo acionamento para nova tentativa.
- Se a penalidade levar o cronômetro a zero, encerrar conforme o controlador de rodada da spec 7; não alterar o prazo individual de outros NPCs.
- A duração inicial da rodada, metas, estrelas e total de fases não são definidos aqui: pertencem à spec 7.

## Aceite da proposta

A aprovação foi registrada em DEC-33 e propagada às specs 02/04/07/08 e à rastreabilidade. Os números continuam parâmetros iniciais de teste, não garantia de balanceamento final. O primeiro teste jogável pode exigir reajuste dos números, especialmente com o transporte unitário e o kit ENADE de três componentes.
