# Reportar bugs por spec

Cada bug precisa de uma **spec principal**, usada no título, na investigação e na correção. Outras specs podem aparecer como relacionadas. Uma issue deve descrever um problema reproduzível; problemas independentes recebem issues separadas.

[Abrir formulário de bug no GitHub](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml)

O link abre o formulário. Você precisa entrar no GitHub, preencher os campos e clicar em **Submit new issue / Enviar nova issue** para criar o relato. Isso não envia uma issue automaticamente só de clicar no link, nem exige configurar tokens dentro do jogo.

## 1. Antes de abrir

1. Identifique a versão e o ambiente conforme o [guia de instalação](../instalacao/README.md#identificar-a-versão-para-um-relato).
2. Pesquise nas [issues existentes](https://github.com/zMarcio/Sprits-cd/issues), inclusive nas fechadas. Se o mesmo defeito já estiver aberto, acrescente evidências nessa issue. Uma regressão de um defeito fechado pode receber nova issue com link para a anterior.
3. Consulte a tabela abaixo e a [cobertura atual](../../specs/IMPLEMENTACAO_INTEGRADA.md). As decisões mais recentes em [decisions.md](../../specs/decisions.md) prevalecem sobre trechos históricos do GDD.
4. Registre uma sequência curta que outra pessoa consiga repetir. Capturas, vídeo e logs do painel **Saída / Output** do Godot ajudam; remova dados pessoais ou credenciais que apareçam neles.

Uma regra ainda provisória pode ser debatida na issue, mas deve ser identificada como **proposta de ajuste**, sem apresentá-la como requisito aprovado que o jogo descumpriu.

## 2. Escolher a spec principal

| Código | Assunto e exemplos | IDs úteis | Documento |
| --- | --- | --- | --- |
| SPEC-01 | Movimento, colisão dos jogadores, cooperação, aparência e isolamento de controles | JOG-* | [Jogador e cooperativo](../../specs/01-jogador-e-cooperativo.md) |
| SPEC-02 | Coleta, um item na mão, mesas, seleção/retirada, duplicação e entrega | INV-* | [Inventário e atendimento](../../specs/02-inventario-e-atendimento.md) |
| SPEC-03 | Combinação de componentes, filtro, receita inválida e autocraft | REC-* | [Receitas e validação](../../specs/03-receitas-e-validacao.md) |
| SPEC-04 | Perfis/pedidos dos alunos, fila, reservas, capacidade, chegada e paciência | ALU-* | [Alunos, fila e paciência](../../specs/04-alunos-fila-e-paciencia.md) |
| SPEC-05 | NPC sem caminho, spawn/destino inacessível, A*, obstáculos e cache de rotas | NAV-* | [Navegação e algoritmos](../../specs/05-navegacao-e-algoritmos.md) |
| SPEC-06 | Vento, troca de direção, rival, ansiedade e acolhimento | EVT-* | [Eventos e Saúde](../../specs/06-eventos-e-saude.md) |
| SPEC-07 | Tempo de rodada, pontos/combo, vitória, desbloqueio, recorde e save | CAM-* | [Campanha e save](../../specs/07-fases-campanha-e-save.md) |
| SPEC-08 | HUD, menus, pausa, remapeamento, legibilidade, acessibilidade e áudio | UI-* | [Interface e áudio](../../specs/08-interface-acessibilidade-audio.md) |
| SPEC-09 | Diálogos, história, conteúdo cultural, aparência dos pins, sprites e camadas visuais | NAR-* | [Narrativa, conteúdo e arte](../../specs/09-narrativa-conteudo-e-arte.md) |
| SPEC-10 | Importação, exportação, distribuição, compatibilidade, desempenho e testes | VAL-* | [Validação e entrega](../../specs/10-validacao-e-entrega.md) |

Escolha pelo **comportamento quebrado**, não pelo nome do arquivo onde você suspeita que esteja a causa. Exemplos:

- Kit duplica na retirada: **SPEC-02**, com SPEC-01 relacionada se acontece na disputa entre jogadores.
- Receita aceita ingrediente errado: **SPEC-03**, com SPEC-02 relacionada.
- Aluno abandona antes do prazo: **SPEC-04**; se só ocorre com ansiedade, inclua SPEC-06.
- Pin não é salvo após vitória: **SPEC-07**. Pin salvo, mas com desenho errado: **SPEC-09**.
- Texto cortado ao usar 150%: **SPEC-08**. Jogo não importa ou não abre: **SPEC-10**.

Se não souber classificar, selecione **A classificar** e use `[BUG][TRIAGEM]` no título. A pessoa responsável deve definir a spec principal antes de concluir a triagem. Não escolha uma spec aleatória ou invente um ID de requisito.

## 3. Padrão de título

```text
[BUG][SPEC-XX] Comportamento observado em uma frase
```

Exemplo:

```text
[BUG][SPEC-02] Kit duplica quando P1 e P2 retiram da mesma mesa
```

Use o número com dois dígitos, de `01` a `10`. O formulário começa com `SPEC-XX`: substitua o marcador pela classificação escolhida. O GitHub não preenche esse prefixo automaticamente a partir do dropdown. Depois da triagem, título e campo **Spec principal** devem concordar.

## 4. Conteúdo da issue

O formulário pede:

- Spec principal e, quando houver, specs relacionadas.
- Requisito ou cenário, por exemplo `INV-12` e `INV-A06`. Se desconhecido, escreva **A identificar na triagem**.
- Versão/commit, versão do Godot, sistema operacional e controle.
- Modo, fase e quantidade de jogadores.
- Passos numerados, resultado esperado e resultado observado.
- Frequência, impacto e evidências disponíveis.

Este é um **exemplo fictício de preenchimento**, não um defeito confirmado:

```markdown
### Spec principal
SPEC-02 — Inventário e atendimento

### Specs relacionadas
SPEC-01 — Cooperação local

### Requisito ou cenário
INV-12; INV-A06

### Versão testada
Commit: <hash real ou data do ZIP>

### Ambiente
Godot 4.7.2; Windows 11; teclado compartilhado

### Modo e fase
Normal; Biblioteca; cooperativo; P1 menino e P2 menina

### Passos para reproduzir
1. Colocar Livro de Biologia e Estetoscópio na mesma mesa.
2. Aguardar o Kit de Medicina aparecer.
3. Aproximar ambos os jogadores com as mãos livres.
4. Segurar a interação de ambos quase simultaneamente.

### Resultado esperado
Só um jogador recebe o kit; a mesa deixa de oferecer esse resultado.

### Resultado observado
<Descreva somente o que realmente aconteceu no seu teste.>

### Frequência
<Por exemplo, 3 de 5 tentativas.>

### Impacto
<Por exemplo, impede atendimento ou permite duplicação.>

### Evidências
<Captura, vídeo ou trecho do Output; informar quando não houver.>
```

## 5. Para a pessoa ou IA que corrigir

Siga [CONTRIBUTING.md](../../CONTRIBUTING.md) e [AGENTS.md](../../AGENTS.md). O fluxo é:

1. Localizar a issue existente ou registrar o relato no padrão acima, quando o acesso ao GitHub estiver autorizado. Reutilizar o número em toda a correção.
2. Confirmar spec/requisito e reproduzir o defeito; registrar o resultado na issue. Resolver divergências pela decisão vigente, sem mudar regras silenciosamente.
3. Criar branch `fix/<numero>-spec-<xx>-<resumo>`; por exemplo, `fix/123-spec-02-retirada-unica`.
4. Corrigir a causa e executar verificação relevante, incluindo caso de regressão quando o risco justificar.
5. Abrir PR com título `[SPEC-02] Corrige retirada duplicada (#123)` e `Closes #123` no corpo. O fechamento automático depende do merge na branch padrão do GitHub.
6. Relatar o que foi verificado, o que ficou pendente e como o usuário pode repetir a validação. Aprovação humana não pode ser declarada pela IA.

Se a issue for de múltiplos sistemas, mantenha uma spec principal e liste as demais. Se forem defeitos independentes, separe-os e relacione os números. Etiquetas de GitHub ajudam, mas a classificação obrigatória fica no título e no corpo; este projeto não depende de etiquetas personalizadas existentes.

Sem acesso ao GitHub, prepare o relato em arquivo local no mesmo formato e informe que a issue ainda não foi criada. Continue o trabalho já autorizado que não dependa da publicação e não invente número de issue.
