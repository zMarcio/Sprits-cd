# Fontes e estado observado

Status: inventário documental e de código. Esta página não atesta que requisitos planejados estão funcionando.

**Registro histórico da investigação inicial.** O checkout descrito abaixo antecede DEC-65 e a campanha integrada. Consulte [a cobertura vigente](IMPLEMENTACAO_INTEGRADA.md) e [a auditoria de 15/11/2026](../docs/auditorias/2026-11-15/README.md) para o estado implementado; o inventário original foi preservado.

## Documentos recebidos

| Fonte | Identificação | Uso nesta organização |
| --- | --- | --- |
| GDD | `GDD CAMINHOS DA UNIFOR.docx ` | Lido integralmente: gênero, regras, fórmulas, estruturas de dados, conteúdo, acessibilidade e metas técnicas. [168 parágrafos](sources/gdd-extract.md). |
| Documento narrativo | `Documento Narrativo Caminhos da Unifor 57 Storyboards.docx ` | Lido integralmente: SB01–SB57 e diretrizes finais. [451 parágrafos](sources/narrativa-extract.md). |
| PDF | `Caminhos da Unifor Storyboards SB01 a SB57.pdf ` | Não inspecionado: transferência anterior excedeu o limite de 32MiB. Não foi usado para inferir aparência ou regras. |
| Código local | ` project.godot `, ` scripts/personagem.gd `, ` demo/galeria.gd `, ` demo/verificar.gd `, cenas/recursos de ` personagens/` | Auditoria de estrutura e comportamento descrito no código, sem implementação nova. |

DOCX são evidência de intenção de produto. O código é evidência do estado implementado. Conflitos ou políticas não definidas estão em [decisions.md](decisions.md), sem converter recomendações em requisitos confirmados.

**Decisão posterior aprovada pelo usuário — DEC-18:** cada jogador transporta um único item por vez, que pode ser componente ou kit pronto. Os componentes são depositados separadamente em uma mesa de trabalho; a montagem acontece na mesa, e o resultado é recolhido para entrega ao aluno. Essa decisão substitui a capacidade de três itens e a montagem no inventário descritas nas fontes originais. Os DOCX e seus extratos permanecem intactos como histórico. O autocraft foi aprovado em DEC-22: reunir componentes válidos na mesa dispensa ação extra de montagem.

**Fechamento parcial da spec 2 — DEC-24:** a mesa comporta os componentes necessários para uma receita completa, não um estoque ilimitado; sua interface mostra o conteúdo e permite escolher qual item retirar, preservando o transporte unitário. No cooperativo há duas mesas físicas, ambas compartilhadas pelos jogadores. A receita Bolsa reutilizável + Bloco de anotações + Guia de preparação para o ENADE = Kit de preparação para o ENADE foi aprovada. Entrega errada perde combo e pontos. O valor da penalidade, a forma exata da perda de combo, consumo ou preservação do kit, comandos/abertura da interface, política de pausa e demais detalhes não respondidos seguem DEC-25; não inferir essas regras a partir da aprovação geral.

## Estado do checkout

| Componente | Observado | Diferença para o GDD |
| --- | --- | --- |
| Motor e renderizador | Godot4, GDScript, ` gl_compatibility ` | Versão mínima exata do editor ainda precisa ser fixada pela equipe. README atual indica 4.3+; arte foi testada anteriormente em 4.6.3. |
| Cena principal | ` res://demo/galeria.tscn ` | Não é uma fase de atendimento. |
| Movimento | `CharacterBody2D`, InputMap criado em runtime, `Input.get_vector `, ` move_and_slide ` | WASD e setas controlam o mesmo personagem; não há isolamento de dois jogadores. |
| Animação | ` idle_down `, ` walk_down `, ` idle_up `, ` walk_up ` | Movimento horizontal mantém a última orientação vertical. Não há sprites laterais no pacote. |
| Galeria | Seleção de 16 personagens, Tab troca ator e V alterna orientação das miniaturas | A seleção de NPCs da galeria não define personagens jogáveis na campanha. |
| Arte |16 folhas transparentes individuais; backgrounds estáticos em PNG FullHD | Fundos são ilustrações sem tiles de colisão, bancadas interativas ou camadas de oclusão. |
| Validação existente | ` demo/verificar.gd ` carrega cenas/frames e verifica reprodução/movimento da galeria | Não valida coleta, receitas, filas, A*, campanha nem cooperação. |
| Resolução | Galeria1152×720, stretch ` canvas_items` | GDD pede jogo interno 640×360 com escala inteira/stretch viewport (GDD-P099, P127). |
| Colisão do personagem | Cena de arte usa cápsula nos pés | GDD cita AABB com retângulo (GDD-P067); política deve ser alinhada sem tratar a cápsula da galeria como regra final. |

Não foram encontrados sistemas de coleta/entrega, receitas, alunos em fila, spawn, eventos de vento/rival, pontuação de fase, campanha ou save de progresso. Recursos de arte existentes não provam implementação dessas funcionalidades.

## Produto de referência

- Título: **Caminhos da Unifor: O Desafio do Conhecimento** (GDD-P002).
- Plataforma planejada: Windows 11 e Linux 64 bits; não há requisito de jogo para iOS (GDD-P006, P135).
- Mundo: campus da Unifor em Fortaleza, presente, durante o Festival da Saúde e Cultura (GDD-P069–P079).
- Campanha: dez fases; 57 storyboards são cenas/fluxos narrativos, não 57 fases (GDD-P038, P082 e documento narrativo §7).
- Estruturas originalmente exigidas: pilha, FIFO, min-heap própria, hash, DAG/Kahn, A* próprio e BFS (GDD-P048–P062). Com o transporte de um item aprovado em DEC-18, a aplicação acadêmica demonstrável da pilha precisa ser reconciliada em DEC-20; não está cumprida nem removida por esta atualização.

## Precedência e mudanças

Instruções do usuário > decisões explicitadas pela equipe > GDD/narrativa reconciliados > propostas destas specs. Alterar um contrato de gameplay deve atualizar a spec, seus cenários e a rastreabilidade; a documentação não autoriza sobrescrever alterações existentes nem publicar builds automaticamente.
