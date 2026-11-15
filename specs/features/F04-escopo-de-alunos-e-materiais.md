# F04 — Escopo de alunos, receitas e materiais por mapa

**Status atual — Done (implementação), DEC-75.** Código, assets e verificações disponíveis na branch do [PR #11](https://github.com/zMarcio/Sprits-cd/pull/11). [Auditoria final de 15/11/2026](../../docs/auditorias/2026-11-15/README.md). PR aberto para revisão; fechamento da issue não significa merge ou aceite humano completo.

Autorização/implementação inicial: restrição solicitada e implementação autorizada em 14/11/2026. Distribuição temática abaixo aprovada pelo usuário em resposta à pergunta: “Divisão temática, com todos no Festival”.

Implementada para teste humano. [Validação e fotos](../../docs/features/F02-F04/README.md).

## Objetivo

Se uma fase permite alunos X/Y, só sortear esses perfis e os seus pedidos habilitados. Fornecer exatamente os componentes dessas receitas; não mostrar os quinze materiais em todos os mapas.

Domínios: SPEC-03/04/07/08. [Issue de feature #14](https://github.com/zMarcio/Sprits-cd/issues/14). Esta solicitação substitui a ampliação cumulativa de perfis quando conflita com a especialização abaixo. Tempos, metas e limites simultâneos continuam iguais.

## Configuração inicial

| Mapa | Perfis | Receitas | Tipos de materiais |
| --- | --- | --- | --- |
| Biblioteca | Medicina, Direito | Medicina, Direito | Livro de Biologia, Estetoscópio, Vade Mecum, Caneta (4) |
| Parque/Praça | Educação Física, Padrão/ENADE | Energia, Antiestresse, ENADE | Maçã, Água, Chá, Cartilha, Bolsa, Bloco, Guia (7) |
| Cultural | Artes/Design, Padrão/ENADE | Cordel, Forró, ENADE | Xilogravura, Cordel, Sanfona, Zabumba, Bolsa, Bloco, Guia (7) |
| Festival | Todos os cinco perfis | As sete receitas | União dos componentes (15) |

O Festival reúne os escopos anteriores como fase final, mantendo todas as receitas existentes utilizáveis. A restrição continua orientada pelos dados; não há exceção no código para aceitar pedidos proibidos. A capacidade de quatro/cinco/seis/seis alunos é distinta da variedade de perfis.

## Requisitos

- F04-REQ-01: dados da fase declaram perfis e IDs de receitas permitidos. Validar listas vazias, duplicatas, IDs/perfis desconhecidos e receita incompatível com o perfil antes da rodada; apresentar erro contextual sem iniciar spawn.
- F04-REQ-02: sorteio e spawn explícito respeitam a interseção perfil/receita da fase. Pedido proibido é recusado, mesmo que exista no catálogo global. Perfil sem receita válida é erro de configuração, não fallback para outro curso.
- F04-REQ-03: componentes são a união exata dos ingredientes das receitas habilitadas, sem duplicatas. Agrupar lugares nas bancadas a partir dessas receitas. Nenhum material necessário fica faltando e nenhum material inútil aparece.
- F04-REQ-04: montagem, receitas da pausa, resumo da fase e balões usam o mesmo escopo resolvido. Desabilitar uma receita de um perfil que tem duas não deixa a outra implicitamente habilitada.
- F04-REQ-05: vento/rival apenas permutam componentes já permitidos. Transição/reinício recria as bancadas e alunos a partir da nova fase; sem vazamento de dados da fase anterior.
- F04-REQ-06: preservar sete receitas no catálogo global, perfis/sprites originais, aleatoriedade controlável, metas, prazos, capacidade, três filas e funcionamento do save. Não criar novos kits.

## Aceites

- F04-AC-01: várias sementes nos quatro mapas só produzem perfis/receitas habilitados, com todos os componentes presentes nas bancadas.
- F04-AC-02: bloquear explicitamente perfil ou kit proibido. Configuração inválida não inicia rodada e mostra o motivo.
- F04-AC-03: configurar Educação Física com apenas Energia: Antiestresse não spawna, não é montável nem aparece em receitas/fontes.
- F04-AC-04: mudar de mapa não mantém material, NPC ou receita do anterior; fontes/pedidos/pausa correspondem ao novo escopo.
- F04-AC-05: percorrer coleta → montagem → entrega em ambos os modos de jogadores, sem alterar pontuação e FIFO.
